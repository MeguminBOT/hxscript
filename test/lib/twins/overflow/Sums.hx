package twins.overflow;

import twins.overflow.Till;

/** Whole numbers that grow past what an `Int` holds. */
class Sums {
	public static function matched():Void {
		Say.that(Till.f((switch (Two(2147483647, "bc")) { case Nil: 1; case One(n): n; case Two(a, s): a + s.length; })));
		Say.that(Till.f((switch (Two(2147483647, "bc")) { case Nil: 1; case One(n): n; case Two(a, s): a + 2; })));
		Say.that(Till.f((switch (Two(2147483647, "bc")) { case Two(a, s): a + 1; case _: 0; })));
		Say.that(Till.f((switch (One(2147483647)) { case One(a): a + 1; case _: 0; })));
		Say.that(switch (Two(2147483647, "bc")) { case Two(a, s): a + a; case _: 0; });
		Say.that(switch (Two(-2147483647, "bc")) { case Two(a, s): a - s.length; case _: 0; });
		Say.that(switch (Two(2147483647, "bc")) { case Two(a, s): a * s.length; case _: 0; });
		Say.that(switch (Two(65536, "bc")) { case Two(a, s): a * a; case _: 0; });
	}

	public static function variables():Void {
		Say.that(Till.f({ var a = 2147483647; a + 1; }));
		Say.that(Till.f({ var a = 2147483647; var s = "bc"; a + s.length; }));
		Say.that({ var a = 2147483647; var s = "bc"; a + s.length; });
		Say.that({ var s = "bc"; 2147483647 + s.length; });
		Say.that({ var s = "bc"; var a:Int = 2147483647; a + s.length; });
		Say.that({ var a = 2147483647; a * 2; });
		Say.that({ var a = 2147483647; var b = [1, 2]; a * b[1]; });
		Say.that({ var a = 2147483647; var b = {x: 2}; a + b.x; });
		Say.that({ var a = {x: 2147483647}; var b = {x: 2}; a.x + b.x; });
	}

	public static function lists():Void {
		Say.that([2147483647, 5].map(x -> x + 1).join(","));
		Say.that([for (x in [2147483647, 5]) x + x].join(","));
		Say.that(Till.f([for (x in [2147483647, 5]) x + x][0]));
		Say.that({ var t = 0; for (x in [2147483647, 5]) t += x; t; });
		Say.that({ var t = [2147483647]; t[0]++; t[0] + "" + (t[0] - 1); });
	}

	public static function fields():Void {
		Say.that({ var t = {n: 2147483647}; t.n += 5; t.n; });
		Say.that({ var t = {n: 2147483647}; t.n++; t.n; });
		Say.that({ var t = ["a" => 2147483647]; t["a"] += 2; Till.g(t["a"]); });
		Say.that({ var o = new Holds(); o.n += 2147483647; o.n + o.n; });
		Say.that({ var o = new Holds(); o.n = 2147483647; o.up() + o.n; });
		Say.that(Holds.all + 2147483647);
		Say.that({ Holds.all += 2147483647; Holds.all++; var x = Holds.all; Holds.all = 1; x; });
	}

	public static function functions():Void {
		Say.that({ var f = (a, b) -> a + b; f(2147483647, 2); });
		Say.that({ var f = function(a:Int, b:Int) return a + b; f(2147483647, 2); });
		Say.that({ var a = 2147483647; -a - 2; });
		Say.that({ var a = -2147483647 - 1; -a; });
		Say.that({ var a = -2147483647 - 1; Till.f(-a); });
	}
}
