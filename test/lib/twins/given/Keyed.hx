package twins.given;

import twins.given.Coins;
import twins.given.Marks;

using twins.given.Marks;

/** Values of abstracts, and what becomes one, as keys, as an index, in front of an extension method and for arguments that may be left out. */
class Keyed {
	static var prices:Map<Cents, String> = [2.5 => "low", 7.5 => "high"];

	static function pay(?c:Cents, ?name:String, ?at:Seat):String return (c == null ? "-" : c.show()) + " " + name + " " + (at == null ? "-" : at.show());

	static function seat(s:Seat):String return s.show();

	static function sorted(l:Array<String>):String {
		l.sort((a, b) -> a < b ? -1 : a > b ? 1 : 0);
		return l.join(",");
	}

	public static function amounts():Void {
		var m:Map<Cents, String> = [2.5 => "a", (new Cents(7)) => "b"];
		Say.that(m.get(2.5));
		Say.that(m[new Cents(250)]);
		Say.that(m.exists(0.07));
		Say.that(m.exists(new Cents(8)));
		m[2.5] = "c";
		m.set(0.08, "d");
		Say.that(m[2.5]);
		Say.that(m.get(new Cents(8)));
		Say.that(m.remove(0.07));
		Say.that(m.remove(0.07));
		Say.that(sorted([for (k in m.keys()) k.show()]));
		Say.that(sorted([for (k => v in m) k.show() + v]));
		for (k => v in m)
			if (v == "d")
				Say.that(k.raw());
		var k:Cents = 2.5;
		Say.that(m[k]);
		Say.that(m[k + k]);
		Say.that(prices[2.5]);
		Say.that(sorted([for (k in prices.keys()) k.show()]));
		var c = m.copy();
		Say.that(c[2.5]);
		var empty = new Map<Cents, Int>();
		empty[1.5] = 3;
		empty[1.5] += 4;
		Say.that(empty[1.5]);
		Say.that([for (k in empty.keys()) k.show()]);
	}

	public static function names():Void {
		var m:Map<Seat, Int> = ["a" => 1, "b" => 2];
		Say.that(m["a"]);
		m["c"] = 3;
		Say.that(m.get("c"));
		Say.that(sorted([for (k in m.keys()) k.show()]));
		Say.that(sorted([for (k => v in m) k.show() + v]));
		var s:Seat = "b";
		Say.that(m[s]);
		Say.that(m.exists(s));
		var made:Map<Seat, Seat> = [for (i in 0...3) (("s" + i) : Seat) => (("t" + i) : Seat)];
		Say.that(sorted([for (k => v in made) k.show() + v.show()]));
		Say.that(made["s1"].show());
	}

	public static function kinds():Void {
		var m:Map<Way, Int> = [Up => 1, Down => 2];
		Say.that(m[Up]);
		Say.that(m[Way.Down]);
		Say.that(m[Left]);
		m[Left] = 3;
		Say.that(m.get(Left));
		var ways = [for (k in m.keys()) k];
		Say.that(ways.length);
		Say.that(sorted([
			for (k in m.keys())
				switch (k) {
					case Up: "u";
					case Down: "d";
					case Left: "l";
				}
		]));
		Say.that(sorted([for (k => v in m) k.first() + v]));
	}

	public static function undeclared():Void {
		var m = [new Cents(1) => "a", new Cents(2) => "b"];
		Say.that(sorted([for (k in m.keys()) k.show()]));
		Say.that(sorted([for (k => v in m) k.show() + v]));
		Say.that(m[new Cents(2)]);
		Say.that(m[0.01]);
		m[0.03] = "c";
		Say.that(m.get(new Cents(3)));
		var n = [for (i in 0...3) new Cents(i) => i * 2];
		Say.that(sorted([for (k => v in n) k.show() + v]));
		Say.that(n[0.02]);
		var o = [("x" : Seat) => new Cents(4)];
		for (k => v in o) {
			Say.that(k.show());
			Say.that(v.show());
			Say.that(k.wide() + v.twice().show());
		}
		Say.that(o["x"].show());
		o["x"] = 0.5;
		Say.that(o["x"].show());
		for (k in o.keys())
			Say.that(k.show());
	}

