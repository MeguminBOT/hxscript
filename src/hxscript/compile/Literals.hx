package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Frame.Finding;
import hxscript.compile.Frame.Local;
import hxscript.compile.Kind;
import hxscript.runtime.Nulled;
import hxscript.runtime.Numbers;
import hxscript.syntax.Expr;
import hxscript.types.ScriptedClass;
import hxscript.types.StructInit;

/** A function that is ready for a compiler. */
typedef Composed = {
	/** What it takes. */
	var args:Array<Argument>;

	/** What it does. */
	var e:Expr;

	/** What it answers. */
	var gives:Finding;
}

/** Makes lists, maps, structures and functions. */
class Literals {
	var body:Body;

	/** Whether what is composed stands inside of another function, so that it is called as a value, by whoever has anything for it. */
	var isInner:Bool = false;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/**
	 * Reads a function.
	 *
	 * @param args What it takes, as it is written.
	 * @param params The same, as it is meant.
	 * @param e What it does.
	 * @param gives What it has to answer, or null when nothing is written about that.
	 * @param bare What a `return` without a value answers, or null for nothing.
	 * @param first What has to happen before anything that is written, or null.
	 * @return The function.
	 */
	public function compose(args:Array<Argument>, params:Array<Parameter>, e:Null<Expr>, gives:Null<Kind>, ?bare:Term, ?first:Void->Void):Composed {
		var from:Position = body.at;
		var mark:Int = body.mark();
		var made:Array<Argument> = [];
		var found:Null<Finding> = null;

		var list:Array<Expr> = body.aside(function():Void {
			if (first != null)
				first();
			for (i => arg in args)
				made.push(parameter(arg, params[i]));
			found = body.within(gives, bare, () -> body.run(e));
		});

		body.restore(mark);
		body.at = from;
		return {args: made, e: {e: EBlock(list), pos: from}, gives: found};
	}

	/** Brings one argument into reach, and writes what it is when it is left out. */
	function parameter(arg:Argument, param:Parameter):Argument {
		if (arg.name == 'this')
			return self(arg, param.kind);

		var isWritten:Bool = arg.t != null;
		var isKnown:Bool = isWritten && !Types.isUnplaced(param.kind) && !Types.isOpen(param.kind);
		var id:String = body.frame.name(arg.name);
		var slot:Term = body.make(EIdent(id), KUnknown, false);

		if (param.rest == true) {
			body.declare(arg.name, {id: id, kind: param.kind, isSure: true, from: arg, isWritten: true, isSteady: !body.frame.changes(arg.name)});
			return {name: id};
		}

		if (param.opt && arg.value != null && !arg.value.e.match(EIdent('null'))) {
			var given:Null<Term> = null;
			var before:Array<Expr> = body.aside(() -> given = body.value(arg.value, param.kind));
			var made:Null<Term> = null;

			if (isWritten || param.kind == KFloat) {
				before = before.concat(body.aside(() -> given = Types.isAbstract(param.kind) ? body.abstracts.asItIs(given, param.kind) : body.convert.to(given, param.kind)));
				made = Types.isAbstract(param.kind) ? body.abstracts.asItIs(slot, param.kind) : isWritten ? body.convert.to(slot, param.kind) : body.make(ECheckType(slot.e, CTPath(['Float'], null)), KFloat);
			} else {
				before = before.concat(body.aside(() -> given = body.convert.open(given)));
				made = slot;
			}

			var joined:Term = body.joined(body.convert.isNull(slot), {out: before, term: given}, {out: [], term: made}, null);
			var local:Local = body.newLocal(arg.name, arg, param.kind, isWritten && isKnown || param.kind == KFloat, isWritten);
			body.put(EVar(local.id, body.slotOf(local), joined.e));
			return {name: id, opt: true};
		}

		var kind:Kind = param.opt ? Types.nullable(param.kind) : param.kind;
		if (isInner && isWritten && kind.match(KNull(KInt | KFloat | KBool))) {
			var given:Expr = body.convert.to(slot.as(KAny, false), kind).e;
			var local:Local = body.newLocal(arg.name, arg, kind, true, true);
			body.put(EVar(local.id, body.slotOf(local), given));
			return {name: id, opt: param.opt};
		}

		var found:Null<Finding> = isWritten ? null : body.frame.finding(arg);
		if (param.isTold == true) {
			var local:Local = body.newLocal(arg.name, arg, found?.kind ?? kind, found?.isSure ?? false, false);
			body.put(EVar(local.id, body.slotOf(local), told(slot, kind).e));
			return {name: id, opt: param.opt};
		}

		if (param.opt) {
			body.declare(arg.name, {
				id: id,
				kind: found?.kind ?? Types.loosened(param.kind),
				isSure: found?.isSure ?? isKnown,
				from: arg,
				isWritten: isWritten,
				isLeft: !isWritten && arg.value == null,
				isSteady: !body.frame.changes(arg.name)
			});
			return {name: id, opt: true};
		}

		switch (param.kind) {
			case KArray(of, true) if (isKnown && Access.isStoredAs(of)):
				if (body.isLoose || body.frame.finding(arg) != null) {
					body.declare(arg.name, {id: id, kind: KArray(of, false), isSure: true, from: arg, isWritten: true, isSteady: !body.frame.changes(arg.name)});
					return {name: id};
				}

				body.packed.push({id: id, of: of});
				var local:Local = body.newLocal(arg.name, arg, param.kind, true, true);
				body.put(EVar(local.id, body.slotOf(local), body.mk(ECheckType(slot.e, Types.written(param.kind)))));
				return {name: id};
			case _:
		}

		var local:Local = {
			id: id,
			kind: found?.kind ?? param.kind,
			isSure: found?.isSure ?? isKnown,
			from: arg,
			isWritten: isWritten,
			isSteady: !body.frame.changes(arg.name)
		};
		body.declare(arg.name, local);
		return {name: id, t: body.slotOf(local)};
	}

