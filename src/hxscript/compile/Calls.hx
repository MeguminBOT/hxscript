package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.compile.Names.Named;
import hxscript.compile.Types.Fit;
import hxscript.lib.stdlib.Shims;
import hxscript.runtime.Interp;
import hxscript.runtime.Origin;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Spot;
import hxscript.types.ArgumentTools;
import hxscript.types.Externs;
import hxscript.types.Inlined;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.Members;
import hxscript.types.ScriptedInterface;
import hxscript.types.ScriptedTypedef;
import hxscript.types.TypeCollection;
import hxscript.types.TypeParams;
import hxscript.types.TypeTools;

/** What a call is given, once it is known where each argument belongs. */
typedef Given = {
	/** The arguments, one for each parameter, or the ones that were written where nothing is known of the function. */
	var args:Array<Expr>;

	/** All that is left, when the last parameter takes that. */
	var ?rest:Array<Expr>;

	/** What was found out about the type parameters. */
	var bound:Map<String, Kind>;

	/** A list that is handed on behind all others. */
	var ?spread:Expr;

	/** How many arguments a function of the host takes, when only the values can tell which ones are left out. */
	var ?takes:Int;
}

/** Makes calls: finds what is called, puts the arguments where they belong and fills in what is left out. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedInterface)
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.runtime.Interp)
class Calls {
	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/**
	 * Reads a call.
	 *
	 * @param callee What is called.
	 * @param args What it is given.
	 * @param want What is wanted in this place, if that is known.
	 * @return What it answers.
	 */
	public function call(callee:Expr, args:Array<Expr>, want:Null<Kind>):Term {
		if (Access.isSafe(callee))
			return body.access.safely({e: ECall(callee, args), pos: body.at}, want);

		var around:Null<Expr> = called;
		called = callee;
		var made:Term = switch (callee.e) {
			case EParent(inner): call(inner, args, want);
			case EIdent('super'): baseConstructor(args);
			case EIdent(name): byName(name, args, want);
			case EField({e: EIdent('super')}, name, _): ofBase(name, args, want);
			case EField(owner, name, _): byField(owner, name, args, want);
			case EMeta(_, _, inner): call(inner, args, want);
			case _: ofValue(body.value(callee), args);
		}
		called = around;
		return made;
	}

	/** What is called, as it is written. */
	var called:Null<Expr> = null;

	/** @return What is called, by what is written on the way there where the value itself does not tell it, see `Origin.heldAs`. */
	function heldKind(callee:Term):Kind {
		var kind:Kind = Types.solid(callee.kind);
		var at:Null<Spot> = called == null || !Types.isUnknown(kind) ? null : body.placeOf(called);
		var held:Null<CType> = at == null ? null : body.shape.origin.heldAs(at);
		if (held == null)
			return kind;

		var written:Kind = Types.kindOf(held, body.shape.scope);
		return written.match(KCallable(_, _)) ? written : kind;
	}

	/**
	 * @param params What a function takes that is held as a value.
	 * @return The same as it is written somewhere on the way there, see `Origin.heldAs`, or with the mark that nobody wrote it.
	 */
	function takenHeld(params:Array<Parameter>):Array<Parameter> {
		var at:Null<Spot> = called == null ? null : body.placeOf(called);
		if (at == null)
			return params;

		var held:Null<CType> = body.shape.origin.heldAs(at);
		return [
			for (i => param in params) {
				var kind:Kind = held == null || !Types.isUnknown(param.kind) ? param.kind : Types.kindOf(Interp.takenAt(held, i), body.shape.scope);
				var taken:Parameter = Types.retaken(param, Types.isBasic(Types.solid(kind)) ? kind : param.kind);
				taken.isUnsaid = held == null && param.isHosted != true && (Types.isUnknown(param.kind) || Types.isBasic(Types.solid(param.kind)));
				taken;
			}
		];
	}

	/** Calls what a name stands for. */
	function byName(name:String, args:Array<Expr>, want:Null<Kind>):Term {
		if (body.local(name) != null)
			return ofValue(body.access.local(body.local(name)).read(), args);
		if (name == 'abstract')
			return ofValue(body.abstracts.self(), args);

		var own:Null<Named> = body.names.own(name);
		if (own == null && want != null) {
			var found = body.access.enumIn(want, name);
			if (found != null && !(found.type is ScriptedAbstract))
				return ofConstructor(found.type, name, args, found.params);
		}

		var found:Null<Named> = own ?? body.names.value(name);
		if (found != null && found.match(NMember(_, {kind: KFunction(_)}) | NStatic(_, {kind: KFunction(_)}) | NHosted(_) | NField(_, _)))
			body.takeBare();
		return switch (found) {
			case null: throw new Unsupported('Unknown identifier: $name', body.at);
			case NMember(holder, field): ofMember(body.self(), holder, field, args, body.paramsAt(holder), want);
			case NStatic(holder, field): ofStatic(holder, field, args, want);
			case NHosted(field): ofHosted(body.self(), body.shape.host, field, args);
			case NType(type): throw new Unsupported('$name is a type and called', body.at);
			case NField(type, field): ofType(type, field, args);
			case NConstructor(type, constructor): ofConstructor(type, constructor, args, null);
			case NBound:
				var given:Given = open(args, [], name == 'trace');
				var held:Term = body.make(EIdent(name), KUnknown, false);
				if (given.spread != null)
					handOn(body.nothing(), held, given, KUnknown);
				else if (name == 'trace')
					body.helper('trace', [held, body.make(EArrayDecl(given.args), KUnknown, false), position()], KVoid);
				else
					body.make(ECall(held.e, given.args), KUnknown, false);
		}
	}

	/** Calls what stands behind a dot. */
	function byField(owner:Expr, name:String, args:Array<Expr>, want:Null<Kind>):Term {
		var from:Position = body.at;
		var type:Dynamic = body.access.typeNamedBy(owner, name);
		if (type != null) {
			body.takeBare();
			return ofType(type, name, args, owner, want);
		}

		var bare:Int = body.bare;
		var mark:Int = body.out.length;
		var held:Term = body.value(owner);
		body.at = from;
		if (held.kind == KNever)
			return held;

		if (body.abstracts.isChanging(held.kind, name)) {
			body.out.resize(mark);
			body.bare = bare;
			return body.abstracts.callAt(owner, held.kind, name, args);
		}
		body.takeBare();
		return ofMethod(held, name, args, owner, want);
	}

	/**
	 * Calls a static of a type.
	 *
	 * @param type The type.
	 * @param name The static.
	 * @param args What it is given.
	 * @param named What the script names the type with, or null.
	 * @param want What is wanted in this place, if that is known.
	 * @return What it answers.
	 */
	function ofType(type:Dynamic, name:String, args:Array<Expr>, ?named:Expr, ?want:Kind):Term {
		type = Access.unalias(type);
		if (name == 'new')
			return constructOf(type, TypeTools.pathOf(type), args, null);

		if (isReplaced(type, name)) {
			var given:Given = open(args, []);
			return body.helper('replaced', [body.access.typeTerm(type), body.text(name), body.make(listed(given.args, given.spread).e, KUnknown, false)], KUnknown, false);
		}

		return switch (body.names.staticOf(type, name)) {
			case null:
				extension(body.access.typeTerm(type), name, args) ?? ofEnumType(type, name, args, named)
					?? throw new Unsupported('${TypeTools.pathOf(type)} has no field $name', body.at);
			case NStatic(holder, field): ofStatic(holder, field, args, want);
			case NField(host, field) if (TypeCollection.isCallable(World.nameOf(host).substr(1), field)): ofValue(body.access.ofHost(host, field).read(), args);
			case NField(host, field): ofHostStatic(host, field, args);
			case NConstructor(of, constructor):
				var wanted = want == null ? null : body.access.enumIn(want, constructor);
				ofConstructor(of, constructor, args, wanted == null || wanted.type != of ? null : wanted.params);
			case _: throw new Unsupported('$name is called', body.at);
		}
	}

	/**
	 * Calls a method of a value.
	 *
	 * @param owner The value.
	 * @param name The method.
	 * @param args What it is given.
	 * @param from What the value was read from.
	 * @param want What is wanted in this place, if that is known.
	 * @return What it answers.
	 */
	public function ofMethod(owner:Term, name:String, args:Array<Expr>, from:Expr, ?want:Kind):Term {
		if (name == 'match' && args.length == 1 && isEnumValue(owner.kind))
			return body.patterns.test(owner, args[0]);
		if (name == 'bind' && owner.kind.match(KCallable(_, _)))
			return body.literals.bind(owner, args, from.e.match(EField(_, 'new', _)));

		switch (Types.solid(owner.kind)) {
			case KType(type):
				return ofType(type, name, args, from, want);

			case KClass(type, params):
				var shape:Shape = body.world.shapeOf(type);
				var holder:Null<Shape> = shape.holderOf(name);
				if (holder != null)
					return ofMember(owner, holder, holder.members.get(name), args, Types.asBase(type, params, holder.type) ?? [], want);
				if (hasHosted(shape.host, name))
					return ofHosted(owner, shape.host, name, args);
				return extension(owner, name, args) ?? throw new Unsupported('${type.path} has no field $name', body.at);

			case KInterface(type, params):
				var found = type.required(name);
				if (found == null)
					return extension(owner, name, args) ?? ofHosted(owner, null, name, args);

				switch (found.field.kind) {
					case KFunction(fn):
						var bound:Map<String, Kind> = found.by == type ? Types.bind(type.decl.params, params) : [];
						var held:Array<Term> = [owner];
						var given:Given = arrange(Types.parameters(fn.args, found.by.interp, bound), args, held);
						var gives:Kind = Types.substitute(Types.kindOf(fn.ret, found.by.interp, bound), given.bound);
						return loosely(held[0], name, given, gives);
					case KVar(_):
						return ofValue(body.access.member(owner, name).read(), args);
				}

			case KAbstract(_, _):
				return body.abstracts.call(owner, name, args, from);

			case KParameter(_, by) if (by != null):
				return ofMethod(owner.bounded(), name, args, from, want);

			case KStructure(shape):
				if (shape.kindOf(name) != null)
					return ofValue(body.access.member(owner, name).read(), args);
				return extension(owner, name, args) ?? ofHosted(owner, null, name, args);

			case KEnum(_, _):
				return extension(owner, name, args) ?? ofEnumValue(owner, name, args);

			case KHost(path, _) if (Type.resolveEnum(path) != null || path == 'EnumValue'):
				return extension(owner, name, args) ?? ofEnumValue(owner, name, args);

			case KNothing:
				var made:Null<Term> = extension(owner, name, args);
				if (made != null)
					return made;
				return ofUnknown(owner.as(KUnknown, false), name, args, from);

			case KVoid:
				throw new Unsupported('a call on something that has no value', body.at);

			case KCaught(raised) if (Patterns.answersCaught(name)):
				var asked:Term = body.helper('raised', [owner.as(KUnknown, false), body.make(EIdent(raised), KUnknown, false), body.text(name)], KUnknown, false);
				return ofHosted(asked, null, name, args);

			case kind:
				var known:Null<Kind> = Known.fieldOf(kind, name);
				if (known != null)
					return ofKnown(owner, name, known, args, from);

				var cls:Null<Class<Dynamic>> = kind.match(KHost(_, _)) ? Type.resolveClass(kind.getParameters()[0]) : null;
				if (cls != null && hasHosted(cls, name))
					return ofHosted(owner, cls, name, args);

				if (cls != null)
					return extension(owner, name, args) ?? ofHosted(owner, cls, name, args);
				if (!Known.isWhole(kind))
					return ofUnknown(owner, name, args, from);

				var made:Null<Term> = extension(owner, name, args);
				if (made != null)
					return made;
				if (owner.isSure || name == 'append' || name == 'prepend')
					made = ofRest(owner, kind, name, args);
				if (made == null && owner.isSure)
					throw new Unsupported('${Types.describe(kind)} has no field $name', body.at);
				return made ?? ofUnknown(owner, name, args, from);
		}
	}

	/** Calls what the list of all arguments that are left has on top of other lists. */
	function ofRest(owner:Term, kind:Kind, name:String, args:Array<Expr>):Null<Term> {
		var of:Kind = switch (Types.solid(kind)) {
			case KArray(of, _): of;
			case _: return null;
		}

		if (name == 'toArray' && args.length == 0)
			return body.make(ECall(body.mk(EField(owner.e, 'copy', false)), []), KArray(of, false), owner.isSure);
		if (name != 'append' && name != 'prepend' || args.length != 1)
			return null;

		var list:Term = name == 'prepend' ? body.hold(owner) : owner;
		var terms:Array<Term> = [list];
		var mark:Int = body.out.length;
		terms.push(body.convert.stored(body.value(args[0], of), of));
		body.keep(terms, 1, mark);

		var one:Expr = body.make(EArrayDecl([terms[1].e]), KArray(of, false)).e;
		var first:Expr = name == 'append' ? terms[0].e : one;
		return body.make(ECall(body.mk(EField(first, 'concat', false)), [name == 'append' ? one : terms[0].e]), KArray(of, false), owner.isSure);
	}

	static function isEnumValue(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KEnum(_, _): true;
			case KHost(path, _): path == 'EnumValue' || Type.resolveEnum(path) != null;
			case _: false;
		}
	}

	/** @return Whether instances of a class of the host have a member of that name. */
	public static function hasHosted(type:Null<Class<Dynamic>>, name:String):Bool {
		return type != null && Type.getInstanceFields(type).indexOf(name) >= 0;
	}

	/** Asks an enum for what every one of them answers, or gives null when it is none or answers nothing of the kind. */
	function ofEnumType(type:Dynamic, name:String, args:Array<Expr>, named:Null<Expr>):Null<Term> {
		if (named == null || !(type is ScriptedEnum || TypeTools.isEnumType(type)))
			return null;

		var by:Null<String> = switch (name) {
			case 'getName': 'getEnumName';
			case 'getConstructors': 'getEnumConstructs';
			case 'createByName': 'createEnum';
			case 'createByIndex': 'createEnumIndex';
			case 'createAll': 'allEnums';
			case _: return null;
		}

		var made:Term = ofType(Type, by, [named].concat(args));
		var of:Kind = type is ScriptedEnum ? KEnum(cast type, []) : KHost(TypeTools.pathOf(type), []);
		return switch (name) {
			case 'createByName' | 'createByIndex': made.as(of, true);
			case 'createAll': made.as(KArray(of, false), made.isSure);
			case _: made;
		}
	}

	/** Asks an enum value for what every one of them answers. */
	function ofEnumValue(owner:Term, name:String, args:Array<Expr>):Term {
		inline function ask(by:String, kind:Kind):Term {
			return body.make(ECall(body.mk(EField(body.mk(EIdent('@Type')), by, false)), [owner.e]), kind);
		}

		return switch (name) {
			case 'getName' if (args.length == 0): ask('enumConstructor', KText);
			case 'getIndex' if (args.length == 0): ask('enumIndex', KInt);
			case 'getParameters' if (args.length == 0): ask('enumParameters', KArray(KUnknown, false));
			case 'equals' if (args.length == 1):
				var given:Given = open(args, [owner]);
				body.make(ECall(body.mk(EField(body.mk(EIdent('@Type')), 'enumEq', false)), [owner.e, given.args[0]]), KBool);
			case _: throw new Unsupported('$name of an enum value', body.at);
		}
	}

	/** Calls a method of a list, a text or another type whose members are known. */
	function ofKnown(owner:Term, name:String, known:Kind, args:Array<Expr>, from:Expr):Term {
		switch (known) {
			case KCallable(params, gives):
				var isLoose:Bool = switch (Types.solid(owner.kind)) {
					case KArray(_, isFixed): !isFixed || !owner.isSure;
					case KMap(_, _): !owner.isSure;
					case _: false;
				}
				var isFixed:Bool = switch (Types.solid(owner.kind)) {
					case KArray(of, true): Access.isStoredAs(of);
					case _: false;
				}

				var terms:Array<Term> = [];
				var held:Array<Term> = [owner];
				var takes:Array<Parameter> = name == 'concat' && args.length == 1 ? joinedTo(owner.kind, params, args[0]) : takenBy(owner.kind, name, params, args);
				var given:Given = arrange(isFixed ? fixed(takes) : takes, args, held, isLoose, terms, null, isSeeking(owner.kind, name, params));
				learn(from, owner.kind, name, terms);

				var kind:Kind = Types.substitute(gives, given.bound);
				var isSure:Bool = owner.isSure && !holdsElement(gives, name) || kind == KVoid;
				if (isLoose || name == 'map' || !owner.kind.match(KArray(_, _) | KNull(KArray(_, _))))
					kind = Types.loosened(kind);
				var resized:Null<Term> = name == 'resize' && args.length == 1 ? body.access.resized(held[0], given.args[0], from, args[0]) : null;
				if (resized != null)
					return resized;
				if (terms.length > 0 && isSearch(owner.kind, name, terms[0].kind))
					return body.convert.to(body.helper('search', [held[0], body.text(name), body.make(EArrayDecl(given.args), KUnknown, false)], KUnknown, false), kind);
				if (name == 'sort' && !owner.kind.match(KHost(_, _)))
					body.put(ECall(body.mk(EField(held[0].e, name, false)), given.args));
				else
					return body.make(ECall(body.mk(EField(held[0].e, name, false)), given.args), kind, isSure);
				return body.make(EIdent('null'), KVoid);

			case _:
				return ofValue(body.access.member(owner, name).read(), args);
		}
	}

	/** @return What a method of a list takes that keeps its elements as what is written for them, so that nothing else can be put there. */
	static function fixed(params:Array<Parameter>):Array<Parameter> {
		return [
			for (param in params) {
				var made:Parameter = Types.retaken(param, param.kind);
				made.isKept = false;
				made;
			}
		];
	}

	/** @return What is joined to a list, which holds null as well where a script writes the word in it. */
	static function joinedTo(owner:Kind, params:Array<Parameter>, arg:Expr):Array<Parameter> {
		var isHolding:Bool = switch (ExprTools.expr(arg)) {
			case EArrayDecl(list): Lambda.exists(list, one -> Spot.isNothing(one));
			case _: false;
		}
		return switch (Types.solid(owner)) {
			case KArray(of, _) if (isHolding && Types.isBasic(of)): [Types.retaken(params[0], KArray(KNull(of), false))];
			case _: params;
		}
	}

	/**
	 * @return What a method takes, which is null as well where Haxe puts that into a map or a list as it is, or where a script
	 *         gives it the word. What comes out of `Dynamic` stays what it is where Haxe does not look at it, see `Origin.isLeftThere`.
	 */
	function takenBy(owner:Kind, name:String, params:Array<Parameter>, args:Array<Expr>):Array<Parameter> {
		var at:Null<Int> = Interp.taken.get(name);
		if (at == null || at >= args.length || at >= params.length)
			return params;

		var kind:Kind = params[at].kind;
		var isLeft:Bool = kind.match(KNull(_)) && Types.isBasic(Types.solid(kind)) && body.isLeftThere(args[at]);
		if (!isLeft && (!Types.isFilled(kind) || !Types.solid(owner).match(KMap(_, _) | KHost(_, _))))
			return params;
		if (!isLeft && !Spot.isNothing(args[at]) && !body.isHandedOn(args[at]))
			return params;

		var taken:Array<Parameter> = params.copy();
		taken[at] = Types.retaken(params[at], isLeft ? kind : KNull(kind));
		if (isLeft)
			taken[at].isUnsaid = true;
		return taken;
	}

	/** @return Whether a method looks into a list for what may be a value of an enum, which `Compiled.search` does then. */
	static function isSearch(list:Kind, name:String, of:Kind):Bool {
		return #if hl false #else Types.solid(list).match(KArray(_, _)) && (isEnumValue(of) || Types.isOpen(of))
			&& @:privateAccess hxscript.runtime.Intrinsics.SEARCHING.contains(name) #end;
	}

	/** @return Whether a method only looks for an object among those a list has. */
	static function isSeeking(list:Kind, name:String, params:Array<Parameter>):Bool {
		return Types.solid(list).match(KArray(_, _) | KHost('haxe.ds.List' | 'List', _)) && params.length > 0 && !Types.isBasic(Types.solid(params[0].kind))
			&& Types.solid(params[0].kind) != KText && !Types.isAbstract(params[0].kind) && @:privateAccess hxscript.runtime.Intrinsics.SEARCHING.contains(name);
	}

	/** @return Whether a method answers one of the elements, which only a list with a written type keeps as what they are. */
	static function holdsElement(gives:Kind, name:String):Bool {
		return name == 'pop' || name == 'shift' || name == 'get';
	}

	/** Takes note of what is put into a list or a map no type was written for. */
	function learn(from:Expr, kind:Kind, name:String, terms:Array<Term>):Void {
		var held:Null<Frame.Local> = switch (ExprTools.expr(from)) {
			case EIdent(id): body.local(id);
			case _: null;
		}
		if (held == null || held.isWritten)
			return;

		switch ([Types.solid(kind), name]) {
			case [KArray(of, false), 'push' | 'unshift' | 'insert']:
				put(held, of, terms[terms.length - 1].kind, from, joined -> KArray(joined, false));
			case [KMap(key, of), 'set'] if (terms.length == 2):
				put(held, key, terms[0].kind, null, joined -> KMap(joined, of));
				put(held, of, terms[1].kind, null, joined -> KMap(key, joined));
			case _:
		}
	}

	/** Takes note that something else is put into a local's list, which an earlier use of that may have told what it holds. */
	function put(held:Frame.Local, of:Kind, given:Kind, from:Null<Expr>, make:Kind->Kind):Void {
		if (given == KNothing || given == KNever || Types.isAbstract(of) || Types.isTold(of))
			return;

		if (from != null && !Types.same(of, given))
			switch (body.told(from, true)) {
				case KArray(more = KInt | KFloat | KBool | KText, _): given = Types.join(given, more);
				case _:
			}

		var joined:Kind = Types.join(Types.begun(of), given);
		if (!Types.same(joined, of)) {
			body.frame.decide(held.from, make(joined), held.isSure);
			held.kind = make(joined);
		}
	}

	/**
	 * Calls a member of an instance of a script's class.
	 *
	 * @param owner The instance.
	 * @param holder The class that declares the member.
	 * @param field The member.
	 * @param args What it is given.
	 * @param params What is given for the type parameters of that class.
	 * @param want What is wanted in this place, if that is known.
	 * @return What it answers.
	 */
	function ofMember(owner:Term, holder:Shape, field:FieldDecl, args:Array<Expr>, params:Array<Kind>, want:Null<Kind>):Term {
		switch (field.kind) {
			case KVar(_):
				return ofValue(body.access.ofInstance(owner, holder, field, params).read(), args);

			case KFunction(fn):
				body.access.ofInstance(owner, holder, field, params);
				var bound:Map<String, Kind> = Types.bind(holder.declaration().params, params);
				var held:Array<Term> = [owner];
				var given:Given = arrange(body.world.parameters(fn.args, holder.scope), args, held, false, null, bound);
				var gives:Kind = body.world.gives(holder, field);
				var isHanded:Bool = body.given.hand(field.name, fn, held, given, gives, want);
				var isAlone:Bool = !body.isPresent(held[0]) && Inlined.runsAlone(holder.type, field);
				if (isAlone)
					given.args.unshift(held[0].e);
				var made:Term = finish(isAlone ? body.mk(EIdent(World.nameOf(holder.declared))) : held[0].e, isAlone ? field.name + Inlined.ALONE : field.name, given,
					untold(fn, gives, given, holder), body.world.isGiven(holder, field));
				return isHanded && made.kind != KVoid ? body.hold(made) : made;
		}
	}

	/**
	 * Calls an accessor that runs where there is no object too, see `Inlined`.
	 *
	 * @param owner What the property is asked of.
	 * @param name The accessor.
	 * @param args What it is given.
	 * @return The call, or null when `owner` is there for sure or the accessor is another one.
	 */
	public function alone(owner:Term, name:String, args:Array<Expr>):Null<Expr> {
		if (body.isPresent(owner))
			return null;

		switch (Types.solid(owner.kind)) {
			case KClass(type, _) if (type.runsAlone(name)):
				var holder:Shape = body.world.shapeOf(type).holderOf(name);
				var home:Expr = body.mk(EIdent(World.nameOf(holder.declared)));
				return body.mk(ECall(body.mk(EField(home, name + Inlined.ALONE, false)), [owner.e].concat(args)));
			case _:
				return null;
		}
	}

	/** Calls a static of a script's class. */
	public function ofStatic(holder:Shape, field:FieldDecl, args:Array<Expr>, ?want:Kind):Term {
		if (holder.isReceiver(field.name))
			return body.abstracts.ofOwn(holder, field, args);

		switch (field.kind) {
			case KVar(_):
				return ofValue(body.access.ofClass(holder, field).read(), args);

			case KFunction(fn):
				body.access.ofClass(holder, field);
				var given:Given = arrange(body.world.parameters(fn.args, holder.scope), args, []);
				var owner:Expr = body.mk(EIdent(World.nameOf(holder.declared)));
				var gives:Kind = body.world.gives(holder, field);
				var isHanded:Bool = body.given.hand(field.name, fn, null, given, gives, want);
				var made:Term = finish(owner, field.name, given, untold(fn, gives, given, holder), body.world.isGiven(holder, field));
				return isHanded && made.kind != KVoid ? body.hold(made) : made;
		}
	}

	/** @return What a function answers, in which a type parameter of its own that no argument tells is one its uses tell. */
	static function untold(fn:FunctionDecl, gives:Kind, given:Given, holder:Shape):Kind {
		if (fn.params == null || fn.params.length == 0)
			return gives;
		if (gives.match(KParameter(_) | KNull(KParameter(_))))
			return Types.constrained(gives, fn.ret, holder.scope, given.bound);
		return Types.substitute(gives, [for (name in fn.params) if (!given.bound.exists(name)) name => KNever]);
	}

	/**
	 * Puts a call of a function of a script together. One that takes any number of arguments is given them in a list, and has
	 * a name of its own for that.
	 */
	public function finish(owner:Expr, name:String, given:Given, gives:Kind, isGiven:Bool):Term {
		var args:Array<Expr> = given.rest == null ? given.args : given.args.concat([listed(given.rest, given.spread)]);
		if (name == '__init__' && owner.e.match(EIdent(_)) && !owner.e.match(EIdent('this' | 'super')))
			name = Lower.START;
		var callee:Expr = body.mk(EField(owner, given.rest == null ? name : name + Lower.REST, false));
		var kind:Kind = Types.loosened(Types.substitute(gives, given.bound));
		var isSure:Bool = isGiven && !Types.isUnplaced(gives);
		return body.make(ECall(body.mk(callee.e), args), kind, isSure || kind == KVoid);
	}

	/** @return A list of some values, and of what another list holds behind them. */
	function listed(list:Array<Expr>, more:Null<Expr>):Expr {
		var made:Expr = body.mk(EArrayDecl(list));
		return more == null ? made : (list.length == 0 ? more : body.mk(ECall(body.mk(EField(made, 'concat', false)), [more])));
	}

	/**
	 * Calls a method by its name, whatever the value has under it.
	 *
	 * @param isHosted Whether the value is one of a class of the host that has such a method. Anything else may be one the
	 *        interpreter made, which is asked in another way.
	 */
	function loosely(owner:Term, name:String, given:Given, gives:Kind, isHosted:Bool = false):Term {
		if (given.spread != null)
			return handOn(owner, body.make(EField(owner.e, name, false), KUnknown, false), given, gives);

		var args:Array<Expr> = given.rest == null ? given.args : given.args.concat(given.rest);
		if (isHosted)
			return body.make(ECall(body.mk(EField(owner.e, name, false)), args), gives, gives == KVoid);

		var asked:Array<Term> = [owner, body.text(name)];
		for (arg in args)
			if (!isIdle(arg))
				return body.helper('invoke', asked.concat([body.make(EArrayDecl(args), KUnknown, false)]), gives, gives == KVoid);
		return body.make(ECall(body.helper('method', asked, KUnknown, false).e, args), gives, gives == KVoid);
	}

	/** @return Whether nothing happens when an expression is read, so that it may as well be read later. */
	public static function isIdle(e:Expr):Bool {
		return switch (e.e) {
			case EConst(_) | EIdent(_) | EFunction(_, _, _, _, _): true;
			case _: false;
		}
	}

	/** Calls something with arguments that end in a list. */
	function handOn(owner:Term, callee:Term, given:Given, gives:Kind):Term {
		var list:Expr = listed(given.rest == null ? given.args : given.args.concat(given.rest), given.spread);
		return body.helper('apply', [owner, callee, body.make(list.e, KUnknown, false)], gives, gives == KVoid);
	}

	/** Calls a static of a class of the host. */
	function ofHostStatic(type:Dynamic, name:String, args:Array<Expr>):Term {
		var path:String = World.nameOf(type);
		if (path == '@Type' && (name == 'resolveClass' || name == 'resolveEnum')) {
			var given:Given = open(args, []);
			var found:Term = body.make(ECall(body.mk(EField(body.mk(EIdent(path)), name, false)), given.args), KUnknown, false);
			return body.helper('standing', [found], KUnknown, false);
		}

		var callee:Expr = body.mk(EField(body.mk(EIdent(path)), name, false));

		if (path == '@Std' && name == 'string' && args.length == 1) {
			var given:Term = body.value(args[0]);
			var made:Null<Term> = Types.isAbstract(given.kind) ? body.abstracts.asString(given) : null;
			return made ?? body.make(ECall(callee, [body.convert.to(given, KAny).e]), KText);
		}

		var known:Null<Kind> = Known.staticOf(path.substr(1), name);
		if (known != null)
			switch (known) {
				case KCallable(params, gives):
					var given:Given = arrange(params, args, []);
					var kind:Kind = Types.loosened(Types.substitute(gives, given.bound));
					return body.make(ECall(callee, given.args), kind, kind == KVoid || !Types.isUnplaced(gives) && !Types.isOpen(gives));
				case _:
			}

		var shape:Null<Array<Parameter>> = skipShape(type, name);
		var told:Null<Kind> = Known.hostedBy(type, name, true, body.shape.scope);
		var takes:Null<Array<Parameter>> = Known.taken(told);
		var gives:Kind = Known.given(told);
		if (ArgumentTools.lists(name))
			return invoke(body.access.typeTerm(type), name, allOf(open(args, [], takes)), shape).as(gives, false);

		var given:Given = shape == null ? open(args, [], takes) : arrangeHost(shape, args, [], takes);
		if (given.spread != null)
			return handOn(body.access.typeTerm(type), body.make(callee.e, KUnknown, false), given, KUnknown);
		if (given.takes != null)
			return invoke(body.access.typeTerm(type), name, body.mk(EArrayDecl(given.args)), shape).as(gives, false);
		return body.make(ECall(callee, given.args), gives, false);
	}

	/** @return Whether something else stands in for a static function of the host, or the host has no such function to call. */
	static function isReplaced(type:Dynamic, name:String):Bool {
		if (!TypeTools.isClass(type) || @:privateAccess Interp.resolveCallShim(type, name) == null)
			return false;
		return !Shims.isAlike(World.nameOf(type).substr(1) + '.$name') || Type.getClassFields(type).indexOf(name) < 0;
	}

	/** Calls a method of the host that is left to find out which arguments were left out. */
	function invoke(owner:Term, name:String, args:Expr, shape:Null<Array<Parameter>>):Term {
		var given:Array<Term> = [owner, body.text(name), body.make(args.e, KUnknown, false)];
		if (shape == null ? positioned.exists(name) : Lambda.exists(shape, part -> isPosition(part.kind)))
			given.push(position());
		return body.helper('invoke', given, KUnknown, false);
	}

	/** @return All arguments as one list. */
	function allOf(given:Given):Expr {
		return listed(given.args, given.spread);
	}

	/** Reads what the constructor of a class of the host is given, or a method that has to be told how many arguments there are. */
	function forHost(type:Class<Dynamic>, name:Null<String>, shape:Null<Array<Parameter>>, args:Array<Expr>, ?bound:Map<String, Kind>):Given {
		var takes:Null<Array<Parameter>> = Known.taken(Known.hostedBy(type, name ?? 'new', false, body.shape.scope, bound));
		if (!(name == null ? ArgumentTools.listsNew(type) : ArgumentTools.lists(name)))
			return shape == null || name != null && args.length >= shape.length && !isGathering(shape) ? open(args, [], takes) : arrangeHost(shape, args, [], takes);

		var given:Given = open(args, [], takes);
		given.takes = shape == null ? given.args.length : shape.length;
		return given;
	}

	/** Every argument of a call that has to write down each of them, though only the values can tell which ones were left out. */
	function completed(type:Class<Dynamic>, name:Null<String>, given:Given):Array<Expr> {
		if (given.takes == null)
			return given.args;

		var args:Array<Term> = [
			body.access.typeTerm(type),
			name == null ? body.nothing() : body.text(name),
			body.make(EArrayDecl(given.args), KUnknown, false),
			body.whole(given.takes),
			position()
		];
		var held:Term = body.hold(body.helper('completed', args, KUnknown, false));
		return [for (i in 0...given.takes) body.mk(EArray(held.e, body.whole(i).e))];
	}

	/** Calls a method of an instance of the host, or of something only the value itself knows. */
	function ofHosted(owner:Term, type:Null<Class<Dynamic>>, name:String, args:Array<Expr>):Term {
		var held:Array<Term> = [owner];
		var shape:Null<Array<Parameter>> = type == null ? null : skipShape(type, name);
		var told:Null<Kind> = Known.hosted(owner.kind, name, body.shape.scope) ?? Known.hostedBy(type, name, false, body.shape.scope);
		var takes:Null<Array<Parameter>> = Known.taken(told);
		var gives:Kind = Known.given(told);
		if (ArgumentTools.lists(name)) {
			var given:Expr = allOf(open(args, held, takes));
			return invoke(held[0], name, given, shape).as(gives, false);
		}
		if (shape == null || args.length >= shape.length && !isGathering(shape)) {
			var given:Given = open(args, held, takes);
			return loosely(held[0], name, given, gives, hasHosted(type, name));
		}

		var given:Given = arrangeHost(shape, args, held, takes);
		if (given.takes != null)
			return invoke(held[0], name, body.mk(EArrayDecl(given.args)), shape).as(gives, false);
		return body.make(ECall(body.mk(EField(held[0].e, name, false)), given.args), gives, false);
	}

	/** Calls a method of something nothing is known about: its own, or one that a `using` brings. */
	function ofUnknown(owner:Term, name:String, args:Array<Expr>, ?from:Expr):Term {
		if (name == 'bind')
			return bindLoosely(owner, args);

		var first:Dynamic = forAnything(owner.kind, name);
		if (first != null)
			return extension(owner, name, args, [first]);

		var holders:Array<Dynamic> = holdersOf(owner.kind, name);
		var held:Array<Term> = [owner];
		var given:Given = open(args, held, false, null, from != null && isHolder(from));
		if (holders.length > 0)
			return eitherWay(held[0], name, given, holders);
		var resized:Null<Term> = name == 'resize' && args.length == 1 && given.spread == null && from != null ? body.access.resized(held[0], given.args[0], from, args[0]) : null;
		if (resized != null)
			return resized.as(KUnknown, false);
		if (given.spread == null && ENUM_METHODS.get(name) == args.length)
			return body.helper('ofEnum', [held[0], body.text(name), body.make(EArrayDecl(given.args), KUnknown, false)], KUnknown, false);
		if (given.spread == null ? isSkippable(name, args.length) : ArgumentTools.gathers(name) || ArgumentTools.lists(name))
			return invoke(held[0], name, allOf(given), null).as(Types.within(owner.kind), false);
		return loosely(held[0], name, given, Types.within(owner.kind));
	}

	/** @return Whether something is a list or a map by all that is written, where the value alone does not say so to the compiler. */
	function isHolder(e:Expr):Bool {
		var kind:Null<Kind> = body.told(e);
		return kind != null && Types.solid(kind).match(KArray(_, _) | KMap(_, _) | KHost('haxe.ds.List' | 'List', _));
	}

	/** Gives something that is most likely a function some of its arguments. */
	function bindLoosely(owner:Term, args:Array<Expr>):Term {
		var isLeft:Array<Bool> = [for (arg in args) arg.e.match(EIdent('_'))];
		var held:Array<Term> = [owner];
		var given:Given = open([for (i => arg in args) isLeft[i] ? body.nothing().e : arg], held);
		if (given.spread != null)
			throw new Unsupported('bind of a list of arguments', body.at);

		var left:Array<Expr> = [for (i => isOpen in isLeft) if (isOpen) body.whole(i).e];
		return body.helper('bound', [held[0], body.make(EArrayDecl(given.args), KUnknown, false), body.make(EArrayDecl(left), KUnknown, false)], KUnknown, false);
	}

	/** What every enum value can be asked, and how many arguments that takes. */
	static final ENUM_METHODS:Map<String, Int> = ['getName' => 0, 'getIndex' => 0, 'getParameters' => 0, 'equals' => 1];

	/** Calls a method the value may have, or else the first function a `using` brings that takes it. */
	function eitherWay(owner:Term, name:String, given:Given, holders:Array<Dynamic>):Term {
		return body.helper('either', [
			owner,
			body.text(name),
			body.make(listed(given.args, given.spread).e, KUnknown, false)
		].concat(asked(name, holders)).concat(isSkippable(name, given.args.length) && positioned.exists(name) ? [position()] : []), KUnknown, false);
	}

	/**
	 * @param name A function.
	 * @param holders The types a `using` names that have it.
	 * @return These types for the program, and what the function of each takes first, for `Compiled.takes` to tell.
	 */
	public function asked(name:String, holders:Array<Dynamic>):Array<Term> {
		var takes:Array<Expr> = [
			for (holder in holders) {
				var kind:Kind = firstKind(holder, name);
				switch (Types.solid(kind)) {
					case KInt: body.mk(EIdent('@Int'));
					case KFloat: body.mk(EIdent('@Float'));
					case KBool: body.mk(EIdent('@Bool'));
					case KText: body.mk(EIdent('@String'));
					case KArray(_, _): body.mk(EIdent('@Array'));
					case KCallable(_, _): body.mk(EArrayDecl([body.text('()').e]));
					case KStructure(shape): body.mk(EArrayDecl([for (field in shape.fields) if (!shape.isOptional(field.name)) body.text(field.name).e]));
					case KUnknown | KAny | KSealed | KParameter(_): body.nothing().e;
					case known:
						var type:Null<String> = Convert.typeNameOf(known);
						if (type == null)
							throw new Unsupported('$name, which a using brings for ${Types.describe(kind)}', body.at);
						body.mk(EIdent(type));
				}
			}
		];

		return [
			body.make(EArrayDecl([for (holder in holders) body.access.typeTerm(holder).e]), KUnknown, false),
			body.make(EArrayDecl(takes), KUnknown, false)
		];
	}

	/** The names of host methods with an argument in the middle that may be left out, and how many arguments they take. */
	static var skippable:Null<Map<String, Int>> = null;

	/** Stands for any number of arguments. */
	static inline var GATHERING:Int = 0x7FFFFFFF;

	/** The names of methods of the host that are told where they are called. */
	static var positioned:Map<String, Bool> = [];

	/** @return Whether some class of the host has a method of that name that takes more, of which some may be left out. */
	static function isSkippable(name:String, count:Int):Bool {
		if (skippable == null) {
			skippable = ['substr' => 2, 'substring' => 2, 'indexOf' => 2, 'lastIndexOf' => 2, 'slice' => 2];
			for (info in TypeCollection.main.types.all)
				if (info.methodSkip != null)
					for (method => shape in info.methodSkip) {
						if (ArgumentTools.gathers(method)) {
							skippable.set(method, GATHERING);
							continue;
						}
						var parts:Array<String> = shape.split('|');
						if ((skippable.get(method) ?? 0) < parts.length)
							skippable.set(method, parts.length);
						if (parts.contains('?@'))
							positioned.set(method, true);
					}
		}

		return count < (skippable.get(name) ?? 0) || ArgumentTools.lists(name);
	}

	/** @return What a method of the host takes, when something in the middle of it may be left out. */
	static function skipShape(type:Null<Class<Dynamic>>, name:String):Null<Array<Parameter>> {
		while (type != null) {
			var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(type));
			var shape:Null<String> = infos == null || infos.length == 0 ? null : infos[0].methodSkip?.get(name);
			if (shape != null)
				return readShape(shape);
			type = Type.getSuperClass(type);
		}

		return null;
	}

	/** @return What a written shape says, see `TypeInfo.ctorSkip`. */
	public static function readShape(shape:String):Array<Parameter> {
		return [
			for (i => part in shape.split('|')) {
				var isOptional:Bool = part.charAt(0) == '?';
				var isRest:Bool = part.substr(0, 3) == '...';
				var key:String = isOptional ? part.substr(1) : isRest ? part.substr(3) : part;
				{name: 'arg$i', kind: kindBy(key), opt: isOptional, rest: isRest, key: key};
			}
		];
	}

	/**
	 * @param key A type as the build wrote it down.
	 * @param isWhole Whether every field of a structure has to be there.
	 * @return What it is, as far as one kind says it.
	 */
	static function kindBy(key:String, isWhole:Bool = false):Kind {
		return switch (key) {
			case '': KUnknown;
			case 'Int': KInt;
			case 'Float' | 'Single': KFloat;
			case 'Bool': KBool;
			case 'String': KText;
			case 'Array': KArray(KUnknown, false);
			case 'Map': KMap(KUnknown, KUnknown);
			case '()': KCallable([], KUnknown);
			case '@': KHost('haxe.PosInfos', []);
			case _ if (key.indexOf('/') > 0): KUnknown;
			case _ if (key.charAt(0) == '{'):
				var names:Array<String> = key.length == 2 ? [] : key.substring(1, key.length - 1).split(',');
				var spare:Array<String> = [for (name in names) if (name.charAt(0) == '?') name.substr(1)];
				KStructure(Structure.of([for (name in names) {name: name.charAt(0) == '?' ? name.substr(1) : name, kind: KUnknown}], isWhole ? null : spare));
			case path: KHost(path, []);
		}
	}

	/**
	 * @param kind What is given.
	 * @param key What a function of the host takes, as the build wrote it down.
	 * @return How surely it can be given.
	 */
	static function suits(kind:Kind, key:String):Fit {
		if (key.indexOf('/') > 0) {
			var best:Fit = No;
			for (one in key.split('/'))
				switch (suits(kind, one)) {
					case Yes: return Yes;
					case Maybe: best = Maybe;
					case No:
				}
			return best;
		}

		return switch ([Types.solid(kind), key]) {
			case [KCallable(_, _), '()']: Yes;
			case [KType(type), 'Class']: TypeTools.isClass(type) || type is ScriptedClass || type is ScriptedInterface ? Yes : No;
			case [KType(type), 'Enum']: TypeTools.isEnumType(type) || type is ScriptedEnum ? Yes : No;
			case [KType(_), '()' | 'Map' | 'EnumValue']: No;
			case [KHost(path, _), 'EnumValue'] if (Type.resolveEnum(path) != null): Yes;
			case [known, _]: Types.fits(known, kindBy(key, !known.match(KStructure(_))));
		}
	}

	/** Where what the arguments of a constructor of the host tell of its type parameters goes while they are read, or null. */
	var finding:Null<Map<String, Kind>> = null;

	/**
	 * Reads an argument for a function of the host.
	 *
	 * @param arg The argument.
	 * @param at Which one it is.
	 * @param takes What the function takes, or null when that is not known.
	 * @return It, converted where it is a value of an abstract and something else is taken.
	 */
	function handed(arg:Expr, at:Int, takes:Null<Array<Parameter>>):Term {
		var kind:Null<Kind> = takes == null ? null : meantFor(arg, at, takes);
		var into:Null<Map<String, Kind>> = finding;
		finding = null;
		var given:Term = kind == null || Types.isOpen(kind) ? body.value(arg) : body.value(arg, kind);
		finding = into;
		if (kind != null)
			Types.meet(given.kind, kind);
		if (into != null && kind != null)
			Types.infer(kind, given.kind, into, body.access.kindIn);
		if (kind == null || Types.isOpen(kind))
			return body.convert.loosely(given, kind);

		if (Types.isAbstract(given.kind) ? Types.isSameAbstract(given.kind, kind) : !body.abstracts.isMade(given.kind, kind))
			return given;
		return body.convert.to(given, kind, true);
	}

	/** @return What a function takes where an argument goes: one that may be left out is passed over when that shows in how the argument is written. */
	function meantFor(arg:Expr, at:Int, takes:Array<Parameter>):Null<Kind> {
		var last:Null<Parameter> = takes[takes.length - 1];
		if (last != null && last.rest == true && at >= takes.length - 1)
			return Types.elementOf(last.kind);
		if (at >= takes.length)
			return null;

		var i:Int = at;
		while (i < takes.length) {
			if (isMeant(arg, takes[i].kind))
				return takes[i].kind;
			if (!takes[i].opt)
				break;
			i++;
		}
		return takes[at].kind;
	}

	/** @return Whether an argument can be for a kind, as far as the way it is written tells. */
	function isMeant(arg:Expr, kind:Kind):Bool {
		return switch ([ExprTools.expr(arg), Types.solid(kind)]) {
			case [EIdent(name) | ECall({e: EIdent(name)}, _), _] if (TypeTools.isTypeIdentifier(name) && body.local(name) == null): body.access.enumIn(kind, name) != null;
			case [EFunction(_, _, _, _, _) | EObject(_), KInt | KFloat | KBool | KText | KArray(_, _) | KMap(_, _) | KHost(_, _)]: false;
			case [EFunction(_, _, _, _, _), KStructure(_)] | [EObject(_), KCallable(_, _)]: false;
			case [EArrayDecl(_), KInt | KFloat | KBool | KText | KCallable(_, _) | KStructure(_)]: false;
			case _: true;
		}
	}

	/** Puts arguments where a function of the host takes them, and hands the list on where only the values can tell. */
	function arrangeHost(shape:Array<Parameter>, args:Array<Expr>, before:Array<Term>, ?takes:Array<Parameter>):Given {
		var terms:Array<Term> = before.copy();
		var isSpread:Bool = false;
		for (i => arg in args) {
			var mark:Int = body.out.length;
			switch (arg.e) {
				case EUnop('...', true, inner) if (i == args.length - 1 && isGathering(shape)):
					terms.push(body.value(inner));
					isSpread = true;
				case _:
					terms.push(body.convert.open(handed(arg, i, takes)));
			}
			body.keep(terms, terms.length - 1, mark);
		}
		for (i in 0...before.length)
			before[i] = terms[i];

		var given:Array<Term> = terms.slice(before.length);
		var last:Null<Term> = isSpread ? given.pop() : null;
		var placed:Array<Expr> = [];
		var at:Int = 0;
		var isSkipped:Bool = false;

		for (part in shape) {
			if (part.rest == true) {
				placed.push(listed([while (at < given.length) given[at++].e], last?.e));
				isSkipped = true;
				continue;
			}

			if (at >= given.length) {
				if (!part.opt)
					throw new Unsupported('too few arguments', body.at);
				placed.push(blank(part).e);
				isSkipped = isSkipped || part.kind.match(KHost('haxe.PosInfos', _));
				continue;
			}

			var fit:Fit = given[at].kind == KNothing ? Yes : suits(given[at].kind, part.key);
			if (fit == Yes && !given[at].isSure && !Types.isOpen(part.kind))
				fit = Maybe;

			if (!part.opt || fit == Yes)
				placed.push(given[at++].e);
			else if (fit == No) {
				placed.push(blank(part).e);
				isSkipped = true;
			} else if (isSpread)
				throw new Unsupported('a list handed on behind an argument that may be left out', body.at);
			else
				return {args: [for (term in given) term.e], bound: [], takes: shape.length};
		}

		if (at < given.length)
			return {args: [for (term in given) term.e], bound: []};
		return {args: isSkipped ? placed : [for (term in given) term.e], bound: []};
	}

	/** @return Whether a function of the host takes a rest argument. */
	static function isGathering(shape:Null<Array<Parameter>>):Bool {
		return shape != null && shape.length > 0 && shape[shape.length - 1].rest == true;
	}

	/** @return What stands for an argument that is left out. */
	public function blank(part:Parameter):Term {
		return isPosition(part.kind) ? position() : body.nothing();
	}

	static function isPosition(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KHost('haxe.PosInfos', _): true;
			case KStructure(shape): shape.fields.length == 5 && shape.isPosition();
			case _: false;
		}
	}

	/** @return The place of the call, the way `haxe.PosInfos` tells it. */
	function position():Term {
		return body.make(EObject([
			{name: 'fileName', e: body.text(body.at.origin).e},
			{name: 'lineNumber', e: body.whole(body.at.line).e},
			{name: 'className', e: body.text(body.shape.of == null ? body.shape.type.path : body.shape.of.holder).e},
			{name: 'methodName', e: body.text(ScriptedAbstract.heldAs(body.member)).e}
		]), KUnknown, false);
	}

	/** Reads arguments for something of which nothing is known, but that it may be a list or a map, see `Body.firmed`. */
	public function open(args:Array<Expr>, before:Array<Term>, isShown:Bool = false, ?takes:Array<Parameter>, isHeld:Bool = false):Given {
		var terms:Array<Term> = before.copy();
		var spread:Null<Term> = null;

		for (i => arg in args) {
			var mark:Int = body.out.length;
			switch (arg.e) {
				case EUnop('...', true, inner):
					if (i < args.length - 1)
						throw new Unsupported('... before another argument', arg.pos);
					spread = body.value(inner);
				case _:
					var given:Term = isHeld ? body.firmed(handed(arg, i, takes), arg) : handed(arg, i, takes);
					var shown:Null<Term> = isShown && Types.isAbstract(given.kind) ? body.abstracts.asString(given) : null;
					terms.push(shown ?? body.convert.open(given));
			}
			body.keep(terms, spread == null ? terms.length - 1 : terms.length, mark);
		}

		for (i in 0...before.length)
			before[i] = terms[i];
		return {args: [for (term in terms.slice(before.length)) term.e], bound: [], spread: spread?.e};
	}

	/** @return Whether an argument is a function that does not say what it takes, where a type parameter stands that is not known so far. */
	static function isAsking(arg:Expr, kind:Kind):Bool {
		return switch ([ExprTools.expr(arg), Types.solid(kind)]) {
			case [EFunction(args, _, null, _, _), KCallable(takes, _)]:
				Lambda.exists(args, one -> one.t == null && one.value == null) && Lambda.exists(takes, one -> Types.isFree(one.kind));
			case _: false;
		}
	}

	/** Has the types that are written in a function say what the type parameters stand for in the place it is put. */
	function tellWritten(arg:Expr, kind:Kind, known:Map<String, Kind>, bound:Null<Map<String, Kind>>):Void {
		switch ([ExprTools.expr(arg), Types.solid(kind)]) {
			case [EFunction(args, _, _, _, _), KCallable(takes, _)]:
				for (i => one in args)
					if (one.t != null && i < takes.length)
						Types.inferMore(takes[i].kind, Types.kindOf(one.t, body.shape.scope), known, bound, body.access.kindIn);
			case _:
		}
	}

	/**
	 * Reads arguments and puts them where a function takes them. A function that does not say what it takes is read last,
	 * when the others have told what the type parameters stand for.
	 *
	 * @param params What the function takes.
	 * @param args What it is given.
	 * @param before What was read already, which must not be overtaken. It is kept in locals where that is needed.
	 * @param isLoose Whether what is given is only stored the way the function stores it, without a check.
	 * @param read Where what was read goes, which whoever calls a method of a list or a map asks for.
	 * @param bound What is known already of the type parameters.
	 * @param isSeeking Whether the function only looks for the first one, which may be anything then.
	 * @return The arguments in the order the function takes them.
	 */
	public function arrange(params:Array<Parameter>, args:Array<Expr>, before:Array<Term>, isLoose:Bool = false, ?read:Array<Term>,
			?bound:Map<String, Kind>, isSeeking:Bool = false):Given {
		var from:Position = body.at;
		var known:Map<String, Kind> = bound == null ? [] : bound.copy();
		var terms:Array<Term> = before.copy();
		var spread:Null<Term> = null;
		var fixed:Null<Int> = null;
		var at:Int = 0;
		var late:Array<{term:Int, read:Int, arg:Expr, param:Parameter}> = [];

		var spare:Int = args.length;
		for (param in params)
			if (!param.opt && param.rest != true)
				spare--;
		if (spare < 0)
			throw new Unsupported('Invalid number of parameters. Got ${args.length}, required ${args.length - spare}', from);

		for (param in params) {
			var kind:Kind = taken(param.kind, known, at < args.length ? args[at] : null);

			if (param.rest == true) {
				fixed = terms.length;
				while (at < args.length) {
					var of:Kind = taken(Types.elementOf(param.kind), known, args[at]);
					var mark:Int = body.out.length;
					switch (args[at].e) {
						case EUnop('...', true, inner):
							if (at < args.length - 1)
								throw new Unsupported('... before another argument', args[at].pos);
							var list:Term = body.value(inner, Types.isUnknown(of) || Types.isFree(of) ? null : KArray(of, false));
							Types.inferMore(param.kind, list.kind, known, bound, body.access.kindIn);
							spread = body.convert.to(list, KArray(KUnknown, false));
							body.at = from;
							body.keep(terms, terms.length, mark);
						case _:
							var given:Term = body.value(args[at], of);
							Types.inferMore(Types.elementOf(param.kind), given.kind, known, bound, body.access.kindIn);
							terms.push(param.isHosted == true ? body.convert.to(given, of, true) : body.convert.stored(given, of));
							body.keep(terms, terms.length - 1, mark);
					}
					at++;
				}
				break;
			}

			if (at >= args.length || param.opt && spare <= 0) {
				terms.push(blank(param));
				continue;
			}

			if (at < args.length - 1 && !param.opt && isAsking(args[at], kind)) {
				tellWritten(args[at], param.kind, known, bound);
				late.push({term: terms.length, read: read == null ? 0 : read.length, arg: args[at], param: param});
				terms.push(body.nothing());
				if (read != null)
					read.push(body.nothing());
				at++;
				continue;
			}

			var mark:Int = body.out.length;
			if (param.opt)
				kind = Types.nullable(kind);
			var given:Term = body.value(args[at], kind);
			body.at = from;
			if (Types.solid(param.kind).match(KParameter(_, _)) && Types.isBasic(Types.solid(kind)) && Types.isAnything(given.kind) && body.isLeftThere(args[at]))
				kind = KUnknown;
			if (param.isUnsaid == true && Types.isAnything(given.kind)) {
				given = body.filledIn(given, args[at]);
				kind = KUnknown;
			} else if (isLoose || read != null || param.kind.match(KParameter(_, _)) || param.hint == null && Types.isUnknown(param.kind) && Types.isAbstract(given.kind))
				given = body.firmed(given, args[at], isSeeking && at == 0);
			else if (param.hint != null && Types.isAbstract(given.kind) && Types.isUnknown(param.kind) && body.abstracts.fits(given.kind, param.hint) == Yes)
				given = body.convert.to(given, param.hint);
			else if (param.hint != null && Types.isAnything(given.kind) && Types.isUnknown(param.kind))
				given = body.convert.to(given, Types.nullable(param.hint));
			else if (param.hint == null && param.value == null && !param.opt && Types.isUnknown(param.kind) && Types.mayBeNull(given.kind))
				given = body.filledIn(given, args[at]);
			if (isPosition(kind) && Types.isUnknown(given.kind))
				tellPlace(args[at], kind);
			if (param.opt && !isTaken(given, param.hint ?? kind)) {
				body.out.resize(mark);
				terms.push(blank(param));
				continue;
			}

			if (learned(param, given.kind))
				kind = given.kind;
			if (read != null)
				read.push(given);
			Types.inferMore(param.opt ? KNull(param.kind) : param.kind, given.kind, known, bound, body.access.kindIn);
			if (isSeeking && at == 0 && Types.isAnything(given.kind))
				terms.push(body.convert.open(given));
			else
				terms.push(isLoose && !Types.isAbstract(given.kind) ? body.convert.kept(given, kind) : body.convert.handed(given, kind, param));
			body.keep(terms, terms.length - 1, mark);
			at++;
			if (param.opt)
				spare--;
		}

		if (at < args.length)
			throw new Unsupported('too many arguments', from);

		for (one in late) {
			var kind:Kind = taken(one.param.kind, known);
			var given:Term = body.value(one.arg, kind);
			body.at = from;
			if (read != null)
				read[one.read] = given;
			Types.inferMore(one.param.kind, given.kind, known, bound, body.access.kindIn);
			terms[one.term] = isLoose && !Types.isAbstract(given.kind) ? body.convert.kept(given, kind) : body.convert.handed(given, kind, one.param);
		}

		for (i in 0...before.length)
			before[i] = terms[i];
		return {
			args: [for (term in terms.slice(before.length, fixed ?? terms.length)) term.e],
			rest: fixed == null ? null : [for (term in terms.slice(fixed)) term.e],
			bound: known,
			spread: spread?.e
		};
	}

	/**
	 * @param declared What a function declares in a place.
	 * @param known What the type parameters stand for.
	 * @param arg What it is given there, or null for nothing.
	 * @return What it takes, which can be null where only a type parameter is declared, whatever that stands for. A choice is made
	 *         what it is wanted as, a value of an abstract at once and a number by `Body.firmed`.
	 */
	static function taken(declared:Kind, known:Map<String, Kind>, ?arg:Expr):Kind {
		var kind:Kind = Types.substitute(declared, known);
		return declared.match(KParameter(_, _)) && (Types.isBasic(kind) || Types.isAbstract(kind) && (arg == null || !Origin.isTakingOn(arg))) ? KNull(kind) : kind;
	}

	/**
	 * Notes which abstract a parameter without a written type is given a value of.
	 *
	 * @param param The parameter.
	 * @param kind The kind of the value.
	 * @return Whether that says what the parameter takes.
	 */
	public function learned(param:Parameter, kind:Kind):Bool {
		if (param.from == null || !Types.isUnknown(param.kind) || !Types.isAbstract(kind))
			return false;
		body.world.teach(param.from, kind);
		return true;
	}

	/** Takes note that an argument no type is written for is a source position, as it is handed on as one. A call that leaves it out fills it in then. */
	function tellPlace(arg:Expr, kind:Kind):Void {
		var held:Null<Frame.Local> = switch (ExprTools.expr(arg)) {
			case EIdent(name): body.local(name);
			case _: null;
		}
		if (held != null && held.isLeft)
			body.world.teach(held.from, kind);
	}

	/** @return Whether an argument that may be left out is meant by a value. */
	function isTaken(given:Term, kind:Kind):Bool {
		return given.kind == KNothing || given.kind == KNever || !given.isSure || body.abstracts.fits(given.kind, kind) != No;
	}

	/** Calls a value. */
	public function ofValue(callee:Term, args:Array<Expr>):Term {
		callee = callee.bounded();
		if (callee.kind == KNever)
			return callee;
		if (Types.isAbstract(callee.kind)) {
			var made:Null<Term> = body.abstracts.invoke(callee, args);
			if (made != null)
				return made;
			callee = body.convert.open(callee);
		}

		var held:Array<Term> = [callee];
		switch (heldKind(callee)) {
			case KCallable(params, gives) if (callee.isSure && !Types.isUnknown(callee.kind)):
				var given:Given = arrange(params, args, held);
				var kind:Kind = Types.substitute(gives, given.bound);
				if (given.spread != null)
					return handOn(body.nothing(), held[0], given, kind);
				return body.make(ECall(held[0].e, given.rest == null ? given.args : given.args.concat(given.rest)), kind, kind == KVoid);

			case KCallable(params, gives):
				var given:Given = arrange(takenHeld(params), args, held, true);
				return handOn(body.nothing(), held[0], given, Types.substitute(gives, given.bound));

			case KUnknown | KAny | KSealed | KNothing | KParameter(_):
				var given:Given = open(args, held);
				return handOn(body.nothing(), held[0], given, Types.within(callee.kind));

			case _:
				throw new Unsupported('${Types.describe(callee.kind)} is not a function', body.at);
		}
	}

	/** Makes an enum value. */
	public function ofConstructor(type:Dynamic, name:String, args:Array<Expr>, params:Null<Array<Kind>>):Term {
		if (TypeTools.isClass(type))
			throw new Unsupported('$name is a constant and called', body.at);

		var callee:Expr = body.mk(EField(body.mk(EIdent(World.nameOf(type))), name, false));
		if (!(type is ScriptedEnum)) {
			if (Access.isConstant(type, name))
				throw new Unsupported('$name takes nothing', body.at);

			var known:Null<Array<Parameter>> = Known.takesOf(type, name);
			if (known != null) {
				var names:Array<String> = Externs.enumOf(type).params;
				var given:Given = arrange(known, args, [], false, null, params == null || params.length == 0 ? null : Types.bind(names, params));
				return body.make(ECall(callee, given.args), KHost(Type.getEnumName(type), [for (param in names) given.bound.get(param) ?? KUnknown]));
			}

			var takes:Null<Array<Parameter>> = Known.constructed(type, name, body.shape.scope);
			var given:Given = open(args, [], takes);
			if (takes != null && given.spread == null)
				while (given.args.length < takes.length && takes[given.args.length].opt)
					given.args.push(body.nothing().e);
			var kind:Kind = KHost(Type.getEnumName(type), params ?? []);
			if (type != Type.ValueType)
				return body.make(ECall(callee, given.args), kind);

			var maker:Expr = body.mk(EField(body.mk(EIdent('@Type')), 'createEnum', false));
			return body.make(ECall(maker, [body.access.typeTerm(type).e, body.text(name).e, body.make(EArrayDecl(given.args), KUnknown, false).e]), kind);
		}

		var owner:ScriptedEnum = cast type;
		var takes:Array<Parameter> = Types.parameters(owner.constructs.get(name).arguments ?? [], owner.module?.interp);
		if (takes.length == 0)
			throw new Unsupported('$name takes nothing', body.at);
		for (param in takes)
			param.isKept = true;

		var names:Array<String> = owner.decl.params ?? [];
		var given:Given = arrange(takes, args, [], false, null, params == null ? null : Types.bind(names, params));
		return body.make(ECall(callee, given.args), KEnum(owner, [for (param in names) given.bound.get(param) ?? KUnknown]));
	}

	/** Runs the constructor of the base. */
	function baseConstructor(args:Array<Expr>):Term {
		if (body.name != 'new')
			throw new Unsupported('super() outside of a constructor', body.at);

		var holder:Null<Shape> = body.shape.above == null ? null : constructorOf(body.shape.above);
		var callee:Expr = body.mk(EIdent('super'));
		if (holder != null) {
			var fn:Null<FunctionDecl> = switch (holder.members.get('new').kind) {
				case KFunction(fn): fn;
				case _: null;
			}
			var given:Given = arrange(body.world.parameters(fn.args, holder.scope), args, [], false, null, Types.bind(holder.declaration().params, body.paramsAt(holder)));
			return body.make(ECall(callee, together(given)), KVoid);
		}

		var host:Null<Class<Dynamic>> = body.shape.host;
		if (host == null) {
			if (args.length > 0)
				throw new Unsupported('super() is given something the base does not take', body.at);
			return body.make(ECall(callee, []), KVoid);
		}

		var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(host));
		var shape:Null<String> = infos == null || infos.length == 0 ? null : infos[0].ctorSkip;
		var given:Given = forHost(host, null, shape == null || shape == '' ? null : readShape(shape), args, Types.hostGiven(body.shape.type, body.paramsAt(body.shape)));
		if (given.spread != null)
			throw new Unsupported('a list handed on to super()', body.at);
		return body.make(ECall(callee, completed(host, null, given)), KVoid);
	}

	/** @return The class whose constructor runs for instances of one, or null when only the host has one. */
	public static function constructorOf(shape:Shape):Null<Shape> {
		return shape.holderOf('new');
	}

	/** Calls what a base makes of a method. */
	function ofBase(name:String, args:Array<Expr>, want:Null<Kind>):Term {
		if (body.isStatic)
			throw new Unsupported('super in a static function', body.at);

		var holder:Null<Shape> = body.shape.above == null ? null : body.shape.above.holderOf(name);
		var callee:ExprDef = EField(body.mk(EIdent('super')), name, false);
		if (holder == null) {
			if (!hasHosted(body.shape.host, name)) {
				var above:Null<Term> = body.shape.above == null ? null : body.self().as(KClass(body.shape.above.type, body.paramsAt(body.shape.above)), true);
				return (above == null ? null : extension(above, name, args)) ?? throw new Unsupported('super.$name', body.at);
			}

			var shape:Null<Array<Parameter>> = skipShape(body.shape.host, name);
			var bound:Null<Map<String, Kind>> = Types.hostGiven(body.shape.type, body.paramsAt(body.shape));
			var given:Given = forHost(body.shape.host, name, shape, args, bound);
			if (given.spread != null)
				throw new Unsupported('a list handed on to super.$name', body.at);
			return body.make(ECall(body.mk(callee), completed(body.shape.host, name, given)),
				Known.given(Known.hostedBy(body.shape.host, name, false, body.shape.scope, bound)), false);
		}

		var field:FieldDecl = holder.members.get(name);
		switch (field.kind) {
			case KVar(_):
				return ofValue(body.access.ofBase(name).read(), args);
			case KFunction(fn):
				var given:Given = arrange(body.world.parameters(fn.args, holder.scope), args, [], false, null, Types.bind(holder.declaration().params, body.paramsAt(holder)));
				var gives:Kind = body.world.gives(holder, field);
				var isHanded:Bool = body.given.hand(name, fn, null, given, gives, want);
				var made:Term = finish(body.mk(EIdent('super')), name, given, gives, body.world.isGiven(holder, field));
				return isHanded && made.kind != KVoid ? body.hold(made) : made;
		}
	}

	/**
	 * Reads `new`.
	 *
	 * @param path The type, as it is written.
	 * @param args What its constructor is given.
	 * @param want What is wanted in this place, if that is known.
	 * @param e The whole of it as it is written, of which its uses tell what it does not say itself.
	 * @return The instance.
	 */
	public function construct(path:String, args:Array<Expr>, want:Null<Kind>, ?e:Expr):Term {
		var scope = body.shape.scope;
		if (body.given.has(path)) {
			var given:Given = open(args, []);
			return body.given.construct(path, body.make(listed(given.args, given.spread).e, KUnknown, false), want);
		}
		if ((path == 'Map' || path == 'haxe.ds.Map') && scope.ownMap(path) == null)
			return switch (want == null ? null : Types.solid(want)) {
				case KMap(key, _): body.literals.newMap(key).as(Types.solid(want), true);
				case _: body.helper('map', [], KMap(KNever, KNever));
			}

		var type:Dynamic = scope.typeNamed(path);
		var isAlias:Bool = type is ScriptedTypedef;
		type = Access.unalias(type);
		if (type is ScriptedClass && (cast type : ScriptedClass).hasParams() && (isAlias || scope.typedefNamed(path) != null)
			&& (want == null || !Types.solid(want).match(KClass(_ == type => true, _))))
			want = Types.kindOf(CTPath(path.split('.'), null), scope);
		if (type == null)
			type = TypeTools.resolve(path, scope.environment);
		if (type == null && path.indexOf('.') < 0)
			switch (body.names.reached(path)) {
				case NType(found): type = Access.unalias(found);
				case _:
			}
		if (type == null)
			throw new Unsupported('$path, which is no type', body.at);
		return constructOf(type, path, args, want, e);
	}

	/**
	 * Reads `new` with a type that was found already.
	 *
	 * @param type The type.
	 * @param path What the script calls it.
	 * @param args The arguments.
	 * @param want What is wanted in this place, or null.
	 * @param e See `construct`.
	 * @return The new value.
	 */
	public function constructOf(type:Dynamic, path:String, args:Array<Expr>, want:Null<Kind>, ?e:Expr):Term {
		if (type is ScriptedAbstract)
			return body.abstracts.construct(cast type, args, want);
		if (type is ScriptedClass)
			return ofClass(cast type, args, want, e);
		if (!TypeTools.isClass(type))
			throw new Unsupported('new $path', body.at);

		var name:String = World.nameOf(type);
		var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(type));
		var written:Null<String> = infos == null || infos.length == 0 ? null : infos[0].ctorSkip;
		var names:Array<String> = Members.params(name.substr(1));
		if (names.length == 0)
			names = Externs.find(name.substr(1))?.params ?? names;
		var bound:Map<String, Kind> = switch (want == null ? KUnknown : Types.solid(want)) {
			case KHost(path, params) if (path == name.substr(1) && params.length == names.length): Types.bind(names, params);
			case _: [];
		}
		var outer:Null<Map<String, Kind>> = finding;
		var found:Map<String, Kind> = [];
		finding = names.length == 0 ? null : found;
		var given:Given = forHost(type, null, written == null || written == '' ? null : readShape(written), args, bound);
		finding = outer;
		if (given.spread != null)
			throw new Unsupported('a list handed on to the constructor of $path', body.at);
		if (name == '@Dynamic' || name == '@Int' || name == '@Float' || name == '@Bool')
			throw new Unsupported('$path has no constructor', body.at);
		given.args = completed(type, null, given);

		return switch (name) {
			case '@String' if (given.args.length == 1): body.helper('text', [new Term(given.args[0].e, given.args[0].pos, KUnknown, false)], KText);
			case '@Array': body.make(EArrayDecl([]), want != null && Types.solid(want).match(KArray(_, _)) ? Types.solid(want) : KArray(KNever, false));
			case '@haxe.ds.StringMap': body.make(ENew(name, given.args), KMap(KText, elementOf(want)));
			case '@haxe.ds.IntMap': body.make(ENew(name, given.args), KMap(KInt, elementOf(want)));
			case '@haxe.ds.ObjectMap': body.make(ENew(name, given.args), KMap(KUnknown, elementOf(want)));
			case '@haxe.ds.EnumValueMap': body.make(ENew('@hxscript.runtime.ScriptedEnumMap', given.args), KMap(KUnknown, elementOf(want)));
			case _:
				body.make(ENew(name, given.args), switch (want == null ? KUnknown : Types.solid(want)) {
					case KHost(path, params) if (path == name.substr(1)): KHost(path, params);
					case _:
						var isFound:Bool = Lambda.exists(found, Types.isAbstract);
						KHost(name.substr(1), [for (one in names) isFound && found.exists(one) && Types.isAbstract(found.get(one)) ? found.get(one) : KUnknown]);
				});
		}
	}

	/** @return What a map holds where one is wanted. */
	static function elementOf(want:Null<Kind>):Kind {
		return want == null ? KNever : switch (Types.solid(want)) {
			case KMap(_, of) | KHost('haxe.ds.StringMap' | 'haxe.ds.IntMap', [of]) | KHost('haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap', [_, of]): of;
			case _: KNever;
		}
	}

	/** Makes an instance of a script's class. */
	function ofClass(type:ScriptedClass, args:Array<Expr>, want:Null<Kind>, ?e:Expr):Term {
		if (type.decl.isAbstract == true)
			throw new Unsupported('new ${type.path}', body.at);

		var shape:Shape = body.world.shapeOf(type);
		var holder:Null<Shape> = constructorOf(shape);
		var names:Array<String> = type.decl.params ?? [];
		var name:String = World.nameOf(type);

		if (holder == null) {
			if (shape.host == null)
				throw new Unsupported('${type.path} has no constructor', body.at);

			var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(shape.host));
			var written:Null<String> = infos == null || infos.length == 0 ? null : infos[0].ctorSkip;
			var wanted:Array<Kind> = switch (want == null ? KUnknown : Types.solid(want)) {
				case KClass(other, params) if (other == type && params.length == names.length): params;
				case _: [for (param in names) KUnknown];
			}
			var given:Given = forHost(shape.host, null, written == null || written == '' ? null : readShape(written), args, Types.hostGiven(type, wanted));
			if (given.spread != null)
				throw new Unsupported('a list handed on to the constructor of ${type.path}', body.at);
			given.args = completed(shape.host, null, given);
			return body.make(ENew(name, given.args), KClass(type, wanted));
		}

		var fn:FunctionDecl = switch (holder.members.get('new').kind) {
			case KFunction(fn): fn;
			case _: throw new Unsupported('${type.path} has no constructor', body.at);
		}
		var wanted:Null<Array<Kind>> = switch (want == null ? KUnknown : Types.solid(want)) {
			case KClass(other, params) if (other == type): params;
			case _: null;
		}
		var above:Array<Kind> = Types.asBase(type, [for (param in names) KParameter(param)], holder.type) ?? [];
		var bound:Null<Map<String, Kind>> = null;
		if (wanted != null || holder != shape)
			bound = Types.bind(holder.declaration().params, wanted == null ? above : Types.asBase(type, wanted, holder.type) ?? []);

		var given:Given = arrange(body.world.parameters(fn.args, holder.scope), args, [], false, null, bound);
		var learned:Map<String, Kind> = [];
		for (i => param in holder.declaration().params ?? [])
			if (i < above.length)
				Types.infer(above[i], given.bound.get(param) ?? KUnknown, learned);
		var params:Array<Kind> = [
			for (i => param in names) {
				var written:Kind = wanted == null || i >= wanted.length ? KUnknown : wanted[i];
				var told:Kind = learned.get(param) ?? KUnknown;
				written != KUnknown && !(Types.isFree(written) && told != KUnknown) ? written : told.match(KParameter(_)) ? KUnknown : told;
			}
		];
		var known:Array<Kind> = [for (i => param in params) param == KUnknown && wanted != null && i < wanted.length ? wanted[i] : param];
		if (e != null && body.world.keepsGiven(shape))
			switch (body.world.opened(e, KClass(type, known), body.frame, true, () -> body.told(e))) {
				case KClass(_, all): known = all;
				case _:
			}
		var isHanded:Bool = body.given.making(shape, known, given);
		var made:Term = body.make(ENew(name, together(given)), KClass(type, params));
		return isHanded ? body.hold(made) : made;
	}

	/** @return The arguments of a function that takes any number of them, with those as a list at the end. */
	function together(given:Given):Array<Expr> {
		return given.rest == null ? given.args : given.args.concat([listed(given.rest, given.spread)]);
	}

	/** @return What makes objects of a type, as a function. */
	public function maker(type:Dynamic):Term {
		if (type is ScriptedAbstract) {
			var made:Null<Term> = body.abstracts.maker(cast type);
			if (made != null)
				return switch (made.kind) {
					case KCallable(params, _) if (Lambda.exists(params, param -> param.value != null && !Spot.isNothing(param.value))):
						body.helper('filling', [made, blanksOf(type)], made.kind, made.isSure);
					case _: made;
				}

			var under:Term = maker(Access.unalias((cast type : ScriptedAbstract).impl.interp.typeNamed(switch ((cast type : ScriptedAbstract).underlying) {
				case CTPath(path, _): path.join('.');
				case _: throw new Unsupported('new of ${TypeTools.pathOf(type)}', body.at);
			})));
			return switch (under.kind) {
				case KCallable(params, _): under.as(KCallable(params, KAbstract(cast type, [for (_ in body.world.rulesOf(cast type).params) KUnknown])), true);
				case _: under;
			}
		}

		var kind:Kind = KUnknown;
		if (type is ScriptedClass) {
			var holder:Null<Shape> = constructorOf(body.world.shapeOf(cast type));
			kind = switch (holder == null ? null : holder.members.get('new').kind) {
				case KFunction(fn): KCallable(body.world.parameters(fn.args, holder.scope), KClass(cast type, []));
				case _: KUnknown;
			}
		} else if (!TypeTools.isClass(type))
			throw new Unsupported('new of ${TypeTools.pathOf(type)}', body.at);
		return body.helper('maker', [body.access.typeTerm(type), blanksOf(type)], kind, kind != KUnknown);
	}

	/** @return What null is for each argument of the constructor of a class or an abstract as a value, or null where it is null for all of them. */
	function blanksOf(type:Dynamic):Term {
		var made:Array<Expr> = switch (body.shape.origin.factory(type)) {
			case t = CTFun(args, _): [for (i in 0...args.length) body.convert.unset(Types.kindOf(Interp.takenAt(t, i), body.shape.scope), true).e];
			case _: [];
		}
		return Lambda.exists(made, one -> !Spot.isNothing(one)) ? body.make(EArrayDecl(made), KUnknown, false) : body.nothing();
	}

	/** @return The types a `using` brings that have a function of that name which may take such a value first. */
	public function holdersOf(kind:Kind, name:String):Array<Dynamic> {
		var found:Array<Dynamic> = [];
		var scope = body.shape.scope;
		var bound:Null<Array<Dynamic>> = switch (Types.solid(kind)) {
			case KClass(type, _): type.extensions(scope.environment);
			case KInterface(type, _): type.extensions(scope.environment);
			case KEnum(type, _): type.extensions(scope.environment);
			case KAbstract(type, _): type.impl.extensions(scope.environment);
			case KStructure(shape): shape.brings;
			case KType(type):
				if (type is ScriptedClass)
					(cast type : ScriptedClass).extensions(scope.environment);
				else if (type is ScriptedEnum)
					(cast type : ScriptedEnum).extensions(scope.environment);
				else
					null;
			case _: null;
		}

		for (list in [bound, scope.usings, scope.outer?.usings])
			if (list != null)
				for (holder in list) {
					var type:Dynamic = Access.unalias(holder);
					if (found.indexOf(type) < 0 && firstOf(type, kind, name) != No)
						found.push(type);
				}
		if (found.length < 2 || body.isAdmitted)
			return found;

		var offered:Array<Dynamic> = [for (type in found) if (!(type is ScriptedClass) || (cast type : ScriptedClass).offers(name, body.shape.type, body.member)) type];
		return offered.length == 0 ? found : offered;
	}

	/** @return The type whose function of that name a `using` brings for anything, which Haxe asks before a value declared as that, or null. */
	public function forAnything(kind:Kind, name:String):Dynamic {
		return Types.isAnything(kind) ? body.shape.origin.takingAnything(name) : null;
	}

	/** @return Whether a `using` brings a function of that name which may take such a value first. */
	public inline function isBrought(kind:Kind, name:String):Bool {
		return holdersOf(kind, name).length > 0;
	}

	/** @return What a function that a static variable holds takes first, or null when it holds none. */
	function takenFirst(holder:Shape, field:FieldDecl):Null<Kind> {
		return switch (Types.solid(body.world.held(holder, field))) {
			case KCallable(params, _) if (params.length > 0): params[0].kind;
			case _: null;
		}
	}

	/** @return What a static of a type takes first. */
	function firstKind(type:Dynamic, name:String):Kind {
		if (type is ScriptedClass || type is ScriptedAbstract) {
			var holder:Shape = type is ScriptedClass ? body.world.shapeOf(cast type) : body.world.shapeOfAbstract(cast type);
			return switch (holder.statics.get(name)?.kind) {
				case KFunction({args: args}) if (args.length > 0): Types.kindOf(args[0].t, holder.scope);
				case KVar(_): takenFirst(holder, holder.statics.get(name)) ?? KUnknown;
				case _: KUnknown;
			}
		}

		return firstHosted(type, name) ?? KUnknown;
	}

	/** @return What a static function of the host takes first, or null when that is not known. */
	static function firstHosted(type:Class<Dynamic>, name:String):Null<Kind> {
		switch (Known.staticOf(World.nameOf(type).substr(1), name)) {
			case KCallable(params, _) if (params.length > 0):
				return params[0].kind;
			case _:
		}

		var key:Null<String> = ArgumentTools.takenFirst(type, name);
		return switch (key) {
			case null | '' | '@': null;
			case _: kindBy(key);
		}
	}

	/** @return Whether a static of a type takes such a value first. */
	function firstOf(type:Dynamic, kind:Kind, name:String):Fit {
		if (type is ScriptedClass || type is ScriptedAbstract) {
			var holder:Shape = type is ScriptedClass ? body.world.shapeOf(cast type) : body.world.shapeOfAbstract(cast type);
			var field:Null<FieldDecl> = holder.statics.get(name);
			if (field == null || holder.isReceiver(name))
				return No;
			return switch (field.kind) {
				case KFunction({args: args}) if (args.length > 0): kind == KNothing ? Yes : body.abstracts.fits(kind, Types.kindOf(args[0].t, holder.scope));
				case KVar(_):
					var takes:Null<Kind> = takenFirst(holder, field);
					takes == null ? No : (kind == KNothing ? Yes : body.abstracts.fits(kind, takes));
				case _: No;
			}
		}

		if (!TypeTools.isClass(type) || Type.getClassFields(type).indexOf(name) < 0)
			return No;

		var takes:Null<Kind> = firstHosted(type, name);
		return switch (takes) {
			case null: Maybe;
			case KCallable([], KUnknown): kind.match(KCallable(_, _)) ? Yes : (Types.isOpen(kind) ? Maybe : No);
			case _: body.abstracts.fits(kind, takes);
		}
	}

	/**
	 * @param owner A value.
	 * @param name A function that a `using` brings for it.
	 * @return The function, with the value as its first argument.
	 */
	public function brought(owner:Term, name:String):Term {
		var type:Dynamic = forAnything(owner.kind, name);
		if (type == null) {
			var holders:Array<Dynamic> = holdersOf(owner.kind, name);
			type = (holders.length > 1 ? narrowed(holders, owner.kind, name) : holders)[0];
		}
		return body.literals.bindFirst(body.access.ofType(type, name).read(), owner);
	}

	/** Calls a function a `using` brings, or gives null when there is none. */
	public function extension(owner:Term, name:String, args:Array<Expr>, ?among:Array<Dynamic>):Null<Term> {
		var holders:Array<Dynamic> = among ?? holdersOf(owner.kind, name);
		if (holders.length == 0)
			return null;
		if (holders.length > 1)
			holders = narrowed(holders, owner.kind, name);

		var type:Dynamic = holders[0];
		if (holders.length > 1 && firstOf(type, owner.kind, name) != Yes) {
			var asked:Array<Term> = [owner];
			var given:Given = open(args, asked);
			return eitherWay(asked[0], name, given, holders);
		}

		var id:String = body.frame.name('first@');
		var held:Term = body.hold(owner);
		var mark:Int = body.mark();
		var known:Expr = body.mk(EIdent(id));
		body.declare(id, {id: nameOf(held), kind: held.kind, isSure: held.isSure, from: known, isWritten: true, isSteady: true});
		var made:Term = ofType(type, name, [known].concat(args));
		body.restore(mark);
		return made;
	}

	/** @return Of several types with a function for a value those whose constraints that fits, or all of them when it fits none. */
	function narrowed(holders:Array<Dynamic>, kind:Kind, name:String):Array<Dynamic> {
		var fitting:Array<Dynamic> = [
			for (type in holders)
				if (!(type is ScriptedClass) || switch (body.world.shapeOf(cast type).statics.get(name)?.kind) {
					case KFunction({args: args}) if (args.length > 0 && TypeParams.mentions(args[0].t)):
						meets(kind, args[0].t, body.world.shapeOf(cast type).scope);
					case _: true;
				}) type
		];
		return fitting.length == 0 ? holders : fitting;
	}

	/** @return Whether a value may be what a type says whose type parameters are constrained, each of which stands for what the value has there. */
	function meets(kind:Kind, t:CType, scope:Interp):Bool {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_, by)]): by.match(CTPath(['Dynamic'], _)) || meets(kind, by, scope);
			case CTParent(inner): meets(kind, inner, scope);
			case CTPath(['Array'], [of]) if (TypeParams.mentions(of) && Types.solid(kind).match(KArray(_, _))):
				switch (Types.solid(kind)) {
					case KArray(held, _): meets(held, of, scope);
					case _: false;
				}
			case _: body.abstracts.fits(kind, Types.kindOf(TypeParams.bounded(t), scope)) != No;
		}
	}

	/** @return What a value that is held is called, put into a local when it is a constant. */
	function nameOf(held:Term):String {
		return switch (held.e.e) {
			case EIdent(id): id;
			case _: nameOf(body.heldAt(held, body.out.length));
		}
	}
}
#end
