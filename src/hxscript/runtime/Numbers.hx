package hxscript.runtime;

/**
 * Which kind of number a value is.
 *
 * In Haxe the type of a number decides whether arithmetic on it wraps, and a script often has the value alone. `is Int`
 * does not tell: it is true of a whole `Float` too. What the value is stored as does, on most targets.
 */
class Numbers {
	/** Not a number. */
	public static inline var NONE:Int = 0;

	/** An `Int`. */
	public static inline var INT:Int = 1;

	/** A `Float`. */
	public static inline var FLOAT:Int = 2;

	/**
	 * @param v A value.
	 * @return `INT`, `FLOAT` or `NONE`.
	 */
	public static inline function kind(v:Dynamic):Int {
		#if cpp
		var type:Int = (v == null) ? 0 : untyped v.__GetType();
		return type == 0xff ? INT : (type == 1 ? FLOAT : NONE);
		#elseif hl
		return switch (hl.Type.getDynamic(v).kind) {
			case HI32 | HUI8 | HUI16: INT;
			case HF64 | HF32: FLOAT;
			case _: NONE;
		}
		#else
		return switch (Type.typeof(v)) {
			case TInt: INT;
			case TFloat: FLOAT;
			case _: NONE;
		}
		#end
	}

	/**
	 * @param v A number of the kind `FLOAT`.
	 * @return It, a HashLink `Single` as the `Float` it becomes where one is declared.
	 */
	public static #if !hl inline #end function widened(v:Dynamic):Dynamic {
		#if hl
		if (hl.Type.getDynamic(v).kind == HF32) {
			var wide:Float = v;
			return wide;
		}
		#end
		return v;
	}

	/**
	 * @param a A value.
	 * @param b Another one.
	 * @return Whether they are ordered as numbers, which null is beside a number on HashLink.
	 */
	public static inline function areOrdered(a:Dynamic, b:Dynamic):Bool {
		#if hl
		return kind(a) != NONE ? b == null || kind(b) != NONE : a == null && b != null && kind(b) != NONE;
		#else
		return kind(a) != NONE && kind(b) != NONE;
		#end
	}

	/** Whether there are numbers stored as an `Int` that may have been a `Float`, see `isUnsure`. */
	public static inline var VAGUE:Bool = #if (cpp || js) true #else false #end;

	/**
	 * Whether a number stored as an `Int` may have been a `Float`: hxcpp stores the whole ones from -1 to 255 as an
	 * `Int`, and JavaScript knows no difference.
	 *
	 * @param v The number.
	 * @return Whether only the source text can tell.
	 */
	public static inline function isUnsure(v:Int):Bool {
		return #if cpp v >= -1 && v < 256 #elseif js true #else false #end;
	}
}