	/** @return What a function gets for an argument without a type, as the number or the truth value it is given there. */
	function told(slot:Term, kind:Kind):Term {
		var none:Term = Types.isBasic(kind) ? body.convert.unset(kind, true) : body.nothing();
		return body.helper('given', [slot, none, body.whole(switch (Types.solid(kind)) {
			case KInt: Numbers.INT;
			case KFloat: Numbers.FLOAT;
			case _: Numbers.NONE;
		})], kind, false);
	}

	/** Brings the value a function of an abstract is called on into reach, in a list of one when the function may put another one there. */
	function self(arg:Argument, kind:Kind):Argument {
		var rules:Rules = body.world.rulesOf(body.shape.of);
		var isShared:Bool = rules.sharesSelf(body.name);
		var local:Local = {
			id: body.frame.name('self@'),
			kind: Types.loosened(kind),
			isSure: !Types.isFree(kind) && !Types.isOpen(kind),
			from: arg,
			isWritten: true,
			isSteady: !isShared && !body.frame.changes('this'),
			isCell: isShared
		};
		body.declare('this', local);
		return {name: local.id, t: isShared ? null : body.slotOf(local)};
	}

	/** Declares `this` for the constructor of an abstract, which gives it its value. */
	public function unmade(arg:Argument, kind:Kind):Void {
		var isShared:Bool = body.world.rulesOf(body.shape.of).sharesSelf(body.name);
		var local:Local = {
			id: body.frame.name('self@'),
			kind: Types.loosened(kind),
			isSure: !Types.isFree(kind) && !Types.isOpen(kind),
			from: arg,
			isWritten: true,
			isSteady: false,
			isCell: isShared
		};
		body.declare('this', local);

		var given:Expr = body.convert.unset(local.kind, local.isSure).e;
		body.put(EVar(local.id, isShared ? null : body.slotOf(local), isShared ? body.mk(EArrayDecl([given])) : given));
	}

