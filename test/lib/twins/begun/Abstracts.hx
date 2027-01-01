package twins.begun;

import twins.begun.Till;

/** Values of abstracts where no type is written and the first value was of a type they are converted to. */
class Abstracts {
	static var kept = 5;
	static var share = 0.25;
	static var isOn = false;
	static var list = [0.25];
	static var name = "k";
	static var names = ["k"];
	static var other = new Other("a");
	static var others = [new Other("a")];

	var own = 3;
	var some = [0.25];
	var part = 0.25;
	var held = ["a" => 0.25];
	var pair = {n: 0.25, b: false};
	var word = "o";
	var words = ["o"];
	var points = [new Point(1)];
	var texts = ["a" => "o"];
	var inner = {n: "o", p: new Point(1)};
	var made = new Other("a");
	var within = {n: new Other("a")};

	function new() {}

	static function sum(a:Float, b:Float = 0.25)
		return a + b;

	static function sums(a:Float, b = 0.25)
		return a + b;

	static function maybe(a:Float, ?b:Float)
		return b == null ? a : a + b;

	static function picks(a:Bool, w = "d", n = 0.5, b = false)
		return a ? w : w + n + b;

	public static function variables():Void {
		Say.that({ var f = 0.25; f = Till.cents; f; });
		Say.that({ var n = 4; n = Till.tens; n; });
		Say.that({ var b = false; b = Till.sign; b; });
		Say.that({ var q = Till.yes ? 0.25 : 0.5; q = Till.cents; q; });
		Say.that({ var f = 0.25; var g = f = Till.cents; g; });
		Say.that({ var s = "a"; s = Till.word; s; });
		Say.that({ var p = new Point(1); p = Till.spot; p.x; });
		Say.that({ var c = Till.yes ? "x" : "y"; c = Till.word; c; });
	}

	public static function members():Void {
		Say.that({ share = Till.cents; share; });
		Say.that({ kept = Till.tens; kept; });
		Say.that({ isOn = Till.sign; isOn; });
		Say.that({ name = Till.word; name; });
		var o = new Abstracts();
		Say.that({ o.part = Till.cents; o.part; });
		Say.that({ o.own = Till.tens; o.own; });
		Say.that({ o.pair.n = Till.cents; o.pair.n; });
		Say.that({ o.pair.b = Till.sign; o.pair.b; });
		Say.that({ o.word = Till.word; o.word; });
		Say.that({ o.inner.n = Till.word; o.inner.n; });
		Say.that({ o.inner.p = Till.spot; o.inner.p.x; });
	}

	public static function lists():Void {
		list = [0.25];
		names = ["k"];
		Say.that({ var l = [0.25]; l.push(Till.cents); l[0] = Till.cents; l.unshift(Till.cents); l; });
		Say.that({ list.push(Till.cents); list; });
		Say.that({ names.push(Till.word); names; });
		var o = new Abstracts();
		Say.that({ o.some.push(Till.cents); o.some; });
		Say.that({ o.some[0] = Till.cents; o.some; });
		Say.that({ o.points.push(Till.spot); o.points[1].x; });
		Say.that({ var l = ["a"]; l.push(Till.word); l[0] = Till.word; l; });
		Say.that({ var l = [new Point(1)]; l.push(Till.spot); l[1].x; });
		Say.that({ var l = [[1]]; l.push(Till.many); l; });
		Say.that({ var l = [Till.yes ? Left : Right]; l.push(Till.turn); l; });
		Say.that({ var l = [(x:Int) -> x + 1]; l.push(Till.act); l[1](1); });
		Say.that({ var l = [[0.25]]; l[0].push(Till.cents); l; });
		Say.that({ var l = [Till.yes ? 0.25 : 1.0]; l.push(Till.cents); l; });
		Say.that({ var l = [for (x in 0...2) x + 0.5]; l.push(Till.cents); l; });
		Say.that({ var l = ["a", "b"].map(x -> x + "!"); l.push(Till.word); l; });
	}

