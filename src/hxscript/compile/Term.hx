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
}
#end
