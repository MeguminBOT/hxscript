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
		check('operators chosen by type', 'var a = new D(9); return (a - 7).v() + (a - "x");', '29x', '', '
			abstract D(Int) { public function new(v:Int) this = v; @:op(A - B) function less(n:Int):D return new D(this - n); @:op(A - B) function cut(s:String):String return this + s; public function v():Int return this; }
		');
		check('operator within its own function', 'var a:N = 4; var b:N = 5; return ((a + b) : Int);', '10', '',
			'abstract N(Int) from Int to Int { @:op(A + B) public function add(o:N):N return this + o + 1; }');
		check('unequal without an operator of its own', 'var a = new E(1); var b = new E(2); return (a == b) + "," + (a != b);', 'true,true', '',
			'abstract E(Int) { public function new(v:Int) this = v; @:op(A == B) function same(o:E):Bool return true; }');
		check('comparisons that answer a text', 'var a = new Q("a"); var b = new Q("b"); return [a == b, a != b, a < b, a >= 5].join(";");',
			'a = b;a <> b;a < b;a >= 5', '', '
			abstract Q(String) {
				public function new(v:String) this = v;
				@:op(A == B) function same(o:Q):String return this + " = " + o.text();
				@:op(A != B) function other(o:Q):String return this + " <> " + o.text();
				@:op(A < B) function less(o:Q):String return this + " < " + o.text();
				@:op(A >= B) function least(n:Int):String return this + " >= " + n;
				public function text():String return this;
			}
		');
		check('commutative operator', 'var s = new S("ab"); return (s * 2) + "," + (3 * s);', 'abab,ababab', '', '
			abstract S(String) { public function new(v:String) this = v; @:commutative @:op(A * B) function times(n:Int):String { var r = ""; for (i in 0...n) r += this; return r; } }
		');
		check('operand converted for a static operator', 'var a:A = 4; return (a - 7) + ":" + (7 - a);', '33:66', '', '
			abstract A(Int) from Int { @:op(A - B) static function sub(a:A, b:A):Int return a.v() * 10 - b.v(); public function v():Int return this; }
		');
		check('operators without a body', 'var a:B = 1; var b:B = 6; return (a | b).v() + ":" + ((a | b) & 3).v();', '7:3', '', '
			abstract B(Int) from Int { @:op(A | B) function or(o:B):B; @:op(A & B) static function and(a:B, b:B):B; public function v():Int return this; }
		');
		check('compound operator of its own', 'var p = new P(1); p += 2; return p.v();', '21', '', '
			abstract P(Int) { public function new(v:Int) this = v; @:op(A += B) public inline function plus(n:Int):P { this += n * 10; return new P(this); } public function v():Int return this; }
		');
		check('own members named bare', 'var q = new Q(8); q.four(); return q.v() + ":" + q.both();', '32:24', '', '
			abstract Q(Int) {
				public var half(get, never):Int;
				public function new(v:Int) this = v;
				function get_half():Int return Std.int(this / 2);
				public function quarter():Int return Std.int(half / 2);
				public function both():Int return half + quarter();
				public inline function twice():Void this = this * 2;
				public inline function four():Void { twice(); twice(); }
				public function v():Int return this;
			}
		');
		check('text of an abstract',
			'var t = new X(1); var u = new U(2); var w = new W(3); return "" + t + u + w + ";" + Std.string(t) + Std.string(u) + Std.string(w);',
			'<1>[2]3;<1>23', '', '
			abstract X(Int) { public function new(v:Int) this = v; public function toString():String return "<" + this + ">"; }
			abstract U(Int) { public function new(v:Int) this = v; @:to public function text():String return "[" + this + "]"; }
			abstract W(Int) { public function new(v:Int) this = v; }
		');
		check('argument converted once', 'function f(c:C):Int return c.v(); var c = C.ofInt(5); return f(4) + ":" + f("abc") + ":" + f(c);',
			'8:3:10', '', '
			abstract C(Int) { inline function new(v:Int) this = v; @:from public static function ofInt(v:Int):C return new C(v * 2); @:from static function ofText(s:String):C return new C(s.length); public function v():Int return this; }
		');
		check('optional argument of an abstract',
			'function f(n:Int, ?m:M):Int return n + (m == null ? 100 : m.dbl()); return f(1) + f(1, 4);', '110', '',
			'abstract M(Int) from Int { public function dbl():Int return this * 2; }');
		check('abstract in a map',
			'var m:Map<String, M> = ["a" => 4, "b" => 5]; var s = 0; for (v in m) s += v.dbl(); for (k => v in m) s += v.dbl(); return s + m["a"].dbl();',
			'44', '', 'abstract M(Int) from Int { public function dbl():Int return this * 2; }');
		check('method changing a field and an element',
			'var h = new H(); h.c.inc(); h.c.inc(); var a = [new K(5)]; a[0].inc(); return h.c.v() + ":" + a[0].v();', '3:6', '', '
			class H { public var c:K; public function new() c = new K(1); }
			abstract K(Int) { public inline function new(v:Int) this = v; public inline function inc():Void this++; public function v():Int return this; }
		');
		check('abstract kept as Dynamic', 'var d:Dynamic = new K(5); return (d + 1) + ":" + (d == 5);', '6:true', '',
			'abstract K(Int) { public function new(v:Int) this = v; }');
		check('members of an enum abstract', 'var c = Green; return c.next() + c.name + Blue.name + Red.next();', '3c2c32', '', '
			enum abstract Col(Int) { var Red = 1; var Green; var Blue; public var name(get, never):String; public function next():Int return this + 1; function get_name():String return "c" + this; }
		');
		check('values following written ones',
			'return [(A : Int), (B : Int), (C : Int), (D : Int), (E : Int), (F : Int)].join(",");', '5,6,16,7,-3,-2', '',
			'enum abstract V(Int) to Int { var A = 5; var B; var C = 1 << 4; var D; var E = -3; var F; }');
		check('flags of an enum abstract',
			'var f:Flag = One | Four; return (f & Two) + ":" + (f & Four) + ":" + (f << 1) + ":" + (f ^ One);', '0:4:10:4', '',
			'enum abstract Flag(Int) from Int to Int { var One = 1; var Two = 2; var Four = 4; }');
		check('index counted once where a property changes a value',
			'var a = [new V()]; var i = 0; var r = a[i++].prop += 2; return r + "," + i;', '2,1', '', '
			abstract V(Int) { public var prop(get, set):Int; public inline function new() this = 0; inline function get_prop():Int return this; inline function set_prop(v:Int):Int return this = v; }
		');
		check('constructor of the enum underneath where the abstract is meant',
			'return S.show(Some(4)) + S.show(None);', 'some4none', '', '
			abstract Maybe(haxe.ds.Option<Int>) from haxe.ds.Option<Int> { public function text():String return switch (this) { case Some(v): "some" + v; case None: "none"; } }
			class S { public static function show(m:Maybe):String return m.text(); }
		');
		check('typedef of an abstract',
			'var t:Tint = 0xFF0000; var s:{t:Tint} = {t: 0x110000}; return t.red + "," + s.t.red;', '255,17', '', '
			abstract Color(Int) from Int to Int { public var red(get, never):Int; function get_red():Int return (this >> 16) & 255; }
			typedef Tint = Color;
		');
		check('statics with names a library could use itself',
			'A.pack = 4; return [A.name(), A.from(2), A.path, A.create(1), A.init + "", A.pack + "", A.module(), M.name, M.module, "" + (E.name == E.name), Type.enumConstructor(E.path(2))].join(",");',
			'an,af2,ap,ac1,5,4,am,mn,mm,true,path', '', '
			abstract A(Int) {
				public static function name() return "an";
				public static function from(n:Int) return "af" + n;
				public static var path = "ap";
				public static function create(n:Int) return "ac" + n;
				public static inline var init = 5;
				public static var pack = 1;
				public static function module() return "am";
			}
			enum E { name; path(n:Int); }
			enum abstract M(String) to String { var name = "mn"; var module = "mm"; }
		');
		check('operators told where they stand',
			'var a = new A(3); return [a[1], a[1] = 2, a.x, a.x = "y", a(), a + 1].join(",");', 'get,set,read,write,call,add', '', '
			abstract A(Int) {
				public function new(v:Int) this = v;
				@:op([]) function get(i:Int, ?p:haxe.PosInfos):String return p == null ? "nowhere" : "get";
				@:op([]) function set(i:Int, v:Int, ?p:haxe.PosInfos):String return p == null ? "nowhere" : "set";
				@:op(a.b) function read(f:String, ?p:haxe.PosInfos):String return p == null ? "nowhere" : "read";
				@:op(a.b) function write(f:String, v:String, ?p:haxe.PosInfos):String return p == null ? "nowhere" : "write";
				@:op(a()) function call(?p:haxe.PosInfos):String return p == null ? "nowhere" : "call";
				@:op(A + B) function add(n:Int, ?p:haxe.PosInfos):String return p == null ? "nowhere" : "add";
			}
		');
		check('static of an abstract written from outside',
			'C.count = 5; C.more(); return C.count;', '6', '',
			'abstract C(Int) { public static var count:Int = 1; public static function more():Void count++; }');
		check('kept by a structure in a list',
			'var l = [{c: new C(5)}, {c: new C(6)}]; return [for (e in l) e.c.twice()].join(",");', '10,12', '',
			'abstract C(Int) { public function new(v:Int) this = v; public function twice():Int return this * 2; }');
	}
}
