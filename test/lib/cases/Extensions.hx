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
		check('an extension of an abstract makes others and leaves its own as it was',
			'var c:Cents = 5; c.doubled(); var l = [c]; l[0].doubled(); C.sc.doubled(); var d:Cents = 1; d.grow(3); d.more(); return c.show() + l[0].show() + C.sc.show() + d.show();',
			'c500c500c500c103', '', '
			using world.T.X;
			class C { public static var sc:Cents = 5; }
			class X { public static function doubled(c:Cents):Cents return c + c; }
			abstract Cents(Int) {
				public inline function new(v:Int) this = v;
				@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
				@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
				public inline function grow(by:Int):Cents { this += by; return new Cents(this); }
				public function more():Cents return new Cents(this * 2);
				public function show():String return "c" + this;
				public function raw():Int return this;
			}
		');
		check('extension by metadata', 'return A.text() + B(2).text();', 'A:0B:1', '', '
			@:using(world.T.Tools) enum E { A; B(n:Int); }
			class Tools { public static function text(e:E):String return e.getName() + ":" + e.getIndex(); }
		');
	}
}
