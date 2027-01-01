package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Body.Way;
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeTools;

/** Works out operators: with one instruction where both sides are known in any case, else by asking the values. */
class Operators {
	/** What compares two values, by operator. */
	static final ORDERS:Map<String, String> = ['<' => 'less', '>' => 'more', '<=' => 'atMost', '>=' => 'atLeast'];

	/** What calculates with two values, by operator. */
	static final NUMBERS:Map<String, String> = ['-' => 'sub', '*' => 'mul', '%' => 'mod'];

	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/**
	 * Reads an operator between two expressions.
	 *
	 * @param op The operator.
	 * @param a What stands before it.
	 * @param b What stands behind it.
	 * @param want What is wanted in this place, if that is known.
	 * @return What comes out.
	 */
	public function binary(op:String, a:Expr, b:Expr, want:Null<Kind>):Term {
		var from:Position = body.at;

		switch (op) {
			case '=':
				return body.access.assign(a, b);
			case '&&' | '||':
				return both(op == '&&', a, b);
			case '??':
				return otherwise(a, b, want);
			case 'is':
				return isA(a, b);
			case '=>':
				throw new Unsupported('=> outside of a map', from);
			case _ if (Frame.isAssignment(op)):
				return body.access.change(op.substr(0, op.length - 1), a, b);
			case _:
		}

		var meant:Null<Kind> = body.abstracts.promoted(op, want);
		var terms:Array<Term> = [body.value(a, meant)];
		var mark:Int = body.out.length;
		terms.push(body.value(b, op == '==' || op == '!=' || ORDERS.exists(op) && Types.isAbstract(terms[0].kind) ? terms[0].kind : ORDERS.exists(op) ? null : meant));
		if ((op == '==' || op == '!=') && ExprTools.isChoice(b))
			terms[1] = ledInto(terms[1], terms[0].kind);
		body.keep(terms, 1, mark);
		body.at = from;
		return between(op, terms, a, b);
	}

	/**
	 * Works out an operator between two values that were read from the script, see `apply`.
	 *
	 * @param op An operator that only works on values.
	 * @param terms The values.
	 * @param a What the first was written as.
	 * @param b What the second was written as.
	 * @return What comes out.
	 */
	public function between(op:String, terms:Array<Term>, a:Expr, b:Expr):Term {
		if (op != '+' && !NUMBERS.exists(op) || Types.isAbstract(terms[0].kind) || Types.isAbstract(terms[1].kind))
			return apply(op, terms[0], terms[1]);

		var numbers:Array<Term> = [counted(terms[0], a), counted(terms[1], b)];
		if (op != '%' && isHashed(numbers, a))
			return body.helper('${op == '+' ? 'add' : NUMBERS.get(op)}Bits', [for (term in numbers) body.convert.open(term)], KFloat);
		return apply(op, numbers[0], numbers[1], isPast(numbers, a));
	}

	/**
	 * @param terms What is calculated with.
	 * @param e What the first of that was written as.
	 * @return Whether one of them has a fraction to Haxe, and only the bits of what comes out are wanted.
	 */
	function isHashed(terms:Array<Term>, e:Expr):Bool {
		return Lambda.exists(terms, isFloat) && !Lambda.exists(terms, term -> Types.solid(term.kind) == KText) && body.isHashed(e);
	}

	/**
	 * @param terms What is calculated with.
	 * @param e What the first of that was written as.
	 * @return Whether what comes out goes past what an `Int` holds, though neither is known to have a fraction.
	 */
	public function isPast(terms:Array<Term>, e:Expr):Bool {
		var isLoose:Bool = false;
		for (term in terms)
			switch (Types.solid(term.kind)) {
				case KFloat | KText | KAbstract(_, _): return false;
				case KInt: isLoose = isLoose || !term.isSure;
				case _: isLoose = true;
			}
		return isLoose && body.goesPast(e);
	}