	/** @return What a function without a name does, takes and answers. */
	public function closure(args:Array<Argument>, e:Expr, ret:Null<CType>, want:Null<Kind>):Term {
		var params:Array<Parameter> = body.taking(args, e);
		var gives:Null<Kind> = ret == null ? null : Types.kindOf(ret, body.shape.scope);

		switch (want == null ? KUnknown : Types.solid(want)) {
			case KCallable(takes, wanted):
				for (i => param in params)
					if (args[i].t == null && i < takes.length && Types.isUnknown(param.kind))
						tell(param, args[i], e, takes[i].kind, takes[i].isUnsaid != true && Types.isBasic(Types.solid(takes[i].kind)));
				if (gives == null && !Types.isOpen(wanted) && !Types.isFree(wanted))
					gives = wanted;
			case _:
		}

		var made:Composed = inner(args, want == null ? passed(args, params, e) : params, e, gives);
		var fn:Expr = gathering(body.mk(EFunction(made.args, made.e, null, gives == null ? null : Types.written(gives))), params);
		return body.make(fn.e, KCallable(params, gives ?? made.gives.kind));
	}

	/** Notes what an argument without a type is by the place its function is written in, or by where that is handed on. */
	function tell(param:Parameter, arg:Argument, e:Expr, kind:Kind, isTold:Bool):Void {
		param.kind = isTold && body.isAsked(e, arg) ? Types.nullable(kind) : kind;
		param.isTold = isTold;
	}

	/**
	 * @param args What a function takes that is written where nothing says that.
	 * @param params The same, for those who call it: a script that does so by its name may give it anything.
	 * @param e What it does.
	 * @return The same for the function itself. One that is handed on makes what it gets what it takes there.
	 */
	function passed(args:Array<Argument>, params:Array<Parameter>, e:Expr):Array<Parameter> {
		var takes:Null<Array<Null<CType>>> = body.passedOn(args, e);
		if (takes == null)
			return params;

		return [
			for (i => param in params) {
				var kind:Kind = takes[i] == null ? KUnknown : Types.kindOf(takes[i], body.shape.scope);
				if (args[i].t != null || args[i].value != null || !Types.isUnknown(param.kind) || !Types.isBasic(Types.solid(kind)))
					param;
				else {
					var own:Parameter = Types.retaken(param, kind);
					tell(own, args[i], e, kind, true);
					own;
				}
			}
		];
	}

	/** Composes a function inside of another one. */
	function inner(args:Array<Argument>, params:Array<Parameter>, e:Expr, gives:Null<Kind>):Composed {
		var isLoose:Bool = body.isLoose;
		var wasInner:Bool = isInner;
		body.isLoose = isInner = true;
		var made:Composed = compose(args, params, e, gives);
		body.isLoose = isLoose;
		isInner = wasInner;
		return made;
	}

	/**
	 * @param fn A function whose last parameter holds the list of what is left, if it takes any number of arguments.
	 * @param params What it takes.
	 * @return The function as it is called.
	 */
	function gathering(fn:Expr, params:Array<Parameter>):Expr {
		var count:Int = params.length - 1;
		if (count < 0 || params[count].rest != true)
			return fn;

		var held:Expr = body.heldAt(new Term(fn.e, fn.pos, KUnknown, false), body.out.length).e;
		return Lower.gathering(held, count, body.at);
	}

	/**
	 * Reads a function with a name, which is a local that holds it.
	 *
	 * @param e The whole declaration.
	 * @param args What it takes.
	 * @param work What it does.
	 * @param name Its name.
	 * @param ret What it answers, as it is written.
	 */
	public function named(e:Expr, args:Array<Argument>, work:Expr, name:String, ret:Null<CType>):Void {
		var params:Array<Parameter> = body.taking(args, work);
		var gives:Null<Kind> = ret == null ? null : Types.kindOf(ret, body.shape.scope);
		var local:Local = body.newLocal(name, e, KCallable(params, gives ?? KUnknown), true, true);

		var made:Composed = inner(args, passed(args, params, work), work, gives);
		var fn:Expr = body.mk(EFunction(made.args, made.e, null, gives == null ? null : Types.written(gives)));
		if (gives == null)
			local.kind = KCallable(params, made.gives.kind);

		if (!local.isUsed) {
			body.put(EVar(local.id, null, gathering(fn, params)));
			return;
		}

		body.put(EVar(local.id, null, body.nothing().e));
		var given:Expr = gathering(fn, params);
		body.put(EBinop('=', body.mk(EIdent(local.id)), given));
	}

