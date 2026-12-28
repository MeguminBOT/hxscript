package twins.functions;

import twins.functions.Till;

/** Functions as values. */
class Handed {
	public static function methods():Void {
		Say.that({ var t = new Till(); var f = t.add; f(5); });
		Say.that({ var t = new Till(); var f = t.add; t.n = 20; f(5); });
		Say.that({ var t = new Low(); var f = t.add; f(5); });
		Say.that({ var t:Till = new Low(); var f = t.add; f(5); });
		Say.that(new Low().both());
		Say.that(new Low(3).inner()(2));
	}

	public static function kept():Void {
		Say.that({ var t = new Till(); t.f = t.add; t.f(1); });
		Say.that({ var t = new Till(); t.f = v -> v * v; t.f(7) + t.g(2); });
		Say.that({ var t = new Till(); t.g = v -> v - 1; t.g(2); });
		Say.that({ var t = new Till(); t.swap = v -> v * 100; t.swap(2); });
		Say.that({ var t = new Till(); var a = t.swap(1); t.swap = t.add; a + "," + t.swap(1); });
		Say.that({ var o = Till.sswap; Till.sswap = v -> v * 100; var r = Till.sswap(2); Till.sswap = o; r + "," + Till.sswap(2); });
	}

	public static function optional():Void {
		Say.that({ var t = new Till(); var f = t.opt; f(1) + f(1, 2) + f(1, 2, 4); });
		Say.that({ var t = new Till(); t.opt(1) + t.opt(1, null, 5) + t.opt(1, 2, 4); });
		Say.that({ var f = Till.sopt; f() + f("a") + f("a", false) + f("a", false, 2.5); });
		Say.that(Till.sopt(false) + Till.sopt("x", 2.5) + Till.sopt(1.5));
		Say.that({ var t = new Till(); t.rest(1) + t.rest(1, 2) + t.rest(1, 2, 3); });
		Say.that({ var t = new Till(); t.rest(1, ...[4, 5]); });
	}

	public static function given():Void {
		Say.that({ var f = Till.twice; Till.apply(f, 4) + Till.apply(Till.twice, 5) + Till.apply(v -> v + 1, 6); });
		Say.that(Till.all([Till.twice, Till.adder(3), v -> v * v], 5));
		Say.that({ var a = Till.adder(1); var b = Till.adder(10); a(1) + b(1); });
		Say.that({ var c = Till.counter(); c(); c(); var d = Till.counter(); d(); c() * 10 + d(); });
		Say.that({ var p = Till.pair(); p.inc(); p.inc(); var q = Till.pair(); q.inc(); p.get() + "," + q.get(); });
		Say.that(Till.late((a, ?b) -> a + ":" + b));
		Say.that(Till.late(function(a:Int, ?b:Int):String return a + ":" + (b ?? 7)));
		Say.that(Till.curry((a, b) -> a * 10 + b)(3)(4));
		Say.that({ var f = Till.curry((a, b) -> a - b)(3); f(1) + f(2); });
		Say.that({ var n = 0; Till.none(() -> n++); Till.none(() -> n += 5); n; });
		Say.that({ var n = 0; Till.none(function() { n = 3; }); n; });
		Say.that(Till.str(s -> s + s, "ab") + Till.str(StringTools.trim, " x "));
		Say.that({ var t = new Till(); var b = t.bump(); b(1); b(2); t.n; });
	}

	@:judges(eval, hl)
	public static function givenElsewhere():Void {
		Say.that(Till.gen(v -> v + 1, 5) + Till.gen(v -> v + "!", "a"));
	}

	public static function listening():Void {
		Say.that({ var t = new Till(); var b = t.me().bump(); b(5) + t.me().add(1); });
		Say.that({ var t = new Till(); var s = 0; t.on.push(v -> s += v); t.on.push(v -> s += v * 10); t.fire(2); s; });
	}

	public static function captured():Void {
		Say.that({ var t = new Till(); var s = ""; for (i in 0...3) t.on.push(v -> s += i + ":" + v + ","); t.fire(7); s; });
		Say.that({ var l = [for (i in 0...3) () -> i]; [for (f in l) f()].join(","); });
		Say.that({ var l = []; var i = 0; while (i < 3) { var j = i; l.push(() -> j); i++; }; [for (f in l) f()].join(","); });
		Say.that({ var l = []; var i = 0; while (i < 3) { l.push(() -> i); i++; }; [for (f in l) f()].join(","); });
		Say.that({ var l = []; for (s in ["a", "b"]) l.push(() -> s = s + "!"); l[0](); l[0]() + l[1](); });
		Say.that({ var x = 1; var f = () -> x; x = 2; f(); });
		Say.that({ var x = 1; var f = () -> { x++; return x; }; f(); f(); x; });
		Say.that({ var x = 1; var f = () -> { var x = 5; return x; }; f() + x; });
		Say.that({ var f = (x:Int) -> { x += 1; return x; }; var y = 3; f(y) + y; });
		Say.that({ function fact(n:Int):Int return n < 2 ? 1 : n * fact(n - 1); fact(5); });
	}

	public static function named():Void {
		Say.that({ var fib = null; fib = (n:Int) -> n < 2 ? n : fib(n - 1) + fib(n - 2); fib(10); });
		Say.that({ function a(n:Int):Int { function b(m:Int):Int return m + n; return b(1) * b(2); } a(3); });
		Say.that({ var f = function(a:Int, b:Int = 2):Int return a + b; f(1) + f(1, 5); });
		Say.that({ var f = (a, b) -> a + b; f(1, 2); });
		Say.that({ var f = (a:String, b:Int) -> a + b; f("x", 2); });
		Say.that({ var f = Till.twice.bind(4); f(); });
		Say.that({ var t = new Till(); var f = t.add.bind(4); t.n = 1; f(); });
	}

