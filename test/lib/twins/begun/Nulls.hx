package twins.begun;

import twins.begun.Till;

/** Null where no type is written and the first value was a number or a truth value, which leaves none of it there. */
class Nulls {
	static var kept = 5;
	static var share = 1.5;
	static var isOn = true;
	static var list = [1, 2];

	var own = 3;
	var some = [1.5];
	var held = ["a" => 1];
	var pair = {n: 1, b: true};

	function new() {}

	public static function variables():Void {
		Say.that({ var n = 4; n = Till.whole; n; });
		Say.that({ var n = 4; n = Till.none(); n; });
		Say.that({ var f = 1.5; f = Till.part; f; });
		Say.that({ var b = true; b = Till.flag; b; });
		Say.that({ var n = "abc".length; n = Till.whole; n; });
		Say.that({ var n = Std.int(1.5); n = Till.whole; n; });
		Say.that({ var n = 1 + 2; n = Till.whole; n; });
		Say.that({ var n = 5; n = Till.yes ? Till.whole : 3; n; });
		Say.that({ var n = 5; var m = n = Till.whole; m; });
	}

	public static function members():Void {
		Say.that({ kept = Till.whole; kept; });
		Say.that({ share = Till.part; share; });
		Say.that({ isOn = Till.flag; isOn; });
		Say.that({ var o = new Nulls(); o.own = Till.whole; o.own; });
		Say.that({ var o = new Nulls(); o.some.push(Till.part); o.some; });
		Say.that({ var o = new Nulls(); o.some[0] = Till.part; o.some; });
		Say.that({ var o = new Nulls(); o.held["b"] = Till.whole; o.held["b"]; });
		Say.that({ var o = new Nulls(); o.held.set("c", Till.whole); o.held.get("c"); });
		Say.that({ var o = new Nulls(); o.pair.n = Till.whole; o.pair.n; });
		Say.that({ var o = new Nulls(); o.pair.b = Till.flag; o.pair.b; });
	}

	public static function lists():Void {
		list = [1, 2];
		Say.that({ var l = [1, 2]; l.push(Till.whole); l; });
		Say.that({ var l = [1, 2]; l[0] = Till.whole; l; });
		Say.that({ var l = [1, 2]; l.unshift(Till.whole); l; });
		Say.that({ var l = [1, 2]; l.insert(1, Till.whole); l; });
		Say.that({ var l = [1, 2]; l = [Till.whole, 2]; l; });
		Say.that({ var l = [1, 2]; for (x in 0...2) l[x] = Till.whole; l; });
		Say.that({ var l = [1.5, 2]; l.push(Till.whole); l[0] = Till.part; l; });
		Say.that({ var l = []; l.push(1); l.push(Till.whole); l; });
		Say.that({ list.push(Till.whole); list; });
		Say.that({ list[0] = Till.whole; list; });
	}

	public static function made():Void {
		Say.that({ var l = [for (i in 0...2) i]; l.push(Till.whole); l; });
		Say.that({ var l = [1, 2].copy(); l.push(Till.whole); l; });
		Say.that({ var l = [1, 2].concat([Till.whole]); l; });
		Say.that({ var l = [1, 2].map(x -> x + 1); l.push(Till.whole); l; });
		Say.that({ var l = [1, 2].filter(x -> x > 1); l.push(Till.whole); l; });
		Say.that([for (x in 0...3) x > 1 ? Till.whole : x]);
	}

	public static function nested():Void {
		Say.that({ var l = [[1]]; l[0].push(Till.whole); l; });
		Say.that({ var l = [[1]]; l.push([Till.whole, 1]); l; });
		Say.that({ var l = [[1]]; l[0][0] = Till.whole; l; });
		Say.that({ var s = {n: 1, l: [1]}; s.n = Till.whole; s.n; });
		Say.that({ var s = {n: 1, l: [1]}; s.l.push(Till.whole); s.l; });
		Say.that({ var s = {n: 1, l: [1]}; s.l[0] = Till.whole; s.l; });
		Say.that({ var s = {n: 1, l: [1]}; s = {n: Till.whole, l: [Till.whole]}; s.n; });
		Say.that({ var s = {n: 1, l: [1]}; s = {n: Till.whole, l: [Till.whole]}; s.l; });
	}

	public static function functions():Void {
		function sum(a:Int, b = 2)
			return a + b;
		function first(isFirst:Bool) {
			if (isFirst)
				return 4;
			return Till.whole;
		}
		function either(isFirst:Bool) {
			if (isFirst)
				return true;
			return Till.flag;
		}
		var take = function(x:Int) return x;
		Say.that(sum(1, Till.whole));
		Say.that(first(false));
		Say.that(either(false));
		Say.that(take(Till.whole));
	}
}
