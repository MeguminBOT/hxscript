package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Calls.Given;
import hxscript.compile.Frame.Local;
import hxscript.compile.Kind;
import hxscript.compile.Types.Fit;
import hxscript.syntax.Expr;
import hxscript.types.AbstractOperator;
import hxscript.types.ScriptedAbstract;
import hxscript.types.TypeTools;

/** How a value of one kind becomes one of another. */
typedef Conversion = {
	/** How surely it does. */
	var fit:Fit;

	/** The function that does it, or null when the value is taken as it is. */
	var by:Null<FieldDecl>;

	/** The abstract that function is of. */
	var rules:Null<Rules>;

	/** The abstract a value becomes on the way, or stops being, where one is declared to be taken as another one or for it. */
	var ?through:Kind;
}

/** A function that is declared for an operator, and which way round it takes the operands. */
typedef Choice = {
	/** The function. */
	var by:AbstractOperator;

	/** Whether it takes the second operand first. */
	var isSwapped:Bool;
}

/** What a loop walks when it is given a value of an abstract. */
typedef Walk = {
	/** What it walks. */
	var it:Term;

	/** What that gives, where it is known better than by `it`. */
	var ?of:Kind;

	/** Reads how many values there are, when they are asked for by their number. */
	var ?count:Void->Term;

	/** Reads one of them. */
	var ?item:Term->Term;
}

/** Works with values of abstracts, which are what lies underneath once the program runs. */
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.runtime.Interp)
class Abstracts {
	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/** @return What an abstract says about its values, or null for anything else. */
	function rulesOf(kind:Kind):Null<Rules> {
		return switch (Types.solid(kind)) {
			case KAbstract(type, _): body.world.rulesOf(type);
			case _: null;
		}
	}

	/** @return What the type parameters of an abstract stand for in a value of that kind. */
	static function boundOf(kind:Kind):Map<String, Kind> {
		return switch (Types.solid(kind)) {
			case KAbstract(type, params): Types.bind(type.decl.params, params);
			case _: [];
		}
	}

	/** @return The kind of `this` when it is seen as a value of the abstract. */
	static function kindWithin(rules:Rules):Kind {
		return KAbstract(rules.type, [for (param in rules.params) KParameter(param)]);
	}

	/** @return The class that holds the functions of an abstract. */
	function holderOf(rules:Rules):Expr {
		return body.mk(EIdent(World.nameOf(rules.shape.declared)));
	}

	static function functionOf(field:FieldDecl):FunctionDecl {
		return switch (field.kind) {
			case KFunction(fn): fn;
			case _: throw new Unsupported('${field.name} is called');
		}
	}

	/** @return Whether the function that is made ready is one of the abstract. */
	inline function isInside(rules:Rules):Bool {
		return body.shape == rules.shape;
	}

	/**
	 * @param from What there is.
	 * @param to What is wanted.
	 * @return How surely it can be given, conversions of abstracts among the ways.
	 */
	public function fits(from:Kind, to:Kind):Fit {
		if (!Types.isAbstract(from) && !Types.isAbstract(to) || Types.isOpen(from) || Types.isOpen(to) || from == KNever)
			return Types.fits(from, to);
		return conversion(Types.solid(from), Types.solid(to)).fit;
	}

	/**
	 * Finds how a value of one kind becomes one of another when one of them is an abstract, in the order Haxe looks: what
	 * is declared for the very type before what takes it too, and what is taken as it is first and last.
	 *
	 * @param from What there is.
	 * @param to What is wanted.
	 * @return The way.
	 */
	function conversion(from:Kind, to:Kind):Conversion {
		var out:Null<Rules> = rulesOf(from);
		var into:Null<Rules> = rulesOf(to);
		if (out != null && out == into)
			return {fit: Yes, by: null, rules: out};

		var given:Map<String, Kind> = boundOf(from);
		var taken:Map<String, Kind> = boundOf(to);
		var left:Array<Kind> = out == null ? [] : [for (t in out.to) Types.solid(Types.kindOf(t, out.shape.scope, given))];
		var right:Array<Kind> = into == null ? [] : [for (t in into.from) Types.solid(Types.kindOf(t, into.shape.scope, taken))];

		var gives:Array<Kind> = out == null ? [] : [
			for (giver in out.givers) Types.solid(Types.substitute(body.world.gives(out.shape, giver), given))
		];
		var takes:Array<Kind> = into == null ? [] : [for (maker in into.makers) isInside(into) && maker.name == body.name ? KNever : takenBy(into, maker)];

		var isMap:Bool = from.match(KMap(_, _));
		var perhaps:Null<Conversion> = null;
		for (isExact in [true, false]) {
			for (i => kind in left)
				switch (isAnything(out.to[i]) ? No : isExact ? Types.equal(kind, to, false) : unifies(kind, to)) {
					case Yes: return {fit: Yes, by: null, rules: out};
					case Maybe: perhaps ??= {fit: Maybe, by: null, rules: out};
					case No:
				}
			for (i => kind in right)
				switch (isAnything(into.from[i]) || isMap && isMaps(into.from[i]) ? No : isExact ? Types.equal(toldBy(from, kind), kind, true) : unifies(toldBy(from, kind), kind)) {
					case Yes: return {fit: Yes, by: null, rules: into};
					case Maybe: perhaps ??= {fit: Maybe, by: null, rules: into};
					case No:
				}
			for (i => kind in gives)
				switch (isAnything(functionOf(out.givers[i]).ret) ? No : isExact ? Types.equal(kind, to, false) : unifies(kind, to)) {
					case Yes: return {fit: Yes, by: out.givers[i], rules: out};
					case Maybe: perhaps ??= {fit: Maybe, by: out.givers[i], rules: out};
					case No:
				}
			for (i => kind in takes) {
				var written:Null<CType> = functionOf(into.makers[i]).args[0]?.t;
				switch (kind == KNever || isAnything(written) || isMap && isMaps(written) ? No : isExact ? Types.equal(toldBy(from, kind), kind, false) : unifies(toldBy(from, kind), kind)) {
					case Yes: return {fit: Yes, by: into.makers[i], rules: into};
					case Maybe: perhaps ??= {fit: Maybe, by: into.makers[i], rules: into};
					case No:
				}
			}
		}

		for (i => kind in gives)
			if (Types.fits(kind, to) == Yes)
				return {fit: Yes, by: out.givers[i], rules: out};
		for (i => kind in takes)
			if (kind != KNever && Types.fits(from, kind) == Yes)
				return {fit: Yes, by: into.makers[i], rules: into};
		for (kind in left)
			if (Types.fits(kind, to) == Yes)
				return {fit: Yes, by: null, rules: out};
		for (kind in right)
			if (Types.fits(from, kind) == Yes)
				return {fit: Yes, by: null, rules: into};
		for (kind in left)
			for (wanted in right)
				if (Types.fits(kind, wanted) == Yes)
					return {fit: Yes, by: null, rules: into};
		if (out != null && out.isTransitive)
			for (kind in left)
				for (i => wanted in takes)
					if (Types.fits(kind, wanted) == Yes)
						return {fit: Yes, by: into.makers[i], rules: into};

		for (kind in right)
			if (Types.isAbstract(kind) && fits(from, kind) == Yes)
				return {fit: Yes, by: null, rules: into, through: kind};
		for (kind in left)
			if (Types.isAbstract(kind) && fits(kind, to) == Yes)
				return {fit: Yes, by: null, rules: out, through: kind};

		return perhaps ?? {fit: No, by: null, rules: null};
	}

