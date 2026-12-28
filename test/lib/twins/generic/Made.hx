package twins.generic;

import twins.generic.Till;

/** Functions with type parameters, called with a new value. */
class Made {
	public static function choosing():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(new Cents(150), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  (Till.pick(new Cents(150), 2.5) + 1).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d:Cents = Till.pick(new Cents(150), 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.pick(new Cents(150), 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([new Cents(150)]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([new Cents(150), new Cents(150)]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair(new Cents(150), 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair(new Cents(150), 2.5); p[0].show() + p[1].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (v in Till.pair(new Cents(150), 2.5)) v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair(new Cents(150), 2.5).map(v -> v + 1)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair(new Cents(150), 2.5); p.push(3.5); p[2].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pick; f(new Cents(150), new Cents(150)).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pair.bind(new Cents(150)); f(new Cents(150))[1].show(); }; });
	}

	public static function structures():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap(new Cents(150)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(new Cents(150)); w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(new Cents(150)); w.v = 3.5; w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap([new Cents(150)]).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(new Cents(150)); var d:Cents = w.v; d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both(new Cents(150), "s").a.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both(1, new Cents(150)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.both(new Cents(150), 5); p.a.show() + (p.b + 1); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.swap(Till.both(new Cents(150), 5)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.swap({a: new Cents(150), b: 5}); p.b.show() + p.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.deep(new Cents(150))[1][1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.deep(new Cents(150)); d[0][0].show() + d[1].length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.wrap; f(new Cents(150)).v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap(Till.wrap(new Cents(150))).v.v.show(); });
	}

	public static function walking():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map([1, 2], v -> new Cents(150))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fold(l, (v, s) -> Till.pick(s, v), new Cents(150)).show(); });
	}

	public static function maps():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", new Cents(150))["a"].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", new Cents(150)).get("a").show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var m = Till.keyed("a", new Cents(150)); m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (k => v in Till.keyed("a", new Cents(150))) k + v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.it(Till.keyed("a", new Cents(150))).show(); });
	}

	public static function enums():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  switch (Till.some(new Cents(150))) { case Some(v): v.show(); case None: ""; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Till.some(new Cents(150)), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(None, new Cents(150)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Some(new Cents(150)), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var o = Till.some(new Cents(150)); switch (o) { case Some(v): (v + 1).show(); case _: ""; }; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.some(Till.some(new Cents(150))).match(Some(Some(_))); });
	}

	public static function objects():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.open(Till.box(new Cents(150))).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).map(v -> v + 1).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).map(v -> v.show()).v; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(3).map(v -> new Cents(150)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).with(5).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(5).with(new Cents(150)).s.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(new Cents(150)).list(1, 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Box.of(new Cents(150)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box(new Cents(150)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box(new Cents(150)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box(new Cents(150)); b.v = 2.5; b.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box(new Cents(150)); b.put(2.5).get().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box(new Cents(150)).zip(Till.box("s")); z.a.show() + z.b; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box("s").zip(Till.box(new Cents(150))); z.b.show() + z.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Till.box(new Cents(150)), Till.box(new Cents(150))).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([Till.box(new Cents(150))]).get().show(); });
	}

	public static function functions():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fn(new Cents(150))().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.fn(new Cents(150)); f().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.twice((v:Cents) -> v + 1)(new Cents(150)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.twice((v:Cents) -> v + 1); f(new Cents(150)).show() + f(2.5).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text(new Cents(150), v -> v.show()); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text(new Cents(150), function(v) { return v.show() + "!"; }); });
	}

	public static function arguments():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe(new Cents(150), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe(null, new Cents(150)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(new Cents(150))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(new Cents(150), [])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(new Cents(150), l)[2].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.rest(new Cents(150))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.stay(new Cents(150)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same(new Cents(150), 1.5); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same(new Cents(150), 2.5); });
	}

	public static function ownMethods():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().mine(new Cents(150))[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().id(new Cents(150)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var t = new Till(); var f = t.mine; f(new Cents(150))[0].show(); }; });
	}

	public static function locals():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function id<T>(v:T):T return v; id(new Cents(150)).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function two<T>(v:T):Array<T> return [v, v]; two(new Cents(150))[1].show() + two("a")[0]; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function put<T>(v:T):{v:T} return {v: v}; put(new Cents(150)).v.show() + put(5).v; }; });
	}

	public static function abstracts():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(new Cents(150)).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(new Cents(150))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Few(new Cents(150)).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of(new Cents(150)); f.put(2.5); f[1].show() + f.at(1).show() + f.length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(new Cents(150)).map(v -> v + 1).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(new Cents(150)).map(v -> v.show()).at(0); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var a:Array<Cents> = Few.of(new Cents(150)); a[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of(new Cents(150)).map(v -> {v: v}); f[0].v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Few.of(new Cents(150)), Few.of(new Cents(150))).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(Few.of(new Cents(150))).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var l:Array<Few<Cents>> = [[new Cents(150)], [2.5]]; l[1].at(0).show(); }; });
	}
}
