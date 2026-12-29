package twins.calls;

import twins.calls.Till;

/** Calls that leave arguments out, at the end and in between. */
class Arguments {
	public static function constructors():Void {
		Say.that(new Till(1).f);
		Say.that(new Till(1, 2.5).f);
		Say.that(new Low(3).f + new Low(3).say());
		Say.that(new Skip().t + new Skip(1).t + new Skip("a").t + new Skip(true).t + new Skip(1, true).t + new Skip(1, "b", false).t + new Skip("c", true).t);
		Say.that(new Rest(1).t + new Rest(1, "a").t + new Rest(1, "a", "b").t);
		Say.that(new Bare().t + new Bare(Nil).t + new Bare(One(1)).t + new Bare(One(1, "z")).t);
		Say.that(new Under().t + new Under("u").t);
	}

	public static function methods():Void {
		Say.that(new Till(4).say() + new Till(4).say(3) + new Till(4).say(3, "x"));
		Say.that(new Till(4).say("only"));
		Say.that(new Till(4).pick("only") + new Till(4).pick(2, "both"));
		Say.that(new Low(1).more() + new Low(1).more(1) + new Low(1).more(true));
		Say.that({ var o = new Till(1); var f = o.say; f(1, "q") + f(); });
	}

	public static function statics():Void {
		Say.that(Till.made(1) + Till.made(1, 2) + Till.made(1, 2, "c") + Till.made(1, 2, "c", false) + Till.made(1, "c") + Till.made(1, false));
		Say.that(Till.text() + Till.text(1) + Till.text("t") + Till.text(new Till(1)) + Till.text(2, new Till(1)));
		Say.that(Till.rest(1) + Till.rest(1, 2) + Till.rest(1, 2, 3) + Till.rest(1, ...[4, 5]));
		Say.that(Till.held(1) + Till.held(1, "b"));
		Say.that({ var f = Till.made; f(1, 2.5, "c", true); });
	}

	public static function reflection():Void {
		Say.that(Type.createInstance(Till, [5]).f);
		Say.that(Type.createInstance(Till, [5, 6.5]).f + Type.createInstance(Skip, []).t);
		Say.that(Reflect.callMethod(null, Reflect.field(Till, "made"), [1]) + Reflect.callMethod(null, Till.made, [1, 2.5]));
		Say.that({ var o = new Till(7); Reflect.callMethod(o, Reflect.field(o, "say"), []) + Reflect.callMethod(o, Reflect.field(o, "say"), [1]); });
	}

	public static function bound():Void {
		Say.that([1, 2].map(x -> new Till(x).f).join(","));
		Say.that({ var m = Till.new.bind(3); m(2.5).f; });
		Say.that({ var m = Till.new; m(3, 4.5).f; });
	}
}
