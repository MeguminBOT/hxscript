package hxscript.runtime;

import hxscript.syntax.Expr;

/** A local variable that holds a function of which it is known what it takes. */
class LocalFunction extends Variable {
	/** Tells the type an argument is declared with, by its place. */
	public var takes(default, null):Int->Null<CType>;

	/** How many arguments it is written with. */
	public var count(default, null):Int;

	/** The type of what the function answers, or null when it does not say. */
	public var gives(default, null):Null<CType>;

	/**
	 * @param f The function.
	 * @param count How many arguments it is written with.
	 * @param takes Tells the type an argument is declared with, by its place.
	 * @param gives The type of what the function answers, if it says.
	 */
	public function new(f:Dynamic, count:Int, takes:Int->Null<CType>, ?gives:CType) {
		super(f);
		this.count = count;
		this.takes = takes;
		this.gives = gives;
	}

	/** @return Its type. What it says nothing about is `Dynamic` in it. */
	public function type():CType {
		var any:CType = CTPath(['Dynamic'], null);
		return CTFun([for (at in 0...count) takes(at) ?? any], gives ?? any);
	}
}
