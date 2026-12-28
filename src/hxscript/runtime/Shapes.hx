package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.Printer;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;
import hxscript.types.ScriptedAbstractValue;
import hxscript.types.ScriptedEnumValue;

/**
 * What the values inside a structure, an array or a map were of.
 *
 * Haxe knows from the types of a program that `data.tint` is a `FlxColor`. The structure holds a number, which is what
 * compiled code reading it needs. So what the number was is noted on the variable the structure is put in.
 */
class Shapes {
	/** Whether a script has an abstract so far, or uses one of the host or of the library. Nothing here is asked before. */
	public static var any(default, null):Bool = false;

	/** The `Variable.castState` of a variable whose type is the first one in `noted`, the next ones count down from it. */
	static inline var FIRST:Int = -3;

	/** The types noted on variables. */
	static var noted:Array<CType> = [];

	/** The type of a variable of which only that is known. */
	static var FLOAT:CType = CTPath(['Float'], null);

	/** Where each is in `noted`, by the way it is written. */
	static var places:Map<String, Int> = [];

	/** How many values are remembered. */
	static inline var KEPT:Int = 8;

	/** The values made or handed over last that hold values of abstracts. */
	static var made(default, never):Array<Dynamic> = [for (_ in 0...KEPT) null];

	/** The type of each of them. */
	static var kinds(default, never):Array<Null<CType>> = [for (_ in 0...KEPT) null];

	/** Where the next one goes. */
	static var next:Int = 0;

	/** What the null is of that the function called last gave, when it has no written result and that is known. */
	public static var absent:Null<CType> = null;

	/**
	 * @param v A value just made out of values of abstracts, or handed over with a type that says it holds some. A number
	 *          or a text is none: two equal ones are the same.
	 * @param t Its type.
	 */
	public static function note(v:Dynamic, t:CType):Void {
		if (v == null || v is Float || v is String || v is Bool)
			return;

		any = true;
		if (isConstant(v))
			return;

		var at:Int = placeOf(v);
		if (at < 0) {
			at = next;
			next = (next + 1) % KEPT;
			made[at] = v;
		}
		kinds[at] = t;
	}

	/** @return Where a value is among the last ones, or -1. */
	static function placeOf(v:Dynamic):Int {
		for (i in 0...KEPT)
			if (isOne(made[i], v))
				return i;
		return -1;
	}

	/** @return Whether two values are one and the same, which two equal values of an enum are not. */
	static inline function isOne(a:Dynamic, b:Dynamic):Bool {
		return #if cpp untyped __cpp__('({0}.mPtr == {1}.mPtr)', a, b) #else a == b #end;
	}

	/** @return Whether it is a value of an enum that was given nothing, of which there is one for all types it can be of. */
	static function isConstant(v:Dynamic):Bool {
		if (v is ScriptedEnumValue)
			return (cast v : ScriptedEnumValue).arguments == null;
		return Reflect.isEnumValue(v) && Type.enumParameters(v).length == 0;
	}

	/** Has it noted from now on what values hold: a script has a type whose values tell that by their declared type alone. */
	public static inline function expect():Void {
		any = true;
	}

	/**
	 * @param v A value.
	 * @return The type noted for it, or null.
	 */
	public static function of(v:Dynamic):Null<CType> {
		if (v is AbstractValue)
			return v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).given != null ? ofBox(v) : null;

		var at:Int = v == null || !any ? -1 : placeOf(v);
		return at < 0 ? null : kinds[at];
	}

	/**
	 * @param v A value of an abstract.
	 * @return The abstract.
	 */
	public static function ofBox(v:AbstractValue):CType {
		return CTPath(AbstractTools.resolveName(v).split('.'), v is ScriptedAbstractValue ? (cast v : ScriptedAbstractValue).given : null);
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
	 * Notes the type of a variable declared without one.
	 *
	 * @param l The variable.
	 * @param t The type, with full paths.
	 */
	public static function mark(l:Variable, t:CType):Void {
		if (l.t == null && l.castState == -1)
			l.castState = stateOf(t);
	}

	/** @return The type noted on a variable that is declared without one, or null. */
	public static inline function markOf(l:Variable):Null<CType> {
		return l.t == null && l.castState <= FIRST ? noted[FIRST - l.castState] : null;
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
