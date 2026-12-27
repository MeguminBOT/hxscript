package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.Printer;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;

/**
 * What the values inside a structure, an array or a map were of.
 *
 * Haxe knows from the types of a program that `data.tint` is a `FlxColor`. The structure holds a number, which is what
 * compiled code reading it needs. So what the number was is noted on the variable the structure is put in.
 */
class Shapes {
	/** Whether a script has put a value of an abstract inside another value so far. Nothing here is asked before. */
	public static var any(default, null):Bool = false;

	/** The `Variable.castState` of a variable whose type is the first one in `noted`, the next ones count down from it. */
	static inline var FIRST:Int = -3;

	/** The types noted on variables. */
	static var noted:Array<CType> = [];

	/** The type of a variable of which only that is known. */
	static var FLOAT:CType = CTPath(['Float'], null);

	/** Where each is in `noted`, by the way it is written. */
	static var places:Map<String, Int> = [];

	/** The value made last out of values of abstracts, and its type. */
	static var made:Dynamic = null;

	static var madeOf:Null<CType> = null;

	/**
	 * @param v A value just made out of values of abstracts. A number or a text is none: two equal ones are the same.
	 * @param t Its type.
	 */
	public static function note(v:Dynamic, t:CType):Void {
		if (v is Float || v is String || v is Bool)
			return;

		any = true;
		made = v;
		madeOf = t;
	}

	/** Has structures looked at from now on, for one whose declared type says that it holds values of abstracts. */
	public static inline function expect():Void {
		any = true;
	}

	/**
	 * @param v A value.
	 * @return The type noted for it, or null.
	 */
	public static function of(v:Dynamic):Null<CType> {
		return (made != null && v == made) ? madeOf : null;
	}

	/**
	 * @param v A value of an abstract.
	 * @return The abstract.
	 */
	public static function ofBox(v:AbstractValue):CType {
		return CTPath(AbstractTools.resolveName(v).split('.'), null);
	}

	/**
	 * Notes on a variable declared without a type what the value put in it is.
	 *
	 * @param l The variable.
	 * @param v The value.
	 */
	public static function keep(l:Variable, v:Dynamic):Void {
		var t:Null<CType> = of(v);
		if (t != null && l.t == null && l.castState == -1)
			l.castState = stateOf(t);
	}

	/**
	 * @param t A type.
	 * @return The `Variable.castState` of a variable whose value is of it.
	 */
	public static function stateOf(t:CType):Int {
		var name:String = new Printer().typeToString(t);
		var place:Null<Int> = places.get(name);
		if (place == null) {
			place = noted.push(t) - 1;
			places.set(name, place);
		}

		return FIRST - place;
	}

	/**
	 * @param l A variable.
	 * @return The type it is declared with, or the one noted for its value, or null.
	 */
	public static function typeOf(l:Variable):Null<CType> {
		if (l.t != null)
			return l.t;
		if (l.castState <= FIRST)
			return noted[FIRST - l.castState];
		return l.castState == Variable.FLOATING ? FLOAT : null;
	}
}