	/**
	 * @param term A value that is calculated with.
	 * @param e What it was written as.
	 * @return It as a number with a fraction, where only the rest of the script tells that it is one: a whole number may have
	 *         been put there, see `Origin`. Any other stays what it is.
	 */
	public function counted(term:Term, e:Expr):Term {
		var isLeftOpen:Bool = switch (Types.solid(term.kind)) {
			case KUnknown | KOpen(_): true;
			case KInt: !term.isSure;
			case _: false;
		}
		var told:Null<Kind> = isLeftOpen ? body.told(e, true) : null;
		return told != null && Types.solid(told) == KFloat ? term.as(told, false) : term;
	}

	/**
	 * @param term A choice that is compared with a value of an abstract.
	 * @param kind What that is.
	 * @return It as a value of the same abstract, where only another one leads there that this is made from. Haxe goes that way
	 *         with everything but numbers and truth values.
	 */
	function ledInto(term:Term, kind:Kind):Term {
		var from:Kind = Types.solid(term.kind);
		return !Types.isAbstract(kind) || Types.isAbstract(from) || Types.isBasic(from) || from.match(KNothing | KNever | KUnknown | KAny | KSealed)
			|| body.abstracts.fits(from, kind) != Yes ? term : body.convert.to(term, kind);
	}

	/**
	 * @param op An operator that only works on values.
	 * @param a What stands before it.
	 * @param b What stands behind it.
	 * @param isPast Whether what comes out goes past what an `Int` holds, see `isPast`.
	 * @return What comes out.
	 */
	public function apply(op:String, a:Term, b:Term, isPast:Bool = false):Term {
		a = operand(a);
		b = operand(b);
		if (a.kind == KNever || b.kind == KNever)
			return body.make(EIdent('null'), KNever);

		if (Types.isAbstract(a.kind) || Types.isAbstract(b.kind)) {
			var made:Null<Term> = body.abstracts.operate(op, [a, b]);
			if (made != null)
				return made;
		}

		return plainly(op, a, b, isPast);
	}

	/** @return A value that is calculated with, as a number or a text when its type parameter is constrained to such. */
	static function operand(term:Term):Term {
		return switch (Types.solid(Types.constraintOf(term.kind) ?? KUnknown)) {
			case KInt | KFloat | KBool | KText: term.bounded();
			case _: term;
		}
	}

	/** Works out an operator on values none of which is an abstract's, or whose abstract does not say anything about it. */
	public function plainly(op:String, a:Term, b:Term, isPast:Bool = false):Term {
		return switch (op) {
			case '+' if (isPast): body.helper('addPast', [body.convert.open(a), body.convert.open(b)], Types.isAnything(a.kind) || Types.isAnything(b.kind) ? KAny : KUnknown, false);
			case '-' | '*' | '%' if (isPast): body.helper('${NUMBERS.get(op)}Past', [body.convert.open(a), body.convert.open(b)], KUnknown, false);
			case '+': sum(a, b);
			case '-' | '*' | '%': number(op, a, b);
			case '/': body.make(EBinop('/', broken(a).e, broken(b).e), KFloat);
			case '&' | '|' | '^' | '<<' | '>>' | '>>>': body.make(EBinop(op, bits(a).e, bits(b).e), KInt);
			case '==': equal(a, b);
			case '!=': not(equal(a, b));
			case '<' | '>' | '<=' | '>=': order(op, a, b);
			case '...': body.make(ENew('@IntIterator', [body.convert.to(a, KInt, true).e, body.convert.to(b, KInt, true).e]), KHost('IntIterator', []));
			case _: throw new Unsupported('the operator $op', body.at);
		}
	}

