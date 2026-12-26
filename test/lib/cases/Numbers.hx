package cases;

import Corpus.Check;

/** Whole numbers, fractions, their limits and the operators on them. */
class Numbers {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('int add wraps', 'var a = 2147483647; return a + 1;', '-2147483648');
		check('int multiply wraps', 'var a = 123456789; return a * 1000;', '-1097262584');
		check('int negate wraps', 'var a = -2147483648; return -a;', '-2147483648');
		check('int subtract wraps', 'var a = -2147483648; return a - 1;', '2147483647');
		check('int increment wraps', 'var a = 2147483647; a++; return a;', '-2147483648');
		check('int compound add wraps', 'var a = 2147483647; a += 5; return a;', '-2147483644');
		check('int field add wraps', 'n += 5; return n;', '-2147483644', 'static var n:Int = 2147483647;');
		check('shift left to the sign bit', 'return 1 << 31;', '-2147483648');
		check('shift by more than the width', 'var n = 33; return 1 << n;', '2');
		check('shift right keeps the sign', 'var a = -17; return a >> 2;', '-5');
		check('unsigned shift right', 'var a = -1; return a >>> 28;', '15');
		check('unsigned shift by zero', 'var a = -5; return a >>> 0;', '-5');
		check('bitwise precedence', 'return 5 & 3 | 8 ^ 2;', '11');
		check('bitwise complement', 'var a = 5; return ~a;', '-6');
		check('modulo keeps the sign', 'var a = -7; var b = 7; return [a % 3, b % -3].join(",");', '-1,1');
		check('float modulo', 'var a = 7.5; return a % 2;', '1.5');
		check('division is a float', 'var a = 7; return a / 2;', '3.5');
		check('whole division equals an int', 'var a = 6; return a / 2 == 3;', 'true');
		check('Std.int truncates', 'return [Std.int(2.9), Std.int(-2.9)].join(",");', '2,-2');
		check('Math.round halves', 'return [Math.round(2.5), Math.round(-2.5), Math.round(-0.5)].join(",");', '3,-2,0');
		check('Math floor and ceil',
			'return [Math.floor(-1.5), Math.ceil(-1.5), Math.floor(1.5), Math.ceil(1.2)].join(",");', '-2,-1,1,2');
		check('NaN comparisons', 'var n = Math.NaN; return [n == n, n != n, n < 1, n > 1, Math.isNaN(n)].join(",");',
			'false,true,false,false,true');
		check('infinity',
			'var z = 0.0; return [1 / z == Math.POSITIVE_INFINITY, -1 / z == Math.NEGATIVE_INFINITY, Math.isFinite(1 / z)].join(",");',
			'true,true,false');
		check('hex literals', 'return 0xFF + 0x10;', '271');
		check('hex literal with the high bit', 'return 0xFFFFFFFF;', '-1');
		check('digit separators', 'return 1_000_000 + 1_0;', '1000010');
		check('int suffix', 'return 12i32 + 1;', '13');
		check('float suffix', 'return 12f64 + 0.5;', '12.5');
		check('int64 suffix', 'var x = 5000000000i64; return haxe.Int64.toStr(x);', '5000000000');
		check('exponent literals', 'return 1e3 + 1.5e1;', '1015');
		check('float literals without a digit', 'return .5 + 1.;', '1.5');
		check('number then text', 'return 1 + 2 + "a" + 1 + 2;', '3a12');
		check('text then number', 'return "" + 1 + 2;', '12');
		check('parseInt forms',
			'return [Std.parseInt("12abc"), Std.parseInt("0x1F"), Std.parseInt("-5"), Std.parseInt(" 7"), Std.parseInt("x")].join(",");',
			'12,31,-5,7,null');
		check('parseFloat forms',
			'return [Std.parseFloat("3.5"), Std.parseFloat("2.5e2"), Std.parseFloat("-1.5x")].join(",");',
			'3.5,250,-1.5');
		check('int equals float', 'var a = 3; var b = 3.0; return a == b;', 'true');
		check('float compound divide', 'var x:Float = 7; x /= 2; return x;', '3.5');
		check('bitwise compound', 'var a = 6; a |= 1; a &= 5; a ^= 2; a <<= 2; a >>= 1; a >>>= 1; return a;', '7');
		check('modulo compound', 'var a = 17; a %= 5; return a;', '2');
		check('min and max', 'return Math.max(1, 2) + Math.min(3, 4);', '5');
		check('uint compares unsigned', 'var u:UInt = -1; return u > 5;', 'true');
		check('uint as float', 'var u:UInt = 0xFFFFFFFF; var f:Float = u; return f;', '4294967295');
		check('uint to text', 'var u:UInt = 0xFFFFFFFF; return "" + u;', '4294967295');
		check('int64 add',
			'var a = haxe.Int64.make(1, 0); var b = haxe.Int64.ofInt(5); return haxe.Int64.toStr(a + b);',
			'4294967301');
		check('int64 multiply and modulo',
			'var a:haxe.Int64 = 100000; var b = a * a; return haxe.Int64.toStr(b) + "," + haxe.Int64.toInt(b % 7);',
			'10000000000,4');
		check('int64 compare', 'var a:haxe.Int64 = 3; var b:haxe.Int64 = 4; return [a < b, a == b, a > b].join(",");',
			'true,false,false');
		check('pre and post increment', 'var a = 5; var b = a++ + ++a; return a + "," + b;', '7,12');
		check('unary precedence', 'var a = 3; return -a * 2 + ~a;', '-10');
		check('index evaluated once in a compound',
			'var a = [1, 2, 3]; var i = 0; a[i++] += 10; return a.join(",") + ":" + i;', '11,2,3:1');
		check('index evaluated once in an increment',
			'var a = [1, 2, 3]; var i = 0; a[i++]++; return a.join(",") + ":" + i;', '2,2,3:1');
		check('decrement in a condition', 'var n = 3; var s = ""; while (n-- > 0) s += n; return s + "|" + n;',
			'210|-1');
		check('int stays an int through a function',
			'function half(v:Int):Int return v >> 1; return half(9) + half(3);', '5');
		check('float parameter given an int', 'function f(v:Float):Float return v / 4; return f(3);', '0.75');
		check('abs of ints and floats', 'return [Math.abs(-3), Math.abs(-2.5)].join(",");', '3,2.5');
		check('large numbers without a type are compared by value',
			'var a:Dynamic = 100000; var b:Dynamic = 100000; var c:Dynamic = 100000.0; var d:Dynamic = 100000.5; return [a == b, a == c, a != d, a < d, c >= b].join(",");',
			'true,true,true,true,true');
		check('large numbers without a type are found in an array',
			'var l:Array<Dynamic> = [100000, 0.5, "100000", -7]; var a:Dynamic = 50000 * 2; var h:Dynamic = 1.0 / 2; return l.indexOf(a) + "," + l.contains(h) + "," + l.indexOf("100000") + "," + l.remove(a) + l.length;',
			'0,true,2,true3');
		check('trigonometry',
			'return Math.round(Math.sin(Math.PI / 2) * 100) + Math.round(Math.cos(0) * 10) + Math.round(Math.atan2(1, 1) * 100);',
			'189');
		check('pow and sqrt', 'return Math.pow(2, 10) + Math.sqrt(81);', '1033');
	}
}
