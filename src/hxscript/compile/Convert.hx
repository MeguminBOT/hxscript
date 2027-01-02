package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.compile.Types.Fit;
import hxscript.runtime.Numbers;
import hxscript.syntax.Expr;

/** Makes a value fit the place it goes to, and refuses what never could. */
class Convert {
	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/**
	 * @param kind What a variable holds.
	 * @param isSure Whether it holds that in any case.
	 * @return What it holds before anything is put into it.
	 */
	public function unset(kind:Kind, isSure:Bool):Term {
		return switch (kind) {
			case KInt if (isSure): body.whole(0);
			case KFloat if (isSure): body.make(EConst(CFloat(0.0)), KFloat);
			case KBool if (isSure): body.truth(false);
			case KAbstract(_, _) if (isSure && Types.isLong(kind, true)): body.helper('toLong', [body.nothing(), body.truth(false)], kind);
			case KAbstract(_, _) if (isSure): unset(Types.plain(kind), true).as(kind, true);
			case _: body.nothing().as(kind == KUnknown ? KNothing : kind, isSure);
		}
	}

	/**
	 * @param term A value that may be something else than is declared for it.
	 * @param kind A number or a truth value, or that and null.
	 * @return It, as that where it is a number, a truth value or null, and as it is where it is something else. Who takes it for
	 *         a number or a truth value converts what it was.
	 */
	public function given(term:Term, kind:Kind):Term {
		var made:Term = body.helper('given', [term, unset(kind, true), body.whole(switch (Types.solid(kind)) {
			case KInt: Numbers.INT;
			case KFloat: Numbers.FLOAT;
			case _: Numbers.NONE;
		})], kind, false);
		made.was = term;
		return made;
	}

	/**
	 * @param term A value.
	 * @return It without what only the script knows of it: of an abstract, what lies underneath.
	 */
	public function open(term:Term):Term {
		return switch (term.kind) {
			case KAbstract(_, _) | KNull(KAbstract(_, _)):
				term.as(Types.plain(term.kind), term.isSure);
			case _: term;
		}
	}

	/**
	 * @param term A value.
	 * @return Of an abstract, it as what that is declared over, which may be a value of an abstract again or hold some.
	 *         The same for any other.
	 */
	public function below(term:Term):Term {
		return switch (term.kind) {
			case KAbstract(type, params): term.as(Types.loosened(Types.underneath(type, params)), term.isSure);
			case KNull(KAbstract(type, params)): term.as(Types.nullable(Types.loosened(Types.underneath(type, params))), term.isSure);
			case _: term;
		}
	}

	/**
	 * Makes a value fit a place without a written type, where it only has to be stored the way the others are.
	 *
	 * @param term The value.
	 * @param kind What the place holds.
	 * @return The value in the form the place takes.
	 */
	public function towards(term:Term, kind:Kind):Term {
		Types.meet(term.kind, kind);
		if (Types.isAbstract(kind))
			return Types.isSameAbstract(term.kind, kind) || term.kind == KNothing ? term : to(term, kind);
		if (Types.solid(kind) == KFloat && term.isSure && term.kind == KInt)
			return to(term, KFloat);
		return open(term);
	}

	/**
	 * @param term A value for the method of a list or a map that is declared to hold one kind and may hold others.
	 * @param kind What the method is declared to take.
	 * @return The value the way it is kept. Null, which no number and no condition is, becomes 0 or false. One out of `Dynamic`
	 *         has to be what is declared.
	 */
	public function kept(term:Term, kind:Kind):Term {
		if (Types.isAnything(term.kind))
			return to(term, kind);

		var made:Term = towards(term, kind);
		if (!Types.isBasic(kind) || made.kind == KNothing || made.isSure && !made.kind.match(KNull(_)) && !Types.isOpen(made.kind))
			return made;
		return body.helper('filled', [made, unset(kind, true)], Types.solid(made.kind), false);
	}

	/**
	 * Makes a value fit a place that is only meant for one kind, such as an element of a list, a value of a map or a field of
	 * a structure. Nobody looks at what is put there, so a script may keep something else in it.
	 *
	 * @param term The value.
	 * @param kind What is declared for the place.
	 * @param isFixed Whether the platform can hold nothing else there.
	 * @return The value the way it is kept there. One that is surely something else is refused, as Haxe does it.
	 */
	public function stored(term:Term, kind:Kind, isFixed:Bool = false):Term {
		if (isFixed || term.kind.match(KNothing | KNever | KVoid) || Types.isOpen(kind) || Types.isAbstract(kind) || Types.isAbstract(term.kind)
			|| Types.isAnything(term.kind) || term.isSure && isSettled(term.kind, kind))
			return to(term, kind, isFixed);

		switch (Types.solid(kind)) {
			case KCallable(takes, _): learned(term.kind, takes);
			case _:
		}
		return kept(term, kind);
	}