	/** @return Whether a kind is a number's, or null beside one. */
	public static function isNumber(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KInt | KFloat: true;
			case _: false;
		}
	}

	static inline function isFloat(term:Term):Bool {
		return Types.solid(term.kind) == KFloat;
	}

	static inline function isText(term:Term):Bool {
		return term.isSure && Types.solid(term.kind) == KText;
	}

	static inline function isFirmNumber(term:Term):Bool {
		return term.isSure && (term.kind == KInt || term.kind == KFloat);
	}

	/** Adds two numbers, or puts two texts together. */
	function sum(a:Term, b:Term):Term {
		if (isText(a) || isText(b))
			return body.make(EBinop('+', body.convert.asText(a).e, body.convert.asText(b).e), KText);

		var x:Term = body.convert.firm(a);
		var y:Term = body.convert.firm(b);
		if (isFirmNumber(x) && isFirmNumber(y))
			return native('+', x, y);

		var isJoined:Bool = Types.solid(a.kind) == KText || Types.solid(b.kind) == KText;
		var gives:Kind = isJoined ? KText : Types.isAnything(a.kind) || Types.isAnything(b.kind) ? KAny : numberOf(a, b);
		a = body.convert.open(a);
		b = body.convert.open(b);
		if (isJoined)
			return body.helper('addText', [a, b], gives, false);
		return body.helper(isFloat(a) || isFloat(b) ? 'addBroken' : 'add', [a, b], gives, false);
	}

	/** What comes out of calculating with two numbers that are not known in any case. */
	static function numberOf(a:Term, b:Term):Kind {
		if (!isNumber(a.kind) || !isNumber(b.kind))
			return KUnknown;
		return isFloat(a) || isFloat(b) ? KFloat : KInt;
	}

	/** Calculates with two numbers of known kinds. */
	function native(op:String, a:Term, b:Term):Term {
		return a.kind == KInt && b.kind == KInt ? body.make(EBinop(op, a.e, b.e), KInt) : body.make(EBinop(op, broken(a).e, broken(b).e), KFloat);
	}

	/** Subtracts, multiplies or divides for the remainder. */
	function number(op:String, a:Term, b:Term):Term {
		var x:Term = body.convert.firm(a);
		var y:Term = body.convert.firm(b);
		if (isFirmNumber(x) && isFirmNumber(y))
			return native(op, x, y);
		if (isFloat(a) || isFloat(b))
			return body.make(EBinop(op, broken(x).e, broken(y).e), KFloat);

		a = body.convert.open(a);
		b = body.convert.open(b);
		return body.helper(NUMBERS.get(op), [a, b], numberOf(a, b), false);
	}

	/** @return A number as one with a fraction. */
	function broken(term:Term):Term {
		var firmed:Term = body.convert.firm(body.convert.open(term));
		return isFirmNumber(firmed) ? body.convert.to(firmed, KFloat) : body.helper('broken', [firmed], KFloat);
	}

	/** @return A number as a whole one, whatever stands behind its point. */
	function bits(term:Term):Term {
		var firmed:Term = body.convert.firm(body.convert.open(term));
		return firmed.isSure && firmed.kind == KInt ? firmed : body.helper('whole', [firmed], KInt);
	}

	/** Tells whether one value comes before another. Beside null nothing does, except on HashLink, where that stands for 0. */
	function order(op:String, a:Term, b:Term):Term {
		a = body.convert.open(a);
		b = body.convert.open(b);
		#if !hl
		var held:Null<Term> = behindGuards(op, a, b);
		if (held != null)
			return held;
		#end

		var x:Term = mayBeNothing(a) ? a : body.convert.firm(a);
		var y:Term = mayBeNothing(b) ? b : body.convert.firm(b);
		if (isFirmNumber(x) && isFirmNumber(y))
			return ordered(op, x, y);
		if (isText(x) && isText(y))
			return body.make(EBinop(op, x.e, y.e), KBool);

		return body.helper(ORDERS.get(op), [x, y], KBool);
	}

	/** Compares two numbers of known kinds. */
	function ordered(op:String, a:Term, b:Term):Term {
		var isWhole:Bool = a.kind == KInt && b.kind == KInt;
		return body.make(EBinop(op, isWhole ? a.e : broken(a).e, isWhole ? b.e : broken(b).e), KBool);
	}

	/** @return Whether a value can be null and that counts, which it does not on HashLink. */
	static function mayBeNothing(term:Term):Bool {
		return #if hl false #else term.kind.match(KNull(_)) || term.e.e.match(ETernary(_, {e: EIdent('null')}, _)) #end;
	}

	/**
	 * Compares numbers one or both of which are read of something that may be null, while nothing else may be: nothing
	 * comes before or behind them then.
	 *
	 * @param op The operator.
	 * @param a What stands before it.
	 * @param b What stands behind it.
	 * @return What comes out, or null when they are others.
	 */
	function behindGuards(op:String, a:Term, b:Term):Null<Term> {
		var none:Expr = body.truth(false).e;
		return switch ([a.e.e, b.e.e]) {
			case [ETernary(test, {e: EIdent('null')}, inner), ETernary(other, {e: EIdent('null')}, with)]:
				var x:Null<Term> = numberIn(inner), y:Null<Term> = numberIn(with);
				if (x == null || y == null)
					null;
				else {
					var both:Expr = body.make(ETernary(other, none, ordered(op, x, y).e), KBool).e;
					body.make(ETernary(test, op.length == 2 ? other : none, both), KBool);
				}
			case [ETernary(test, {e: EIdent('null')}, inner), _] if (isFirmNumber(b) && isIdle(b.e)):
				var x:Null<Term> = numberIn(inner);
				x == null ? null : body.make(ETernary(test, none, ordered(op, x, b).e), KBool);
			case [_, ETernary(test, {e: EIdent('null')}, inner)] if (isFirmNumber(a) && isIdle(a.e)):
				var y:Null<Term> = numberIn(inner);
				y == null ? null : body.make(ETernary(test, none, ordered(op, a, y).e), KBool);
			case _: null;
		}
	}

	/** @return Whether nothing happens when a number is read, so that it may as well be left out. */
	static function isIdle(e:Expr):Bool {
		return switch (e.e) {
			case EConst(_) | EIdent(_) | EField({e: EIdent('this')}, _, _): true;
			case _: false;
		}
	}

	/** @return What is read behind a test for null, where that is a number in any case, or null. */
	static function numberIn(inner:Expr):Null<Term> {
		return switch (inner.t) {
			case CTPath(['Int'], _): new Term(inner.e, inner.pos, KInt);
			case CTPath(['Float'], _): new Term(inner.e, inner.pos, KFloat);
			case _: null;
		}
	}

	/**
	 * @param a A value.
	 * @param b Another one.
	 * @return Whether both are the same.
	 */
	public function equal(a:Term, b:Term):Term {
		if (a.kind == KNothing || b.kind == KNothing) {
			var other:Term = a.kind == KNothing ? b : a;
			if (!other.isSure || !Types.isBasic(other.kind))
				return body.make(body.convert.isNull(body.convert.open(other)).e, KBool);
			body.drop(other);
			return body.truth(false);
		}

		a = body.convert.open(a);
		b = body.convert.open(b);
		if (isFirmNumber(a) && isFirmNumber(b)) {
			var isWhole:Bool = a.kind == KInt && b.kind == KInt;
			return body.make(EBinop('==', isWhole ? a.e : broken(a).e, isWhole ? b.e : broken(b).e), KBool);
		}
		if (isText(a) && isText(b) || a.isSure && b.isSure && a.kind == KBool && b.kind == KBool)
			return body.make(EBinop('==', a.e, b.e), KBool);

		return body.helper('equals', [a, b], KBool);
	}

	/** @return The opposite of a condition. */
	public function not(term:Term):Term {
		return switch (term.e.e) {
			case EIdent('true'): body.truth(false);
			case EIdent('false'): body.truth(true);
			case EUnop('!', _, inner): new Term(inner.e, inner.pos, KBool);
			case _: body.make(EUnop('!', true, term.e), KBool);
		}
	}

	/** Reads `&&` or `||`, whose second side is only looked at when the first does not settle it. */
	function both(isAnd:Bool, a:Expr, b:Expr):Term {
		var from:Position = body.at;
		var left:Expr = body.condition(a);
		var right:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> right = body.condition(b));
		body.at = from;

		if (before.length == 0)
			return body.make(EBinop(isAnd ? '&&' : '||', left, right), KBool);

		var way:Way = {out: before, term: new Term(right.e, right.pos, KBool)};
		var settled:Way = {out: [], term: body.truth(!isAnd)};
		return isAnd ? body.joined(left, way, settled, null) : body.joined(left, settled, way, null);
	}

	/** Reads `??`. */
	function otherwise(a:Expr, b:Expr, want:Null<Kind>):Term {
		var from:Position = body.at;
		var first:Term = body.branch(a, want == null ? null : Types.nullable(want));
		body.at = from;
		if (first.kind == KNever || first.isSure && Types.isBasic(first.kind))
			return first;

		if (want != null && Types.isAbstract(want) && !Types.isAbstract(first.kind) && first.kind != KNothing)
			want = null;
		var held:Term = body.hold(first);
		var second:Null<Term> = null;
		var out:Array<Expr> = body.aside(() -> second = body.branch(b, want ?? Types.solid(first.kind)));
		body.at = from;
		if (first.kind == KNothing)
			held = held.as(KNever, true);

		var known:Term = held.kind.match(KNull(_)) ? certain(held) : held;
		return body.joined(body.mk(EBinop('!=', held.e, body.mk(EIdent('null')))), {out: [], term: known}, {out: out, term: second}, want);
	}

	/** @return A value that is not null now, as what it is then. */
	function certain(term:Term):Term {
		var kind:Kind = Types.solid(term.kind);
		if (!term.isSure || !Types.isBasic(kind))
			return term.as(kind, term.isSure);
		return body.convert.to(term, kind);
	}

	/** Reads `value is Type`. */
	function isA(a:Expr, b:Expr):Term {
		var from:Position = body.at;
		var tested:Dynamic = switch (b.e) {
			case EIdent(name) if (TypeTools.isTypeIdentifier(name)): body.names.typeOf([name]);
			case _: null;
		}
		var terms:Array<Term> = body.several([() -> body.value(a), () -> tested == null ? body.value(b) : body.access.typeTerm(tested)]);
		body.at = from;

		switch (terms[1].kind) {
			case KType(type) if (type is ScriptedAbstract):
				throw new Unsupported('is with an abstract', from);
			case _:
		}

		return body.make(ECall(body.mk(EField(body.mk(EIdent('@Std')), 'isOfType', false)), [body.convert.open(terms[0]).e, terms[1].e]), KBool);
	}

	/**
	 * Reads an operator before or behind one expression.
	 *
	 * @param op The operator.
	 * @param isPrefix Whether it stands before it.
	 * @param e The expression.
	 * @param want What is wanted in this place, if that is known.
	 * @return What comes out.
	 */
	public function unary(op:String, isPrefix:Bool, e:Expr, want:Null<Kind>):Term {
		var from:Position = body.at;
		if (op == '++' || op == '--')
			return body.access.step(e, isPrefix, op == '++' ? 1 : -1);

		var given:Term = operand(body.value(e, op == '-' ? want : null));
		body.at = from;
		if (given.kind == KNever)
			return given;

		if (Types.isAbstract(given.kind)) {
			var made:Null<Term> = body.abstracts.operate('u' + op, [given]);
			if (made != null)
				return made;
		}

		if (op != '-')
			return alone(op, given);

		given = counted(given, e);
		if (isHashed([given], e))
			return body.helper('negateBits', [body.convert.open(given)], KFloat);
		return isPast([given], e) ? body.helper('negatePast', [body.convert.open(given)], KUnknown, false) : alone(op, given);
	}

	/** Works out an operator before one value, on what lies underneath one of an abstract. */
	public function alone(op:String, given:Term):Term {
		return switch (op) {
			case '!': not(body.convert.holds(given));
			case '-': negative(body.convert.open(given));
			case '~': body.make(EUnop('~', true, bits(given).e), KInt);
			case _: throw new Unsupported('the operator $op', body.at);
		}
	}

	/** @return A number the other way around, which is 0 and not -0 for one that may be null and is. */
	function negative(term:Term):Term {
		if (isFloat(term) && term.kind.match(KNull(_)))
			return body.helper('negateBroken', [term], KFloat);

		var firmed:Term = body.convert.firm(term);
		if (isFirmNumber(firmed))
			return switch (firmed.e.e) {
				case EConst(CInt(v)): body.whole(-v);
				case _: body.make(EUnop('-', true, firmed.e), firmed.kind);
			}
		if (isFloat(term))
			return body.make(EUnop('-', true, broken(term).e), KFloat);

		return body.helper('negate', [term], isNumber(term.kind) ? KInt : KUnknown, false);
	}
}
#end
