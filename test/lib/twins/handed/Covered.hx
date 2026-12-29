package twins.handed;

class GatheringOver extends HostGathering {
	override public function joined(by:String, ...parts:String):String {
		return "over " + parts.length + by + super.joined(by, ...parts);
	}

	public function within():String {
		return joined("/", "a") + this.joined("/", "b", "c") + super.joined("/") + joined("/", ...["d", "e", "f"]);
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
}