	/** @return Whether it is certain that one kind is another, or that it is not. */
	static function isSettled(from:Kind, to:Kind):Bool {
		return switch (Types.fits(from, to)) {
			case Yes: true;
			case No: Types.fits(to, from) == No;
			case Maybe: false;
		}
	}

	/**
	 * @param term A value.
	 * @param kind What a function takes.
	 * @param param Where it takes that.
	 * @return The value in the form it is handed over.
	 */
	public inline function handed(term:Term, kind:Kind, param:Parameter):Term {
		return param.isKept == true ? stored(term, kind) : to(term, kind, param.isHosted == true);
	}

	/**
	 * @param term A value that may be null.
	 * @param kind A number or a truth value.
	 * @return It with 0 or false in the place of null. What is something else stays that.
	 */
	public function filled(term:Term, kind:Kind):Term {
		var from:Kind = Types.solid(term.kind);
		if (term.isSure && (Types.same(from, kind) || from == KInt && kind == KFloat) || from == KAny || from == KSealed)
			return to(term, kind);
		return body.helper('filled', [open(term), unset(kind, true)], from, false);
	}

	/**
	 * @param term A value for one of several places whose kind is told by what is put there.
	 * @param wanted What is declared for them, or null.
	 * @return It, of an abstract as what that is where `Dynamic` is declared.
	 */
	public function loosely(term:Term, wanted:Null<Kind>):Term {
		return wanted == KAny && Types.isAbstract(term.kind) ? to(term, KAny) : term;
	}

	/**
	 * Makes a value fit a written type.
	 *
	 * @param term The value.
	 * @param kind What the type says.
	 * @param isHosted Whether the host or the language itself takes it. A number or a truth value becomes the one that is
	 *        taken there, as it does on every platform for a script that runs interpreted. What a script declares takes its own kind.
	 * @return The value in the form the place takes, or the same when it fits already.
	 */
	public function to(term:Term, kind:Kind, isHosted:Bool = false):Term {
		if (term.kind == KNever)
			return term;
		if (term.kind == KVoid && kind != KVoid)
			throw new Unsupported('the result of something that has none', body.at);

		Types.meet(term.kind, kind);
		kind = Types.known(kind);
		switch (Types.solid(term.kind)) {
			case KParameter(_, by) if (by != null && Types.isAbstract(kind)): term = term.bounded();
			case _:
		}

		switch (kind) {
			case KUnknown | KOpen(_) | KParameter(_) | KNothing | KVoid | KNever | KCaught(_):
				return open(term);
			case KAny:
				return (Types.isAbstract(term.kind) ? body.abstracts.asDynamic(term) : term).as(KAny, false);
			case KSealed:
				return term.as(KSealed, false);
			case KNull(of):
				return orNull(term, of, isHosted);
			case KAbstract(_, _):
				return body.abstracts.into(term, kind);
			case _:
		}

		if (Types.isAbstract(term.kind))
			return to(body.abstracts.outOf(term, kind), kind, isHosted);
		if (term.kind == KNothing)
			return Types.isBasic(kind) ? unset(kind, true) : term.as(kind, true);

		var isMade:Bool = isHosted || Types.isAnything(term.kind);
		return switch (kind) {
			case KInt: basic(term, KInt, isMade ? 'toInt' : 'int', isMade);
			case KFloat: basic(term, KFloat, isMade ? 'toFloat' : 'float', isMade);
			case KBool: basic(term, KBool, isMade ? 'toBool' : 'bool', isMade);
			case KText if (Types.isAnything(term.kind)): body.helper('text', [term], KText);
			case KText: basic(term, KText, 'string');
			case KStructure(_) if (Types.isAnything(term.kind)): term.as(kind, false);
			case KArray(of, isFixed): list(term, of, isFixed);
			case KMap(key, _) if (Types.solid(term.kind).match(KMap(KNever | KOpen(_), _)) && !key.match(KNever | KOpen(_) | KUnknown | KAny | KSealed)):
				body.helper('settled', [term, body.literals.newMap(key)], kind, term.isSure);
			case KMap(_, _): isMap(term.kind) ? term.as(kind, term.isSure) : body.helper('mapped', [certain(term, kind)], kind);
			case KCallable(takes, _):
				learned(term.kind, takes);
				term.kind.match(KCallable(_, _)) && term.isSure ? term.as(kind, true) : body.helper('called', [certain(term, kind)], kind);
			case KStructure(shape): structure(term, kind, shape);
			case _: checked(term, kind);
		}
	}

