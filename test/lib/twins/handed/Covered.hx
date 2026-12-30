package twins.handed;

class GatheringOver extends HostGathering {
	override public function joined(by:String, ...parts:String):String {
		return "over " + parts.length + by + super.joined(by, ...parts);
	}

	public function within():String {
		return joined("/", "a") + this.joined("/", "b", "c") + super.joined("/") + joined("/", ...["d", "e", "f"]);
	}
}

class GatheringNumbers extends HostGathering {
	public var calls:Int = 0;

	override public function summed(...all:Int):Int {
		calls++;
		return all.length * 100 + super.summed(...all);
	}

	override public function noted(mark:String, ?by:Float, ...all:Float):Void {
		super.noted(mark + "o", by, ...all);
		for (one in all)
			seen += "," + one;
	}
}

class GatheringLast extends GatheringNumbers {
	override public function summed(...all:Int):Int return all.length == 0 ? -1 : super.summed(...[for (n in all) n * 2]);

	override public function joined(by:String, ...parts:String):String return parts.length + by;

	public function own():String return summed(4) + "," + this.summed(...[1, 1]) + "," + super.summed() + "," + joined("j", "k") + super.joined("l", "m");
}

class GatheringSet extends HostGathering {
	public var calls:Int = 1;
}

class GatheringSetMore extends GatheringSet {
	public var more:Int = 2;
}

class GatheringSetUp extends GatheringSetMore {
	public var last:String = "l";

	public function new(a:Int, ...b:Int) {
		super("u", ...[a].concat(b.toArray()));
		last += b.length;
	}
}

/** A function of the host with a rest argument that a script overrides. */
class Covered {
	public static function overridden():Void {
		Say.that(new GatheringOver("o", 1).joined("*", "a", "b"));
		Say.that(new GatheringOver("o", 1).asked());
		Say.that(new GatheringOver("o", 1).within());
		Say.that({ var base:HostGathering = new GatheringOver("b"); base.joined("+", ...["g"]); });
		Say.that({ var one = new GatheringOver("w"); var f = one.joined; f("+", "a", "b"); });
	}

	public static function numbers():Void {
		var one = new GatheringNumbers("s");
		Say.that(one.told());
		Say.that(one.calls);
		Say.that(one.summed(5, 6));
		Say.that(one.summed(...[1, 2, 3, 4]));
		Say.that({ one.noted("p", 1.5); one.noted("q", null, 2, 0.25); one.seen; });
		var base:HostGathering = one;
		Say.that(base.summed(7) + base.summed(...[8, 9]) + base.summed());
		Say.that({ var f = base.summed; f(1, 2); });
		Say.that({ var f = one.summed; f(1, 2) + f(); });
	}

	public static function made():Void {
		Say.that(new GatheringSet("s").seen);
		Say.that(new GatheringSet("s", 1, 2).seen);
		Say.that(new GatheringSet("s", ...[3, 4]).seen);
		Say.that({ var one = new GatheringSetMore("t", 5, 6); one.seen + one.more + one.calls; });
		Say.that({ var one = new GatheringSetUp(7, 8, 9); one.seen + one.last + one.more + one.calls; });
		Say.that({ var one = new GatheringSetUp(7); one.seen + one.last; });
	}

	public static function twice():Void {
		var one = new GatheringLast("s", 3);
		Say.that(one.told());
		Say.that(one.own());
		Say.that(one.asked());
		Say.that(one.calls);
		var base:HostGathering = one;
		Say.that(base.joined("+", "a", "b", "c") + base.summed(10));
		var middle:GatheringNumbers = one;
		Say.that(middle.summed(1, 2) + middle.calls);
		Say.that([for (g in ([new HostGathering("h"), new GatheringNumbers("n"), one] : Array<HostGathering>)) g.summed(1, 1)]);
	}
}
