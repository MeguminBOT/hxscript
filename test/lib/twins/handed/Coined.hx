package twins.handed;

/** A number that converts nothing. */
abstract Coin(Int) {
	public inline function new(v:Int) this = v;
	public function twice():Int return this * 2;
}

/** Lists and maps that do not say that they hold values of an abstract: the host finds what lies underneath, and so does whoever looks for one. */
class Coined {
	public static function toTheHost():Void {
		var l = [];
		l.push(new Coin(6));
		HostLists.dyns = cast l;
		Say.that(HostLists.dyns[0] + 1);
		Say.that(Type.typeof(HostLists.getDyns()[0]) == TInt);

		var m = [];
		m[0] = new Coin(7);
		HostLists.dyns = cast m;
		Say.that(HostLists.dyns[0] + 1);
		Say.that(Type.typeof(HostLists.getDyns()[0]) == TInt);

		var n:Array<Coin> = [];
		n.insert(0, new Coin(8));
		n.unshift(new Coin(9));
		HostLists.dyns = cast n;
		Say.that(HostLists.dyns[0] + 1);
		Say.that(HostLists.dyns[1] + 1);
	}

	public static function lookedFor():Void {
		var l = [];
		l[0] = new Coin(6);
		Say.that(l.indexOf(new Coin(6)));
		Say.that(l.indexOf(new Coin(7)));
		Say.that(l.contains(new Coin(6)));
		Say.that(l.remove(new Coin(6)));
		Say.that(l.length);
	}

	public static function used():Void {
		var l = [];
		l.push(new Coin(6));
		Say.that([for (x in l) x.twice()]);
		var m = new Map();
		m["a"] = new Coin(5);
		Say.that(m["a"].twice());
		Say.that([for (x in m) x.twice()]);
	}
}
