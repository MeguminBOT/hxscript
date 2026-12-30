package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;

/** A local variable that holds a function of which it is known what it takes. */
class LocalFunction extends Variable {
	/** Tells the type an argument is declared with, by its place. */
	public var takes(default, null):Int->Null<CType>;

	/** How many arguments it is written with. */
	public var count(default, null):Int;

	/** The type of what the function answers, or null when it does not say. */
	public var gives(default, null):Null<CType>;

	/** Its arguments and its body, or null when it was not written where the variable is declared. */
	public var args:Null<Array<Argument>> = null;

	public var body:Null<Expr> = null;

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

	/** The first value of an abstract each argument without a type was given, or null while there is none. */
	var firsts:Null<Array<Null<AbstractValue>>> = null;

	/**
	 * Converts what it is called with where no type is written: such an argument is of the type its first value was of.
	 *
	 * @param args The arguments, which are changed.
	 */
	public function learn(args:Array<Dynamic>):Void {
		for (at in 0...(args.length < count ? args.length : count)) {
			var v:Dynamic = args[at];
			var first:Null<AbstractValue> = firsts == null ? null : firsts[at];
			if (v == null || first == null && !(v is AbstractValue) || takes(at) != null)
				continue;

			if (first == null) {
				firsts ??= [for (_ in 0...count) null];
				firsts[at] = v;
			} else if (!(v is AbstractValue)) {
				args[at] = AbstractTools.alike(first, v);
			}
		}
	}

	/** @return Its type. What it says nothing about is `Dynamic` in it. */
	public function type():CType {
		var any:CType = CTPath(['Dynamic'], null);
		return CTFun([for (at in 0...count) takes(at) ?? any], gives ?? any);
	}
}