	/**
	 * Reads `f.bind(..)`.
	 *
	 * @param owner The function.
	 * @param args What it is given now, where `_` stands for what is given later.
	 * @param isMaker Whether it is a constructor, whose arguments all have to be given once it is a value.
	 * @return A function that takes the rest.
	 */
	public function bind(owner:Term, args:Array<Expr>, isMaker:Bool):Term {
		return bound(owner, args, null, isMaker);
	}

	/**
	 * @param owner A function.
	 * @param first What it is always given first.
	 * @return A function that takes the rest.
	 */
	public function bindFirst(owner:Term, first:Term):Term {
		return bound(owner, [], first, false);
	}

	/** Does the work of `bind` and `bindFirst`. */
	function bound(owner:Term, args:Array<Expr>, first:Null<Term>, isMaker:Bool):Term {
		var params:Array<Parameter> = [];
		var gives:Kind = KUnknown;
		switch (Types.solid(owner.kind)) {
			case KCallable(takes, answered):
				params = takes;
				gives = answered;
			case _:
		}
		if (args.length > params.length)
			throw new Unsupported('too many arguments to bind', body.at);

		var from:Position = body.at;
		var terms:Array<Term> = [body.hold(owner)];
		var open:Array<Parameter> = [];
		var holes:Array<Argument> = [];
		var passed:Array<Null<Term>> = [];
		var known:Map<String, Kind> = [];

		for (i => param in params) {
			if (param.rest == true)
				throw new Unsupported('bind of a function that takes any number of arguments', from);

			var given:Null<Expr> = i < args.length ? args[i] : null;
			if (i == 0 && first != null) {
				Types.infer(param.kind, first.kind, known, body.access.kindIn);
				passed.push(body.hold(body.convert.handed(first, Types.substitute(param.kind, known), param)));
			} else if (given == null && param.opt && first == null && !isMaker) {
				passed.push(body.nothing());
			} else if (given == null || given.e.match(EIdent('_'))) {
				var id:String = body.frame.name('left@');
				open.push(param);
				holes.push({name: id, opt: param.opt});
				passed.push(body.make(EIdent(id), KUnknown, false));
			} else {
				var kind:Kind = Types.substitute(param.kind, known);
				var term:Term = body.value(given, kind);
				Types.infer(param.kind, term.kind, known, body.access.kindIn);
				passed.push(body.hold(body.convert.handed(term, kind, param)));
				body.at = from;
			}
		}

		var call:Expr = body.mk(ECall(terms[0].e, [for (term in passed) term.e]));
		var work:Expr = body.mk(EBlock([gives == KVoid ? call : body.mk(EReturn(call))]));
		return body.make(EFunction(holes, work, null, null), Types.substitute(KCallable(open, gives), known));
	}

	/** @return A structure. */
	public function structure(fields:Array<{name:String, e:Expr}>, want:Null<Kind>):Term {
		var shape:Null<Structure> = switch (want == null ? KUnknown : Types.solid(want)) {
			case KStructure(shape): shape;
			case KClass(type, _) if (StructInit.isOn(type)): return object(type, fields, want);
			case _: null;
		}

		var terms:Array<Term> = body.several([
			for (field in fields) {
				var wanted:Null<Kind> = shape == null ? null : shape.kindOf(field.name);
				() -> placed(field.e, wanted);
			}
		]);

		for (term in terms)
			if (term.kind == KNever)
				return term;
			else if (term.kind == KVoid)
				throw new Unsupported('a field is given the result of something that has none', body.at);

		var world:Null<Environment> = body.shape.scope.environment;
		var held:Array<{name:String, kind:Kind}> = [
			for (i => field in fields)
				{
					name: field.name,
					kind: terms[i].kind == KNothing ? begun(field.e)
						: Types.holding(Types.kept(terms[i].kind), world == null ? 0 : world.nothings().at(Nulled.STRUCTURE + field.name))
				}
		];
		return body.make(EObject([for (i => field in fields) {name: field.name, e: body.convert.open(terms[i]).e}]), KStructure(Structure.of(held)));
	}

