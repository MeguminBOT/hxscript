package twins.constructed;

import twins.constructed.Till;

/** Classes that make values of what is given for their type parameters, by name, by an argument or by the class below. */
class Classes {
	public static function named():Void {
		Say.that({ var p = new Deep<Foo>(); p.held.n; });
		Say.that({ var p = new Deep<Foo>(); p.again().n; });
		Say.that({ var p = new Deep<Foo>(); p.many(3); });
		Say.that({ var p = new Deep<Foo>(); p.late()(); });
		Say.that({ var p = new Deep<Sub>(); p.held + " " + p.again() + " " + p.late()(); });
		Say.that({ var p = new Keep<Bar, Foo>("x"); p.k + " " + p.v + " " + p.name + " " + p.other("y"); });
		Say.that({ var p = new Keep<Baz, Foo>("x"); p.k + " " + p.v + " " + p.other("y"); });
		Say.that({ var p = new Holding<Foo>(); p.inner.held + " " + p.inner.again(); });
	}

	public static function ofTheLibrary():Void {
		Say.that({ var p = new Deep<haxe.io.BytesBuffer>(); p.held.length + " " + p.again().length; });
		Say.that({ var p = new Deep<StringBuf>(); p.held.add("x"); p.held.toString() + p.again().length; });
	}

	public static function below():Void {
		Say.that({ var p = new Under<Foo>(); p.own + " " + p.held + " " + p.again(); });
		Say.that({ var p = new Fixed(); p.held + " " + p.again(); });
		Say.that({ var p:Deep<Item> = new Fixed(); p.held + " " + p.again(); });
		Say.that({ var p = new Mid<Item, Thing>(); p.first + " " + p.held + " " + p.both() + " " + p.again(); });
		Say.that({ var p = new Mid<Thing, Item>(); p.first + " " + p.held + " " + p.both() + " " + p.again(); });
		Say.that({ var p = new Low(); p.first + " " + p.held + " " + p.both() + " " + p.again() + " " + p.more; });
		Say.that({ var p:Deep<Thing> = new Low(); p.held + " " + p.again(); });
	}

	public static function told():Void {
		Say.that({ var p = new Told(new Item()); p.a + " " + p.b; });
		Say.that({ var p = new Told(new Thing()); p.a + " " + p.b; });
		Say.that({ var p = new ToldBy([new Thing()], v -> "got " + v); p.k + " " + p.got; });
	}

	public static function typedefs():Void {
		Say.that({ var p = new Of(); p.a + " " + p.list; });
		Say.that({ var p:Of = new Of(); p.list.length; });
		Say.that({ var p = new Swap(); p.text(); });
		Say.that({ var p = new Twice(); p.text(); });
		Say.that({ var p:Pair<Thing, Item> = new Twice(); p.text(); });
		Say.that({ var p = new Firsts<Thing>(); p.a + " " + p.list; });
		Say.that({ var p = new Pair<Item, Thing>(); p.text(); });
	}

	public static function constants():Void {
		Say.that({ var s = new Size<4, "four">(); s.n + " " + s.text() + " " + s.sum(5) + " " + s.isBig() + " " + s.half(); });
		Say.that({ var s = new Size<40, "forty">(); s.n + " " + s.text() + " " + s.sum(2) + " " + s.isBig() + " " + s.half(); });
		Say.that({ var s = new Size<4, "four">(); s.at(0) + s.at(1) + s.at(4) + s.closed()(); });
		Say.that({ var s = new Wide(); s.n + " " + s.text() + " " + s.twice() + " " + s.sum(1); });
		Say.that({ var s = new Three(); s.n + " " + s.text() + " " + s.sum(1); });
		Say.that({ var p = new Rows<12>(); var q = new Rows<5>(); p.size() + " " + q.size(); });
		Say.that({ var p = new Named<"abc">(); p.at + " " + p.text(); });
	}
}