	/** Notes which abstracts a function is called with, where it says nothing about them itself. */
	function learned(kind:Kind, takes:Array<Parameter>):Void {
		switch (Types.solid(kind)) {
			case KCallable(params, _):
				for (i => param in params)
					if (i < takes.length)
						body.calls.learned(param, takes[i].kind);
			case _:
		}
	}

	/** Makes a value fit where null may stand as well. */
	function orNull(term:Term, of:Kind, isHosted:Bool):Term {
		var wanted:Kind = Types.nullable(of);
		if (term.kind == KNothing)
			return term.as(wanted, true);
		if (!Types.isBasic(of) && !Types.isAbstract(of))
			return to(term, of, isHosted);
		if (term.isSure && (Types.same(Types.solid(term.kind), of) || of == KFloat && Types.solid(term.kind) == KInt && term.kind != KInt))
			return term.as(wanted, true);
		if (term.isSure && !Types.isOpen(term.kind) && !term.kind.match(KNull(_)) || body.abstracts.isMade(term.kind, of))
			return to(term, of, isHosted).as(wanted, true);

		var held:Term = body.hold(term);
		var made:Null<Term> = null;
		var out:Array<Expr> = body.aside(() -> made = to(held, of, isHosted));
		return body.joined(isNull(held), {out: [], term: body.nothing()}, {out: out, term: made}, null).as(wanted, true);
	}

	/** @return A test for null. */
	public inline function isNull(term:Term):Expr {
		return body.mk(EBinop('==', term.e, body.mk(EIdent('null'))));
	}

	/** Makes a value a number, a text or a condition, by a helper that takes numbers and truth values for each other where `isMade`. */
	function basic(term:Term, kind:Kind, by:String, isMade:Bool = false):Term {
		if (term.was != null && Types.isBasic(kind) && Types.same(Types.solid(term.kind), kind))
			return to(term.was.as(KAny, false), kind);

		var from:Kind = Types.solid(term.kind);
		if (term.isSure && Types.same(from, kind) && (kind == KText || !term.kind.match(KNull(_))))
			return term.as(kind, true);

		if (kind == KFloat && term.isSure && term.kind == KInt)
			return switch (term.e.e) {
				case EConst(CInt(v)): body.make(EConst(CFloat(v + 0.0)), KFloat);
				case _: body.make(ECheckType(term.e, CTPath(['Float'], null)), KFloat);
			}

		var guarded:Null<Term> = behindGuard(term, kind);
		if (guarded != null)
			return guarded;

		return body.helper(by, [kind == KInt && from == KFloat || isMade && Types.isBasic(from) ? open(term) : certain(term, kind)], kind);
	}

	/** What is read of something that may be null gives nothing then, where a number or a condition is wanted. */
	function behindGuard(term:Term, kind:Kind):Null<Term> {
		return switch (term.e.e) {
			case ETernary(test, {e: EIdent('null')}, inner) if (inner.t != null && inner.t.match(CTPath(['Int' | 'Float' | 'Bool'], _))):
				var held:Kind = Types.kindOf(inner.t, null);
				if (Types.fits(held, kind) != Yes)
					null;
				else
					body.make(ETernary(test, unset(kind, true).e, to(new Term(inner.e, inner.pos, held), kind).e), kind);
			case _: null;
		}
	}

	/**
	 * @param term A value.
	 * @return The same number, text or condition in a form that is of its kind in any case, where that takes nothing to find out.
	 */
	public function firm(term:Term):Term {
		if (term.isSure && !term.kind.match(KNull(_)))
			return term;

		return switch (Types.solid(term.kind)) {
			case KInt | KFloat | KBool: term.isSure ? to(term, Types.solid(term.kind)) : behindGuard(term, Types.solid(term.kind)) ?? term;
			case _: term;
		}
	}

	/**
	 * @param term A value.
	 * @return What is written for it when it is put behind or before a text.
	 */
	public function asText(term:Term):Term {
		if (Types.isAbstract(term.kind))
			return body.abstracts.asText(term);

		return switch (term.kind) {
			case KText | KNull(KText) | KInt | KFloat if (term.isSure): term;
			case KNothing: body.text('null');
			case _: body.make(ECall(body.mk(EField(body.mk(EIdent('@Std')), 'string', false)), [term.e]), KText);
		}
	}

	/** Puts a list where one is declared. It stays the list it is: one stored in another way than the type says is a loose one from here on. */
	function list(term:Term, of:Kind, isFixed:Bool):Term {
		var wanted:Kind = KArray(of, isFixed);
		switch (term.kind) {
			case KArray(held, isHeldFixed) | KNull(KArray(held, isHeldFixed)):
				if (isHeldFixed && term.isSure && Types.same(Types.plain(held), Types.plain(of)))
					return term.as(wanted, true);
				return term.as(Types.loosened(wanted), term.isSure);
			case _:
				return body.helper('listed', [certain(term, wanted)], Types.loosened(wanted));
		}
	}

