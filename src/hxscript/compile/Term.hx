package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;

/** An expression that is ready for a compiler, and what is known of its value. */
class Term {
	/** The expression. */
	public var e(default, null):Expr;

	/** What its value is, as far as the script tells. */
	public var kind(default, null):Kind;

	/**
	 * Whether the value is that in any case. Where it is not, a script that Haxe would refuse may have put something else
	 * there, so that nothing may be done with it that only works for this kind.
	 */
	public var isSure(default, null):Bool;

	/** What its value is by the rest of the script, where the kind leaves that open. Only a conversion is chosen by it. */
	public var told(default, null):Null<Kind> = null;

	/** What it was written as, where the kind leaves something open and nobody has asked the rest of the script yet, or null. */
	public var from(default, null):Null<Expr> = null;

	/** What was read, where the expression makes that a number or a truth value for who takes anything, see `Convert.given`, or null. */
	public var was:Null<Term> = null;

	/**
	 * @param def What the expression does.
	 * @param pos Where it was written.
	 * @param kind What its value is.
	 * @param isSure Whether it is that in any case.
	 */
	public function new(def:ExprDef, pos:Position, kind:Kind, isSure:Bool = true) {
		kind = Types.known(kind);
		this.e = {e: def, pos: pos, t: isSure ? Types.written(kind) : null};
		this.kind = kind;
		this.isSure = isSure;
	}

	/**
	 * @param kind What its value is.
	 * @param isSure Whether it is that in any case.
	 * @return The same expression, known to be that.
	 */
	public inline function as(kind:Kind, isSure:Bool):Term {
		return new Term(e.e, e.pos, kind, isSure);
	}

	/**
	 * @param kind What its value is.
	 * @param isSure Whether it is that in any case.
	 * @return The same expression, known to be that, with what the rest of the script tells of it.
	 */
	public function seenAs(kind:Kind, isSure:Bool):Term {
		var made:Term = as(kind, isSure);
		made.told = told;
		made.from = from;
		return made;
	}

	/** @return It as a value of what its type parameter is constrained to, or itself when it is of none with such a constraint. */
	public function bounded():Term {
		var by:Null<Kind> = Types.constraintOf(kind);
		return by == null ? this : as(by, false);
	}

	/**
	 * @param told What its value is by the rest of the script.
	 * @return The same expression, with that beside its kind.
	 */
	public function beside(told:Kind):Term {
		var made:Term = as(kind, isSure);
		made.told = told;
		return made;
	}

	/**
	 * @param from What it was written as.
	 * @return The same expression, with that beside its kind.
	 */
	public function writtenAs(from:Expr):Term {
		var made:Term = as(kind, isSure);
		made.from = from;
		return made;
	}

	/**
	 * @param def Another expression.
	 * @return It as one that gives the same value.
	 */
	public function kept(def:ExprDef):Term {
		var made:Term = new Term(def, e.pos, kind, isSure);
		made.told = told;
		made.from = from;
		return made;
	}
}
#end
