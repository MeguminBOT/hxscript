package twins.generic;

import twins.generic.Till;

/** Functions with type parameters, called with a value written down. */
class Written {
	public static function choosing():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick((1.5 : Cents), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  (Till.pick((1.5 : Cents), 2.5) + 1).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d:Cents = Till.pick((1.5 : Cents), 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.pick((1.5 : Cents), 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([(1.5 : Cents)]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([(1.5 : Cents), (1.5 : Cents)]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first(l).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair((1.5 : Cents), 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair((1.5 : Cents), 2.5); p[0].show() + p[1].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (v in Till.pair((1.5 : Cents), 2.5)) v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair((1.5 : Cents), 2.5).map(v -> v + 1)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair((1.5 : Cents), 2.5); p.push(3.5); p[2].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pick; f((1.5 : Cents), (1.5 : Cents)).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pair.bind((1.5 : Cents)); f((1.5 : Cents))[1].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(l[0], 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  (Till.pick(l[0], 2.5) + 1).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d:Cents = Till.pick(l[0], 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.pick(l[0], 2.5); d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([l[0]]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([l[0], l[0]]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair(l[0], 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair(l[0], 2.5); p[0].show() + p[1].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (v in Till.pair(l[0], 2.5)) v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pair(l[0], 2.5).map(v -> v + 1)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.pair(l[0], 2.5); p.push(3.5); p[2].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pick; f(l[0], l[0]).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.pair.bind(l[0]); f(l[0])[1].show(); }; });
	}

	public static function structures():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap((1.5 : Cents)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap((1.5 : Cents)); w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap((1.5 : Cents)); w.v = 3.5; w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap([(1.5 : Cents)]).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap((1.5 : Cents)); var d:Cents = w.v; d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both((1.5 : Cents), "s").a.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both(1, (1.5 : Cents)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.both((1.5 : Cents), 5); p.a.show() + (p.b + 1); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.swap(Till.both((1.5 : Cents), 5)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.swap({a: (1.5 : Cents), b: 5}); p.b.show() + p.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.deep((1.5 : Cents))[1][1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.deep((1.5 : Cents)); d[0][0].show() + d[1].length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.wrap; f((1.5 : Cents)).v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap(Till.wrap((1.5 : Cents))).v.v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap(l[0]).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(l[0]); w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(l[0]); w.v = 3.5; w.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap([l[0]]).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var w = Till.wrap(l[0]); var d:Cents = w.v; d.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both(l[0], "s").a.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.both(1, l[0]).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.both(l[0], 5); p.a.show() + (p.b + 1); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.swap(Till.both(l[0], 5)).b.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var p = Till.swap({a: l[0], b: 5}); p.b.show() + p.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.deep(l[0])[1][1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var d = Till.deep(l[0]); d[0][0].show() + d[1].length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.wrap; f(l[0]).v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.wrap(Till.wrap(l[0])).v.v.show(); });
	}

	public static function walking():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, v -> v.show())[1]; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, v -> v + 1)[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map([1, 2], v -> (1.5 : Cents))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, v -> {v: v})[0].v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, v -> [v])[1][0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, function(v) return v.show()).join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fold(l, (v, s) -> s + v, (0 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fold(l, (v, s) -> s + v.show(), ""); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fold(l, (v, s) -> Till.pick(s, v), (1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map([1, 2], v -> l[0])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fold(l, (v, s) -> Till.pick(s, v), l[0]).show(); });
	}

	public static function maps():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", (1.5 : Cents))["a"].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", (1.5 : Cents)).get("a").show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var m = Till.keyed("a", (1.5 : Cents)); m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (k => v in Till.keyed("a", (1.5 : Cents))) k + v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.it(Till.keyed("a", (1.5 : Cents))).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", l[0])["a"].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.keyed("a", l[0]).get("a").show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var m = Till.keyed("a", l[0]); m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  [for (k => v in Till.keyed("a", l[0])) k + v.show()].join(","); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.it(Till.keyed("a", l[0])).show(); });
	}

	public static function enums():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  switch (Till.some((1.5 : Cents))) { case Some(v): v.show(); case None: ""; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Till.some((1.5 : Cents)), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(None, (1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Some((1.5 : Cents)), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var o = Till.some((1.5 : Cents)); switch (o) { case Some(v): (v + 1).show(); case _: ""; }; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.some(Till.some((1.5 : Cents))).match(Some(Some(_))); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, Till.some).length; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  switch (Till.some(l[0])) { case Some(v): v.show(); case None: ""; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Till.some(l[0]), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(None, l[0]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.or(Some(l[0]), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var o = Till.some(l[0]); switch (o) { case Some(v): (v + 1).show(); case _: ""; }; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.some(Till.some(l[0])).match(Some(Some(_))); });
	}

	public static function objects():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.open(Till.box((1.5 : Cents))).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).map(v -> v + 1).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).map(v -> v.show()).v; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(3).map(v -> (1.5 : Cents)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).with(5).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(5).with((1.5 : Cents)).s.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box((1.5 : Cents)).list(1, 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Box.of((1.5 : Cents)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box((1.5 : Cents)).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box((1.5 : Cents)).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box((1.5 : Cents)); b.v = 2.5; b.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box((1.5 : Cents)); b.put(2.5).get().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box((1.5 : Cents)).zip(Till.box("s")); z.a.show() + z.b; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box("s").zip(Till.box((1.5 : Cents))); z.b.show() + z.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Till.box((1.5 : Cents)), Till.box((1.5 : Cents))).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([Till.box((1.5 : Cents))]).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, Till.box)[1].v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.open(Till.box(l[0])).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).map(v -> v + 1).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).map(v -> v.show()).v; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(3).map(v -> l[0]).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).with(5).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(5).with(l[0]).s.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(l[0]).list(1, 2.5)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Box.of(l[0]).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box(l[0]).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Box(l[0]).get().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box(l[0]); b.v = 2.5; b.v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var b = Till.box(l[0]); b.put(2.5).get().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box(l[0]).zip(Till.box("s")); z.a.show() + z.b; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var z = Till.box("s").zip(Till.box(l[0])); z.b.show() + z.a; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Till.box(l[0]), Till.box(l[0])).v.show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.first([Till.box(l[0])]).get().show(); });
	}

	public static function functions():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fn((1.5 : Cents))().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.fn((1.5 : Cents)); f().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.twice((v:Cents) -> v + 1)((1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.twice((v:Cents) -> v + 1)(2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.twice((v:Cents) -> v + 1); f((1.5 : Cents)).show() + f(2.5).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text((1.5 : Cents), v -> v.show()); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text((1.5 : Cents), function(v) { return v.show() + "!"; }); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.fn(l[0])().show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.fn(l[0]); f().show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.twice((v:Cents) -> v + 1)(l[0]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Till.twice((v:Cents) -> v + 1); f(l[0]).show() + f(2.5).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text(l[0], v -> v.show()); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.text(l[0], function(v) { return v.show() + "!"; }); });
	}

	public static function arguments():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe((1.5 : Cents), 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe(null, (1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt((1.5 : Cents))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt((1.5 : Cents), [])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt((1.5 : Cents), l)[2].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.rest((1.5 : Cents))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.rest(...l)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.it(l).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.stay((1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same((1.5 : Cents), 1.5); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same((1.5 : Cents), 2.5); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe(l[0], 2.5).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.maybe(null, l[0]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(l[0])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(l[0], [])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.opt(l[0], l)[2].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.rest(l[0])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.stay(l[0]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same(l[0], 1.5); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.same(l[0], 2.5); });
	}

	public static function ownMethods():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().mine((1.5 : Cents))[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().own(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().id((1.5 : Cents)).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var t = new Till(); var f = t.mine; f((1.5 : Cents))[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.map(l, new Till().id)[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().mine(l[0])[1].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Till().id(l[0]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var t = new Till(); var f = t.mine; f(l[0])[0].show(); }; });
	}

	public static function locals():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function id<T>(v:T):T return v; id((1.5 : Cents)).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function two<T>(v:T):Array<T> return [v, v]; two((1.5 : Cents))[1].show() + two("a")[0]; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function put<T>(v:T):{v:T} return {v: v}; put((1.5 : Cents)).v.show() + put(5).v; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function id<T>(v:T):T return v; id(l[0]).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function two<T>(v:T):Array<T> return [v, v]; two(l[0])[1].show() + two("a")[0]; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { function put<T>(v:T):{v:T} return {v: v}; put(l[0]).v.show() + put(5).v; }; });
	}

	public static function abstracts():Void {
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of((1.5 : Cents)).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of((1.5 : Cents))[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Few((1.5 : Cents)).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f:Few<Cents> = [1.5, 2.5]; f.at(1).show() + f[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of((1.5 : Cents)); f.put(2.5); f[1].show() + f.at(1).show() + f.length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of((1.5 : Cents)).map(v -> v + 1).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of((1.5 : Cents)).map(v -> v.show()).at(0); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var a:Array<Cents> = Few.of((1.5 : Cents)); a[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of((1.5 : Cents)).map(v -> {v: v}); f[0].v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Few.of((1.5 : Cents)), Few.of((1.5 : Cents))).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(Few.of((1.5 : Cents))).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var l:Array<Few<Cents>> = [[(1.5 : Cents)], [2.5]]; l[1].at(0).show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(l[0]).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(l[0])[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  new Few(l[0]).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of(l[0]); f.put(2.5); f[1].show() + f.at(1).show() + f.length; }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(l[0]).map(v -> v + 1).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Few.of(l[0]).map(v -> v.show()).at(0); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var a:Array<Cents> = Few.of(l[0]); a[0].show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var f = Few.of(l[0]).map(v -> {v: v}); f[0].v.show(); }; });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.pick(Few.of(l[0]), Few.of(l[0])).at(0).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  Till.box(Few.of(l[0])).v[0].show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5];  { var l:Array<Few<Cents>> = [[l[0]], [2.5]]; l[1].at(0).show(); }; });
	}
}