	/** Makes a value something with the fields of a structure. */
	function structure(term:Term, kind:Kind, shape:Structure):Term {
		return switch (Types.solid(term.kind)) {
			case KStructure(held):
				if (term.isSure && Types.fits(term.kind, kind) == No)
					refuse(term, kind);
				term.as(kind, term.isSure);
			case KClass(_, _) | KInterface(_, _) | KHost(_, _) | KText | KArray(_, _) | KMap(_, _):
				term.as(kind, true);
			case KType(_):
				term.as(kind, true);
			case _:
				var names:Array<Expr> = [for (field in shape.fields) if (!shape.isOptional(field.name)) body.text(field.name).e];
				body.helper('shaped', [certain(term, kind), body.make(EArrayDecl(names), KUnknown, false)], kind);
		}
	}

	/** Makes sure that a value is of a class, an interface or an enum. */
	function checked(term:Term, kind:Kind):Term {
		if (Types.fits(term.kind, kind) == Yes && term.isSure)
			return isOfOne(Types.solid(term.kind), kind) ? (term.kind.match(KNull(_)) ? term.as(Types.solid(term.kind), true) : term) : term.as(kind, true);

		return check(certain(term, kind), kind);
	}

	/** @return Whether two kinds are the same class, interface or enum, whatever their type parameters are. */
	static function isOfOne(a:Kind, b:Kind):Bool {
		return switch ([a, b]) {
			case [KClass(x, _), KClass(y, _)]: x == y;
			case [KInterface(x, _), KInterface(y, _)]: x == y;
			case [KHost(x, _), KHost(y, _)]: x == y;
			case _: a.getIndex() == b.getIndex();
		}
	}

	/** @return A term that raises an error when a value is not of a class, an interface or an enum. */
	function check(term:Term, kind:Kind):Term {
		var type:Null<String> = typeNameOf(kind);
		if (type == null)
			return term.as(kind, false);

		return body.helper('checked', [open(term), body.make(EIdent(type), KUnknown, false), body.text(type.substr(1))], kind);
	}

	/** @return What a class, an interface or an enum is called in what comes out, or null for anything else. */
	public static function typeNameOf(kind:Kind):Null<String> {
		return switch (kind) {
			case KClass(type, _): World.nameOf(type);
			case KInterface(type, _): World.nameOf(type);
			case KEnum(type, _): World.nameOf(type);
			case KHost('EnumValue', _): null;
			case KHost(path, _) if (Type.resolveClass(path) != null || Type.resolveEnum(path) != null): '@' + path;
			case _: null;
		}
	}

	/** Refuses a value that is surely not what is wanted, and hands on any other. */
	function certain(term:Term, kind:Kind):Term {
		if (term.isSure && Types.fits(term.kind, kind) == No && Types.fits(kind, term.kind) == No)
			refuse(term, kind);
		return open(term);
	}

	function refuse(term:Term, kind:Kind):Void {
		throw new Unsupported('${Types.describe(term.kind)} should be ${Types.describe(kind)}', body.at);
	}

	static function isMap(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KMap(_, _): true;
			case _: false;
		}
	}

	/**
	 * Reads `cast(value, Type)`, which raises an error when the value is something else.
	 *
	 * @param term The value.
	 * @param kind What the type says.
	 * @return The value.
	 */
	public function castTo(term:Term, kind:Kind):Term {
		return switch (kind) {
			case KInt | KFloat | KBool | KText if (!term.isSure || !Types.same(term.kind, kind)):
				var name:String = switch (kind) {
					case KInt: 'int';
					case KFloat: 'float';
					case KBool: 'bool';
					case _: 'string';
				}
				Types.isAbstract(term.kind) || kind == KFloat && term.kind == KInt ? to(term, kind) : body.helper(name, [open(term)], kind);
			case KClass(_, _) | KInterface(_, _) | KEnum(_, _) | KHost(_, _):
				Types.fits(term.kind, kind) == Yes && term.isSure ? term.as(kind, true) : check(term, kind);
			case KAbstract(_, _):
				var made:Term = castTo(open(term), Types.plain(kind));
				made.as(kind, made.isSure);
			case _: to(term, kind);
		}
	}

	/**
	 * @param term A value.
	 * @return A `Bool` that tells whether it is `true`.
	 */
	public function holds(term:Term):Term {
		if (term.kind == KNever)
			return body.truth(false);
		if (Types.isAbstract(term.kind))
			term = body.abstracts.outOf(term, KBool);

		var firmed:Term = firm(term);
		if (firmed.kind == KBool && firmed.isSure)
			return firmed;
		return body.helper('holds', [open(term)], KBool);
	}
}
#end
