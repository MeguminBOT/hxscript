package hxscript.syntax;

/** A version as a `#if` names one, `version("4.3.0-rc.1")`, and the order of what a `#if` compares. */
class Version {
	/** The release, `4.3.0`. */
	var release:Array<Int>;

	/** The parts of what follows a `-`, or null for a release itself, which comes after all of those. */
	var before:Null<Array<String>>;

	/** @param text The version as it is written. */
	public function new(text:String) {
		var build:Int = text.indexOf('+');
		if (build >= 0)
			text = text.substr(0, build);

		var dash:Int = text.indexOf('-');
		before = dash < 0 ? null : text.substr(dash + 1).split('.');
		release = [
			for (part in (dash < 0 ? text : text.substr(0, dash)).split('.'))
				Std.parseInt(part) ?? 0
		];
	}

	/**
	 * Orders two values of a condition.
	 *
	 * @param a A `Bool`, a number, a text, a version, or null.
	 * @param b Another.
	 * @return Below 0, 0 or above 0, or null where Haxe finds nothing to compare.
	 */
	public static function compare(a:Dynamic, b:Dynamic):Null<Int> {
		if (a == null || b == null)
			return null;

		if (a is Version || b is Version) {
			var left:Null<Version> = of(a);
			var right:Null<Version> = of(b);
			return left == null || right == null ? null : left.against(right);
		}

		if (a is Bool || b is Bool)
			return !(a is Bool && b is Bool) ? null : a == b ? 0 : a == true ? 1 : -1;

		if (a is String && b is String)
			return Reflect.compare((a : String), (b : String));

		var left:Float = number(a);
		var right:Float = number(b);
		return left < right ? -1 : left > right ? 1 : left == right ? 0 : null;
	}

	/** @return What a value names as a version. */
	static function of(value:Dynamic):Null<Version> {
		return value is Version ? value : value is String ? new Version(value) : null;
	}

	/** @return A value as a number, or `NaN` for a text that is not one from end to end. */
	static function number(value:Dynamic):Float {
		if (!(value is String))
			return value;

		var text:String = value;
		var dots:Int = 0;

		for (i in 0...text.length) {
			var c:Int = StringTools.fastCodeAt(text, i);

			if (c == '.'.code)
				dots++;
			else if (c < '0'.code || c > '9'.code)
				return Math.NaN;
		}

		return dots > 1 || text.length == 0 ? Math.NaN : Std.parseFloat(text);
	}

	/** @return How this compares with another version. */
	function against(other:Version):Int {
		for (i in 0...3) {
			var by:Int = (release[i] ?? 0) - (other.release[i] ?? 0);
			if (by != 0)
				return by;
		}

		if (before == null || other.before == null)
			return before == other.before ? 0 : before == null ? 1 : -1;

		for (i in 0...before.length) {
			if (i >= other.before.length)
				return 1;

			var left:Null<Int> = Std.parseInt(before[i]);
			var right:Null<Int> = Std.parseInt(other.before[i]);

			var by:Int = left != null && right != null ? left - right : left != null ? -1 : right != null ? 1 : Reflect.compare(before[i], other.before[i]);
			if (by != 0)
				return by;
		}

		return before.length - other.before.length;
	}
}