	/** Reads a value for a field of a structure. Where the type of that leaves something open, the value tells what it is. */
	function placed(e:Expr, wanted:Null<Kind>):Term {
		if (wanted == null || wanted.match(KParameter(_)))
			return body.firmed(body.value(e), e);

		var given:Term = body.value(e, wanted);
		if (Types.isBasic(wanted) && given.kind.match(KNull(_)) && body.isPartBare(e))
			wanted = KNull(wanted);
		var made:Term = body.convert.to(given, wanted);
		return Types.isFree(wanted) && !Types.isOpen(given.kind) ? made.as(given.kind, made.isSure && given.isSure) : made;
	}

	/**
	 * Makes an object of a class marked `@:structInit`.
	 *
	 * @param type The class.
	 * @param fields What is written, which is read in that order.
	 * @param want The kind that is wanted.
	 * @return The object.
	 */
	function object(type:ScriptedClass, fields:Array<{name:String, e:Expr}>, want:Kind):Term {
		var params:Array<Argument> = StructInit.parameters(type) ?? [];
		var places:Array<Int> = StructInit.places(type, params, [for (field in fields) field.name]);
		var isOrdered:Bool = true;
		for (i in 1...places.length)
			isOrdered = isOrdered && places[i - 1] < places[i];

		var given:Array<Expr> = [for (_ in params) body.mk(EIdent('null'))];
		var takes:Array<Parameter> = isOrdered ? [] : body.world.parameters(params, body.world.shapeOf(StructInit.holder(type)).scope);
		for (i => field in fields) {
			if (isOrdered) {
				given[places[i]] = field.e;
				continue;
			}

			var kind:Kind = takes[places[i]].opt ? Types.nullable(takes[places[i]].kind) : takes[places[i]].kind;
			var term:Term = body.convert.handed(body.value(field.e, kind), kind, takes[places[i]]);
			if (term.kind == KNever)
				return term;
			var name:String = 'field ' + field.name;
			var local:Local = body.newLocal(name, field, term.kind, term.isSure, true);
			body.put(EVar(local.id, term.e.t, term.e));
			given[places[i]] = body.mk(EIdent(name));
		}

		while (given.length > 0 && !places.contains(given.length - 1))
			given.pop();
		return body.calls.constructOf(type, type.path, given, want);
	}

	/** @return A list or a map. */
	public function list(list:Array<Expr>, want:Null<Kind>):Term {
		var wanted:Kind = want == null ? KUnknown : Types.solid(want);
		if (list.length == 1 && Loops.isComprehension(list[0]))
			return body.loops.comprehension(list[0], wanted);
		if (list.length == 0)
			return empty(wanted);
		if (list[0].e.match(EBinop('=>', _, _)))
			return map(list, wanted);

		var of:Null<Kind> = null;
		var declared:Null<Kind> = null;
		var isFixed:Bool = false;
		switch (wanted) {
			case KArray(held, fixed):
				declared = held;
				of = Types.isOpen(held) && !Types.isAbstract(held) ? null : held;
				isFixed = fixed;
			case _:
		}

		var from:Position = body.at;
		var isStored:Bool = of != null && isFixed && Access.isStoredAs(of);
		var terms:Array<Term> = body.several([
			for (e in list) () -> of == null ? body.convert.loosely(body.firmed(body.value(e), e), declared) : body.convert.stored(body.value(e, of), of, isStored)
		]);
		body.at = from;

		var joined:Kind = KNever;
		for (term in terms)
			if (term.kind == KNever)
				return term;
			else if (term.kind == KVoid)
				throw new Unsupported('a list is given the result of something that has none', from);
			else
				joined = Types.join(joined, term.kind);

		if (of != null)
			return body.make(EArrayDecl([for (term in terms) body.convert.open(term).e]), KArray(of, isFixed));
		return body.make(EArrayDecl([for (term in terms) body.convert.towards(term, joined).e]), KArray(joined == KNothing ? begun(list[0]) : Types.kept(joined), false));
	}

	/** @return What a place in a literal holds that begins with null: what a script puts there later tells. */
	function begun(e:Expr):Kind {
		return body.world.opened(e, KNothing, body.frame, false, () -> body.told(e));
	}

