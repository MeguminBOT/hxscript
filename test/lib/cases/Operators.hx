package cases;

import Corpus.Check;

/** Operators, their order, and statements used as values. */
class Operators {
	/** A number of every kind as a field. */
	static inline final TILL:String = 'class Till { public var i:Int = 7; public var j:Int = -3; public var z:Int = 0; public var g:Int = 2147483647; '
		+ 'public var n:Null<Int> = 4; public var d:Dynamic = 3; public function new() {} }';

	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('and or short circuit',
			'var n = 0; function f(v:Bool):Bool { n++; return v; } var r = f(false) && f(true) || f(true); return r + ":" + n;',
			'true:2');
		check('nested ternary',
			'function f(n:Int):String return n < 0 ? "neg" : n == 0 ? "zero" : "pos"; return f(-1) + f(0) + f(1);',
			'negzeropos');
		check('assignment as a value', 'var a = 0; var b = 0; a = b = 3; return a + b;', '6');
		check('assignment inside a condition',
			'var v = 0; var s = 0; var a = [3, 2, 1, 0]; var i = 0; while ((v = a[i++]) != 0) s += v; return s;', '6');
		check('null coalescing', 'var a:Null<Int> = null; return (a ?? 5) + (a ?? 1);', '6');
		check('null coalescing keeps false and zero',
			'var a:Null<Bool> = false; var b:Null<Int> = 0; return (a ?? true) + "," + (b ?? 9);', 'false,0');
		check('null coalescing is lazy',
			'var n = 0; function f():Int { n++; return 1; } var a:Null<Int> = 4; var r = a ?? f(); return r + ":" + n;',
			'4:0');
		check('null coalescing chained',
			'var a:Null<String> = null; var b:Null<String> = null; return a ?? b ?? "c";', 'c');
		check('null coalescing assignment', 'var a:Null<Int> = null; a ??= 3; a ??= 9; return a;', '3');
		check('null coalescing assignment on a field',
			'var o:{v:Null<Int>} = {v: null}; o.v ??= 4; o.v ??= 5; return o.v;', '4');
		check('safe navigation on null', 'var o:Null<{v:Int}> = null; return o?.v == null;', 'true');
		check('safe navigation chain', 'var o:Null<{a:{b:String}}> = null; return (o?.a.b ?? "none");', 'none');
		check('safe navigation call',
			'var s:Null<String> = null; var t:Null<String> = "ab"; return (s?.toUpperCase() ?? "-") + (t?.toUpperCase() ?? "-");',
			'-AB');
		check('text comparison', 'return ["a" < "b", "b" > "abc", "a" <= "a", "Z" < "a"].join(",");',
			'true,true,true,true');
		check('block as a value', 'var x = { var a = 1; a + 2; }; return x;', '3');
		check('if as a value', 'var a = 5; var s = if (a > 3) "big" else "small"; return s;', 'big');
		check('switch as a value', 'var a = 2; return switch (a) { case 1: "one"; case 2: "two"; default: "many"; };',
			'two');
		check('try as a value',
			'function f(b:Bool):Int return try { if (b) throw "x"; 1; } catch (e:String) 2; return f(true) * 10 + f(false);',
			'21');
		check('evaluation order of operands',
			'var log = ""; function f(n:Int):Int { log += n; return n; } var r = f(1) + f(2) * f(3); return r + ":" + log;',
			'7:123');
		check('evaluation order of arguments',
			'var log = ""; function f(n:Int):Int { log += n; return n; } function g(a:Int, b:Int, c:Int):Int return a; g(f(3), f(1), f(2)); return log;',
			'312');
		check('evaluation order of an array literal', 'var i = 0; var a = [i++, i++, i++]; return a.join(",");',
			'0,1,2');
		check('evaluation order of an object literal',
			'var log = ""; function f(n:Int):Int { log += n; return n; } var o = {b: f(1), a: f(2)}; return log + o.a + o.b;',
			'1221');
		check('type check expression', 'var x = (3 : Float); return x / 2;', '1.5');
		check('is operator',
			'var a:Dynamic = "s"; var b:Dynamic = 3; return [a is String, b is Int, b is Float, b is String, null is String].join(",");',
			'true,true,true,false,false');
		check('not binds tighter than and', 'var a = false; var b = true; return !a && b;', 'true');
		check('comparison before logic', 'var a = 3; return a > 2 && a < 4 || a == 9;', 'true');
		check('in place text append', 'var s = "a"; s += 1; s += true; s += null; return s;', 'a1truenull');
		check('increment on a map entry', 'var m = ["a" => 1]; m["a"]++; m["a"] += 5; return m["a"];', '7');
		check('compound on a nested field', 'var o = {p: {n: 1}}; o.p.n += 4; o.p.n *= 3; return o.p.n;', '15');
		check('arrow of a block', 'var f = (a:Int) -> { var b = a * 2; b + 1; }; return f(4);', '9');
		check('null assignment leaves its right side alone',
			'var n = 0; function f():Int { n++; return 9; } var a:Null<Int> = 4; a ??= f(); var b:Null<Int> = null; b ??= f(); return a + ":" + b + ":" + n;',
			'4:9:1');
		check('shift to the left by a count beyond the bits',
			'var i:Int = 7; var j:Int = -3; var z:Int = 0; var g:Int = 2147483647; return [i << j, i << g, j << j, j << g, z << j, z << g, g << j, g << g].join(",");',
			'-536870912,-2147483648,-1610612736,-2147483648,0,0,-536870912,-2147483648');
		check('shift to the left by a count beyond the bits, fields', 'var t = new Till(); return [t.i << t.g, t.z << t.j, t.g << t.g, t.n << t.g, t.d << t.j].join(",");',
			'-2147483648,0,-2147483648,0,1610612736', '', TILL);
		check('shift to the left by a count beyond the bits, no plain Int',
			'var n:Null<Int> = 4; var d:Dynamic = 3; var j:Int = -3; var g:Int = 2147483647; return [n << j, n << g, d << j, d << g].join(",");',
			'-2147483648,0,1610612736,-2147483648');
		check('shift to the right by a count beyond the bits',
			'var i:Int = 7; var j:Int = -3; var z:Int = 0; var g:Int = 2147483647; return [i >> j, i >> g, j >> j, j >> g, z >> j, z >> g, g >> j, g >> g].join(",");',
			'0,0,-1,-1,0,0,3,0');
		check('shift to the right by a count beyond the bits, fields', 'var t = new Till(); return [t.i >> t.g, t.z >> t.j, t.g >> t.g, t.n >> t.g, t.d >> t.j].join(",");',
			'0,0,0,0,0', '', TILL);
		check('shift to the right by a count beyond the bits, no plain Int',
			'var n:Null<Int> = 4; var d:Dynamic = 3; var j:Int = -3; var g:Int = 2147483647; return [n >> j, n >> g, d >> j, d >> g].join(",");',
			'0,0,0,0');
		check('shift to the right without the sign by a count beyond the bits',
			'var i:Int = 7; var j:Int = -3; var z:Int = 0; var g:Int = 2147483647; return [i >>> j, i >>> g, j >>> j, j >>> g, z >>> j, z >>> g, g >>> j, g >>> g].join(",");',
			'0,0,7,1,0,0,3,0');
		check('shift to the right without the sign by a count beyond the bits, fields', 'var t = new Till(); return [t.i >>> t.g, t.z >>> t.j, t.g >>> t.g, t.n >>> t.g, t.d >>> t.j].join(",");',
			'0,0,0,0,0', '', TILL);
		check('shift to the right without the sign by a count beyond the bits, no plain Int',
			'var n:Null<Int> = 4; var d:Dynamic = 3; var j:Int = -3; var g:Int = 2147483647; return [n >>> j, n >>> g, d >>> j, d >>> g].join(",");',
			'0,0,0,0');
	}
}