	public static function begunEmpty():Void {
		Say.that({ var e = []; e.push(0.25); e.push(Till.cents); e; });
		Say.that({ var e = []; e.push(0.25); e[1] = Till.cents; e; });
		Say.that({ var e = []; e[0] = 0.25; e.push(Till.cents); e; });
		Say.that({ var e = []; e.push("a"); e.push(Till.word); e; });
		Say.that({ var e = new Map(); e["a"] = 0.25; e["b"] = Till.cents; e["b"]; });
		Say.that({ var e = new Map(); e.set("a", 0.25); e.set("b", Till.cents); e["b"]; });
		Say.that({ var e = new List(); e.add(0.25); e.add(Till.cents); [for (x in e) x]; });
		Say.that({ var e = new List(); e.add("a"); e.push(Till.word); [for (x in e) x]; });
	}

	public static function maps():Void {
		Say.that({ var m = ["x" => 0.25]; m["y"] = Till.cents; m["y"]; });
		Say.that({ var m = ["x" => 0.25]; m.set("z", Till.cents); m["z"]; });
		Say.that({ var m = ["x" => "a"]; m["y"] = Till.word; m["y"]; });
		Say.that({ var m = [for (x in 0...2) 'k$x' => x + 0.5]; m["z"] = Till.cents; m["z"]; });
		Say.that({ var o = new Abstracts(); o.held["b"] = Till.cents; o.held["b"]; });
		Say.that({ var o = new Abstracts(); o.texts["b"] = Till.word; o.texts["b"]; });
	}

	public static function structures():Void {
		var s = {n: [0.25], o: {t: "x"}, v: 0.25};
		Say.that({ s.v = Till.cents; s.v; });
		Say.that({ s.o.t = Till.word; s.o.t; });
		Say.that({ s.n.push(Till.cents); s.n; });
		Say.that({ s.n = [Till.cents]; s.n; });
		Say.that({ s.o = {t: Till.word}; s.o.t; });
	}

	public static function nothing():Void {
		list = [0.25];
		var o = new Abstracts();
		Say.that({ var f = 0.25; f = Till.nocents; f; });
		Say.that({ var n = 4; n = Till.notens; n; });
		Say.that({ var b = false; b = Till.nosign; b; });
		Say.that({ var s = "a"; s = Till.noword; s; });
		Say.that({ var p = new Point(1); p = Till.nospot; p.x; });
		Say.that({ share = Till.nocents; share; });
		Say.that({ kept = Till.notens; kept; });
		Say.that({ isOn = Till.nosign; isOn; });
		Say.that({ name = Till.noword; name; });
		Say.that({ o.part = Till.nocents; o.part; });
		Say.that({ o.pair.n = Till.nocents; o.pair.n; });
		Say.that({ o.pair.b = Till.nosign; o.pair.b; });
		Say.that({ o.inner.p = Till.nospot; o.inner.p.x; });
		Say.that({ list.push(Till.nocents); list; });
		Say.that({ var l = [0.25]; l.push(Till.nocents); l[0] = Till.nocents; l.unshift(Till.nocents); l; });
		Say.that({ var l = ["a"]; l.unshift(Till.noword); l[1] = Till.noword; l; });
		Say.that({ var l = [[1]]; l.push(Till.many); l[0] = Till.nomany; l; });
		Say.that({ var m = ["x" => 0.25]; m["y"] = Till.nocents; m.set("z", Till.nocents); [m["y"], m["z"]]; });
		Say.that({ var m = ["x" => "a"]; m["y"] = Till.noword; m["y"]; });
		Say.that({ var s = {n: 0.25, l: [0.25]}; s.n = Till.nocents; s.l.push(Till.nocents); s; });
	}

	public static function handed():Void {
		Say.that(sum(1, Till.cents));
		Say.that(sums(1, Till.cents));
		Say.that(maybe(1, Till.cents));
		Say.that(sum(1, Till.nocents));
		Say.that(sums(1, Till.nocents));
		Say.that(maybe(1, Till.nocents));
		Say.that(picks(true, Till.word));
		Say.that(picks(false, Till.noword, Till.cents, Till.sign));
		Say.that(picks(false, Till.word, Till.nocents, Till.nosign));
		Say.that({ var f = function(a:Float, b = 0.25) return a + b; f(1, Till.cents); });
		Say.that({ var f = function(a:Float, b = 0.25) return a + b; f(1, Till.nocents); });
	}

