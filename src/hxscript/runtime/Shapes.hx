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

	/** The functions of scripts that last gave values of abstracts, or what holds some, to the library or to compiled code. */
	static var givers(default, never):Array<Dynamic> = [for (_ in 0...KEPT) null];

	/** The type of what each of them gave. */
	static var gifts(default, never):Array<Null<CType>> = [for (_ in 0...KEPT) null];

	/** Where the next one of them goes. */
	static var nextGiver:Int = 0;

	/** What the null is of that the function called last gave, when it has no written result and that is known. */
	public static var absent:Null<CType> = null;

	/**
	 * @param v A value just made out of values of abstracts, or handed over with a type that says it holds some. A number
	 *          or a text is none: two equal ones are the same.
	 * @param t Its type.
	 */
	public static function note(v:Dynamic, t:CType):Void {
		if (v == null || Numbers.kind(v) != Numbers.NONE || v is String || v is Bool)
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

	/**
	 * Takes note of what a function of a script gives to whoever is no script, which takes what lies underneath.
	 *
	 * @param f The function.
	 * @param t The type of what it gave.
	 */
	public static function gave(f:Dynamic, t:CType):Void {
		var at:Int = giverAt(f);
		if (at < 0) {
			at = nextGiver;
			nextGiver = (nextGiver + 1) % KEPT;
			givers[at] = f;
		}
		gifts[at] = t;
	}

	/** @return The type of what a function gave last to whoever is no script, or null when that was of no abstract. */
	public static function gift(f:Dynamic):Null<CType> {
		var at:Int = giverAt(f);
		return at < 0 ? null : gifts[at];
	}

	/** Forgets what a function gave so far. */
	public static function forget(f:Dynamic):Void {
		var at:Int = giverAt(f);
		if (at >= 0)
			gifts[at] = null;
	}

	/** @return Where a function is among those that gave something last, or -1. */
	static function giverAt(f:Dynamic):Int {
		for (i in 0...KEPT)
			if (givers[i] != null && isOne(givers[i], f))
				return i;
		return -1;
	}

	/** @return Where a value is among the last ones, or -1. */
	static function placeOf(v:Dynamic):Int {
		for (i in 0...KEPT)
			if (isOne(made[i], v))
				return i;
		return -1;
	}

	/** @return Whether two values are one and the same, which two equal values of an enum are not. */
	public static inline function isOne(a:Dynamic, b:Dynamic):Bool {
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
		if (Numbers.kind(v) != Numbers.NONE)
			return null;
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
		if (l.t != null || l.castState != -1)
			return;

		var t:Null<CType> = of(v);
		if (t != null)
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

	/** What `join` made of two of them, by where these are in `noted`. */
	static var joins:Map<Int, Int> = [];

	/**
	 * Adds to the type noted on a variable what another one says of fields the first says nothing about.
	 *
	 * @param l The variable.
	 * @param state The `Variable.castState` of the other type.
	 */
	public static function join(l:Variable, state:Int):Void {
		if (l.castState > FIRST || state > FIRST || l.castState == state)
			return;

		var key:Int = (FIRST - l.castState) * 65536 + (FIRST - state);
		var made:Null<Int> = joins.get(key);
		if (made == null) {
			made = stateOf(joined(noted[FIRST - l.castState], noted[FIRST - state]));
			joins.set(key, made);
		}
		l.castState = made;
	}

	/** @return The first type with the fields that only the second one has. */
	static function joined(t:CType, other:CType):CType {
		return switch ([t, other]) {
			case [CTAnon(fields), CTAnon(others)]:
				var all:Array<{name:String, t:CType, ?meta:Metadata}> = [];
				for (field in fields) {
					var more:Null<CType> = null;
					for (one in others)
						if (one.name == field.name)
							more = one.t;
					all.push({name: field.name, t: more == null ? field.t : joined(field.t, more), meta: field.meta});
				}
				for (one in others)
					if (!Lambda.exists(fields, field -> field.name == one.name))
						all.push(one);
				CTAnon(all);
			case [CTPath([name], params), CTPath([same], given)] if (name == same && params != null && given != null && params.length == given.length):
				CTPath([name], [for (i => one in params) joined(one, given[i])]);
			case _: t;
		}
	}

	/** @return Whether a variable is declared without a type and one is noted on it. */
	public static inline function isMarked(l:Variable):Bool {
		return l.t == null && l.castState <= FIRST;
	}

	/** @return The type noted on a variable that is declared without one, or null. */
	public static inline function markOf(l:Variable):Null<CType> {
		return isMarked(l) ? noted[FIRST - l.castState] : null;
	}

	/** The type `stateOf` was asked for last, and what it answered. */
	static var lastAsked:Null<CType> = null;

	static var lastState:Int = FIRST;

	/**
	 * @param t A type.
	 * @return The `Variable.castState` of a variable whose value is of it.
	 */
	public static function stateOf(t:CType):Int {
		if (isOne(lastAsked, t))
			return lastState;

		var printer:Printer = new Printer();
		printer.isNaming = true;
		var name:String = printer.typeToString(t);
		var place:Null<Int> = places.get(name);
		if (place == null) {
			place = noted.push(t) - 1;
			places.set(name, place);
		}

		lastAsked = t;
		return lastState = FIRST - place;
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
