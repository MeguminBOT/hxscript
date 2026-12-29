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
}
#end
