package twins;

/** Numbers of both kinds, at every size: an `Int` wraps, a `Float` does not, and a whole `Float` is no `Int`. */
class Numbers {
	static var ints:Array<Int> = [0, 1, -1, 2, 7, 100, 255, 256, -256, 65535, 65536, 1000000, 50000000, 2147483647, -2147483647 - 1];

	static var floats:Array<Float> = [
		0.0, 1.0, -1.0, 0.5, -2.75, 3.0, 100.0, 255.0, 256.0, 65536.0, 50000000.0, 1000000000.0, 2147483647.0, 2147483648.0, 1e15, 1e300
	];

	public static function sumsOfInts():Void {
		for (a in ints)
			for (b in ints)
				Say.that(a + b);
	}

	public static function differencesOfInts():Void {
		for (a in ints)
			for (b in ints)
				Say.that(a - b);
	}

	public static function productsOfInts():Void {
		for (a in ints)
			for (b in ints)
				Say.that(a * b);
	}

	public static function sumsOfFloats():Void {
		for (a in floats)
			for (b in floats)
				Say.that(a + b);
	}

	public static function differencesOfFloats():Void {
		for (a in floats)
			for (b in floats)
				Say.that(a - b);
	}

	public static function productsOfFloats():Void {
		for (a in floats)
			for (b in floats)
				Say.that(a * b);
	}

	public static function sumsOfBoth():Void {
		for (a in ints)
			for (b in floats) {
				Say.that(a + b);
				Say.that(b + a);
			}
	}

	public static function differencesOfBoth():Void {
		for (a in ints)
			for (b in floats) {
				Say.that(a - b);
				Say.that(b - a);
			}
	}

	public static function productsOfBoth():Void {
		for (a in ints)
			for (b in floats) {
				Say.that(a * b);
				Say.that(b * a);
			}
	}

	public static function quotients():Void {
		for (a in ints)
			for (b in ints)
				if (b != 0)
					Say.that(a / b);

		for (a in floats)
			for (b in floats)
				Say.that(a / b);
	}

	public static function remainders():Void {
		for (a in ints)
			for (b in [1, 2, 7, 255, 256, 65536, 1000000, -7])
				Say.that(a % b);

		for (a in floats)
			for (b in [0.5, 1.0, 7.0, 256.0, -2.5, 1e9])
				Say.that(a % b);
	}

	public static function comparisons():Void {
		for (a in ints)
			for (b in floats)
				Say.that([a < b, a <= b, a > b, a >= b, a == b, a != b]);

		for (a in ints)
			for (b in ints)
				Say.that([a < b, a <= b, a > b, a >= b, a == b, a != b]);
	}

	public static function bits():Void {
		for (a in ints)
			for (b in ints)
				Say.that([a & b, a | b, a ^ b]);

		for (a in ints)
			for (n in [0, 1, 7, 8, 31])
				Say.that([a << n, a >> n, a >>> n]);

		for (a in ints)
			Say.that(~a);
	}

	public static function negated():Void {
		for (a in ints)
			Say.that([-a, -(-a)]);

		for (a in floats)
			Say.that([-a, -(-a), 1 / -a]);
	}

	public static function written():Void {
		Say.that(2147483647 + 1);
		Say.that(-2147483648 - 1);
		Say.that(65536 * 65536);
		Say.that(2147483647 + 1.0);
		Say.that(86400000.0 * 365);
		Say.that(365 * 86400000.0);
		Say.that(50000000 * 100.0);
		Say.that(100.0 * 50000000);
		Say.that(50000000 * 100);
		Say.that(2000000000 + 2000000000.0);
		Say.that(1000 * 1000 * 1000 * 1000);
		Say.that(1000.0 * 1000 * 1000 * 1000);
		Say.that(1000 * 1000 * 1000 * 1000.0);
		Say.that((255.0 + 1) * 16777216);
		Say.that((512 / 2) * 16777216);
		Say.that((100 / 2) * 100000000);
		Say.that((7.0 - 5) * 2147483647);
		Say.that((9.0 % 5) * 2147483647);
		Say.that(-(1.0) * -2147483648);
		Say.that((true ? 2.0 : 3) * 2147483647);
		Say.that(0xFF + 0xFFFFFFFF);
		Say.that(0x7FFFFFFF + 1);
		Say.that(1e3 * 3000000);
		Say.that(.5 + 2147483647);
		Say.that(10 / 4 * 2);
		Say.that(7 % 4 * 2.5);
	}

	public static function functionsOfMath():Void {
		for (a in floats)
			Say.that([Math.abs(a), Math.max(a, 3), Math.min(a, 3), Math.sqrt(Math.abs(a))]);

		for (a in [0.4, 0.5, 0.6, -0.4, -0.5, -0.6, 1.5, 2.5, -1.5, -2.5, 1000000.4])
			Say.that([Math.floor(a), Math.ceil(a), Math.round(a), Std.int(a)]);

		Say.that(Math.sqrt(100) * 500000000);
		Say.that(Math.pow(2, 5) * 100000000);
		Say.that(Math.max(1, 2) * 2000000000);
		Say.that(Math.abs(-3.0) * 2000000000);
		Say.that(Math.floor(3.7) * 2000000000);
		Say.that(Math.round(2.6) * 2000000000);
	}

	public static function notNumbers():Void {
		var none:Float = Math.NaN;
		var most:Float = Math.POSITIVE_INFINITY;
		var least:Float = Math.NEGATIVE_INFINITY;

		for (a in [none, most, least, 0.0, 1.0])
			for (b in [none, most, least, 0.0, 1.0])
				Say.that([a + b, a - b, a * b, a / b]);

		for (a in [none, most, least, 0.0, 1.0])
			for (b in [none, most, least, 0.0, 1.0])
				Say.that([a < b, a <= b, a > b, a >= b, a == b, a != b]);

		Say.that([Math.isNaN(none), Math.isNaN(1), Math.isFinite(most), Math.isFinite(1)]);
		Say.that([Math.max(none, 1), Math.min(1, none), Math.max(least, most)]);
	}
}
