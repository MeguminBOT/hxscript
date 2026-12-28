package twins.given;

import twins.given.Coins;

/** What is known of the elements of a list that was made from another one. */
class Mapped {
	static var sc:Cents = 2.5;

	static function say(l:Array<Cents>):String return [for (q in l) q.show()].join(",");

	public static function ofObjects():Void {
		Say.that(say(new Purse<Cents>(sc).all().map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))));
		Say.that(say(new Purse<Cents>(sc).plain().map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))));
		Say.that(say(new Purse<Cents>(sc).all().map(q -> q + new Cents(255))));
		Say.that(say(new Purse<Cents>(sc).all().map(q -> q).map(q -> q + (2.25 : Cents))));
		Say.that(say(new Purse<Cents>(sc).all().map(q -> q + (2.25 : Cents))));
		var b = new Purse<Cents>(sc);
		Say.that(say(b.all().map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))));
		Say.that(say((((new Purse<Cents>(sc)).all()).map(q -> q + new Cents(255))).map(q -> q + (2.25 : Cents))));
		Say.that([for (q in new Purse<Cents>(sc).all().map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))) q.show()].join(","));
		Say.that([for (q in new Purse<Cents>(sc).all().map(q -> q + new Cents(255))) q.show()].join(","));
	}

	public static function ofLists():Void {
		Say.that(say([sc].map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))));
		Say.that([for (q in [sc].map(q -> q + new Cents(255)).map(q -> q + (2.25 : Cents))) q.show()].join(","));
	}

	public static function added():Void {
		var c:Cents = sc;
		c += [(3.75 : Cents), new Cents(2)].map(q -> q + (2.25 : Cents))[0];
		Say.that(c.show());
		c = [(3.75 : Cents), new Cents(2)].map(q -> q + (2.25 : Cents))[0] + c;
		Say.that(c.show());
		c += ["a" => new Cents(5)].get("a");
		Say.that(c.show());
		c += Lambda.map([new Cents(5)], q -> q + new Cents(1))[0];
		Say.that(c.show());
		c += Lambda.fold([new Cents(5)], (q, s:Cents) -> q + s, new Cents(1));
		Say.that(c.show());
		c += [new Cents(5)].filter(q -> true).map(q -> q)[0];
		Say.that(c.show());
		c += [[new Cents(5)]].map(q -> q[0])[0];
		Say.that(c.show());
		var l = new List<Cents>();
		l.add(new Cents(7));
		c += l.map(q -> q + new Cents(1)).first();
		Say.that(c.show());
		c += l.map(q -> q + new Cents(1)).map(q -> q + new Cents(1)).first();
		Say.that(c.show());
	}

	public static function asText():Void {
		var b = new Purse<Pence>(new Pence(5));
		Say.that(b.same());
		Say.that(b.made());
		Say.that(b.twice());
		Say.that(b.other());
		Say.that(b.after());
		Say.that(b.wrapped());
		Say.that(b.wrappedMade());
		Say.that(b.withSame());
		Say.that(b.withMade());
		Say.that(Purse.of([new Pence(5)]));
		Say.that(Purse.kept(b));
		Say.that("" + b.plain().map(x -> x)[0]);
		Say.that("" + b.with(x -> x).v);
	}
}
