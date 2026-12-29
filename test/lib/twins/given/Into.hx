package twins.given;

import twins.given.Coins;
import twins.given.Hold;

/** What a module puts into the lists, maps and structures of an object of another module. */
class Into {
	public static function lists():Void {
		var o = new Hold();
		Say.that({ o.ll.push([2.5]); o.ll.push([Cents.make(1.5)]); o.lists(); });
		Say.that({ o.ll[0] = [Cents.make(1.5), 2.5]; o.lists(); });
		Say.that({ o.ll.insert(0, [Cents.make(3.5)]); o.lists(); });
		Say.that({ o.ll = [[Cents.make(3.5)]]; o.ll = o.ll.concat([[Cents.make(4.5)]]); o.lists(); });
		Say.that({ o.l = [2.5]; o.l = o.l.concat([3.5]); o.l = o.l.concat([Cents.make(1.5)]); o.one(); });
		Say.that({ var m = [Cents.make(1.5)]; o.l = m; m.push(2.5); o.one(); });
		Say.that({ var m = [Cents.make(1.5)]; o.ll = []; o.ll.push(m); m.push(2.5); m.push(Cents.make(3.5)); o.lists(); });
		Say.that({ o.ll = [for (i in 0...2) [for (j in 0...2) Cents.make(i + j)]]; o.lists(); });
		Say.that({ o.l = [Cents.make(1.5), Cents.make(0.5)]; o.l.reverse(); o.one(); });
		Say.that({ o.l = [Cents.make(1.5)]; o.l.unshift(Cents.make(0.5)); o.l.insert(1, 4.5); o.one() + o.l.indexOf(Cents.make(1.5)) + o.l.contains(4.5); });
		Say.that({ var it = [Cents.make(1.5)].iterator(); o.l = [for (c in it) c]; o.one(); });
	}

	public static function maps():Void {
		var o = new Hold();
		Say.that({ o.ml.set("a", [2.5]); o.ml["b"] = [Cents.make(1.5)]; o.maps(); });
		Say.that({ o.ml = [for (i in 0...2) "k" + i => [Cents.make(i)]]; o.maps(); });
	}

	public static function structures():Void {
		var o = new Hold();
		Say.that({ o.o.l = [Cents.make(1.5)]; o.o.c = 3.5; o.made(); });
		Say.that({ o.o.l.push(2.5); o.made(); });
		Say.that({ o.o = {c: 2.5, l: [Cents.make(1.5)]}; o.made(); });
		Say.that({ o.lo.push({c: 2.5}); o.lo.push({c: Cents.make(1.5)}); o.objects(); });
	}
}
