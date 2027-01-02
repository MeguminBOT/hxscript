package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Frame.Local;
import hxscript.compile.Kind;
import hxscript.compile.Names.Named;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.types.Externs;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.TypeTools;

/** One line of a `switch`. */
typedef Case = {
	/** The patterns, one of which has to fit. */
	var values:Array<Expr>;

	/** What it does. */
	var expr:Expr;

	/** What has to hold too. */
	var ?guard:Expr;
}

/** What a `switch` looks at: a value, or several between square brackets, which are kept apart. */
typedef Subject = {
	/** The value, or null when there are several. */
	var ?whole:Term;

	/** The values. */
	var ?parts:Array<Term>;
}

/** Raised when a pattern or a guard turns out to take more than one step. */
private enum Steps {
	/** Everything is worked out again, with statements between the conditions. */
	MoreSteps;
}

/** What the patterns of one line give names to. */
private class Captures {
	/** Whether the names are given something while it is still looked whether the pattern fits. */
	public var isEarly(default, null):Bool;

	/** Whether statements may stand between the conditions, each as a block in the list of them. */
	public var isStepwise(default, null):Bool;

	/** The names, in the order they appear. */
	public var names:Array<{name:String, from:Expr, term:Term, slot:Null<Term>}> = [];

	/**
	 * @param isEarly Whether the names are given something while it is still looked whether the pattern fits.
	 * @param isStepwise Whether statements may stand between the conditions.
	 */
	public function new(isEarly:Bool, isStepwise:Bool) {
		this.isEarly = isEarly;
		this.isStepwise = isStepwise;
	}

	/** @return What a name stands for so far, or null. */
	public function find(name:String):Null<{name:String, from:Expr, term:Term, slot:Null<Term>}> {
		for (one in names)
			if (one.name == name)
				return one;
		return null;
	}
}