	public static function bound():Void {
		Say.that({ var t = new Till(); var f = t.opt.bind(_, 2, _); f(1, 9); });
		Say.that({ var t = new Till(); var f = t.opt.bind(1); f(); });
		Say.that({ var f = ((a:Int, b:Int) -> a - b).bind(_, 1); f(10); });
		Say.that({ var f = (() -> 5); f() + (() -> 6)(); });
		Say.that(((a:Int) -> a + 1)(2));
	}

	public static function called():Void {
		Say.that({ var o = {f: (a:Int) -> a + 1, n: 5}; o.f(o.n); });
		Say.that({ var o = {n: 5, f: null}; o.f = () -> o.n; o.n = 6; o.f(); });
		Say.that({ var m = ["a" => (v:Int) -> v + 1, "b" => Till.twice]; m["a"](5) + m["b"](5); });
		Say.that({ var m:Map<String, Int->Int> = []; m["x"] = v -> v * 5; m["x"](2) + m.get("x")(3); });
		Say.that({ var l = [Till.twice]; l[0](3) + l.pop()(4) + l.length; });
		Say.that({ var t = new Till(); Reflect.compareMethods(t.add, t.add) + "," + Reflect.compareMethods(t.add, new Till().add); });
		Say.that({ var f = Till.twice; (f == f) + "," + Reflect.isFunction(f) + "," + Reflect.isFunction(5); });
		Say.that({ var t = new Till(); Reflect.callMethod(t, t.add, [3]) + Reflect.callMethod(null, Till.twice, [3]); });
	}

	public static function compared():Void {
		Say.that({ var t = new Till(); Reflect.callMethod(t, Reflect.field(t, "add"), [3]); });
		Say.that({ var f:Dynamic = Till.twice; f(4); });
	}

	public static function reflected():Void {
		Say.that({ var f:Dynamic = {g: (a) -> a + "!"}; f.g("x"); });
		Say.that([1, 2, 3].map(Till.twice).join(","));
		Say.that([3, 1, 2].filter(v -> v > 1).map(v -> v * 10).join(","));
		Say.that({ var t = new Till(); [1, 2].map(t.add).join(","); });
		Say.that({ var l = [3, 1, 2]; l.sort((a, b) -> b - a); l.join(","); });
	}

	public static function library():Void {
		Say.that({ var l = ["b", "a"]; l.sort(Reflect.compare); l.join(","); });
		Say.that({ var l = [1, 2, 3, 4]; Lambda.fold(l, (v, r) -> v + r, 0) + "," + Lambda.count(l, v -> v % 2 == 0) + "," + Lambda.exists(l, v -> v > 3); });
		Say.that({ var f = v -> { if (v > 2) return "big"; return "small"; }; f(1) + f(3); });
		Say.that({ var f = function(v:Int) { if (v > 2) return; v = 3; }; f(1); f(3); "ok"; });
		Say.that({ var f = function():Void {}; f(); "ok"; });
		Say.that({ var r = ""; var f = (v:Int) -> switch (v) { case 1: r += "a"; case _: r += "b"; }; f(1); f(2); r; });
	}

	public static function returning():Void {
		Say.that({ var compose = (f:Int->Int, g:Int->Int) -> (v:Int) -> f(g(v)); compose(v -> v + 1, v -> v * 2)(5); });
		Say.that({ var f = (a:Array<Int>) -> { a.push(9); return a.length; }; var l = [1]; f(l) + l.length; });
		Say.that({ var once = false; var f = () -> { if (once) return 0; once = true; return 1; }; f() * 10 + f(); });
		Say.that({ var s = 0; for (i in 0...3) { var f = () -> { s += i; }; f(); }; s; });
		Say.that({ var a = 1, b = 2; var swap = () -> { var c = a; a = b; b = c; }; swap(); a + "," + b; });
		Say.that({ var f = (n:Null<Int>) -> n == null ? "none" : "n" + n; f(null) + f(3); });
		Say.that({ var f = (n:Float) -> n / 2; f(3); });
		Say.that({ var f = function(n:Float):Float return n; f(3) / 2; });
		Say.that({ var g = 0; function set(v:Int):Int return g = v; set(4) + g; });
		Say.that({ var t = new Till(); var h = t.f; t.f = v -> 1; (h == null) + "," + (t.f == null); });
		Say.that({ var t = new Till(); t.f != null ? t.f(1) : -1; });
		Say.that({ var t = new Till(); var f = () -> t; f().n = 3; t.n; });
	}

	public static function checked():Void {
		Say.that({ var t = new Till(); var f = (?o:Till) -> o == null ? -1 : o.n; f() + f(t); });
		Say.that({ var f = (a:Int, ...r:String) -> a + r.toArray().join("-"); f(1, "x", "y") + f(2); });
		Say.that({ var made = Till.new; var t = made(4); t.n; });
		Say.that({ var made = Till.new.bind(4); made().n; });
		Say.that({ var l = [4, 5].map(Till.new); l[1].n; });
		Say.that({ var x = 5; var f = () -> { var g = () -> { x *= 2; return x; }; return g() + g(); }; f() + x; });
		Say.that({ var f:Int->(Int->Int) = a -> b -> a * b; f(3)(4); });
		Say.that({ final k = 3; var f = v -> v * k; f(5); });
		Say.that({ var f = v -> try { if (v == 0) throw "z"; "ok" + v; } catch (e:String) e; f(0) + f(1); });
	}
}
