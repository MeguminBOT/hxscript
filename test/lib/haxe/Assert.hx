package utest;

/** What Haxe's own tests ask beside `unit.Test`, for scripts, answered by `Verdict` in the host. What is asked in more detail than it can answer fails. */
class Assert {
	public static function isTrue(v:Bool, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v, true, pos);
	}

	public static function isFalse(v:Bool, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v, false, pos);
	}

	public static function isNull(v:Dynamic, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v, null, pos);
	}

	public static function notNull(v:Dynamic, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v == null, false, pos);
	}

	public static function equals(expected:Dynamic, v:Dynamic, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v, expected, pos);
	}

	public static function notEquals(expected:Dynamic, v:Dynamic, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.same(v == expected, false, pos);
	}

	public static function same(expected:Dynamic, v:Dynamic, ?recursive:Bool, ?message:String, ?approx:Float, ?pos:haxe.PosInfos) {
		Verdict.alike(v, expected, pos);
	}

	public static function floatEquals(expected:Float, v:Float, ?approx:Float, ?message:String, ?pos:haxe.PosInfos) {
		if (approx == null)
			Verdict.near(v, expected, pos);
		else
			Verdict.failed("another distance than the usual one is not taken", pos);
	}

	public static function contains(v:Dynamic, values:Array<Dynamic>, ?message:String, ?pos:haxe.PosInfos) {
		Verdict.oneOf(v, values, pos);
	}

	public static function raises(f:() -> Void, ?type:Dynamic, ?threw:String, ?wrong:String, ?pos:haxe.PosInfos) {
		if (type == null)
			Verdict.raises(f, pos);
		else
			Verdict.failed("an error of a type is not looked for", pos);
	}

	public static function pass(message:String = "pass expected", ?pos:haxe.PosInfos) {
		Verdict.same(true, true, pos);
	}

	public static function fail(message:String = "failure expected", ?pos:haxe.PosInfos) {
		Verdict.failed(message, pos);
	}
}