	public static function answered():Void {
		function part(a:Bool) {
			if (a)
				return 0.25;
			return Till.cents;
		}
		function none(a:Bool) {
			if (a)
				return 0.25;
			return Till.nocents;
		}
		function text(a:Bool) {
			if (a)
				return "x";
			return Till.word;
		}
		function point(a:Bool) {
			if (a)
				return new Point(3);
			return Till.nospot;
		}
		function made(a:Bool) {
			if (a)
				return new Other("a");
			return 5;
		}
		Say.that([part(true), part(false)]);
		Say.that([none(true), none(false)]);
		Say.that([text(true), text(false)]);
		Say.that([point(true).x, point(false).x]);
		Say.that([made(true).tell(), made(false).tell()]);
	}

	public static function searched():Void {
		var l = [0.25];
		Say.that(l.concat([Till.cents]));
		Say.that(l.concat([Till.nocents]));
		Say.that(l.indexOf(Till.cents));
		l.push(1.5);
		Say.that([l.indexOf(Till.cents), l.lastIndexOf(Till.cents)]);
		Say.that([l.contains(Till.cents), l.contains(Till.nocents)]);
		Say.that([l.remove(Till.cents), l.remove(Till.cents)]);
		Say.that(l);
		var k = ["word" => 1];
		Say.that([k.exists(Till.word), k.exists("w")]);
		Say.that([k[Till.word], k.get(Till.noword)]);
		k[Till.word] = 5;
		Say.that(k["word"]);
		Say.that([k.remove(Till.word), k.exists("word")]);
	}

	public static function intoOne():Void {
		others = [new Other("a")];
		var o = new Abstracts();
		Say.that({ var v = new Other("a"); v = 5; v.tell(); });
		Say.that({ var v = new Other("a"); v = Till.whole; v.tell(); });
		Say.that({ other = 5; other.tell(); });
		Say.that({ other = "x"; other.tell(); });
		Say.that({ o.made = "x"; o.made.tell(); });
		Say.that({ o.within.n = 5; o.within.n.tell(); });
		Say.that({ o.within.n = Till.whole; o.within.n.tell(); });
		Say.that({ var l = [new Other("a")]; l.push(5); l[0] = "x"; [for (v in l) v.tell()]; });
		Say.that({ var l = [new Other("a")]; l.push(Till.whole); l[1].tell(); });
		Say.that({ others.push(5); others[1].tell(); });
		Say.that({ var m = ["a" => new Other("a")]; m["b"] = 5; m.set("c", "x"); [m["b"].tell(), m["c"].tell()]; });
		Say.that({ var m = ["a" => new Other("a")]; m["d"] = Till.whole; m["d"].tell(); });
		Say.that({ var e = []; e.push(new Other("a")); e.push(5); e[1].tell(); });
		Say.that({ var c = Till.yes ? new Other("a") : new Other("b"); c = 5; c.tell(); });
		Say.that({ var s = {o: {t: new Other("a")}}; s.o.t = "x"; s.o.t.tell(); });
		Say.that({ var s = {o: {t: new Other("a")}}; s.o = {t: 5}; s.o.t.tell(); });
	}

	public static function written():Void {
		var l:Array<Float> = [0.25];
		Say.that(l.indexOf(Till.cents));
		l.push(1.5);
		Say.that([l.indexOf(Till.cents), l.lastIndexOf(Till.cents)]);
		Say.that([l.contains(Till.nocents), l.remove(Till.cents)]);
		Say.that(l.concat([Till.cents]));
		var k:Map<String, Int> = ["word" => 1];
		Say.that([k.exists(Till.word), k.exists("w")]);
		Say.that([k[Till.word], k.get(Till.noword)]);
		k[Till.word] = 5;
		Say.that(k["word"]);
		k.set(Till.noword, 6);
		Say.that(k["word"]);
		Say.that([k.remove(Till.word), k.exists("word")]);
		var g:List<Float> = new List();
		g.add(Till.cents);
		g.push(Till.nocents);
		Say.that([for (x in g) x]);
		Say.that(g.remove(Till.cents));
		Say.that(g.length);
		var i:Map<Int, String> = [1 => "a"];
		Say.that(i[Till.one]);
		Say.that(i.exists(Till.one));
		Say.that(i.get(Till.one));
	}
}