/** Makes `switch` and `try`. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.runtime.Interp)
class Patterns {
	/** What an untyped `catch` answers although it holds what was thrown. */
	static final CAUGHT:Array<String> = ['message', 'stack', 'previous', 'native', 'details', 'unwrap', 'toString'];

	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/** @return Whether an untyped `catch` answers a name although it holds what was thrown. */
	public static inline function answersCaught(name:String):Bool {
		return CAUGHT.indexOf(name) >= 0;
	}

	/** @return An expression without what only holds it together. */
	static function plain(e:Expr):Expr {
		return switch (e.e) {
			case EParent(inner) | ECheckType(inner, _) | EMeta(_, _, inner): plain(inner);
			case _: e;
		}
	}

	/**
	 * Reads `switch`.
	 *
	 * @param subject What it looks at.
	 * @param cases The lines.
	 * @param def What happens when none fits, or null.
	 * @param run Reads what a line does. It is given null where nothing is written for a value.
	 * @param isValue Whether the value of the lines is wanted.
	 */
	public function choose(subject:Expr, cases:Array<Case>, def:Null<Expr>, run:Null<Expr>->Void, isValue:Bool = false):Void {
		var from:Position = body.at;
		var looked:Subject;

		switch (plain(subject).e) {
			case EArrayDecl(list) if (list.length > 0 && !Loops.isComprehension(list[0]) && !list[0].e.match(EBinop('=>', _, _)) && areTuples(cases, list.length)):
				var terms:Array<Term> = body.several([for (part in list) () -> body.value(part)]);
				for (term in terms)
					if (term.kind == KNever)
						return;
				looked = {parts: [for (term in terms) body.hold(term)]};
			case _:
				var held:Term = body.value(subject);
				body.at = from;
				if (held.kind == KNever)
					return;
				if (held.kind == KVoid)
					throw new Unsupported('a switch over something that has no value', from);
				if (isTable(held, cases)) {
					table(held, cases, def, run, isValue);
					return;
				}
				looked = {whole: body.hold(held)};
		}

		body.at = from;
		var otherwise:Null<Void->Void> = def != null ? () -> run(def) : (isValue && !isExhaustive(looked, cases) ? () -> run(null) : null);
		line(looked, cases, 0, otherwise, run, from);
	}

	/** @return Whether every pattern takes a list of that many apart, or anything. */
	static function areTuples(cases:Array<Case>, count:Int):Bool {
		function isTuple(e:Expr):Bool {
			return switch (e.e) {
				case EParent(inner) | EMeta(_, _, inner): isTuple(inner);
				case EArrayDecl(list): list.length == count;
				case EIdent('_'): true;
				case EBinop('|', a, b): isTuple(a) && isTuple(b);
				case _: false;
			}
		}

		for (one in cases)
			for (value in one.values)
				if (!isTuple(value))
					return false;
		return true;
	}

	/** Writes one line, and those behind it into what happens when it does not fit. */
	function line(looked:Subject, cases:Array<Case>, index:Int, otherwise:Null<Void->Void>, run:Null<Expr>->Void, from:Position):Void {
		if (index >= cases.length) {
			if (otherwise != null)
				otherwise();
			return;
		}

		var one:Case = cases[index];
		var mark:Int = body.mark();
		var asked:{test:Null<Expr>, captures:Captures} = ask(one.guard != null || one.values.length > 1 || hasChoice(one.values[0]),
			captures -> ways(one, looked, captures));

		body.at = from;
		var then:Expr = body.block(function():Void {
			if (!asked.captures.isEarly)
				for (capture in asked.captures.names) {
					body.at = capture.from.pos;
					var local:Local = body.newLocal(capture.name, capture.from, capture.term.kind, capture.term.isSure, false);
					body.put(EVar(local.id, body.slotOf(local), body.fitted(local, capture.term).e));
				}
			run(one.expr);
		});
		body.restore(mark);
		body.at = from;

		if (asked.test == null) {
			body.out.push(then);
			return;
		}

		var rest:Expr = body.block(() -> line(looked, cases, index + 1, otherwise, run, from));
		body.at = from;
		body.put(EIf(asked.test, then, rest.e.match(EBlock([])) ? null : rest));
	}

	/** @return For every pattern of a line what has to hold for it to fit, one after the other. */
	function ways(one:Case, looked:Subject, captures:Captures):Array<Array<Expr>> {
		return [
			for (value in one.values) {
				var made:Array<Expr> = tests(value, looked, captures);
				if (one.guard != null) {
					body.at = one.guard.pos;
					add(() -> body.condition(one.guard), captures, made);
				}
				made;
			}
		];
	}

	/**
	 * Works out what has to hold, as one condition where that is possible.
	 *
	 * @param isEarly Whether the names have to be given something on the way.
	 * @param work Gives what has to hold for each way to fit.
	 * @return The condition, or null when something fits in any case, and the names.
	 */
	function ask(isEarly:Bool, work:Captures->Array<Array<Expr>>):{test:Null<Expr>, captures:Captures} {
		var out:Array<Expr> = body.out;
		var length:Int = out.length;
		var mark:Int = body.mark();
		var captures:Captures = new Captures(isEarly, false);
		var made:Array<Expr> = [];
		try {
			either(work(captures), made);
		} catch (e:Steps) {
			body.out = out;
			out.resize(length);
			body.restore(mark);
			captures = new Captures(true, true);
			made = [];
			either(work(captures), made);
		}

		var test:Null<Expr> = null;
		for (part in made)
			switch (part.e) {
				case EBlock(steps):
					for (step in steps)
						body.out.push(step);
				case _:
					test = both(test, part);
			}
		return {test: test, captures: captures};
	}

	/** Adds what `read` gives to what has to hold, with what has to be done before that. */
	function add(read:Void->Expr, captures:Captures, into:Array<Expr>):Void {
		var made:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> made = read());
		prepare(before, captures, into);
		into.push(made);
	}

	/** Adds what has to be done before what comes next. */
	function prepare(before:Array<Expr>, captures:Captures, into:Array<Expr>):Void {
		if (before.length == 0)
			return;
		if (!captures.isStepwise)
			throw MoreSteps;
		into.push(body.mk(EBlock(before)));
	}

	/** @return Whether a pattern offers several ways to fit. */
	static function hasChoice(e:Expr):Bool {
		return switch (e.e) {
			case EBinop('|', _, _): true;
			case EParent(inner) | EMeta(_, _, inner) | ECheckType(inner, _) | EBinop('=' | '=>', _, inner): hasChoice(inner);
			case EArrayDecl(list) | ECall(_, list): Lambda.exists(list, hasChoice);
			case EObject(fields): Lambda.exists(fields, field -> hasChoice(field.e));
			case _: false;
		}
	}

	/** @return Two tests that both have to hold, where null always holds. */
	function both(a:Null<Expr>, b:Null<Expr>):Null<Expr> {
		return a == null ? b : (b == null ? a : body.make(EBinop('&&', a, b), KBool).e);
	}

	/** Adds that one of several ways has to fit. */
	function either(ways:Array<Array<Expr>>, into:Array<Expr>):Void {
		if (!Lambda.exists(ways, way -> Lambda.exists(way, part -> part.e.match(EBlock(_))))) {
			var made:Null<Expr> = null;
			for (i => way in ways) {
				var all:Null<Expr> = null;
				for (part in way)
					all = both(all, part);
				if (all == null)
					return;
				made = i == 0 ? all : body.make(EBinop('||', made, all), KBool).e;
			}
			if (made != null)
				into.push(made);
			return;
		}

		var found:Term = body.later(KBool, true);
		var steps:Array<Expr> = [];
		for (i => way in ways) {
			var made:Array<Expr> = [body.mk(EBinop('=', found.e, body.truth(true).e))];
			var at:Int = way.length;
			while (--at >= 0)
				made = switch (way[at].e) {
					case EBlock(before): before.concat(made);
					case _: [{e: EIf(way[at], {e: EBlock(made), pos: way[at].pos}, null), pos: way[at].pos}];
				}
			steps = i == 0 ? made : steps.concat([body.mk(EIf(body.make(EUnop('!', true, found.e), KBool).e, body.mk(EBlock(made)), null))]);
		}
		into.push(body.mk(EBlock(steps)));
		into.push(found.e);
	}

	/** @return What has to hold for a pattern to fit, one after the other. */
	function tests(e:Expr, looked:Subject, captures:Captures):Array<Expr> {
		if (looked.parts == null) {
			var made:Array<Expr> = [];
			fit(e, looked.whole, captures, made);
			return made;
		}

		switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner):
				return tests(inner, looked, captures);
			case EIdent('_'):
				return [];
			case EBinop('|', a, b):
				var made:Array<Expr> = [];
				either([tests(a, looked, captures), tests(b, looked, captures)], made);
				return made;
			case EArrayDecl(list):
				var made:Array<Expr> = [];
				for (i => part in list)
					fit(part, looked.parts[i], captures, made);
				return made;
			case _:
				throw new Unsupported('a pattern like this for several values', e.pos);
		}
	}

	/** Writes what has to hold for a pattern to fit a value. */
	function fit(e:Expr, v:Term, captures:Captures, into:Array<Expr>):Void {
		body.at = e.pos;

		switch (e.e) {
			case EIdent('_'):

			case EIdent(name):
				byName(e, name, v, captures, into);

			case EVar(name, null, null, _, _, _, _):
				capture(e, name, v, captures, into);

			case EParent(inner) | ECheckType(inner, _) | EMeta(_, _, inner):
				fit(inner, v, captures, into);

			case EConst(_) | EUnop('-' | '~' | '!', true, _):
				add(() -> isValue(v, body.value(e, v.kind)), captures, into);

			case EField(owner, name, _):
				var type:Dynamic = body.access.typeNamedBy(owner, name);
				var found:Null<Named> = type == null ? null : body.names.staticOf(Access.unalias(type), name);
				switch (found) {
					case NConstructor(of, constructor) if (Types.isOpen(v.kind) || isOf(v.kind, of)):
						into.push(isMade(v, constructor));
						if (Types.isOpen(v.kind))
							add(() -> isValue(v, body.access.constructor(of, constructor, null)), captures, into);
					case _:
						add(() -> isValue(v, body.value(e, v.kind)), captures, into);
				}

			case EBinop('=', {e: EIdent(name)}, inner):
				capture(e, name, v, captures, into);
				fit(inner, v, captures, into);

			case EBinop('=>', extractor, inner):
				extract(extractor, inner, v, captures, into);

			case EBinop('|', a, b):
				var left:Array<Expr> = [];
				var right:Array<Expr> = [];
				fit(a, v, captures, left);
				fit(b, v, captures, right);
				either([left, right], into);

			case EObject(fields):
				byFields(fields, v, captures, into);

			case EArrayDecl(list):
				byElements(list, v, captures, into);

			case ECall(callee, params):
				byConstructor(callee, params, v, captures, into);

			case _:
				throw new Unsupported('a pattern that is not known', e.pos);
		}
	}

	/** @return A test whether two values are the same. */
	function isValue(v:Term, with:Term):Expr {
		var a:Term = body.convert.open(v);
		var b:Term = body.convert.open(with);
		var isBasic:Bool = a.kind == KNothing || b.kind == KNothing || a.isSure && b.isSure && isSimple(a.kind) && isSimple(b.kind);
		return isBasic ? body.operators.equal(a, b).e : body.helper('matches', [b, a], KBool).e;
	}

	static function isSimple(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KInt | KFloat | KBool | KText: true;
			case _: false;
		}
	}

	/** @return A test whether an enum value was made with a constructor. */
	function isMade(v:Term, name:String):Expr {
		return body.make(EBinop('==', body.helper('constructor', [body.convert.open(v)], KText).e, body.text(name).e), KBool).e;
	}

	/** @return Whether a kind is that of an enum's values. */
	static function isOf(kind:Kind, type:Dynamic):Bool {
		return switch (Types.solid(kind)) {
			case KEnum(of, _): of == type;
			case KHost(path, _): TypeTools.isEnumType(type) && Type.getEnumName(type) == path;
			case _: false;
		}
	}

	/** Gives a name to a value. */
	function capture(e:Expr, name:String, v:Term, captures:Captures, into:Array<Expr>):Void {
		var known = captures.find(name);
		if (!captures.isEarly) {
			if (known != null)
				throw new Unsupported('$name stands twice in a pattern', e.pos);
			captures.names.push({name: name, from: e, term: v, slot: null});
			return;
		}

		if (known == null) {
			var id:String = body.frame.name(name);
			body.put(EVar(id, null, body.nothing().e));
			known = {name: name, from: e, term: v, slot: body.make(EIdent(id), v.kind, false)};
			captures.names.push(known);
			body.declare(name, {id: id, kind: Types.kept(v.kind), isSure: false, from: e, isWritten: true, isSteady: !body.frame.changes(name)});
		} else if (!Types.same(known.term.kind, v.kind)) {
			var local:Local = body.local(name);
			local.kind = Types.kept(Types.join(known.term.kind, v.kind));
		}

		into.push(body.helper('always', [body.make(EBinop('=', known.slot.e, body.convert.open(v).e), KUnknown, false)], KBool).e);
	}

	/** Reads a pattern that is one name. */
	function byName(e:Expr, name:String, v:Term, captures:Captures, into:Array<Expr>):Void {
		if (name == 'null' || name == 'true' || name == 'false') {
			add(() -> isValue(v, name == 'null' ? body.nothing() : body.truth(name == 'true')), captures, into);
			return;
		}

		var wanted = body.access.enumIn(v.kind, name);
		if (wanted != null) {
			switch (body.access.constructorIn(v.kind, name)) {
				case {kind: KEnum(_, _) | KHost(_, _) | KCallable(_, _)}: into.push(isMade(v, name));
				case with: add(() -> isValue(v, with), captures, into);
			}
			return;
		}

		var isType:Bool = TypeTools.isTypeIdentifier(name);
		var found:Null<Named> = meant(name, isType);
		switch (found) {
			case null if (!isType):
				capture(e, name, v, captures, into);
			case null:
				into.push(body.helper('isNamed', [body.convert.open(v), body.text(name)], KBool).e);
			case NConstructor(_, constructor) if (constructor == name):
				into.push(isMade(v, name));
			case _:
				var test:Array<Expr> = [];
				add(() -> isValue(v, body.access.named(name, found).read()), captures, test);
				if (isType && Types.isOpen(v.kind))
					either([[isMade(v, name)], test], into);
				else
					for (part in test)
						into.push(part);
		}
	}

	/** @return What a name in a pattern stands for when it does not give a name to the value. */
	function meant(name:String, isType:Bool):Null<Named> {
		var scope = body.shape.scope;
		if (scope.imports.exists(name) || scope.variables.exists(name))
			return body.names.reached(name);

		var type:ScriptedClass = body.shape.type;
		if (body.shape.statics.exists(name) && (isType || type.isConstantStatic(name)))
			return NStatic(body.shape, body.shape.statics.get(name));

		return isType ? body.names.reached(name) : null;
	}

	/** Reads `extractor => pattern`. */
	function extract(extractor:Expr, inner:Expr, v:Term, captures:Captures, into:Array<Expr>):Void {
		var mark:Int = body.mark();
		var given:Term = v;
		if (!v.e.e.match(EIdent(_))) {
			given = body.later(KUnknown, false).as(v.kind, false);
			into.push(kept(given, v));
		}

		switch (given.e.e) {
			case EIdent(id): body.declare('_', {id: id, kind: given.kind, isSure: given.isSure, from: extractor, isWritten: true, isSteady: true});
			case _:
		}

		var made:Null<Term> = null;
		prepare(body.aside(() -> made = body.value(extractor)), captures, into);
		body.restore(mark);
		body.at = inner.pos;

		var held:Term = body.later(KUnknown, false).as(Types.kept(made.kind), false);
		into.push(kept(held, made));
		fit(inner, held, captures, into);
	}

	/** @return A test that always holds, and puts a value into a local. */
	function kept(into:Term, v:Term):Expr {
		return body.helper('always', [body.make(EBinop('=', into.e, body.convert.open(v).e), KUnknown, false)], KBool).e;
	}

	/** Reads `{field: pattern}`. */
	function byFields(fields:Array<{name:String, e:Expr}>, v:Term, captures:Captures, into:Array<Expr>):Void {
		var isKnown:String->Bool = switch (Types.solid(v.kind)) {
			case KStructure(shape): name -> shape.kindOf(name) != null;
			case KClass(type, _): name -> body.world.shapeOf(type).holderOf(name) != null;
			case KAbstract(type, _): name -> body.world.rulesOf(type).member(name) != null || body.world.rulesOf(type).forwards(name);
			case _: name -> false;
		}
		if (!Types.isAbstract(v.kind) || !Lambda.foreach(fields, field -> isKnown(field.name)))
			into.push(body.helper('isStructure', [body.convert.open(v)], KBool).e);
		else if (!Types.isFilled(v.kind))
			into.push(body.make(EBinop('!=', body.convert.open(v).e, body.nothing().e), KBool).e);

		for (field in fields) {
			body.at = field.e.pos;
			if (!isKnown(field.name))
				into.push(body.helper('has', [body.convert.open(v), body.text(field.name)], KBool).e);

			var held:Null<Term> = null;
			prepare(body.aside(() -> held = body.access.member(v, field.name).read()), captures, into);
			if (!held.isSure && Types.solid(v.kind).match(KStructure(_)) && (held.kind.match(KNull(_)) || Interp.isConstantPattern(field.e)))
				held = body.asPart(held, held.kind);
			fit(field.e, held, captures, into);
		}
	}

	/** Reads `[pattern, pattern]`. */
	function byElements(list:Array<Expr>, v:Term, captures:Captures, into:Array<Expr>):Void {
		var opened:Term = body.convert.open(v);
		into.push(body.helper('isList', [opened, body.whole(list.length)], KBool).e);

		var of:Kind = Types.elementOf(v.kind);
		for (i => part in list) {
			body.at = part.pos;
			var held:Null<Term> = null;
			prepare(body.aside(() -> held = body.access.elementOf(opened, body.whole(i)).read()), captures, into);
			fit(part, held.as(of, false), captures, into);
		}
	}

	/** Reads `Constructor(pattern, pattern)`. */
	function byConstructor(callee:Expr, params:Array<Expr>, v:Term, captures:Captures, into:Array<Expr>):Void {
		var name:String = switch (callee.e) {
			case EIdent(name): name;
			case EField(_, name, _): name;
			case _: throw new Unsupported('a pattern that is not known', callee.pos);
		}

		var type:Dynamic = null;
		var given:Array<Kind> = [];
		switch (Types.solid(v.kind)) {
			case KEnum(of, params):
				type = of;
				given = params;
			case KHost(path, params):
				type = Type.resolveEnum(path);
				given = params;
			case _:
		}

		if (callee.e.match(EIdent(_)) && (type == null || body.access.enumIn(v.kind, name) == null)) {
			var found:Null<Named> = body.shape.scope.imports.exists(name) || body.shape.scope.variables.exists(name) ? body.names.reached(name) : null;
			switch (found) {
				case NConstructor(of, constructor):
					name = constructor;
					type = of;
				case _:
			}
		} else if (type == null) {
			switch (callee.e) {
				case EField(owner, behind, _): type = body.access.typeNamedBy(owner, behind);
				case _:
			}
		}

		into.push(isMade(v, name));

		var takes:Null<Array<Parameter>> = null;
		if (type is ScriptedEnum) {
			var of:ScriptedEnum = cast type;
			if (!of.constructs.exists(name))
				throw new Unsupported('${of.path} has no constructor $name', callee.pos);
			var bound:Map<String, Kind> = Types.bind(of.decl.params, given);
			takes = Types.parameters(of.constructs.get(name).arguments ?? [], of.module?.interp, bound);
		} else if (type != null && Externs.enumOf(type) != null) {
			takes = Known.takesOf(type, name, Types.bind(Externs.enumOf(type).params, given));
		} else if (type is Enum) {
			takes = Known.constructed(cast type, name, body.shape.scope);
		}

		if (takes != null) {
			var looked:Null<Array<Expr>> = lookedAt(params, takes);
			if (looked != null)
				params = looked;
			else if (type is Enum && Externs.enumOf(type) == null)
				takes = null;
			else
				throw new Unsupported('$name takes ${takes.length} values', callee.pos);
		}

		for (i => param in params) {
			body.at = param.pos;
			fit(param, body.helper('parameter', [body.convert.open(v), body.whole(i)], takes == null ? KUnknown : takes[i].kind, false), captures, into);
		}
	}

	/**
	 * @param params The patterns written for the values of a constructor.
	 * @param takes What the constructor takes.
	 * @return Those that look at a value, or null when their number is wrong: a last `_` stands for all that is left, and what may
	 * be left out of a call may be left out here too.
	 */
	static function lookedAt(params:Array<Expr>, takes:Array<Parameter>):Null<Array<Expr>> {
		if (params.length > takes.length)
			return null;
		if (params.length == takes.length)
			return params;
		if (params.length > 0 && params[params.length - 1].e.match(EIdent('_')))
			return params.slice(0, params.length - 1);
		for (i in params.length...takes.length)
			if (!takes[i].opt)
				return null;

		return params;
	}

	/** @return Whether a `switch` only compares a number or a text with some that are written down. */
	function isTable(v:Term, cases:Array<Case>):Bool {
		if (!v.isSure)
			return false;

		var isText:Bool = switch (v.kind) {
			case KText: true;
			case KInt: false;
			case _: return false;
		}

		for (one in cases) {
			if (one.guard != null)
				return false;
			for (value in one.values)
				if (!isLiteral(value, isText))
					return false;
		}

		return cases.length > 0;
	}

	static function isLiteral(e:Expr, isText:Bool):Bool {
		return switch (e.e) {
			case EParent(inner): isLiteral(inner, isText);
			case EConst(CInt(_)) | EUnop('-', true, {e: EConst(CInt(_))}): !isText;
			case EConst(CString(_, _)): isText;
			case EBinop('|', a, b): isLiteral(a, isText) && isLiteral(b, isText);
			case _: false;
		}
	}

	/** Writes a `switch` that only compares with what is written down. */
	function table(v:Term, cases:Array<Case>, def:Null<Expr>, run:Null<Expr>->Void, isValue:Bool):Void {
		var from:Position = body.at;

		function values(e:Expr, into:Array<Expr>):Void {
			switch (e.e) {
				case EParent(inner): values(inner, into);
				case EBinop('|', a, b):
					values(a, into);
					values(b, into);
				case _:
					body.at = e.pos;
					into.push(body.value(e).e);
			}
		}

		var made:Array<Case> = [
			for (one in cases) {
				var given:Array<Expr> = [];
				for (value in one.values)
					values(value, given);
				body.at = from;
				{values: given, expr: body.block(() -> run(one.expr))};
			}
		];

		var otherwise:Null<Expr> = def == null && !isValue ? null : body.block(() -> run(def));
		body.at = from;
		body.put(ESwitch(v.e, made, otherwise));
	}

	/** @return Whether every value there can be is surely taken by some line. */
	function isExhaustive(looked:Subject, cases:Array<Case>):Bool {
		if (looked.whole == null)
			return false;

		var left:Null<Array<String>> = switch (looked.whole.kind) {
			case KEnum(type, _): type.constructNames().copy();
			case KHost(path, _) if (Type.resolveEnum(path) != null): Type.getEnumConstructs(Type.resolveEnum(path));
			case KBool: ['true', 'false'];
			case KAbstract(type, _) if (type.isEnum): type.constants.copy();
			case _: null;
		}

		for (one in cases)
			if (one.guard == null)
				for (value in one.values) {
					if (isAnything(value, looked.whole.kind))
						return true;
					if (left != null)
						take(value, left);
				}

		return left != null && left.length == 0;
	}

	/** @return Whether a pattern takes any value of a kind. */
	function isAnything(e:Expr, kind:Kind):Bool {
		return switch (e.e) {
			case EIdent('_') | EVar(_, _, _, _, _, _, _): true;
			case EIdent('null' | 'true' | 'false'): false;
			case EIdent(name): !TypeTools.isTypeIdentifier(name) && body.access.enumIn(kind, name) == null && meant(name, false) == null;
			case EParent(inner) | EMeta(_, _, inner) | EBinop('=', _, inner): isAnything(inner, kind);
			case EBinop('|', a, b): isAnything(a, kind) || isAnything(b, kind);
			case _: false;
		}
	}

	/** Takes the constructors a pattern takes in any case out of a list. */
	function take(e:Expr, left:Array<String>):Void {
		switch (e.e) {
			case EIdent(name) | EField(_, name, _):
				left.remove(name);
			case ECall({e: EIdent(name) | EField(_, name, _)}, params):
				for (param in params)
					if (!isAnything(param, KUnknown))
						return;
				left.remove(name);
			case EParent(inner) | EMeta(_, _, inner) | EBinop('=', _, inner):
				take(inner, left);
			case EBinop('|', a, b):
				take(a, left);
				take(b, left);
			case _:
		}
	}

	/**
	 * Reads `value.match(pattern)`.
	 *
	 * @param v The value.
	 * @param pattern The pattern.
	 * @return Whether it fits.
	 */
	public function test(v:Term, pattern:Expr):Term {
		var from:Position = body.at;
		var held:Term = body.hold(v);
		var mark:Int = body.mark();
		var made:Null<Expr> = ask(hasChoice(pattern), captures -> [tests(pattern, {whole: held}, captures)]).test;
		body.restore(mark);
		body.at = from;
		return made == null ? body.truth(true) : new Term(made.e, from, KBool);
	}


	/**
	 * Reads `try`.
	 *
	 * @param work What may fail.
	 * @param name What the first `catch` calls what was thrown.
	 * @param t What the first `catch` takes.
	 * @param caught What the first `catch` does.
	 * @param extra The other ones.
	 * @param run Reads what gives a value.
	 */
	public function attempt(work:Expr, name:String, t:Null<CType>, caught:Expr, extra:Null<Array<{v:String, t:Null<CType>, expr:Expr}>>,
			run:Null<Expr>->Void):Void {
		var from:Position = body.at;
		var tried:Expr = body.block(() -> run(work));
		var clauses:Array<{v:String, t:Null<CType>, expr:Expr}> = [{v: name, t: t, expr: caught}];
		if (extra != null)
			clauses = clauses.concat(extra);

		var id:String = body.frame.name('thrown@');
		var given:Term = body.make(EIdent(id), KUnknown, false);
		var handler:Expr = body.block(function():Void {
			var raw:Term = body.later(KUnknown, false);
			body.fill(raw, body.helper('thrown', [given], KUnknown, false));
			var raised:Term = given;
			if (!isTakingAll(t)) {
				raised = body.later(KUnknown, false);
				body.fill(raised, body.helper('exception', [given], KUnknown, false));
			}
			clause(clauses, 0, raw, raised, given, run, from);
		});

		body.at = from;
		body.put(ETry(tried, id, CTPath(['Dynamic'], null), handler, null));
	}

	/** @return Whether a `catch` takes whatever was thrown just as it is, so that nothing asks for the exception around it. */
	function isTakingAll(t:Null<CType>):Bool {
		return t != null && switch (Types.solid(Types.plain(caughtKind(t)))) {
			case KAny | KSealed | KUnknown | KStructure(_): true;
			case _: false;
		}
	}

	/** Writes one `catch`, and those behind it into what happens when it does not take what was thrown. */
	function clause(clauses:Array<{v:String, t:Null<CType>, expr:Expr}>, index:Int, raw:Term, raised:Term, given:Term, run:Null<Expr>->Void,
			from:Position):Void {
		if (index >= clauses.length) {
			body.put(EThrow(given.e));
			return;
		}

		var one = clauses[index];
		var kind:Null<Kind> = one.t == null ? null : caughtKind(one.t);
		body.at = one.expr.pos;

		function handle(held:Term):Void {
			var mark:Int = body.mark();
			var local:Local = body.newLocal(one.v, one.expr, held.kind, held.isSure, false);
			body.put(EVar(local.id, body.slotOf(local), held.e));
			run(one.expr);
			body.restore(mark);
			body.at = from;
		}

		var raisedName:String = switch (raised.e.e) {
			case EIdent(id): id;
			case _: '';
		}

		var tested:Null<Kind> = kind == null ? null : Types.solid(Types.plain(kind));
		switch (tested) {
			case null:
				handle(raw.as(KCaught(raisedName), false));
			case KAny | KSealed | KUnknown | KStructure(_):
				handle(raw.as(Types.isAbstract(kind) ? kind : (tested == KSealed ? KSealed : KAny), false));
			case KHost('haxe.Exception', _):
				handle(raised.as(kind, true));
			case KInt | KFloat | KBool | KText | KClass(_, _) | KInterface(_, _) | KEnum(_, _) | KHost(_, _):
				var type:String = switch (tested) {
					case KInt: '@Int';
					case KFloat: '@Float';
					case KBool: '@Bool';
					case KText: '@String';
					case _: Convert.typeNameOf(tested);
				}
				if (type == null)
					throw new Unsupported('a catch of ${Types.describe(kind)}', from);

				var held:Term = body.hold(body.helper('caught', [raw, raised, body.make(EIdent(type), KUnknown, false)], KUnknown, false));
				var then:Expr = body.block(() -> handle((Types.isBasic(tested) ? body.convert.to(held, tested) : held).as(kind, true)));
				var rest:Expr = body.block(() -> clause(clauses, index + 1, raw, raised, given, run, from));
				body.at = from;
				body.put(EIf(body.mk(EBinop('!=', held.e, body.nothing().e)), then, rest));
			case _:
				throw new Unsupported('a catch of ${Types.describe(kind)}', from);
		}
	}

	/** @return What a `catch` takes. */
	function caughtKind(t:CType):Kind {
		return switch (t) {
			case CTParent(inner): caughtKind(inner);
			case CTPath(['Exception'], _) if (!(body.shape.scope.imports.kept('Exception') is ScriptedClass)): KHost('haxe.Exception', []);
			case _: Types.kindOf(t, body.shape.scope);
		}
	}
}
#end
