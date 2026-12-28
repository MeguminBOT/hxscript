package twins.generic;

import twins.generic.Till;

/** Functions with type parameters, called with a variable. */
class Held {
	public static function choosing():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.pick(c, 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; (Till.pick(c, 2.5) + 1).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var d:Cents = Till.pick(c, 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var d = Till.pick(c, 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.first([c]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.first([c, c]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.pair(c, 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var p = Till.pair(c, 2.5); p[0].show() + p[1].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; [for (v in Till.pair(c, 2.5)) v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.pair(c, 2.5).map(v -> v + 1)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var p = Till.pair(c, 2.5); p.push(3.5); p[2].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Till.pick; f(c, c).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Till.pair.bind(c); f(c)[1].show(); }; });
	}

	public static function structures():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.wrap(c).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var w = Till.wrap(c); w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var w = Till.wrap(c); w.v = 3.5; w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.wrap([c]).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var w = Till.wrap(c); var d:Cents = w.v; d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.both(c, "s").a.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.both(1, c).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var p = Till.both(c, 5); p.a.show() + (p.b + 1); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.swap(Till.both(c, 5)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var p = Till.swap({a: c, b: 5}); p.b.show() + p.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.deep(c)[1][1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var d = Till.deep(c); d[0][0].show() + d[1].length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Till.wrap; f(c).v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.wrap(Till.wrap(c)).v.v.show(); });
	}

	public static function walking():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.map([1, 2], v -> c)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.fold(l, (v, s) -> Till.pick(s, v), c).show(); });
	}

	public static function maps():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.keyed("a", c)["a"].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.keyed("a", c).get("a").show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var m = Till.keyed("a", c); m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; [for (k => v in Till.keyed("a", c)) k + v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.it(Till.keyed("a", c)).show(); });
	}

	public static function enums():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; switch (Till.some(c)) { case Some(v): v.show(); case None: ""; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.or(Till.some(c), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.or(None, c).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.or(Some(c), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var o = Till.some(c); switch (o) { case Some(v): (v + 1).show(); case _: ""; }; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.some(Till.some(c)).match(Some(Some(_))); });
	}

	public static function objects():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.open(Till.box(c)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).map(v -> v + 1).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).map(v -> v.show()).v; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(3).map(v -> c).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).with(5).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(5).with(c).s.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(c).list(1, 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Box.of(c).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; new Box(c).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; new Box(c).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var b = Till.box(c); b.v = 2.5; b.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var b = Till.box(c); b.put(2.5).get().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var z = Till.box(c).zip(Till.box("s")); z.a.show() + z.b; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var z = Till.box("s").zip(Till.box(c)); z.b.show() + z.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.pick(Till.box(c), Till.box(c)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.first([Till.box(c)]).get().show(); });
	}

	public static function functions():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.fn(c)().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Till.fn(c); f().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.twice((v:Cents) -> v + 1)(c).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Till.twice((v:Cents) -> v + 1); f(c).show() + f(2.5).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.text(c, v -> v.show()); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.text(c, function(v) { return v.show() + "!"; }); });
	}

	public static function arguments():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.maybe(c, 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.maybe(null, c).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.opt(c)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.opt(c, [])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.opt(c, l)[2].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.rest(c)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.stay(c).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.same(c, 1.5); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.same(c, 2.5); });
	}

	public static function ownMethods():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; new Till().mine(c)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; new Till().id(c).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var t = new Till(); var f = t.mine; f(c)[0].show(); }; });
	}

	public static function locals():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { function id<T>(v:T):T return v; id(c).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { function two<T>(v:T):Array<T> return [v, v]; two(c)[1].show() + two("a")[0]; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { function put<T>(v:T):{v:T} return {v: v}; put(c).v.show() + put(5).v; }; });
	}

	public static function abstracts():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Few.of(c).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Few.of(c)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; new Few(c).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Few.of(c); f.put(2.5); f[1].show() + f.at(1).show() + f.length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Few.of(c).map(v -> v + 1).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Few.of(c).map(v -> v.show()).at(0); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var a:Array<Cents> = Few.of(c); a[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var f = Few.of(c).map(v -> {v: v}); f[0].v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.pick(Few.of(c), Few.of(c)).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; Till.box(Few.of(c)).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5]; var c:Cents = 1.5; { var l:Array<Few<Cents>> = [[c], [2.5]]; l[1].at(0).show(); }; });
	}
}
