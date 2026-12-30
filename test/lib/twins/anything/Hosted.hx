package twins.anything;

import twins.anything.Till;

/** What the host declares `Any`, beside what it declares `Dynamic`. */
class Hosted {
	public static function into():Void {
		Say.that(HostAnything.tell(new Out(1)));
		Say.that(HostAnything.tellLoose(new Out(1)));
		Say.that(HostAnything.tell(new OutAny(2)));
		Say.that(HostAnything.tellLoose(new OutText(2)));
		Say.that(HostAnything.both(new Out(3), new Out(4)));
		Say.that({ var o = new Out(5); HostAnything.tell(o) + HostAnything.tellLoose(o); });
		Say.that(new HostAnything(new Out(1), new Out(2)).told());
		Say.that(new HostAnything().keep(new Out(3)).keepLoose(new Out(4)).told());
		Say.that({ var h = new HostAnything(); h.any = new Out(5); h.loose = new Out(6); h.told(); });
		Say.that({ var h = new HostAnything(); h.any = h.loose = new Out(7); h.told(); });
		Say.that({ HostAnything.held = new Out(8); var was = Std.string(HostAnything.held); HostAnything.held = "h"; was; });
		Say.that({ HostAnything.heldLoose = new Out(8); var was = Std.string(HostAnything.heldLoose); HostAnything.heldLoose = "h"; was; });
		Say.that(HostAnything.joined([new Out(1), new Out(2)]));
		Say.that({ var l:Array<Any> = [new Out(1), "x"]; HostAnything.joined(l); });
		Say.that(HostAnything.gathered(new Out(1), "x", new OutAny(2)));
		Say.that({ var f = HostAnything.tell; f(new Out(9)); });
		Say.that({ var f = HostAnything.tellLoose; f(new Out(9)); });
	}

	public static function outOf():Void {
		Say.that({ var i:In = HostAnything.give("x"); i.show(); });
		Say.that({ var i:In = HostAnything.giveLoose("x"); i.show(); });
		Say.that(Till.into(HostAnything.give("x")) + Till.into(HostAnything.giveLoose("x")));
		Say.that(Till.intoText(HostAnything.give("x")) + Till.intoAny(HostAnything.give("x")));
		Say.that({ var i:In = HostAnything.held; i.show(); });
		Say.that({ var i:In = HostAnything.heldLoose; i.show(); });
		Say.that({ var h = new HostAnything("a", "l"); Till.into(h.any) + Till.into(h.loose); });
		Say.that({ var h = new HostAnything("a", "l"); var i:In = h.any; var j:In = h.loose; i.show() + j.show(); });
		Say.that({ var i:In = HostAnything.texts()[1]; i.show(); });
		Say.that([for (t in HostAnything.texts()) Till.into(t)]);
		Say.that({ var v = HostAnything.give("v"); var i:In = v; i.show(); });
		Say.that({ var l = HostAnything.texts(); var i:In = l[0]; i.show(); });
		Say.that({ var i:In = HostAnything.texts().pop(); i.show(); });
	}

	public static function functions():Void {
		Say.that(HostAnything.asked(v -> Till.into(v)));
		Say.that(HostAnything.asked(Till.tell));
		Say.that(HostAnything.made(v -> new Out(v)));
		Say.that(HostAnything.madeLoose(v -> new Out(v)));
		Say.that(HostAnything.made(function(v):Any return new Out(v)));
		Say.that(HostAnything.madeLoose(function(v):Dynamic return new Out(v)));
		Say.that(HostAnything.made(Till.out));
	}
}
