package twins.lists;

import twins.lists.Till;

/** Lists and structures handed to another module. */
class Handed {
	public static function fields():Void {
		Say.that({ var t = new Till(); t.list = [1, 2.5]; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = [1, 2]; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = [2.5]; Till.raw(t.list); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1, 2.5]; t.list = l; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = [new Cents(3), new Cents(4)]; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = []; t.list.push(4); t.list.push(2.5); Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = [1, 2.5]; t.list[1].show() + t.list.length; });
		Say.that({ var t = new Till(); t.list = [1, 2.5]; var s = ""; for (c in t.list) s += c.show(); s; });
		Say.that({ Till.all = [1, 2.5]; Till.raw(Till.all); });
	}

	public static function calls():Void {
		Say.that(Till.raw([1, 2.5]));
		Say.that(Till.total([1, 2.5]).show());
		Say.that({ var list:Array<Cents> = [1, 2]; Till.total(list).show(); });
		Say.that({ var list:Array<Cents> = [1, 2]; list[0].show() + list[1].show(); });
		Say.that(Till.sum({x: 1}));
		Say.that(Till.sums([{x: 1}, {x: 2, y: 3}]));
		Say.that({ var s:Spot = {x: 4}; s.text() + Till.sum(s); });
		Say.that(Till.half([1, 2]));
		Say.that({ var l = [1, 2]; Till.half([for (v in l) v]); });
	}

	public static function kinds():Void {
		Say.that({ var t = new Till(); t.ints = [1, 2]; t.ints.join("|"); });
		Say.that({ var t = new Till(); t.floats = [1, 2]; t.floats.join("|") + Till.half(t.floats); });
		Say.that({ var t = new Till(); t.floats = [1.5, 2]; t.floats.join("|") + Till.half(t.floats); });
		Say.that({ var t = new Till(); t.texts = ["a", null]; t.texts.join("|"); });
		Say.that({ var t = new Till(); t.flags = [true, false]; t.flags.join("|"); });
		Say.that({ var t = new Till(); t.any = [1, "a", null, 2.5]; t.any.join("|"); });
	}

	public static function structures():Void {
		Say.that({ var t = new Till(); t.spots = [{x: 1}, {y: 2, x: 3}]; [for (s in t.spots) s.text()].join("|"); });
		Say.that({ var t = new Till(); t.spots = []; t.spots.push({x: 1}); t.spots[0].text(); });
		Say.that({ var t = new Till(); t.spots = [{x: 1}]; t.spots[0] = {x: 2, y: 2}; t.spots[0].text() + Till.sums(t.spots); });
		Say.that({ var t = new Till(); t.spot = {x: 1}; t.spot.text(); });
		Say.that({ Till.last = {x: 7}; Till.last.text(); });
	}

	public static function made():Void {
		Say.that({ var t = new Till(); t.one = 2.5; t.one.show(); });
		Say.that({ var t = new Till(); t.one = new Cents(2); t.one.show(); });
		Say.that({ var t = new Till(); t.ints = [for (i in 0...3) i]; t.ints.push(7); t.ints.join("|"); });
		Say.that({ var t = new Till(); t.list = [for (i in 0...3) i]; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = true ? [1, 2.5] : null; Till.raw(t.list); });
		Say.that({ var t = new Till(); t.list = switch (t.ints.length) { case 0: [1, 2.5]; case _: []; }; Till.raw(t.list); });
	}
}