	/** @return What `[]` is where something is wanted. */
	public function empty(wanted:Kind):Term {
		return switch (wanted) {
			case KMap(key, _): newMap(key).as(wanted, true);
			case KHost(path = 'haxe.ds.StringMap' | 'haxe.ds.IntMap' | 'haxe.ds.ObjectMap', _): body.make(ENew('@' + path, []), wanted);
			case KHost('haxe.ds.EnumValueMap', _): body.make(ENew('@hxscript.runtime.ScriptedEnumMap', []), wanted);
			case KArray(_, _): body.make(EArrayDecl([]), wanted);
			case _: body.make(EArrayDecl([]), KArray(KNever, false));
		}
	}

	/** @return A map with nothing in it that takes such keys. */
	public function newMap(key:Kind):Term {
		var kind:Kind = KMap(key, KNever);
		return switch (Types.plain(Types.solid(key))) {
			case KText: body.make(ENew('@haxe.ds.StringMap', []), kind);
			case KInt: body.make(ENew('@haxe.ds.IntMap', []), kind);
			case KStructure(_) | KClass(_, _) | KInterface(_, _): body.make(ENew('@haxe.ds.ObjectMap', []), kind);
			case KHost(path, _) if (Type.resolveEnum(path) == null && Type.resolveClass(path) != null): body.make(ENew('@haxe.ds.ObjectMap', []), kind);
			case KEnum(_, _) | KHost(_, _): body.make(ENew('@hxscript.runtime.ScriptedEnumMap', []), kind);
			case _: body.helper('map', [], kind);
		}
	}

	/** Reads `[key => value]`. */
	function map(list:Array<Expr>, wanted:Kind):Term {
		var from:Position = body.at;
		var key:Null<Kind> = null;
		var of:Null<Kind> = null;
		var declared:Null<Kind> = null;
		switch (wanted) {
			case KMap(wantedKey, wantedOf):
				declared = wantedOf;
				key = Types.isOpen(wantedKey) ? null : wantedKey;
				of = Types.isOpen(wantedOf) ? null : wantedOf;
			case _:
		}

		var reads:Array<Void->Term> = [];
		for (e in list)
			switch (e.e) {
				case EBinop('=>', k, v):
					reads.push(() -> key == null ? body.firmed(body.value(k), k) : body.convert.to(body.value(k, key), key));
					reads.push(() -> of == null ? body.convert.loosely(body.firmed(body.value(v), v), declared) : body.convert.stored(body.value(v, of), of));
				case _:
					throw new Unsupported('a value without a key in a map', e.pos);
			}

		var terms:Array<Term> = body.several(reads);
		body.at = from;
		var keys:Kind = KNever;
		var values:Kind = KNever;
		var isSure:Bool = true;
		for (i => term in terms) {
			if (term.kind == KNever)
				return term;
			if (term.kind == KVoid)
				throw new Unsupported('a map is given the result of something that has none', from);
			if (i % 2 == 0) {
				keys = Types.join(keys, term.kind);
				isSure = isSure && term.isSure && !term.kind.match(KNull(_));
			} else
				values = Types.join(values, term.kind);
		}

		var kind:Kind = KMap(key ?? Types.kept(keys), of ?? (values == KNothing ? begun(switch (list[0].e) {
			case EBinop(_, _, v): v;
			case _: list[0];
		}) : Types.kept(values)));
		var isPlain:Bool = isSure && switch (Types.plain(key ?? keys)) {
			case KText | KInt: true;
			case _: false;
		}

		var held:Null<Term> = isPlain ? body.hold(newMap(key ?? keys)) : null;
		for (i in 0...terms.length >> 1) {
			var k:Term = body.convert.open(terms[i * 2]);
			var v:Term = body.convert.open(body.convert.towards(terms[i * 2 + 1], values));
			if (isPlain)
				body.put(ECall(body.mk(EField(held.e, 'set', false)), [k.e, v.e]));
			else if (held == null)
				held = body.hold(body.helper('put', [body.nothing(), k, v], KUnknown, false));
			else
				body.put(body.helper('put', [held, k, v], KUnknown, false).e.e);
		}

		return held.as(kind, true);
	}
}
#end
