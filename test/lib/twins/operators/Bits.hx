package twins.operators;

import twins.operators.Till;

/** The bits of every pair of kinds of whole numbers. */
class Bits {
	public static function bothWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i & i); });
		Say.that({ var t = new Till(); Std.string(t.i & t.i); });
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i & j); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i & z); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i & g); });
		Say.that({ var t = new Till(); Std.string(t.i & t.g); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i & n); });
		Say.that({ var t = new Till(); Std.string(t.i & t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i & d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j & i); });
		Say.that({ var j:Int = -3; Std.string(j & j); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j & z); });
		Say.that({ var t = new Till(); Std.string(t.j & t.z); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j & g); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j & n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j & d); });
		Say.that({ var t = new Till(); Std.string(t.j & t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z & i); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z & j); });
		Say.that({ var t = new Till(); Std.string(t.z & t.j); });
		Say.that({ var z:Int = 0; Std.string(z & z); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z & g); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z & n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z & d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g & i); });
		Say.that({ var t = new Till(); Std.string(t.g & t.i); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g & j); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g & z); });
		Say.that({ var g:Int = 2147483647; Std.string(g & g); });
		Say.that({ var t = new Till(); Std.string(t.g & t.g); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g & n); });
		Say.that({ var t = new Till(); Std.string(t.g & t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g & d); });
	}

	public static function bothPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n & i); });
		Say.that({ var t = new Till(); Std.string(t.n & t.i); });
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n & j); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n & z); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n & g); });
		Say.that({ var t = new Till(); Std.string(t.n & t.g); });
		Say.that({ var n:Null<Int> = 4; Std.string(n & n); });
		Say.that({ var t = new Till(); Std.string(t.n & t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n & d); });
	}

	public static function bothOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d & i); });
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d & j); });
		Say.that({ var t = new Till(); Std.string(t.d & t.j); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d & z); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d & g); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d & n); });
		Say.that({ var d:Dynamic = 3; Std.string(d & d); });
	}

	public static function eitherWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i | i); });
		Say.that({ var t = new Till(); Std.string(t.i | t.i); });
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i | j); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i | z); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i | g); });
		Say.that({ var t = new Till(); Std.string(t.i | t.g); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i | n); });
		Say.that({ var t = new Till(); Std.string(t.i | t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i | d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j | i); });
		Say.that({ var j:Int = -3; Std.string(j | j); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j | z); });
		Say.that({ var t = new Till(); Std.string(t.j | t.z); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j | g); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j | n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j | d); });
		Say.that({ var t = new Till(); Std.string(t.j | t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z | i); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z | j); });
		Say.that({ var t = new Till(); Std.string(t.z | t.j); });
		Say.that({ var z:Int = 0; Std.string(z | z); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z | g); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z | n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z | d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g | i); });
		Say.that({ var t = new Till(); Std.string(t.g | t.i); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g | j); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g | z); });
		Say.that({ var g:Int = 2147483647; Std.string(g | g); });
		Say.that({ var t = new Till(); Std.string(t.g | t.g); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g | n); });
		Say.that({ var t = new Till(); Std.string(t.g | t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g | d); });
	}

	public static function eitherPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n | i); });
		Say.that({ var t = new Till(); Std.string(t.n | t.i); });
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n | j); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n | z); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n | g); });
		Say.that({ var t = new Till(); Std.string(t.n | t.g); });
		Say.that({ var n:Null<Int> = 4; Std.string(n | n); });
		Say.that({ var t = new Till(); Std.string(t.n | t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n | d); });
	}

	public static function eitherOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d | i); });
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d | j); });
		Say.that({ var t = new Till(); Std.string(t.d | t.j); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d | z); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d | g); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d | n); });
		Say.that({ var d:Dynamic = 3; Std.string(d | d); });
	}

	public static function oneWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i ^ i); });
		Say.that({ var t = new Till(); Std.string(t.i ^ t.i); });
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i ^ j); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i ^ z); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i ^ g); });
		Say.that({ var t = new Till(); Std.string(t.i ^ t.g); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i ^ n); });
		Say.that({ var t = new Till(); Std.string(t.i ^ t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i ^ d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j ^ i); });
		Say.that({ var j:Int = -3; Std.string(j ^ j); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j ^ z); });
		Say.that({ var t = new Till(); Std.string(t.j ^ t.z); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j ^ g); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j ^ n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j ^ d); });
		Say.that({ var t = new Till(); Std.string(t.j ^ t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z ^ i); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z ^ j); });
		Say.that({ var t = new Till(); Std.string(t.z ^ t.j); });
		Say.that({ var z:Int = 0; Std.string(z ^ z); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z ^ g); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z ^ n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z ^ d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g ^ i); });
		Say.that({ var t = new Till(); Std.string(t.g ^ t.i); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g ^ j); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g ^ z); });
		Say.that({ var g:Int = 2147483647; Std.string(g ^ g); });
		Say.that({ var t = new Till(); Std.string(t.g ^ t.g); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g ^ n); });
		Say.that({ var t = new Till(); Std.string(t.g ^ t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g ^ d); });
	}

	public static function onePerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n ^ i); });
		Say.that({ var t = new Till(); Std.string(t.n ^ t.i); });
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n ^ j); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n ^ z); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n ^ g); });
		Say.that({ var t = new Till(); Std.string(t.n ^ t.g); });
		Say.that({ var n:Null<Int> = 4; Std.string(n ^ n); });
		Say.that({ var t = new Till(); Std.string(t.n ^ t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n ^ d); });
	}

	public static function oneOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d ^ i); });
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d ^ j); });
		Say.that({ var t = new Till(); Std.string(t.d ^ t.j); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d ^ z); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d ^ g); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d ^ n); });
		Say.that({ var d:Dynamic = 3; Std.string(d ^ d); });
	}

	public static function leftWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i << i); });
		Say.that({ var t = new Till(); Std.string(t.i << t.i); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i << z); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i << n); });
		Say.that({ var t = new Till(); Std.string(t.i << t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i << d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j << i); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j << z); });
		Say.that({ var t = new Till(); Std.string(t.j << t.z); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j << n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j << d); });
		Say.that({ var t = new Till(); Std.string(t.j << t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z << i); });
		Say.that({ var z:Int = 0; Std.string(z << z); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z << n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z << d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g << i); });
		Say.that({ var t = new Till(); Std.string(t.g << t.i); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g << z); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g << n); });
		Say.that({ var t = new Till(); Std.string(t.g << t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g << d); });
	}

	@:judges(eval, hl)
	public static function leftWholeElsewhere():Void {
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i << j); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i << g); });
		Say.that({ var t = new Till(); Std.string(t.i << t.g); });
		Say.that({ var j:Int = -3; Std.string(j << j); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j << g); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z << j); });
		Say.that({ var t = new Till(); Std.string(t.z << t.j); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z << g); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g << j); });
		Say.that({ var g:Int = 2147483647; Std.string(g << g); });
		Say.that({ var t = new Till(); Std.string(t.g << t.g); });
	}

	public static function leftPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n << i); });
		Say.that({ var t = new Till(); Std.string(t.n << t.i); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n << z); });
		Say.that({ var n:Null<Int> = 4; Std.string(n << n); });
		Say.that({ var t = new Till(); Std.string(t.n << t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n << d); });
	}

	@:judges(eval, hl)
	public static function leftPerhapsElsewhere():Void {
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n << j); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n << g); });
		Say.that({ var t = new Till(); Std.string(t.n << t.g); });
	}

	public static function leftOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d << i); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d << z); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d << n); });
		Say.that({ var d:Dynamic = 3; Std.string(d << d); });
	}

	@:judges(eval, hl)
	public static function leftOthersElsewhere():Void {
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d << j); });
		Say.that({ var t = new Till(); Std.string(t.d << t.j); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d << g); });
	}

	public static function rightWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i >> i); });
		Say.that({ var t = new Till(); Std.string(t.i >> t.i); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i >> z); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i >> n); });
		Say.that({ var t = new Till(); Std.string(t.i >> t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i >> d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j >> i); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j >> z); });
		Say.that({ var t = new Till(); Std.string(t.j >> t.z); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j >> n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j >> d); });
		Say.that({ var t = new Till(); Std.string(t.j >> t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z >> i); });
		Say.that({ var z:Int = 0; Std.string(z >> z); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z >> n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z >> d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g >> i); });
		Say.that({ var t = new Till(); Std.string(t.g >> t.i); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g >> z); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g >> n); });
		Say.that({ var t = new Till(); Std.string(t.g >> t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g >> d); });
	}

	@:judges(eval, hl)
	public static function rightWholeElsewhere():Void {
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i >> j); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i >> g); });
		Say.that({ var t = new Till(); Std.string(t.i >> t.g); });
		Say.that({ var j:Int = -3; Std.string(j >> j); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j >> g); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z >> j); });
		Say.that({ var t = new Till(); Std.string(t.z >> t.j); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z >> g); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g >> j); });
		Say.that({ var g:Int = 2147483647; Std.string(g >> g); });
		Say.that({ var t = new Till(); Std.string(t.g >> t.g); });
	}

	public static function rightPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n >> i); });
		Say.that({ var t = new Till(); Std.string(t.n >> t.i); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n >> z); });
		Say.that({ var n:Null<Int> = 4; Std.string(n >> n); });
		Say.that({ var t = new Till(); Std.string(t.n >> t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n >> d); });
	}

	@:judges(eval, hl)
	public static function rightPerhapsElsewhere():Void {
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n >> j); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n >> g); });
		Say.that({ var t = new Till(); Std.string(t.n >> t.g); });
	}

	public static function rightOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d >> i); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d >> z); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d >> n); });
		Say.that({ var d:Dynamic = 3; Std.string(d >> d); });
	}

	@:judges(eval, hl)
	public static function rightOthersElsewhere():Void {
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d >> j); });
		Say.that({ var t = new Till(); Std.string(t.d >> t.j); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d >> g); });
	}

	public static function filledWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i >>> i); });
		Say.that({ var t = new Till(); Std.string(t.i >>> t.i); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i >>> z); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i >>> n); });
		Say.that({ var t = new Till(); Std.string(t.i >>> t.n); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i >>> d); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j >>> i); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j >>> z); });
		Say.that({ var t = new Till(); Std.string(t.j >>> t.z); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j >>> n); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j >>> d); });
		Say.that({ var t = new Till(); Std.string(t.j >>> t.d); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z >>> i); });
		Say.that({ var z:Int = 0; Std.string(z >>> z); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z >>> n); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z >>> d); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g >>> i); });
		Say.that({ var t = new Till(); Std.string(t.g >>> t.i); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g >>> z); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g >>> n); });
		Say.that({ var t = new Till(); Std.string(t.g >>> t.n); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g >>> d); });
	}

	@:judges(eval, hl)
	public static function filledWholeElsewhere():Void {
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i >>> j); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i >>> g); });
		Say.that({ var t = new Till(); Std.string(t.i >>> t.g); });
		Say.that({ var j:Int = -3; Std.string(j >>> j); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j >>> g); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z >>> j); });
		Say.that({ var t = new Till(); Std.string(t.z >>> t.j); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z >>> g); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g >>> j); });
		Say.that({ var g:Int = 2147483647; Std.string(g >>> g); });
		Say.that({ var t = new Till(); Std.string(t.g >>> t.g); });
	}

	public static function filledPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n >>> i); });
		Say.that({ var t = new Till(); Std.string(t.n >>> t.i); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n >>> z); });
		Say.that({ var n:Null<Int> = 4; Std.string(n >>> n); });
		Say.that({ var t = new Till(); Std.string(t.n >>> t.n); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n >>> d); });
	}

	@:judges(eval, hl)
	public static function filledPerhapsElsewhere():Void {
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n >>> j); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n >>> g); });
		Say.that({ var t = new Till(); Std.string(t.n >>> t.g); });
	}

	public static function filledOthers():Void {
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d >>> i); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d >>> z); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d >>> n); });
		Say.that({ var d:Dynamic = 3; Std.string(d >>> d); });
	}

	@:judges(eval, hl)
	public static function filledOthersElsewhere():Void {
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d >>> j); });
		Say.that({ var t = new Till(); Std.string(t.d >>> t.j); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d >>> g); });
	}
}
