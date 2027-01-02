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

	/** @return Whether it is a number or a truth value, which Haxe makes one of the other of where it comes out of `Dynamic`. */
	public static inline function isConvertible(v:Dynamic):Bool {
		return kind(v) != NONE || v is Bool || isLong(v);
	}

	/** @return Whether it is a whole number of 64 bits, as the platform stores it. */
	public static inline function isLong(v:Dynamic):Bool {
		#if cpp
		return v != null && untyped __cpp__('({0}->__GetType() == vtInt64)', v);
		#elseif hl
		return hl.Type.getDynamic(v).kind == HI64;
		#else
		return false;
		#end
	}

	/** @return What a `haxe.Int64` holds of something out of `Dynamic`, which Haxe makes one: 0 for null where it is a number of the platform. */
	public static function toLong(v:Dynamic):Dynamic {
		var long:haxe.Int64 = v;
		return long;
	}

	/** @return What an `Int` holds of a number or a truth value out of `Dynamic`: the number without what stands behind its point, 1 for `true`. */
	public static function toInt(v:Dynamic):Int {
		#if target.static
		return v;
		#else
		return v is Bool ? (v ? 1 : 0) : Std.int(v);
		#end
	}

	/**
	 * @param v What is taken for its bits.
	 * @return These, which are the lowest 32 of a number past what an `Int` holds. hxcpp has them so, HashLink itself has none then.
	 */
	public static inline function toBits(v:Dynamic):Int {
		#if hl
		return kind(v) == FLOAT ? lowest(v) : v;
		#else
		return v;
		#end
	}

	/** @return The lowest 32 bits of a number without what stands behind its point, and 0 for one past 64 bits. */
	static function lowest(v:Float):Int {
		if (v > -2147483649.0 && v < 2147483648.0)
			return Std.int(v);
		if (!(v > -9223372036854775808.0 && v < 9223372036854775808.0))
			return 0;

		var rest:Float = v % 4294967296.0;
		if (rest >= 2147483648.0)
			rest -= 4294967296.0;
		else if (rest <= -2147483649.0)
			rest += 4294967296.0;
		return Std.int(rest);
	}

	/** @return Whether a number is past what an `Int` holds. */
	public static inline function isBeyond(v:Float):Bool {
		return v > 2147483647.0 || v < -2147483648.0;
	}

	/** @return Whether a number has 64 bits at most, and no fraction. */
	static inline function isEven(v:Float):Bool {
		return v > -9223372036854775808.0 && v < 9223372036854775808.0 && v == Math.ffloor(v);
	}

	/** @return The sum of two numbers of which only the lowest 32 bits count where it is past what an `Int` holds. One with a fraction adds as ever. */
	public static function addBits(a:Float, b:Float):Float {
		var sum:Float = a + b;
		return isBeyond(sum) && isEven(a) && isEven(b) ? lowest(a) + lowest(b) : sum;
	}

	/** @return The same for the difference. */
	public static function subBits(a:Float, b:Float):Float {
		var gap:Float = a - b;
		return isBeyond(gap) && isEven(a) && isEven(b) ? lowest(a) - lowest(b) : gap;
	}

	/** @return The same for the product. */
	public static function mulBits(a:Float, b:Float):Float {
		var product:Float = a * b;
		return isBeyond(product) && isEven(a) && isEven(b) ? lowest(a) * lowest(b) : product;
	}

	/** @return What a `Float` holds of a number or a truth value out of `Dynamic`. */
	public static function toFloat(v:Dynamic):Float {
		#if target.static
		return v;
		#else
		return v is Bool ? (v ? 1.0 : 0.0) : v;
		#end
	}

	/** @return A number with a part the other way around. Null is a nought there that is turned around too, as HashLink has it. */
	public static function turned(v:Null<Float>):Float {
		var n:Float = v == null ? 0.0 : v;
		return -n;
	}

	/** @return What a `Bool` holds of a number or a truth value out of `Dynamic`: whether anything stands in front of its point. */
	public static function toBool(v:Dynamic):Bool {
		return v is Bool ? v : toInt(v) != 0;
	}

	/** @return Whether a condition holds that gives this: `true` does, and a number unless nothing stands in front of its point. */
	public static function holds(v:Dynamic):Bool {
		return v == true || v != null && v != false && isConvertible(v) && toBool(v);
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