	/** @return A function, with the types its arguments have where it is wanted for those nothing is known of. */
	static function toldBy(from:Kind, wanted:Kind):Kind {
		switch ([from, wanted]) {
			case [KCallable(takes, _), KCallable(given, _)] if (takes.length == given.length):
				var put:Null<Map<String, Kind>> = null;
				for (i => one in takes)
					switch (one.kind) {
						case KParameter(name, null):
							put ??= [];
							put[name] = given[i].kind;
						case _:
					}
				return put == null ? from : Types.substitute(from, put);
			case _:
				return from;
		}
	}

	/** @return Whether a type is the interface of all maps, which a `Map` is not where Haxe looks for a conversion. */
	static function isMaps(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(path, _): path[path.length - 1] == 'IMap';
			case _: false;
		}
	}

	/** @return Whether a type is `Any`, which Haxe takes for a type of its own where it looks for a conversion. */
	static inline function isAnything(t:Null<CType>):Bool {
		return t != null && t.match(CTPath(['Any'], _));
	}

	/**
	 * @param from What there is.
	 * @param to What is wanted.
	 * @return How surely Haxe takes one for the other without a function an abstract has for that. Of two abstracts only one
	 *         that is `@:transitive` leads on to what it is declared `from` or `to`.
	 */
	function unifies(from:Kind, to:Kind):Fit {
		var a:Kind = Types.solid(from);
		var b:Kind = Types.solid(to);
		if (a == KVoid || b == KVoid)
			return a == b ? Yes : No;
		if (Types.isAnything(a) || Types.isAnything(b) || Types.isSameAbstract(a, b))
			return Yes;

		if (Types.isAbstract(a) || Types.isAbstract(b)) {
			var out:Null<Rules> = rulesOf(a);
			var into:Null<Rules> = rulesOf(b);
			if (Types.isOpen(a) || Types.isOpen(b))
				return Types.fits(a, b);
			if (out != null && out.isTransitive)
				for (t in out.to)
					if (unifies(Types.kindOf(t, out.shape.scope, boundOf(a)), b) == Yes)
						return Yes;
			if (into != null && into.isTransitive)
				for (t in into.from)
					if (unifies(a, Types.kindOf(t, into.shape.scope, boundOf(b))) == Yes)
						return Yes;
			return No;
		}

		return switch ([a, b]) {
			case [KArray(_, _), KArray(_, _)] | [KMap(_, _), KMap(_, _)] | [KEnum(_, _), KEnum(_, _)]: Types.equal(a, b, true);
			case [KClass(x, _), KClass(y, _)] if (x == y): Types.equal(a, b, true);
			case [KCallable(p, x), KCallable(q, y)]:
				var found:Fit = p.length != q.length ? No : (Types.solid(y) == KVoid ? Yes : unifies(x, y));
				if (found != No)
					for (i => one in p)
						found = found.and(q[i].opt == true && one.opt != true ? No : unifies(q[i].kind, one.kind));
				found;
			case [KStructure(x), KStructure(y)]: Types.unifiesShape(x, y);
			case [KArray(_, _) | KMap(_, _) | KText, KStructure(_)]: Types.fits(a, b).and(Types.equal(Types.elementOf(a), Types.elementOf(b), true));
			case _: Types.fits(a, b);
		}
	}

	/**
	 * @param from What there is.
	 * @param to What is wanted.
	 * @return Whether a function of an abstract surely stands between, which Haxe runs whatever the value is, null too.
	 */
	public function isMade(from:Kind, to:Kind):Bool {
		var a:Kind = Types.solid(from);
		var b:Kind = Types.solid(to);
		if (a == KAny)
			return Types.isAbstract(b) && anyMaker(rulesOf(b)) != null;
		if (!Types.isAbstract(a) && !Types.isAbstract(b) || Types.isOpen(a) || Types.isOpen(b))
			return false;

		var way:Conversion = conversion(a, b);
		if (way.through != null)
			return isMade(a, way.through) || isMade(way.through, b);
		return way.by != null && (way.fit == Yes || Types.isAbstract(a));
	}

	/** @return The function that makes a value declared `Dynamic` one of an abstract, or null when that is taken as it is. */
	function anyMaker(rules:Rules):Null<FieldDecl> {
		for (maker in rules.makers)
			if (functionOf(maker).args[0]?.t?.match(CTPath(['Dynamic'], null | [])) == true && !(isInside(rules) && maker.name == body.name))
				return maker;
		return null;
	}

	/** @return What a function made by `@:from` takes. */
	static function takenBy(rules:Rules, maker:FieldDecl):Kind {
		var params:Array<Parameter> = Types.parameters(functionOf(maker).args, rules.shape.scope);
		return params.length == 0 ? KNothing : Types.solid(params[0].kind);
	}

	/** @return A value of one kind as one of an abstract. */
	public function into(term:Term, kind:Kind):Term {
		var rules:Rules = rulesOf(kind);

		var anyway:Null<FieldDecl> = Types.solid(term.kind) == KAny ? anyMaker(rules) : null;
		if (anyway != null)
			return apply(rules, anyway, [term]);
		if (term.kind == KNothing || Types.isAnything(term.kind) || Types.isSameAbstract(term.kind, kind))
			return asItIs(term, kind);
		if (Types.isOpen(term.kind))
			return guessed(term, kind, rules);

		var told:Null<Kind> = body.toldOf(term, kind);
		var way:Conversion = conversion(Types.solid(told ?? term.kind), kind);
		if (way.fit == No && told != null)
			way = conversion(Types.solid(term.kind), kind);
		if (way.fit == Maybe && !Types.isAbstract(term.kind))
			return guessed(term, kind, rules);
		if (way.fit == No)
			throw new Unsupported('${Types.describe(term.kind)} should be ${rules.path}', body.at);
		if (way.through != null)
			return asItIs(way.rules == rules ? into(term, way.through) : into(asItIs(term, way.through), kind), kind);
		if (way.by == null)
			return asItIs(term, kind);

		var made:Term = apply(way.rules, way.by, [term]);
		return Types.isSameAbstract(made.kind, kind) ? asItIs(made, kind) : into(made, kind);
	}

	/** @return What lies underneath a value, taken for one of an abstract without a conversion. */
	public function asItIs(term:Term, kind:Kind):Term {
		if (Types.isLong(kind)) {
			var mayBeNull:Bool = !Types.isLong(kind, true);
			if (!term.isSure || !Types.isLong(term.kind, !mayBeNull))
				return body.helper('toLong', [body.convert.open(term), body.truth(mayBeNull)], kind);
		}
		var made:Term = body.convert.to(body.convert.open(term), Types.plain(kind));
		return made.as(kind, made.isSure);
	}

	/** Makes a value whose kind is not known one of an abstract, which only the value can tell how. */
	function guessed(term:Term, kind:Kind, rules:Rules):Term {
		if (rules.makers.length == 0)
			return asItIs(term, kind);

		var held:Term = body.hold(body.convert.open(term));
		var types:Array<Expr> = [];
		for (t in rules.from)
			types.push(testOf(Types.solid(Types.kindOf(t, rules.shape.scope))));
		for (maker in rules.makers)
			types.push(testOf(takenBy(rules, maker)));

		var count:Int = rules.from.length;
		var told:Null<Kind> = body.toldOf(term, kind);
		var way:Null<Conversion> = told == null || Types.isOpen(told) ? null : conversion(Types.solid(told), kind);
		var first:Int = way == null || way.by == null || way.rules != rules ? -1 : rules.makers.indexOf(way.by);
		var at:Term = body.hold(body.helper('wayFor',
			[held, body.make(EArrayDecl(types), KUnknown, false), body.whole(count), body.whole(first < 0 ? -1 : count + first)], KInt));

		function by(i:Int):Term {
			if (i == rules.makers.length)
				return asItIs(held.as(KAny, false), kind);

			var yes:Null<Term> = null;
			var no:Null<Term> = null;
			var first:Array<Expr> = body.aside(() -> yes = asItIs(apply(rules, rules.makers[i], [held]), kind));
			var second:Array<Expr> = body.aside(() -> no = by(i + 1));
			var test:Expr = body.make(EBinop('==', at.e, body.whole(count + i).e), KBool).e;
			return body.joined(test, {out: first, term: yes}, {out: second, term: no}, kind);
		}

		return by(0);
	}

	/** @return The type a value is asked whether it is one of, or `null` when it is anything. */
	function testOf(kind:Kind):Expr {
		if (Types.isOpen(kind))
			return body.nothing().e;

		var name:Null<String> = switch (kind) {
			case KInt: '@Int';
			case KFloat: '@Float';
			case KBool: '@Bool';
			case KText: '@String';
			case KArray(_, _): '@Array';
			case _: Convert.typeNameOf(kind);
		}
		if (name == null)
			throw new Unsupported('${Types.describe(kind)}, which only the program can tell from others', body.at);
		return body.mk(EIdent(name));
	}

	/**
	 * Takes a value of an abstract for one of another kind, by the function made for that or as it is.
	 *
	 * @param term The value.
	 * @param kind What is wanted, which is no abstract.
	 * @return It, as a value of no abstract.
	 */
	public function outOf(term:Term, kind:Kind):Term {
		var rules:Null<Rules> = rulesOf(term.kind);

		var way:Conversion = conversion(Types.solid(term.kind), Types.solid(kind));
		if (way.through != null)
			return outOf(asItIs(term, way.through), kind);
		if (way.by != null)
			return apply(rules, way.by, [term]);

		var raw:Term = body.convert.open(term);
		if (way.fit == No && Types.fits(Types.solid(raw.kind), kind) == No)
			throw new Unsupported('${rules.path} should be ${Types.describe(kind)}', body.at);
		return raw;
	}

	/** @return A value of an abstract as something declared `Dynamic` gets it, which its own conversion may say. */
	public function asDynamic(term:Term):Term {
		var rules:Null<Rules> = rulesOf(term.kind);
		for (giver in rules.givers)
			if (functionOf(giver).ret?.match(CTPath(['Dynamic'], null | [])) == true)
				return apply(rules, giver, [term]);

		return body.convert.open(term);
	}

	/** Works with a value of an abstract unless it is null, which gives `otherwise`. */
	function present(term:Term, otherwise:Term, work:Term->Term):Term {
		var under:Kind = Types.plain(term.kind);
		if (Types.isBasic(under) || under.match(KCallable(_, _)))
			return work(term);

		var held:Term = body.hold(term);
		var made:Null<Term> = null;
		var out:Array<Expr> = body.aside(() -> made = work(held.as(Types.solid(held.kind), held.isSure)));
		return body.joined(body.convert.isNull(held), {out: [], term: otherwise}, {out: out, term: made}, null);
	}

	/**
	 * Works out an operator of an abstract.
	 *
	 * @param op The operator, with `u` in front when it stands before its one operand.
	 * @param terms The operands.
	 * @return What it gives, or null when it works on what lies underneath.
	 */
	public function operate(op:String, terms:Array<Term>):Null<Term> {
		return op == '==' || op == '!=' ? compare(op, terms[0], terms[1]) : declared(op, terms);
	}

	/** Looks for an operator with the abstract of each operand, the first one first: a function that takes them, then one that is asked anyway. */
	function declared(op:String, terms:Array<Term>):Null<Term> {
		for (isPressed in [false, true])
			for (at => term in terms) {
				var rules:Null<Rules> = Types.isAbstract(term.kind) ? rulesOf(term.kind) : null;
				var list:Null<Array<AbstractOperator>> = rules?.operators.get(op);
				if (list != null && (op == '==' || op == '!='))
					list = list.filter(o -> takesNothing(o, terms));
				if (list == null || list.length == 0)
					continue;

				if (isPressed) {
					var made:Null<Term> = pressed(rules, list[list.length - 1], op, terms, at);
					if (made != null)
						return made;
					continue;
				}

				var ways:Array<Choice> = chosen(rules, list, terms, at);
				if (ways.length == 1 && !ways[0].by.isBuiltin && isOwnWork(rules, ways[0].by, terms))
					return null;
				if (ways.length > 0)
					return serve(rules, ways, terms, (by, given) -> served(rules, by, op, given));
			}

		return null;
	}

	/** Works out an operator by a function that does not take the operands, or answers null when it works on what lies underneath. */
	function pressed(rules:Rules, last:AbstractOperator, op:String, terms:Array<Term>, at:Int):Null<Term> {
		if (last.isBuiltin || isOwnWork(rules, last, terms))
			return null;
		if ((op == '==' || op == '!=') && (fits(terms[1].kind, terms[0].kind) == Yes || fits(terms[0].kind, terms[1].kind) == Yes))
			return null;

		var field:FieldDecl = rules.shape.statics.get(last.name);
		if (at == 0) {
			var isPlain:Bool = terms.length == 2 && (Types.solid(terms[1].kind) == KText || (rules.opens() && Operators.isNumber(terms[1].kind)));
			return isPlain ? null : apply(rules, field, terms);
		}
		if (last.isStatic || op != '+' && op != '*' || Types.solid(terms[0].kind) == KText || rules.opens() || isInside(rules))
			return null;

		return apply(rules, field, swapped(terms));
	}

	/** @return What a function that is declared for an operator gives, or the operator underneath where it has no body. */
	function served(rules:Rules, by:AbstractOperator, op:String, terms:Array<Term>):Term {
		if (!by.isBuiltin)
			return apply(rules, rules.shape.statics.get(by.name), terms);

		var first:Int = by.isStatic ? 0 : 1;
		var opened:Array<Term> = [for (i => term in terms) body.convert.open(i < first || by.takes[i - first] == null || Types.isAnything(term.kind) ? term : body.convert.to(term, Types.kindOf(by.takes[i - first], rules.shape.scope)))];
		var made:Term = opened.length == 2 ? body.operators.plainly(op, opened[0], opened[1]) : body.operators.alone(op.substr(1), opened[0]);
		if (by.returns == null)
			return made;

		var gives:Kind = Types.kindOf(by.returns, rules.shape.scope);
		return Types.isAbstract(gives) ? asItIs(made, gives) : body.convert.to(made, gives);
	}

	/**
	 * Runs the first of several functions whose arguments the operands are, which shows only once they are there when
	 * nobody knows what they are before.
	 *
	 * @param rules The abstract.
	 * @param ways The functions, in the order they are asked.
	 * @param terms The operands.
	 * @param work Runs one of them.
	 * @return What it gives.
	 */
	function serve(rules:Rules, ways:Array<Choice>, terms:Array<Term>, work:(by:AbstractOperator, terms:Array<Term>) -> Term):Term {
		if (ways.length == 1)
			return work(ways[0].by, ways[0].isSwapped ? swapped(terms) : terms);

		var held:Array<Term> = [for (term in terms) body.hold(term)];
		function by(i:Int):Term {
			var one:Choice = ways[i];
			var given:Array<Term> = one.isSwapped ? [held[1], held[0]] : held;
			if (i == ways.length - 1)
				return work(one.by, given);

			var test:Null<Expr> = null;
			for (at => t in one.by.takes) {
				var term:Term = given[at + (one.by.isStatic ? 0 : 1)];
				if (takesOperand(rules, term, t) == Yes)
					continue;
				var type:Expr = testOf(Types.solid(Types.plain(Types.kindOf(t, rules.shape.scope))));
				var way:Term = body.helper('wayFor', [body.convert.open(term), body.make(EArrayDecl([type]), KUnknown, false), body.whole(1), body.whole(-1)], KInt);
				var isTaken:Expr = body.make(EBinop('==', way.e, body.whole(0).e), KBool).e;
				test = test == null ? isTaken : body.make(EBinop('&&', test, isTaken), KBool).e;
			}
			if (test == null)
				return work(one.by, given);

			var yes:Null<Term> = null;
			var no:Null<Term> = null;
			var first:Array<Expr> = body.aside(() -> yes = work(one.by, given));
			var second:Array<Expr> = body.aside(() -> no = by(i + 1));
			return body.joined(test, {out: first, term: yes}, {out: second, term: no}, null);
		}
		return by(0);
	}

	/** @return Two operands the other way round, worked out in the order they are written. */
	function swapped(terms:Array<Term>):Array<Term> {
		var first:Term = body.hold(terms[0]);
		return [body.hold(terms[1]), first];
	}

	/**
	 * @param rules The abstract.
	 * @param list Its functions for an operator.
	 * @param terms The operands.
	 * @param at Which of them is the value the abstract is looked for by.
	 * @return The functions that may take the operands, up to the first that does so in any case.
	 */
	function chosen(rules:Rules, list:Array<AbstractOperator>, terms:Array<Term>, at:Int = 0):Array<Choice> {
		if (Lambda.exists(terms, term -> term.told != null || term.from != null)) {
			var ways:Array<Choice> = chosen(rules, list, [
				for (term in terms) {
					var told:Null<Kind> = body.toldOf(term, null);
					told == null || Types.isOpen(told) ? term.as(term.kind, term.isSure) : term.as(told, false);
				}
			], at);
			if (ways.length > 0)
				return ways;
			terms = [for (term in terms) term.as(term.kind, term.isSure)];
		}

		var ways:Array<Choice> = [];
		for (o in list) {
			var made:{fit:Fit, isSwapped:Bool} = arranged(rules, o, terms, at);
			if (made.fit == No)
				continue;
			ways.push({by: o, isSwapped: made.isSwapped});
			if (made.fit == Yes)
				break;
		}
		return ways;
	}

	/**
	 * Tells whether the parameters of an operator take what there is, the other way round where it says it may. The value it
	 * is looked for by has to stand where just its abstract is declared, only the other operand is converted.
	 */
	function arranged(rules:Rules, o:AbstractOperator, terms:Array<Term>, at:Int):{fit:Fit, isSwapped:Bool} {
		var first:Int = o.isStatic ? 0 : 1;
		if (o.takes.length + first != terms.length)
			return {fit: No, isSwapped: false};

		function fit(order:Array<Term>, place:Int):Fit {
			var isExact:Bool = o.isStatic ? order.length != 2 || rulesOf(Types.kindOf(o.takes[place], rules.shape.scope)) == rules : rulesOf(order[0].kind) == rules;
			var made:Fit = isExact ? Yes : No;
			for (i => t in o.takes)
				made = made.and(takesOperand(rules, order[i + first], t));
			return made;
		}

		if (!o.commutative || terms.length != 2)
			return {fit: fit(terms, at), isSwapped: false};

		var turned:Fit = fit([terms[1], terms[0]], 1 - at);
		if (o.isStatic && rulesOf(terms[0].kind) != rules && rulesOf(terms[1].kind) == rules && turned != No)
			return {fit: turned, isSwapped: true};

		var straight:Fit = fit(terms, at);
		return straight == No ? {fit: turned, isSwapped: true} : {fit: straight, isSwapped: false};
	}

	/** @return What Haxe wants of both sides of an operator, which is what is wanted of the whole where that is an abstract with just one function for it, or null. */
	public function promoted(op:String, want:Null<Kind>):Null<Kind> {
		var rules:Null<Rules> = want == null ? null : rulesOf(want);
		return rules != null && (rules.operators.get(op)?.length ?? 0) + (rules.operators.get('$op=')?.length ?? 0) == 1 ? want : null;
	}

	/** @return How surely a parameter of an operator takes an operand. */
	function takesOperand(rules:Rules, term:Term, t:Null<CType>):Fit {
		return t == null || Types.isAnything(term.kind) ? Yes : fits(term.kind, Types.kindOf(t, rules.shape.scope));
	}

	/** @return Whether an operator stands in the very function that serves it, on what that was given. */
	function isOwnWork(rules:Rules, o:AbstractOperator, terms:Array<Term>):Bool {
		if (!isInside(rules) || body.name != o.name)
			return false;

		for (term in terms) {
			if (!Types.isAbstract(term.kind))
				continue;

			var isGiven:Bool = switch (term.e.e) {
				case EIdent(id): Lambda.exists(o.names, name -> body.local(name)?.id == id);
				case _: false;
			}
			if (!isGiven)
				return false;
		}

		return true;
	}

	/** @return Whether a function that compares says that it takes what is written as `null` among the operands. */
	static function takesNothing(o:AbstractOperator, terms:Array<Term>):Bool {
		for (at => term in terms) {
			var place:Int = o.isStatic ? at : at - 1;
			if (term.kind == KNothing && (place < 0 || !AbstractOperator.isNullable(o.takes[place])))
				return false;
		}
		return true;
	}

	/** Compares two values, by the function declared for it, whether they are null or not. A `null` written down is for one that says it takes it. */
	function compare(op:String, a:Term, b:Term):Null<Term> {
		var made:Null<Term> = hasOperator(a.kind, op) || hasOperator(b.kind, op) ? declared(op, [certain(a), certain(b)]) : null;
		return made ?? (a.kind == KNothing || b.kind == KNothing ? null : underneath(op, a, b));
	}

	static inline function certain(term:Term):Term {
		return term.seenAs(Types.solid(term.kind), term.isSure);
	}

	/** @return Whether an abstract declares an operator. */
	function hasOperator(kind:Kind, op:String):Bool {
		return rulesOf(kind)?.operators.exists(op) == true;
	}

	/** Compares the left operand as what the right one is where it becomes that, else the right one as what the left one is. */
	function underneath(op:String, a:Term, b:Term):Term {
		var x:Null<Term> = facing(a, body.toldOf(b, null) ?? b.kind);
		var y:Term = x == null ? facing(b, a.kind) ?? b : b;
		var made:Term = body.operators.equal(body.convert.open(x ?? a), body.convert.open(y));
		return op == '==' ? made : body.operators.not(made);
	}

	/** @return One side of a comparison as what Haxe makes of it for the kind of the other, or null where it is not taken for that. */
	function facing(term:Term, kind:Kind):Null<Term> {
		var from:Kind = Types.solid(body.toldOf(term, null) ?? term.kind);
		var to:Kind = Types.solid(kind);
		if (Types.isSameAbstract(from, to) || !Types.isAbstract(from) && !Types.isAbstract(to))
			return term;
		if (from == KSealed || to == KSealed)
			return term;
		if (to == KAny)
			return asDynamic(term);
		if (from == KAny) {
			var maker:Null<FieldDecl> = anyMaker(rulesOf(to));
			return maker == null ? term : apply(rulesOf(to), maker, [term]);
		}
		if (Types.isOpen(from) || Types.isOpen(to))
			return term;

		var way:Conversion = conversion(from, to);
		if (way.fit == No)
			return null;
		if (way.by == null && way.through == null)
			return term;
		return Types.isAbstract(to) ? into(term, to) : outOf(term, to);
	}

	/**
	 * Reads `a op= b` where the abstract declares a function for just that.
	 *
	 * @param op The operator, without the `=`.
	 * @param place What is assigned to.
	 * @param terms What is there now, and what stands on the right.
	 * @return What it gives, or null when no function serves.
	 */
	public function change(op:String, place:Place, terms:Array<Term>):Null<Term> {
		var rules:Null<Rules> = rulesOf(terms[0].kind);
		var list:Null<Array<AbstractOperator>> = rules == null ? null : rules.operators.get('$op=');
		var ways:Array<Choice> = list == null ? [] : chosen(rules, list, terms);
		if (ways.length == 0)
			return null;

		return serve(rules, ways, terms, function(by:AbstractOperator, given:Array<Term>):Term {
			if (!by.isBuiltin)
				return apply(rules, rules.shape.statics.get(by.name), given, place);
			return place.write(place.fitted(served(rules, by, op, given)));
		});
	}

	/**
	 * Works out `++` and `--`, which without a function of their own count what lies underneath.
	 *
	 * @param place What it stands on.
	 * @param now What that holds.
	 * @param isPrefix Whether it stands before it.
	 * @param by How much is added.
	 * @param isDropped Whether nobody asks for what it gives.
	 * @return What it gives.
	 */
	public function step(place:Place, now:Term, isPrefix:Bool, by:Int, isDropped:Bool):Null<Term> {
		var rules:Null<Rules> = rulesOf(now.kind);

		var list:Null<Array<AbstractOperator>> = rules.operators.get((isPrefix ? 'u' : 'p') + (by > 0 ? '++' : '--'));
		if (list != null && !list[0].isBuiltin)
			return apply(rules, rules.shape.statics.get(list[0].name), [now], place);
		isPrefix = isPrefix || isDropped;

		var old:Term = body.convert.to(body.convert.open(now), Types.solid(Types.plain(now.kind)));
		if (!isPrefix)
			old = body.hold(old);

		var next:Term = body.operators.plainly(by > 0 ? '+' : '-', old, body.whole(1));
		var made:Term = place.write(asItIs(next, Types.solid(now.kind)));
		if (isPrefix)
			return list == null ? body.convert.open(made) : made;

		body.drop(made);
		return list == null ? old : old.as(Types.solid(now.kind), old.isSure);
	}

	/**
	 * Calls a function of an abstract with values that are read already.
	 *
	 * @param rules The abstract.
	 * @param field The function.
	 * @param terms What it is given, the value it is called on first.
	 * @param at Where that value is kept, for a function that puts another one there.
	 * @param isLeft Whether null stays in the last one where a number or a truth value is taken.
	 * @return What it gives.
	 */
	function apply(rules:Rules, field:FieldDecl, terms:Array<Term>, ?at:Place, isLeft:Bool = false):Term {
		var params:Array<Parameter> = body.world.parameters(functionOf(field).args, rules.shape.scope);
		var isAsked:Bool = rules.shape.isReceiver(field.name);
		var bound:Null<Map<String, Kind>> = isAsked ? boundOf(terms[0].kind) : null;
		var known:Map<String, Kind> = bound == null ? [] : bound.copy();
		var args:Array<Term> = [];
		var hasRest:Bool = false;

		if (terms.length > params.length)
			throw new Unsupported('too many arguments for ${field.name}', body.at);

		for (i => param in params) {
			if (param.rest == true) {
				if (i < terms.length)
					throw new Unsupported('${field.name}, which takes any number of arguments', body.at);
				hasRest = true;
				continue;
			}
			if (i >= terms.length) {
				if (!param.opt)
					throw new Unsupported('too few arguments for ${field.name}', body.at);
				args.push(body.calls.blank(param));
				continue;
			}

			var given:Term = isAsked && i == 0 ? body.convert.below(terms[0]) : terms[i];
			if (!isAsked || i > 0)
				Types.inferMore(param.kind, given.kind, known, bound, body.access.kindIn);

			var mark:Int = body.out.length;
			var takes:Kind = Types.substitute(param.kind, known);
			args.push(body.convert.handed(given, isLeft && i == terms.length - 1 && Types.isBasic(takes) ? KNull(takes) : takes, param));
			body.keep(args, args.length - 1, mark);
		}

		var given:Given = {args: [], bound: known, rest: hasRest ? [] : null};
		if (!isAsked || !rules.isChanging(field.name)) {
			given.args = [for (arg in args) arg.e];
			return finish(rules, field, given);
		}

		given.args = [for (arg in args.slice(1)) body.hold(arg).e];
		return through(rules, field, terms[0], given, at);
	}

	function finish(rules:Rules, field:FieldDecl, given:Given):Term {
		return body.calls.finish(holderOf(rules), field.name, given, body.world.gives(rules.shape, field), body.world.isGiven(rules.shape, field));
	}

	/**
	 * Calls a function that may put another value in the place of the one it is called on, which it is given in a list of
	 * one for that.
	 *
	 * @param rules The abstract.
	 * @param field The function.
	 * @param now The value it is called on.
	 * @param given What else it is given.
	 * @param at Where the value is kept, or null when nothing asks for it afterwards.
	 * @return What it gives.
	 */
	function through(rules:Rules, field:FieldDecl, now:Term, given:Given, at:Null<Place>):Term {
		if (at != null && at.local != null && at.local.isCell) {
			given.args.unshift(body.mk(EIdent(at.local.id)));
			return finish(rules, field, given);
		}

		var cell:Term = body.hold(body.make(EArrayDecl([body.convert.open(now).e]), KUnknown, false));
		given.args.unshift(cell.e);

		var made:Term = finish(rules, field, given);
		if (made.kind == KVoid)
			body.drop(made);
		else
			made = body.hold(made);

		if (at != null) {
			body.drop(at.leave(body.make(EArray(cell.e, body.whole(0).e), now.kind, now.isSure)));
			if (at.local != null)
				body.frame.change(at.local.name);
		}

		return made.kind == KVoid ? body.make(EIdent('null'), KVoid) : made;
	}

	/**
	 * Calls a function of an abstract on a value.
	 *
	 * @param rules The abstract.
	 * @param owner The value.
	 * @param field The function.
	 * @param args Its arguments as written.
	 * @param at Where the value is kept, or null.
	 * @return What it gives.
	 */
	function ask(rules:Rules, owner:Term, field:FieldDecl, args:Array<Expr>, at:Null<Place>):Term {
		if (!isInside(rules))
			body.access.reach(rules.shape, field.name);

		var params:Array<Parameter> = body.world.parameters(functionOf(field).args, rules.shape.scope).slice(1);
		var known:Map<String, Kind> = boundOf(owner.kind);
		if (!rules.isChanging(field.name)) {
			var kind:Kind = owner.kind.match(KNull(_)) ? kindWithin(rules) : owner.kind;
			var held:Array<Term> = [Types.isLong(kind, true) ? asItIs(owner, kind) : body.convert.to(body.convert.open(owner), Types.plain(kind))];
			var given:Given = body.calls.arrange(params, args, held, false, null, known);
			given.args.unshift(held[0].e);
			return finish(rules, field, given);
		}

		var held:Term = at == null ? body.hold(owner) : owner;
		var given:Given = body.calls.arrange(params, args, [], false, null, known);
		given.args = [for (arg in given.args) holdAs(arg)];
		if (given.rest != null)
			given.rest = [for (arg in given.rest) holdAs(arg)];

		var now:Term = at == null ? held : at.read();
		return through(rules, field, now.as(owner.kind, now.isSure), given, at);
	}

	/** @return An expression that is worked out by now. */
	function holdAs(e:Expr):Expr {
		var held:Term = body.hold(new Term(e.e, e.pos, KUnknown, false));
		held.e.t = e.t;
		return held.e;
	}

	/** @return Whether a function of an abstract may put another value in the place of the one it is called on. */
	public function isChanging(kind:Kind, name:String):Bool {
		return rulesOf(kind)?.isChanging(name) == true;
	}

	/**
	 * @param kind What a value is.
	 * @param name A field of it, or null for an element.
	 * @return Whether giving that a value may put another value in the place of the first one.
	 */
	public function isChangedBySetting(kind:Kind, name:Null<String>):Bool {
		var rules:Null<Rules> = rulesOf(kind);
		if (rules == null)
			return false;
		if (name == null)
			return rules.isChangedBy('[]=');
		return rules.isChanging('set_$name') || rules.member(name) == null && rules.isChangedBy('.=');
	}

	/** @return Where a value of an abstract is kept, or null when nothing asks for it afterwards. */
	public function homeOf(e:Expr):Null<Place> {
		return switch (e.e) {
			case EParent(inner): homeOf(inner);
			case EIdent('abstract') if (body.local('this') != null): body.access.local(body.local('this'));
			case _: body.access.isPlace(e) ? body.access.placeOf(e) : null;
		}
	}

	/**
	 * Calls a function that may put another value in the place of the one it is called on.
	 *
	 * @param e The value, as written.
	 * @param kind What it is.
	 * @param name The function.
	 * @param args Its arguments.
	 * @return What it gives.
	 */
	public function callAt(e:Expr, kind:Kind, name:String, args:Array<Expr>):Term {
		var from:Position = body.at;
		var at:Null<Place> = homeOf(e);
		if (at != null)
			at.hold();

		var now:Term = at == null ? body.value(e) : at.read();
		body.at = from;
		var rules:Rules = rulesOf(kind);
		return ask(rules, now.as(kind, now.isSure), rules.member(name), args, at);
	}

	/**
	 * Finds what `a.name` means for a value of an abstract.
	 *
	 * @param owner The value.
	 * @param name The field.
	 * @param at Where the value is kept, for a field that puts another one there.
	 * @return The field.
	 */
	public function member(owner:Term, name:String, ?at:Place):Place {
		var rules:Null<Rules> = rulesOf(owner.kind);

		var field:Null<FieldDecl> = rules.member(name);
		if (field != null)
			return own(rules, owner, field, at);

		var gets:Null<Array<AbstractOperator>> = rules.operators.get('.');
		var sets:Null<Array<AbstractOperator>> = rules.operators.get('.=');
		var isNamed:Bool = gets != null || sets != null;
		if (passesOn(rules, owner.kind, name))
			return body.access.memberOf(body.convert.below(owner), name);
		if (body.calls.isBrought(owner.kind, name))
			return body.access.fixed(body.calls.brought(owner, name));
		if (isNamed)
			return resolved(rules, owner, name, gets, sets, at);
		if (rules.forwards(name) || isInside(rules))
			return body.access.memberOf(body.convert.below(owner), name);

		throw new Unsupported('${rules.path} has no field $name', body.at);
	}

	/** Reads and writes a field that the abstract declares itself. */
	function own(rules:Rules, owner:Term, field:FieldDecl, at:Null<Place>):Place {
		var name:String = field.name;
		if (!isInside(rules))
			body.access.reach(rules.shape, name);

		switch (field.kind) {
			case KFunction(fn):
				if (rules.isChanging(name))
					throw new Unsupported('$name as a value, which may change what it is of', body.at);

				var known:Map<String, Kind> = boundOf(owner.kind);
				var takes:Array<Parameter> = body.world.parameters(fn.args, rules.shape.scope, known);
				takes[0] = {name: takes[0].name, kind: Types.plain(Types.solid(owner.kind)), opt: false};
				var kind:Kind = KCallable(takes, Types.substitute(body.world.gives(rules.shape, field), known));
				return body.access.fixed(body.literals.bindFirst(body.make(EField(holderOf(rules), name, false), kind), body.convert.open(owner)));

			case KVar(v):
				var kind:Kind = Types.substitute(body.world.held(rules.shape, field), boundOf(owner.kind));
				return new Place(body, at == null ? [owner] : [], kind, function(parts:Array<Term>):Term {
					if (v.get != 'get' || !rules.shape.statics.exists('get_$name'))
						throw new Unsupported('$name cannot be read here', body.at);
					return apply(rules, rules.shape.statics.get('get_$name'), [at == null ? parts[0] : now(at, owner.kind)], at);
				}, function(parts:Array<Term>, given:Term):Term {
					if (v.set != 'set' || !rules.shape.statics.exists('set_$name'))
						throw new Unsupported('$name cannot be written here', body.at);
					return apply(rules, rules.shape.statics.get('set_$name'), [at == null ? parts[0] : now(at, owner.kind), given], at);
				});
		}
	}

	/** @return What a place holds, as the value of an abstract. */
	static function now(at:Place, kind:Kind):Term {
		var held:Term = at.read();
		return held.as(kind, held.isSure);
	}

	/** Reads and writes a field by the functions that are asked for every name. */
	function resolved(rules:Rules, owner:Term, name:String, gets:Null<Array<AbstractOperator>>, sets:Null<Array<AbstractOperator>>,
			at:Null<Place>):Place {
		var reader:Null<FieldDecl> = gets == null ? null : rules.shape.statics.get(gets[0].name);
		var kind:Kind = reader == null ? KUnknown : Types.substitute(body.world.gives(rules.shape, reader), boundOf(owner.kind));
		var made:Place = new Place(body, at == null ? [owner] : [], kind, function(parts:Array<Term>):Term {
			if (reader == null)
				throw new Unsupported('$name cannot be read here', body.at);
			return apply(rules, reader, [at == null ? parts[0] : now(at, owner.kind), body.text(name)], at);
		}, function(parts:Array<Term>, given:Term):Term {
			if (sets == null)
				throw new Unsupported('$name cannot be written here', body.at);
			return written(apply(rules, rules.shape.statics.get(sets[0].name), [at == null ? parts[0] : now(at, owner.kind), body.text(name), given], at),
				given);
		});
		made.takes = sets == null ? null : wishOf(rules, sets, 2);
		return made;
	}

	/** @return What an assignment gives when a function does it: what that gives, or the value when that is nothing. */
	function written(made:Term, given:Term):Term {
		if (made.kind != KVoid)
			return made;
		body.drop(made);
		return given;
	}

	/** @return What the last parameter of the functions declared for an operator takes, when all of them take the same. */
	function wishOf(rules:Rules, list:Array<AbstractOperator>, at:Int):Kind {
		var wish:Null<Kind> = null;
		for (o in list) {
			var t:Null<CType> = o.takes[o.isStatic ? at : at - 1];
			var kind:Kind = Types.kindOf(t, rules.shape.scope);
			if (wish != null && !Types.same(wish, kind))
				return KUnknown;
			wish = kind;
		}
		return wish == null || Types.isFree(wish) ? KUnknown : wish;
	}

	/**
	 * Finds what `a[index]` means for a value of an abstract.
	 *
	 * @param owner The value.
	 * @param index The index.
	 * @param at Where the value is kept, for an assignment that puts another one there.
	 * @return The element, or null when it is one of what lies underneath.
	 */
	public function element(owner:Term, index:Term, ?at:Place):Null<Place> {
		var rules:Null<Rules> = rulesOf(owner.kind);

		var gets:Null<Array<AbstractOperator>> = rules.operators.get('[]');
		var sets:Null<Array<AbstractOperator>> = rules.operators.get('[]=');
		if (gets == null && sets == null || gets != null && gets[0].isBuiltin)
			return null;

		var reader:Null<FieldDecl> = gets == null ? null : byIndex(rules, gets, [owner, index]);
		var kind:Kind = reader == null ? KUnknown : Types.substitute(body.world.gives(rules.shape, reader), boundOf(owner.kind));

		inline function of(parts:Array<Term>):Array<Term>
			return at == null ? [parts[0], parts[1]] : [now(at, owner.kind), parts[0]];

		var made:Null<Place> = null;
		made = new Place(body, at == null ? [owner, index] : [index], kind, function(parts:Array<Term>):Term {
			if (reader == null)
				throw new Unsupported('an element of ${rules.path} cannot be read with this index', body.at);
			return apply(rules, reader, of(parts));
		}, function(parts:Array<Term>, given:Term):Term {
			if (sets == null)
				throw new Unsupported('an element of ${rules.path} cannot be written', body.at);

			var held:Term = body.hold(given);
			var terms:Array<Term> = of(parts).concat([held]);
			return written(apply(rules, byIndex(rules, sets, terms), terms, at, made.isOpen), held);
		});
		made.isIndexed = true;
		made.takes = sets == null ? null : wishOf(rules, [for (o in sets) if (o.takes.length > 1 && takesOperand(rules, index, o.takes[o.isStatic ? 1 : 0]) != No) o], 2);
		return made;
	}

	/** @return The first function declared for elements that takes what there is. */
	function byIndex(rules:Rules, list:Array<AbstractOperator>, terms:Array<Term>):Null<FieldDecl> {
		var ways:Array<Choice> = chosen(rules, list, terms);
		if (ways.length == 0 && terms.length > 2)
			throw new Unsupported('an element of ${rules.path} cannot be given this', body.at);
		if (ways.length > 1)
			throw new Unsupported('an index that ${ways[0].by.name} and ${ways[1].by.name} may serve', body.at);
		return ways.length == 0 ? null : rules.shape.statics.get(ways[0].by.name);
	}


	/** @return The text of a value where it is joined with another one. */
	public function asText(term:Term):Term {
		var made:Null<Term> = asString(term);
		if (made != null)
			return made;

		var by:Conversion = conversion(Types.solid(term.kind), KText);
		if (by.by == null)
			return body.convert.asText(body.convert.open(term));
		return body.convert.asText(apply(by.rules, by.by, [term]));
	}

	/** @return The text the function of a value gives that is asked for one, as `Std.string` does, or null when there is none. */
	public function asString(term:Term):Null<Term> {
		var rules:Null<Rules> = rulesOf(term.kind);

		var by:Null<FieldDecl> = rules.member('toString');
		return by == null ? null : present(term, body.text('null'), held -> body.convert.asText(apply(rules, by, [held])));
	}

	/** @return `abstract`. */
	public function self():Term {
		var held:Null<Local> = body.local('this');
		if (held == null)
			throw new Unsupported('abstract outside of the functions of a value', body.at);

		var term:Term = body.access.local(held).read();
		return term.as(kindWithin(body.world.rulesOf(body.shape.of)), term.isSure);
	}

	/**
	 * Calls a method on a value of an abstract.
	 *
	 * @param owner The value.
	 * @param name The method.
	 * @param args Its arguments.
	 * @param from What `owner` was read from.
	 * @return What it gives.
	 */
	public function call(owner:Term, name:String, args:Array<Expr>, from:Expr):Term {
		var rules:Null<Rules> = rulesOf(owner.kind);

		var field:Null<FieldDecl> = rules.member(name);
		if (field != null)
			return field.kind.match(KFunction(_)) ? ask(rules, owner, field, args, null) : body.calls.ofValue(member(owner, name).read(), args);
		if (passesOn(rules, owner.kind, name))
			return onUnderlying(owner, name, args);

		var brought:Null<Term> = body.calls.extension(owner, name, args);
		if (brought != null)
			return brought;
		if (rules.operators.exists('.'))
			return body.calls.ofValue(member(owner, name).read(), args);
		if (rules.forwards(name) || isInside(rules))
			return onUnderlying(owner, name, args);

		throw new Unsupported('${rules.path} has no field $name', body.at);
	}

	/** @return Whether a name is one that is forwarded and that what lies underneath has itself. */
	function passesOn(rules:Rules, kind:Kind, name:String):Bool {
		return rules.forwards(name) && declares(Types.underneath(rules.type, switch (Types.solid(kind)) {
			case KAbstract(_, params): params;
			case _: [];
		}), name);
	}

	/** @return Whether a kind has a member of its own, or may have it as nothing is known about it. */
	function declares(kind:Kind, name:String):Bool {
		return switch (Types.solid(kind)) {
			case KAbstract(type, _): body.world.rulesOf(type).member(name) != null || passesOn(body.world.rulesOf(type), kind, name);
			case KClass(type, _):
				var shape:Shape = body.world.shapeOf(type);
				shape.holderOf(name) != null || shape.host != null && Calls.hasHosted(shape.host, name);
			case KInterface(type, _): type.required(name) != null;
			case KStructure(shape): shape.kindOf(name) != null;
			case KHost(path, _): Known.fieldOf(kind, name) != null || Type.resolveEnum(path) != null || Type.resolveClass(path) == null || Calls.hasHosted(Type.resolveClass(path), name);
			case KArray(_, _) | KMap(_, _) | KText: Known.fieldOf(kind, name) != null;
			case KInt | KFloat | KBool | KCallable(_, _): false;
			case _: true;
		}
	}

	function onUnderlying(owner:Term, name:String, args:Array<Expr>):Term {
		return body.calls.ofMethod(body.convert.below(owner), name, args, body.nothing().e);
	}

	/** Finds what a bare name means inside the abstract that declares it. */
	public function ofSelf(holder:Shape, field:FieldDecl):Place {
		var held:Null<Local> = body.local('this');
		if (held == null || holder != body.shape)
			throw new Unsupported('${field.name} without a value to ask it of', body.at);
		return own(body.world.rulesOf(holder.of), self(), field, body.access.local(held));
	}

	/** Calls a method by its bare name inside the abstract that declares it. */
	public function ofOwn(holder:Shape, field:FieldDecl, args:Array<Expr>):Term {
		var held:Null<Local> = body.local('this');
		if (held == null || holder != body.shape)
			throw new Unsupported('${field.name} without a value to ask it of', body.at);
		if (field.kind.match(KVar(_)))
			return body.calls.ofValue(ofSelf(holder, field).read(), args);
		return ask(body.world.rulesOf(holder.of), self(), field, args, body.access.local(held));
	}

	/** @return What makes values of an abstract, as a function, or null when what lies underneath is made instead. */
	public function maker(of:ScriptedAbstract):Null<Term> {
		var rules:Rules = body.world.rulesOf(of);
		var field:Null<FieldDecl> = rules.shape.statics.get(ScriptedAbstract.CTOR);
		if (field == null)
			return of.forwardsNew ? null : throw new Unsupported('${rules.path} has no constructor', body.at);
		if (!isInside(rules))
			body.access.reach(rules.shape, field.name);

		var params:Array<Parameter> = body.world.parameters(functionOf(field).args, rules.shape.scope).slice(1);
		return body.make(EField(holderOf(rules), field.name, false), KCallable(params, KAbstract(of, [for (_ in rules.params) KUnknown])));
	}

	/**
	 * Makes a value of an abstract with `new`.
	 *
	 * @param of The abstract.
	 * @param args The arguments.
	 * @param want What is wanted in this place, or null.
	 * @return The value.
	 */
	public function construct(of:ScriptedAbstract, args:Array<Expr>, want:Null<Kind>):Term {
		var rules:Rules = body.world.rulesOf(of);
		var kind:Kind = KAbstract(of, [for (_ in rules.params) KUnknown]);
		var isWanted:Bool = want != null && Types.isSameAbstract(want, kind);
		var field:Null<FieldDecl> = rules.shape.statics.get(ScriptedAbstract.CTOR);

		if (field != null) {
			if (!isInside(rules))
				body.access.reach(rules.shape, field.name);

			var params:Array<Parameter> = body.world.parameters(functionOf(field).args, rules.shape.scope).slice(1);
			var given:Given = body.calls.arrange(params, args, [], false, null, isWanted ? boundOf(want) : null);
			#if target.static
			if (args.length == 1 && rules.path == 'haxe.ds.Vector') {
				var held:Kind = Types.known(given.bound.get(rules.params[0]) ?? KUnknown);
				given.args[1] = (Types.plain(held) == KUnknown && !Types.isLong(held, true) ? body.access.blankOf(args[0]) : body.convert.unset(held, true)).e;
			}
			#end
			kind = KAbstract(of, [for (param in rules.params) given.bound.get(param) ?? KUnknown]);
			return finish(rules, field, given).as(kind, !Types.isFree(kind) && !Types.isOpen(Types.plain(kind)));
		}

		var maker:Null<String> = of.makerFor(isWanted ? givenIn(want) : null);
		if (maker != null) {
			var by:FieldDecl = rules.shape.statics.get(maker);
			var params:Array<Parameter> = body.world.parameters(functionOf(by).args, rules.shape.scope).slice(1);
			var given:Given = body.calls.arrange(params, args, []);
			given.args.unshift(body.nothing().e);
			return asItIs(finish(rules, by, given), isWanted ? Types.solid(want) : kind);
		}
		if (isWanted)
			kind = Types.solid(want);
		if (!of.forwardsNew)
			return args.length == 1 ? asItIs(body.value(args[0], Types.plain(kind)), kind) : throw new Unsupported('${rules.path} has no constructor', body.at);

		if (isWanted)
			return asItIs(construction(Types.underneath(of, switch (kind) {
				case KAbstract(_, params): params;
				case _: [];
			}), args), kind);

		return switch (of.underlying) {
			case CTPath(path, _): asItIs(body.calls.constructOf(of.impl.interp.typeNamed(path.join('.')), path.join('.'), args, Types.plain(kind)), kind);
			case _: throw new Unsupported('${rules.path} has no constructor', body.at);
		}
	}

	/** @return What a kind gives for the type parameters of the abstract it is of, or null when that is not known. */
	static function givenIn(kind:Kind):Null<Array<CType>> {
		return switch (Types.solid(kind)) {
			case KAbstract(_, params) if (!Lambda.exists(params, one -> Types.isUnknown(one) || Types.isFree(one))): [for (one in params) Types.told(one)];
			case _: null;
		}
	}

	/** Makes a value of a kind with `new`, for an abstract that hands that on to what it is declared over. */
	function construction(kind:Kind, args:Array<Expr>):Term {
		return switch (Types.solid(kind)) {
			case KAbstract(type, _): construct(type, args, kind);
			case KClass(type, _): body.calls.constructOf(type, type.path, args, kind);
			case KText: body.calls.construct('String', args, kind);
			case KArray(_, _): body.calls.construct('Array', args, kind);
			case KMap(_, _): body.calls.construct('Map', args, kind);
			case KHost(path, _): body.calls.constructOf(TypeTools.resolve(path, body.shape.scope.environment), path, args, kind);
			case _: throw new Unsupported('new ${Types.describe(kind)}', body.at);
		}
	}

	/**
	 * Calls a value of an abstract.
	 *
	 * @param callee The value.
	 * @param args The arguments.
	 * @return What it gives, or null when what lies underneath is called.
	 */
	public function invoke(callee:Term, args:Array<Expr>):Null<Term> {
		var rules:Null<Rules> = rulesOf(callee.kind);

		var list:Null<Array<AbstractOperator>> = rules.operators.get('()');
		if (list == null)
			return null;

		for (o in list)
			if (!o.isBuiltin && o.takes.length == args.length)
				return ask(rules, callee, rules.shape.statics.get(o.name), args, null);
		throw new Unsupported('a call of ${rules.path} with ${args.length} arguments', body.at);
	}

	/**
	 * @param want What is wanted in a place.
	 * @return The kind of the list or the map that is wanted there. What only has to be walked counts as a list of what it
	 *         gives where an abstract takes it.
	 */
	public function wishedList(want:Null<Kind>):Null<Kind> {
		var found:Null<Kind> = wish(want, kind -> kind.match(KArray(_, _) | KMap(_, _)) || isWalkable(kind));
		return found != null && isWalkable(found) && Types.isAbstract(want) ? KArray(Types.elementOf(found), false) : found;
	}

	/** @return Whether a structure says how it is walked. */
	static function isWalkable(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KStructure(shape): shape.kindOf('iterator') != null;
			case _: false;
		}
	}

	/**
	 * @param want What is wanted in a place.
	 * @param isMeant Whether something written there can be of a kind.
	 * @return The kind that is wanted when an abstract is, which takes a value of `isMeant`, or `want`.
	 */
	public function wish(want:Null<Kind>, isMeant:Kind->Bool):Null<Kind> {
		var rules:Null<Rules> = want == null ? null : rulesOf(want);
		if (rules == null)
			return want;

		var bound:Map<String, Kind> = boundOf(want);
		var found:Array<Kind> = [for (t in rules.from) Types.solid(Types.kindOf(t, rules.shape.scope, bound))];
		for (maker in rules.makers) {
			var ret:Null<CType> = functionOf(maker).ret;
			var told:Map<String, Kind> = [];
			if (ret != null)
				Types.infer(Types.kindOf(ret, rules.shape.scope), Types.solid(want), told);
			found.push(Types.substitute(takenBy(rules, maker), ret == null ? bound : told));
		}
		found = found.filter(isMeant);
		return found.length == 1 && !Types.isFree(found[0]) ? found[0] : (found.length == 0 ? want : null);
	}


	/**
	 * Finds what a loop walks when it is given a value of an abstract.
	 *
	 * @param term The value.
	 * @param isPairs Whether keys and values are asked for.
	 * @return What it walks.
	 */
	public function walked(term:Term, isPairs:Bool):Walk {
		var rules:Null<Rules> = rulesOf(term.kind);

		var name:String = isPairs ? 'keyValueIterator' : 'iterator';
		if (!isPairs && rules.member('hasNext') != null && rules.member('next') != null)
			return stepping(rules, term);

		var field:Null<FieldDecl> = rules.member(name);
		if (field != null) {
			var made:Term = ask(rules, term, field, [], null);
			return Types.isAbstract(made.kind) ? walked(made, isPairs) : {it: made};
		}

		if (!passesOn(rules, term.kind, name)) {
			var brought:Null<Term> = body.calls.extension(term, name, []);
			if (brought != null)
				return {it: brought};
		}

		var gets:Null<Array<AbstractOperator>> = isPairs || rules.forwards(name) ? null : rules.operators.get('[]');
		if (gets == null || rules.member('length') == null && !rules.forwards('length')) {
			var under:Term = body.convert.below(term);
			return Types.isAbstract(under.kind) ? walked(under, isPairs) : {it: under};
		}

		var held:Term = body.hold(term);
		return {it: held, count: () -> body.convert.to(member(held, 'length').read(), KInt), item: at -> element(held, at).read()};
	}

	/** Walks a value that is asked whether there is more and for the next one, which may change it. */
	function stepping(rules:Rules, term:Term):Walk {
		var id:String = body.frame.temporary();
		var isShared:Bool = rules.isChanging('hasNext') || rules.isChanging('next');
		var opened:Term = body.convert.open(term);
		body.put(EVar(id, null, isShared ? body.mk(EArrayDecl([opened.e])) : opened.e));

		var held:Local = {id: id, kind: term.kind, isSure: term.isSure, from: rules, isWritten: true, isSteady: true, isCell: isShared};
		var of:Kind = Types.substitute(body.world.gives(rules.shape, rules.member('next')), boundOf(term.kind));

		function step(name:String):Expr {
			var made:Null<Term> = null;
			var out:Array<Expr> = body.aside(function():Void {
				var at:Place = body.access.local(held);
				made = body.convert.open(apply(rules, rules.member(name), [at.read()], at));
			});
			return body.mk(EFunction([], body.mk(EBlock(out.concat([body.mk(EReturn(made.e))]))), null, null));
		}

		return {
			it: body.make(ECall(body.mk(EField(body.mk(EIdent('@hxscript.runtime.Compiled')), 'steps', false)), [step('hasNext'), step('next')]),
				KHost('hxscript.runtime.Walker', [])),
			of: Types.kept(of)
		};
	}
}
#end
