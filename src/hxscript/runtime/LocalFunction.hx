package hxscript.runtime;

import hxscript.syntax.Expr;

/** A local variable that holds a function of which it is known what it takes. */
class LocalFunction extends Variable {
	/** Tells the type an argument is declared with, by its place. */
	public var takes(default, null):Int->Null<CType>;

	/** The type of what the function answers, or null when it does not say. */
	public var gives(default, null):Null<CType>;

	/**
	 * @param f The function.
	 * @param takes Tells the type an argument is declared with, by its place.
	 * @param gives The type of what the function answers, if it says.
	 */
	public function new(f:Dynamic, takes:Int->Null<CType>, ?gives:CType) {
		super(f);
		this.takes = takes;
		this.gives = gives;
	}
}
