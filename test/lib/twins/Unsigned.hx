package twins;

/** `UInt`: the numbers of an `Int` read without a sign, in every operator and every place. */
class Unsigned {
	static var values:Array<UInt> = [0, 1, 2, 7, 255, 65536, 50000000, 0x7FFFFFFF, 0x80000000, 0x9747B28C, 0xFFFFFFFE, 0xFFFFFFFF];

	static var ints:Array<Int> = [0, 1, 3, 255, 65537, 0x7FFFFFFF, -1, -5];

	static var floats:Array<Float> = [0.5, 1.0, 2.5, 1000000.0, 4294967295.0, 1e12, -1.5];

	static var counter:UInt = 0xFFFFFFFE;

	public static function arithmetic():Void {
		for (a in values)
			for (b in values) {
				Say.that(a + b);
				Say.that(a - b);
				Say.that(a * b);
			}
	}

	public static function quotients():Void {
		for (a in values)
			for (b in values)
				if (b != 0) {
					Say.that('' + (a / b));
					Say.that(a % b);
				}
	}

	public static function comparisons():Void {
		for (a in values)
			for (b in values)
				Say.that([a > b, a >= b, a < b, a <= b, a == b, a != b]);
	}

	public static function bits():Void {
		for (a in values) {
			Say.that(~a);
			for (b in values)
				Say.that([a & b, a | b, a ^ b]);
			for (n in [0, 1, 4, 31])
				Say.that([a << n, a >> n, a >>> n]);
		}
	}

	public static function withInts():Void {
		for (a in values)
			for (b in ints) {
				Say.that([a + b, b + a, a - b, a * b, b * a]);
				Say.that([a == b, a != b, b == a]);
				Say.that([a & b, a | b, a ^ b]);
			}
	}

	public static function withFloats():Void {
		for (a in values)
			for (b in floats) {
				Say.that(['' + (a + b), '' + (b + a), '' + (a - b), '' + (a * b), '' + (b * a), '' + (a / b)]);
				Say.that([a > b, a >= b, a < b, a <= b, b > a, b >= a, b < a, b <= a]);
			}
	}

	/** Small whole numbers, which hxcpp keeps no differently from an `Int` when a value has no type. */
	public static function withWrittenFloats():Void {
		for (a in values) {
			Say.that([a > 1.0, a >= 1.0, a < 1.0, a <= 1.0, a > -1.0, a >= -1.0, a < -1.0, a <= -1.0]);
			Say.that([1.0 < a, -1.0 < a, 1.0 >= a, -1.0 >= a, (-1.0) > a]);
			Say.that(['' + (a + 1.0), '' + (a - 2.0), '' + (a * 3.0), '' + (a / -1.0 + 0.5), '' + (a % 3.0), '' + (-1.0 - a)]);
		}
	}

	/** HashLink takes 0xFFFFFFFF and 4294967295.0 for different numbers. */
	@:judges(eval, cpp)
	public static function equalToFloats():Void {
		for (a in values) {
			Say.that([a == 1.0, a == -1.0, a != 1.0, a != -1.0, -1.0 == a]);
			for (b in floats)
				Say.that([a == b, a != b, b == a]);
		}
	}

	public static function texts():Void {
		for (a in values) {
			Say.that('' + a);
			Say.that('$a and ${a + 1}');
			Say.that('x' + a + 'y');
		}
	}

	public static function intoFloat():Void {
		for (a in values) {
			var f:Float = a;
			Say.that('' + f);
			Say.that('' + half(a));
			var list:Array<Float> = [a, 0.5];
			Say.that('' + list[0]);
		}
	}

	static function half(f:Float):Float {
		return f / 2;
	}

	public static function intoInt():Void {
		for (a in values) {
			var i:Int = a;
			Say.that(i);
			Say.that(i > 0);
			Say.that(plain(a));
		}
	}

	static function plain(i:Int):Int {
		return i >> 1;
	}

	public static function steps():Void {
		for (a in values) {
			var u:UInt = a;
			Say.that([u++, u, ++u, u--, --u, u]);
			u += 5;
			Say.that('' + u);
			u -= 7;
			Say.that('' + u);
			u *= 3;
			Say.that('' + u);
			u &= 0xF0F0F0F0;
			Say.that('' + u);
			u |= 9;
			u ^= 0xFF;
			Say.that('' + u);
			u <<= 3;
			Say.that('' + u);
			u >>= 2;
			Say.that('' + u);
			u %= 1000;
			Say.that('' + u);
		}
	}

	public static function places():Void {
		counter++;
		Say.that('' + counter);
		counter += 3;
		Say.that('' + counter);
		counter = 0xFFFFFFFE;

		var held:Unsigned = new Unsigned(0xFFFFFFF0);
		held.count += 1;
		Say.that('' + held.count);
		Say.that(held.count > 5);
		Say.that('' + held.twice());

		var record:{n:UInt} = {n: 0xFFFFFFFF};
		Say.that('' + record.n);
		Say.that(record.n > 1);

		var byKey:Map<String, UInt> = ['a' => 0xFFFFFFFF];
		var read:UInt = byKey['a'];
		Say.that('' + read);

		Say.that('' + given());
		Say.that('' + given(7));
		Say.that('' + (function(u:UInt):UInt return u + 1)(0xFFFFFFFE));
	}

	static function given(u:UInt = 0xFFFFFFFD):UInt {
		return u + 1;
	}

	public static function asIndex():Void {
		var list:Array<String> = ['a', 'b', 'c'];
		var at:UInt = 1;
		Say.that(list[at]);
		list[at] = 'z';
		Say.that(list);
		var end:UInt = 3;
		Say.that([for (i in 0...end) i]);
		Say.that(switch (at) {
			case 0: 'none';
			case 1: 'one';
			case _: 'more';
		});
	}

	var count:UInt;

	function new(n:UInt) {
		count = n;
	}

	function twice():UInt {
		return count * 2;
	}
}
