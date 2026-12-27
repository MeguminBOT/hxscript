package hxscript.lib.stdlib;

/** What an `UInt` needs that is not done with an `Int` in the same way. */
@:keep
class UInts {
	/** How many different numbers there are. */
	static inline var ALL:Float = 4294967296.0;

	public static function toFloat(v:Int):Float {
		return v < 0 ? ALL + v : v + 0.0;
	}

	public static function above(a:Int, b:Int):Bool {
		return ((a < 0) == (b < 0)) ? a > b : a < 0;
	}

	public static function remainder(a:Int, b:Int):Int {
		if (a >= 0 && b > 0)
			return a % b;

		var left:Float = toFloat(a) % toFloat(b);
		return left > 2147483647.0 ? Std.int(left - ALL) : Std.int(left);
	}
}
