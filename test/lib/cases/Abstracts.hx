package cases;

import Corpus.Check;

/** Abstracts a script declares. */
class Abstracts {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('abstract with methods', 'var m:Meters = new Meters(2.5); return m.twice() + m.raw();', '7.5', '', '
			abstract Meters(Float) { public inline function new(v:Float) this = v; public function twice():Float return this * 2; public function raw():Float return this; }
		');
		check('implicit from and to', 'var m:M = 3; var n:Int = m; return n + 1;', '4', '',
			'abstract M(Int) from Int to Int {}');
		check('from and to functions', 'var c:C = "7"; var s:String = c; return s + c.v();', '<7>7', '', '
			abstract C(Int) { function new(v:Int) this = v; public function v():Int return this; @:from static function ofText(s:String):C return new C(Std.parseInt(s)); @:to function text():String return "<" + this + ">"; }
		');
		check('binary operators',
			'var a = new V(1, 2); var b = new V(3, 4); var c = a + b; var d = a * 3; return c.show() + d.show() + (a == b) + (a == new V(1, 2));',
			'4/6;3/6;falsetrue', '', '
			abstract V({x:Int, y:Int}) { public function new(x:Int, y:Int) this = {x: x, y: y}; public function show():String return this.x + "/" + this.y + ";"; @:op(A + B) function add(o:V):V return new V(this.x + o.x(), this.y + o.y()); @:op(A * B) function mul(k:Int):V return new V(this.x * k, this.y * k); @:op(A == B) function eq(o:V):Bool return this.x == o.x() && this.y == o.y(); public function x():Int return this.x; public function y():Int return this.y; }
		');
		check('static operator functions',
			'var a:N = 4; var b:N = 5; return ((a + b) : Int) + ((a - b) : Int) + (a < b ? 100 : 0);', '130', '', '
			abstract N(Int) from Int to Int { @:op(A + B) static function add(a:N, b:N):N return (a : Int) + (b : Int) + 1; @:op(A - B) static function sub(a:N, b:N):N return (a : Int) * (b : Int); @:op(A < B) static function lt(a:N, b:N):Bool return (a : Int) < (b : Int); }
		');
		check('unary operators', 'var a:N = 4; var b = -a; return (b : Int) + ((!a) ? 1000 : 0);', '960', '',
			'abstract N(Int) from Int to Int { @:op(-A) function neg():N return this * -10; @:op(!A) function not():Bool return this == 4; }');
		check('increment operator', 'var a:N = 4; a++; ++a; return (a : Int);', '114', '', '
			abstract N(Int) from Int to Int { @:op(A++) public inline function inc():N return this += 10; @:op(++A) public inline function pre():N return this += 100; }
		');
		check('array access', 'var g = new G(); g[2] = "x"; g[1] = "y"; return g[2] + g[1] + g[0];', 'xy-', '', '
			abstract G(Map<Int, String>) { public function new() this = new Map(); @:arrayAccess function get(i:Int):String return this.exists(i) ? this[i] : "-"; @:arrayAccess function set(i:Int, v:String):String { this[i] = v; return v; } }
		');
		check('forward', 'var a = new A([1, 2]); a.push(3); return a.length + a.sum();', '9', '', '
			@:forward(push, length) abstract A(Array<Int>) { public function new(a:Array<Int>) this = a; public function sum():Int { var s = 0; for (v in this) s += v; return s; } }
		');
		check('enum abstract of ints',
			'var c:Col = Green; return (c : Int) + (Blue : Int) * 10 + (c == Green ? 100 : 0);', '121', '',
			'enum abstract Col(Int) to Int { var Red; var Green; var Blue; }');
		check('enum abstract of text', 'var k = Key.Up; return k + "," + Key.Down;', 'Up,dn', '',
			'enum abstract Key(String) to String { var Up; var Down = "dn"; }');
		check('enum abstract from a value', 'var c:Col = 2; return c == Blue;', 'true', '',
			'enum abstract Col(Int) from Int { var Red; var Green; var Blue; }');
		check('abstract over a class', 'var w:W = new W(new I(4)); return w.n + w.more();', '44', '', '
			class I { public var n:Int; public function new(n:Int) this.n = n; }
			@:forward abstract W(I) { public function new(i:I) this = i; public function more():Int return this.n * 10; }
		');
		check('abstract static members', 'return A.make(3).v() + A.K;', '106', '', '
			abstract A(Int) { public static inline var K = 100; function new(v:Int) this = v; public static function make(v:Int):A return new A(v * 2); public function v():Int return this; }
		');
		check('abstract property', 'var a = new A(4); a.half = 10; return a.half + a.v();', '30', '', '
			abstract A(Int) { public var half(get, set):Int; public function new(v:Int) this = v; public function v():Int return this; function get_half():Int return Std.int(this / 2); inline function set_half(n:Int):Int { this = n * 2; return n; } }
		');
		check('abstract in an array',
			'var l:Array<M> = [1, 2]; l.push(3); var s = 0; for (m in l) s += m.dbl(); return s;', '12', '',
			'abstract M(Int) from Int { public function dbl():Int return this * 2; }');
		check('abstract as an argument', 'function f(m:M):Int return m.dbl(); return f(4) + f(5);', '18', '',
			'abstract M(Int) from Int { public function dbl():Int return this * 2; }');
		check('abstract field set through this', 'var c = new C(1); c.inc(); c.inc(); return c.v();', '3', '',
			'abstract C(Int) { public function new(v:Int) this = v; public inline function inc():Void this++; public function v():Int return this; }');
		check('callable abstract', 'var f:F = new F(function(n) return n + 1); return f(4);', '5', '',
			'@:callable abstract F(Int->Int) { public function new(f:Int->Int) this = f; }');
		check('field access operator', 'var o = new O(); o.name = "x"; return o.name + o.other;', 'x?other', '', '
			abstract O(Map<String, String>) { public function new() this = new Map(); @:op(a.b) function read(n:String):String return this.exists(n) ? this[n] : "?" + n; @:op(a.b) function write(n:String, v:String):String return this[n] = v; }
		');
		check('compound writes through array access',
			'var g = new G(); g[1] = 4; g[1] += 2; g[1]++; return g[1] + "," + g[1]++ + "," + g[1];', '7,7,8', '', '
			abstract G(Array<Int>) { public function new() this = [0, 0]; @:arrayAccess inline function get(i:Int):Int return this[i]; @:arrayAccess inline function set(i:Int, v:Int):Int return this[i] = v; }
		');
		check('call operator', 'var f = new F(3); return f(4) + ":" + f(5);', '12:15', '',
			'abstract F(Int) { public function new(n:Int) this = n; @:op(a()) function call(n:Int):Int return this * n; }');
		check('constructor forwarded', 'var b = new B(4); return b.n;', '4', '', '
			class C { public var n:Int; public function new(n:Int) this.n = n; }
			@:forward @:forward.new abstract B(C) {}
		');
		check('statics forwarded', 'return B.make(2) + B.own;', '14', '', '
			class C { public static function make(n:Int):Int return n * 2; }
			@:forwardStatics(make) abstract B(C) { public static inline var own = 10; }
		');
	}
}
