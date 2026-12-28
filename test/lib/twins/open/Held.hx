package twins.open;

import twins.open.Till;

/** Variables, elements and fields with values of abstracts handed to such functions and classes. */
class Held {
	public static function variables():Void {
		Say.that({ var c = new Cents(1); Till.plus(c); });
		Say.that({ var c = new Cents(1); Till.front(c); });
		Say.that({ var c = new Cents(1); Till.told(c); });
		Say.that({ var c = new Cents(1); Till.toldBlock(c); });
		Say.that({ var c = new Cents(1); Till.std(c); });
		Say.that({ var c = new Cents(1); Till.local(c); });
		Say.that({ var c = new Cents(1); Till.typed(c); });
		Say.that({ var c = new Cents(1); Till.adds(c); });
		Say.that({ var c = new Cents(1); Till.dyn(c); });
		Say.that({ var c = new Cents(1); Till.any(c); });
		Say.that({ var c = new Cents(1); Till.maybe(c); });
		Say.that({ var c = new Cents(1); Till.pick(c, c, true); });
		Say.that({ var c = new Cents(1); Till.closed(c)(); });
		Say.that({ var c = new Cents(1); Till.list([c]); });
		Say.that({ var c = new Cents(1); Till.each([c, c]); });
		Say.that({ var c = new Cents(1); Till.mapped([c]); });
		Say.that({ var c = new Cents(1); Till.str({x: c}); });
		Say.that({ var c = new Cents(1); "" + c; });
		Say.that({ var c = new Cents(1); c + ""; });
		Say.that({ var c = new Cents(1); '<${c}>'; });
		Say.that({ var c = new Cents(1); Std.string(c); });
		Say.that({ var c = new Cents(1); "" + Till.same(c); });
		Say.that({ var c = new Cents(1); "" + [c]; });
		Say.that({ var c = new Cents(1); [c].join(","); });
		Say.that({ var c = new Cents(1); Till.call(c, one -> "" + one); });
		Say.that({ var c = new Cents(1); { var s = ""; s += c; s; }; });
		Say.that({ var c = new Cents(1); { var s = "x"; s = s + c + "y"; s; }; });
		Say.that({ var c = new Cents(1); { var d:Dynamic = c; "" + d; }; });
		Say.that({ var c = new Cents(1); { var d:Any = c; "" + d; }; });
		Say.that({ var c = new Cents(1); "" + (true ? c : c); });
		Say.that({ var c = new Cents(1); Till.plus(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.front(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.told(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.toldBlock(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.std(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.local(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.typed(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.adds(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.dyn(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.any(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.maybe(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.pick(Till.same(c), Till.same(c), true); });
		Say.that({ var c = new Cents(1); Till.closed(Till.same(c))(); });
		Say.that({ var c = new Cents(1); Till.list([Till.same(c)]); });
		Say.that({ var c = new Cents(1); Till.each([Till.same(c), Till.same(c)]); });
		Say.that({ var c = new Cents(1); Till.mapped([Till.same(c)]); });
		Say.that({ var c = new Cents(1); Till.str({x: Till.same(c)}); });
		Say.that({ var c = new Cents(1); Till.same(c) + ""; });
		Say.that({ var c = new Cents(1); '<${Till.same(c)}>'; });
		Say.that({ var c = new Cents(1); Std.string(Till.same(c)); });
		Say.that({ var c = new Cents(1); "" + Till.same(Till.same(c)); });
		Say.that({ var c = new Cents(1); "" + [Till.same(c)]; });
		Say.that({ var c = new Cents(1); [Till.same(c)].join(","); });
		Say.that({ var c = new Cents(1); Till.call(Till.same(c), one -> "" + one); });
		Say.that({ var c = new Cents(1); { var s = ""; s += Till.same(c); s; }; });
		Say.that({ var c = new Cents(1); { var s = "x"; s = s + Till.same(c) + "y"; s; }; });
		Say.that({ var c = new Cents(1); { var d:Dynamic = Till.same(c); "" + d; }; });
		Say.that({ var c = new Cents(1); { var d:Any = Till.same(c); "" + d; }; });
		Say.that({ var c = new Cents(1); "" + (true ? Till.same(c) : Till.same(c)); });
		Say.that({ var c = new Cents(1); 1 + "" + c; });
	}

	public static function variablesBoxed():Void {
		Say.that({ var c = new Cents(1); "" + new Box(c); });
		Say.that({ var c = new Cents(1); new Box(c).plus(); });
		Say.that({ var c = new Cents(1); new Box(c).own(); });
		Say.that({ var c = new Cents(1); "" + new Box(c).v; });
		Say.that({ var c = new Cents(1); "" + new Box(c).get(); });
		Say.that({ var c = new Cents(1); "" + new Over(c); });
		Say.that({ var c = new Cents(1); new Over(c).plus(); });
		Say.that({ var c = new Cents(1); "" + new Over(c).get(); });
		Say.that({ var c = new Cents(1); "" + new OverNull(c); });
		Say.that({ var c = new Cents(1); "" + new Box(Till.same(c)); });
		Say.that({ var c = new Cents(1); new Box(Till.same(c)).plus(); });
		Say.that({ var c = new Cents(1); new Box(Till.same(c)).own(); });
		Say.that({ var c = new Cents(1); "" + new Box(Till.same(c)).v; });
		Say.that({ var c = new Cents(1); "" + new Box(Till.same(c)).get(); });
		Say.that({ var c = new Cents(1); "" + new Over(Till.same(c)); });
		Say.that({ var c = new Cents(1); new Over(Till.same(c)).plus(); });
		Say.that({ var c = new Cents(1); "" + new Over(Till.same(c)).get(); });
		Say.that({ var c = new Cents(1); "" + new OverNull(Till.same(c)); });
		Say.that({ var c = new Cents(1); Till.plus(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.front(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.told(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.toldBlock(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.std(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.local(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.typed(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.adds(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.dyn(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.any(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.maybe(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.pick(new Box(c).get(), new Box(c).get(), true); });
		Say.that({ var c = new Cents(1); Till.closed(new Box(c).get())(); });
		Say.that({ var c = new Cents(1); Till.list([new Box(c).get()]); });
		Say.that({ var c = new Cents(1); Till.each([new Box(c).get(), new Box(c).get()]); });
		Say.that({ var c = new Cents(1); Till.mapped([new Box(c).get()]); });
		Say.that({ var c = new Cents(1); Till.str({x: new Box(c).get()}); });
		Say.that({ var c = new Cents(1); new Box(c).get() + ""; });
		Say.that({ var c = new Cents(1); '<${new Box(c).get()}>'; });
		Say.that({ var c = new Cents(1); Std.string(new Box(c).get()); });
		Say.that({ var c = new Cents(1); "" + Till.same(new Box(c).get()); });
		Say.that({ var c = new Cents(1); "" + [new Box(c).get()]; });
		Say.that({ var c = new Cents(1); [new Box(c).get()].join(","); });
		Say.that({ var c = new Cents(1); "" + new Box(new Box(c).get()); });
		Say.that({ var c = new Cents(1); new Box(new Box(c).get()).plus(); });
		Say.that({ var c = new Cents(1); new Box(new Box(c).get()).own(); });
		Say.that({ var c = new Cents(1); "" + new Box(new Box(c).get()).v; });
		Say.that({ var c = new Cents(1); "" + new Box(new Box(c).get()).get(); });
		Say.that({ var c = new Cents(1); "" + new Over(new Box(c).get()); });
		Say.that({ var c = new Cents(1); new Over(new Box(c).get()).plus(); });
		Say.that({ var c = new Cents(1); "" + new Over(new Box(c).get()).get(); });
		Say.that({ var c = new Cents(1); "" + new OverNull(new Box(c).get()); });
		Say.that({ var c = new Cents(1); Till.call(new Box(c).get(), one -> "" + one); });
		Say.that({ var c = new Cents(1); { var s = ""; s += new Box(c).get(); s; }; });
		Say.that({ var c = new Cents(1); { var s = "x"; s = s + new Box(c).get() + "y"; s; }; });
		Say.that({ var c = new Cents(1); { var d:Dynamic = new Box(c).get(); "" + d; }; });
		Say.that({ var c = new Cents(1); { var d:Any = new Box(c).get(); "" + d; }; });
		Say.that({ var c = new Cents(1); "" + (true ? new Box(c).get() : new Box(c).get()); });
	}

	public static function lists():Void {
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.plus(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.front(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.told(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.toldBlock(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.std(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.local(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.typed(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.adds(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.dyn(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.any(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.maybe(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.pick(Till.first(l), Till.first(l), true); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.closed(Till.first(l))(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.list([Till.first(l)]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.each([Till.first(l), Till.first(l)]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.mapped([Till.first(l)]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.str({x: Till.first(l)}); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + Till.first(l); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.first(l) + ""; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; '<${Till.first(l)}>'; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Std.string(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + Till.same(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + [Till.first(l)]; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; [Till.first(l)].join(","); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.call(Till.first(l), one -> "" + one); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var s = ""; s += Till.first(l); s; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var s = "x"; s = s + Till.first(l) + "y"; s; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var d:Dynamic = Till.first(l); "" + d; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var d:Any = Till.first(l); "" + d; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + (true ? Till.first(l) : Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.plus(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.front(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.told(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.toldBlock(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.std(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.local(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.typed(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.adds(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.dyn(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.any(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.maybe(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.pick(l[1], l[1], true); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.closed(l[1])(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.list([l[1]]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.each([l[1], l[1]]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.mapped([l[1]]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.str({x: l[1]}); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + l[1]; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; l[1] + ""; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; '<${l[1]}>'; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Std.string(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + Till.same(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + [l[1]]; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; [l[1]].join(","); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; Till.call(l[1], one -> "" + one); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var s = ""; s += l[1]; s; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var s = "x"; s = s + l[1] + "y"; s; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var d:Dynamic = l[1]; "" + d; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; { var d:Any = l[1]; "" + d; }; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + (true ? l[1] : l[1]); });
	}

	public static function listsBoxed():Void {
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Box(Till.first(l)).plus(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Box(Till.first(l)).own(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(Till.first(l)).v; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(Till.first(l)).get(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Over(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Over(Till.first(l)).plus(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Over(Till.first(l)).get(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new OverNull(Till.first(l)); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Box(l[1]).plus(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Box(l[1]).own(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(l[1]).v; });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Box(l[1]).get(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Over(l[1]); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; new Over(l[1]).plus(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new Over(l[1]).get(); });
		Say.that({ var l = [new Cents(1), new Cents(2)]; "" + new OverNull(l[1]); });
	}

	public static function objects():Void {
		Say.that({ var h = new Holds(new Cents(1)); Till.plus(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.front(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.told(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.toldBlock(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.std(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.local(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.typed(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.adds(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.dyn(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.any(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.maybe(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); Till.pick(h.c, h.c, true); });
		Say.that({ var h = new Holds(new Cents(1)); Till.closed(h.c)(); });
		Say.that({ var h = new Holds(new Cents(1)); Till.list([h.c]); });
		Say.that({ var h = new Holds(new Cents(1)); Till.each([h.c, h.c]); });
		Say.that({ var h = new Holds(new Cents(1)); Till.mapped([h.c]); });
		Say.that({ var h = new Holds(new Cents(1)); Till.str({x: h.c}); });
		Say.that({ var h = new Holds(new Cents(1)); "" + h.c; });
		Say.that({ var h = new Holds(new Cents(1)); h.c + ""; });
		Say.that({ var h = new Holds(new Cents(1)); '<${h.c}>'; });
		Say.that({ var h = new Holds(new Cents(1)); Std.string(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); "" + Till.same(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); "" + [h.c]; });
		Say.that({ var h = new Holds(new Cents(1)); [h.c].join(","); });
		Say.that({ var h = new Holds(new Cents(1)); Till.call(h.c, one -> "" + one); });
		Say.that({ var h = new Holds(new Cents(1)); { var s = ""; s += h.c; s; }; });
		Say.that({ var h = new Holds(new Cents(1)); { var s = "x"; s = s + h.c + "y"; s; }; });
		Say.that({ var h = new Holds(new Cents(1)); { var d:Dynamic = h.c; "" + d; }; });
		Say.that({ var h = new Holds(new Cents(1)); { var d:Any = h.c; "" + d; }; });
		Say.that({ var h = new Holds(new Cents(1)); "" + (true ? h.c : h.c); });
		Say.that({ var h = new Holds(new Cents(1)); h.text(); });
		Say.that({ var h = new Holds(new Cents(1)); "" + h; });
	}

	public static function objectsBoxed():Void {
		Say.that({ var h = new Holds(new Cents(1)); "" + new Box(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); new Box(h.c).plus(); });
		Say.that({ var h = new Holds(new Cents(1)); new Box(h.c).own(); });
		Say.that({ var h = new Holds(new Cents(1)); "" + new Box(h.c).v; });
		Say.that({ var h = new Holds(new Cents(1)); "" + new Box(h.c).get(); });
		Say.that({ var h = new Holds(new Cents(1)); "" + new Over(h.c); });
		Say.that({ var h = new Holds(new Cents(1)); new Over(h.c).plus(); });
		Say.that({ var h = new Holds(new Cents(1)); "" + new Over(h.c).get(); });
		Say.that({ var h = new Holds(new Cents(1)); "" + new OverNull(h.c); });
	}

	public static function structures():Void {
		Say.that({ var s = {x: new Cents(1)}; Till.plus(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.front(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.told(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.toldBlock(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.std(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.local(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.typed(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.adds(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.dyn(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.any(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.maybe(s.x); });
		Say.that({ var s = {x: new Cents(1)}; Till.pick(s.x, s.x, true); });
		Say.that({ var s = {x: new Cents(1)}; Till.closed(s.x)(); });
		Say.that({ var s = {x: new Cents(1)}; Till.list([s.x]); });
		Say.that({ var s = {x: new Cents(1)}; Till.each([s.x, s.x]); });
		Say.that({ var s = {x: new Cents(1)}; Till.mapped([s.x]); });
		Say.that({ var s = {x: new Cents(1)}; Till.str({x: s.x}); });
		Say.that({ var s = {x: new Cents(1)}; "" + s.x; });
		Say.that({ var s = {x: new Cents(1)}; s.x + ""; });
		Say.that({ var s = {x: new Cents(1)}; '<${s.x}>'; });
		Say.that({ var s = {x: new Cents(1)}; Std.string(s.x); });
		Say.that({ var s = {x: new Cents(1)}; "" + Till.same(s.x); });
		Say.that({ var s = {x: new Cents(1)}; "" + [s.x]; });
		Say.that({ var s = {x: new Cents(1)}; [s.x].join(","); });
		Say.that({ var s = {x: new Cents(1)}; Till.call(s.x, one -> "" + one); });
		Say.that({ var s = {x: new Cents(1)}; { var d:Dynamic = s.x; "" + d; }; });
		Say.that({ var s = {x: new Cents(1)}; { var d:Any = s.x; "" + d; }; });
		Say.that({ var s = {x: new Cents(1)}; "" + (true ? s.x : s.x); });
		Say.that({ var s = new Sub(new Cents(1)); "" + s.v + s.get(); });
	}

	public static function structuresBoxed():Void {
		Say.that({ var s = {x: new Cents(1)}; "" + new Box(s.x); });
		Say.that({ var s = {x: new Cents(1)}; new Box(s.x).plus(); });
		Say.that({ var s = {x: new Cents(1)}; new Box(s.x).own(); });
		Say.that({ var s = {x: new Cents(1)}; "" + new Box(s.x).v; });
		Say.that({ var s = {x: new Cents(1)}; "" + new Box(s.x).get(); });
		Say.that({ var s = {x: new Cents(1)}; "" + new Over(s.x); });
		Say.that({ var s = {x: new Cents(1)}; new Over(s.x).plus(); });
		Say.that({ var s = {x: new Cents(1)}; "" + new Over(s.x).get(); });
		Say.that({ var s = {x: new Cents(1)}; "" + new OverNull(s.x); });
	}

	public static function others():Void {
		Say.that({ var m = ["a" => new Cents(1)]; "" + m["a"]; });
		Say.that({ var m = ["a" => new Cents(1)]; "" + m.get("a"); });
	}

	@:judges(eval, hl)
	public static function othersElsewhere():Void {
		Say.that({ var b = new StringBuf(); b.add(new Cents(1)); b.toString(); });
		Say.that({ var b = new StringBuf(); var c = new Cents(1); b.add(c); b.add("" + c); b.toString(); });
	}
}