	public static function gathered():Void {
		var m:Map<Seat, Int> = [for (i in 0...3) ("n" + i : Seat) => i];
		Say.that(sorted([for (k => v in m) k.show() + v]));
		Say.that(m["n2"]);
		m["n2"]++;
		++m["n1"];
		m["n1"] += 5;
		m["n0"] -= 1;
		Say.that([m["n0"], m["n1"], m["n2"]]);
		Say.that(m["n1"]++);
		Say.that(sorted([for (k => v in m) k.show() + v]));
		var deep:Map<Seat, Map<Seat, Int>> = ["a" => ["b" => 1], "c" => ["d" => 2]];
		Say.that(deep["a"]["b"]);
		deep["a"]["e"] = 3;
		deep["a"]["b"] += 4;
		Say.that(sorted([for (k => v in deep) for (l => w in v) k.show() + l.show() + w]));
		var lists:Map<Seat, Array<Cents>> = ["a" => [1.5]];
		lists["a"].push(2.5);
		lists["b"] = [];
		lists["b"].push(0.5);
		Say.that(sorted([for (k => v in lists) k.show() + v.sum().show()]));
		var amount:Map<Seat, Cents> = ["a" => 1.5];
		amount["a"] += 0.5;
		amount["b"] = amount["a"] + 1.0;
		Say.that(amount["a"].show() + amount["b"].show());
	}

	public static function towards():Void {
		var m:Map<String, Int> = ["l1" => 1, "l2" => 2];
		var l = new Tag(2);
		Say.that(m[l]);
		Say.that(m.get(l));
		Say.that(m.exists(l));
		m[l] = 5;
		Say.that(m["l2"]);
		m.set(new Tag(3), 7);
		Say.that(m["l3"]);
		m[new Tag(3)] += 1;
		Say.that(m["l3"]);
		Say.that(m.remove(l));
		Say.that(sorted([for (k in m.keys()) k]));
	}

	public static function own():Void {
		var r = new Row(["sa" => 1, "sb" => 2]);
		Say.that(r["a"]);
		Say.that(r[("b" : Seat)]);
		r["c"] = 3;
		Say.that(r["c"]);
		r["c"] += 4;
		Say.that(r["c"]);
		r["c"]++;
		Say.that(r["c"]);
		var d = new Drawer([1, 2, 3]);
		Say.that(d[1]);
		Say.that(d["2"]);
		Say.that(d[(2 : Spot)]);
		d[0] = 9;
		Say.that(d["0"]);
	}

	public static function held():Void {
		var s = new Shelf();
		s.marks["b"] = 2;
		s.marks["a"] += 5;
		Say.that(sorted([for (k => v in s.marks) k.show() + v]));
		Shelf.all[2.5] = "x";
		Say.that(Shelf.all[new Cents(250)]);
		Say.that(Shelf.all[0.01]);
		var o:{m:Map<Seat, Int>} = {m: ["q" => 1]};
		o.m["r"] = o.m["q"] + 1;
		Say.that(sorted([for (k => v in o.m) k.show() + v]));
		Say.that(count(["a" => 1, "b" => 2]));
		Say.that(count([]));
		Say.that(first(["z" => 3]).show());
	}

	static function count(m:Map<Seat, Int>):Int return m.exists("a") ? m["a"] + m["b"] : 0;

	static function first(m:Map<Seat, Int>):Seat {
		for (k in m.keys())
			return k;
		return "none";
	}

	public static function places():Void {
		var l = ["a", "b", "c", "d"];
		var p:Spot = 2;
		Say.that(l[p]);
		Say.that(l[p + 1]);
		l[p] = "x";
		Say.that(l[2]);
		l[p] += "y";
		Say.that(l[p]);
		var q = new Turn(1);
		Say.that(l[(q : Int)]);
		Say.that(l.slice(p).join(""));
		Say.that(l.slice(q, p).join(""));
		Say.that("abcdef".charAt(p));
		Say.that("abcdef".substr(q, p));
		for (i in 0...p)
			Say.that(i);
		for (i in q...p)
			Say.that(i);
		var v = new haxe.ds.Vector<Int>(p);
		v[p - 1] = p;
		Say.that(v[1]);
		Say.that(v.length);
	}

	public static function helped():Void {
		var c:Cents = 2.5;
		Say.that(c.twice().show());
		Say.that(c.beside("x"));
		var s:Seat = "a";
		Say.that(s.wide());
		Say.that(s.wide(3));
		var p:Spot = 4;
		Say.that(p.half());
		Say.that((4 : Spot).half());
		Say.that(Up.back() == Down);
		Say.that([c, c].sum().show());
	}

	public static function skipped():Void {
		Say.that(pay());
		Say.that(pay(2.5));
		Say.that(pay(2.5, "x"));
		Say.that(pay(new Cents(3)));
		Say.that(pay(null, "x"));
		Say.that(pay(2.5, null, "s"));
		Say.that(pay(2.5, "x", "s"));
		Say.that(seat("q"));
		var s:Seat = "r";
		Say.that(pay(s));
		Say.that(pay(1.5, s));
		var f = pay.bind(2.5);
		Say.that(f());
		var g = pay.bind(_, "y");
		Say.that(g(1.5));
		var h = pay;
		Say.that(h(2.5, "z", "s"));
	}
}
