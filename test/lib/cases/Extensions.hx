package cases;

import Corpus.Check;

/** Static extensions a script declares. */
class Extensions {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('static extension on numbers and text', 'return 3.dbl() + "ab".dup();', '6abab', '', '
			using world.T.X;
			class X { public static function dbl(n:Int):Int return n * 2; public static function dup(s:String):String return s + s; }
		');
		check('static extension on arrays', 'return [1, 2, 3].total() + ["a"].firstOr("z") + [].firstOr("z");', '6az',
			'', '
			using world.T.X;
			class X { public static function total(a:Array<Int>):Int { var s = 0; for (v in a) s += v; return s; } public static function firstOr<T>(a:Array<T>, d:T):T return a.length > 0 ? a[0] : d; }
		');
		check('static extension on a class', 'return new C().plus(3);', '4', '', '
			using world.T.X;
			class C { public var n = 1; public function new() {} }
			class X { public static function plus(c:C, k:Int):Int return c.n + k; }
		');
		check('a real method wins over an extension', 'return new C().f();', 'own', '', '
			using world.T.X;
			class C { public function new() {} public function f():String return "own"; }
			class X { public static function f(c:C):String return "ext"; }
		');
		check('static extension on null', 'var s:String = null; return s.orEmpty() + "x";', 'x', '', '
			using world.T.X;
			class X { public static function orEmpty(s:String):String return s == null ? "" : s; }
		');
		check('static extension as a value', 'var f = 3.add; return f(4);', '7', '', '
			using world.T.X;
			class X { public static function add(a:Int, b:Int):Int return a + b; }
		');
		check('static extension on a structure', 'return {n: 4}.up();', '5', '', '
			using world.T.X;
			class X { public static function up(o:{n:Int}):Int return o.n + 1; }
		');
		check('an error raised by an extension', 'try { return "x".refuse(); } catch (e:String) return e;',
			'refused x', '', '
			using world.T.X;
			class X { public static function refuse(s:String):String throw "refused " + s; }
		');
		check('an error raised by an extension of the host',
			'try { return "x".refuse(); } catch (e:String) return e;', 'refused x', '', '
			using hostnames.Util;
		');
		check('extension by metadata', 'return A.text() + B(2).text();', 'A:0B:1', '', '
			@:using(world.T.Tools) enum E { A; B(n:Int); }
			class Tools { public static function text(e:E):String return e.getName() + ":" + e.getIndex(); }
		');
	}
}
