package twins.handed;

import HostGathering.between;
import HostGathering.count as counted;
import HostGathering.HostChain;

using HostGathering;

class Gathering extends HostGathering {
	public function new() {
		super("own", 1, 2);
	}
}

class GatheringNone extends HostGathering {
	public function new() {
		super("none");
	}
}

class GatheringList extends HostGathering {
	public function new(list:Array<Int>) {
		super("list", ...list);
	}
}

class GatheringUp extends HostGathering {
	public function new() {
		super("up", 3);
	}

	public function twice():String {
		return joined("/", "a") + super.joined("/", "a", "b") + this.joined("/");
	}
}

/** Functions of the host with a rest argument, called in every way. */
class Gathered {
	public static function made():Void {
		Say.that(new HostGathering("a").seen);
		Say.that(new HostGathering("a", 1).seen);
		Say.that(new HostGathering("a", 1, 2, 3).seen);
		Say.that({ var list = [4, 5]; new HostGathering("a", ...list).seen; });
	}

	public static function methods():Void {
		var one:HostGathering = new HostGathering("m", 7);
		Say.that(one.joined("+"));
		Say.that(one.joined("+", "p"));
		Say.that(one.joined("+", "p", "q", "r"));
		Say.that({ var list = ["s", "t"]; one.joined("+", ...list); });
		Say.that(one.asked());
	}

	public static function statics():Void {
		Say.that(HostGathering.count());
		Say.that(HostGathering.count(1));
		Say.that(HostGathering.count(1, "b", null));
		Say.that(HostGathering.count([1, 2, 3]));
		Say.that(HostGathering.count(null));
		Say.that(HostGathering.halves(1, 2, 3));
		Say.that(HostGathering.halves(1.5));
		Say.that({ var n:Int = 3; HostGathering.halves(n, 0.5); });
		Say.that(HostGathering.spots({x: 1}, {x: 2}));
	}

	public static function behindOptional():Void {
		Say.that(HostGathering.between(1));
		Say.that(HostGathering.between(1, 2));
		Say.that(HostGathering.between(1, 2, "a", "b"));
	}

	static function twice(n:Int):Int return n * 2;

	public static function functions():Void {
		Say.that(HostGathering.chained(1));
		Say.that(HostGathering.chained(1, n -> n + 1, twice));
		Say.that({ var steps:Array<Int->Int> = [twice, twice]; HostGathering.chained(3, ...steps); });
		Say.that(new HostChain([n -> n + 1, twice]).run());
		Say.that(new HostChain([twice], 5).run());
		Say.that(new HostChain([]).with([twice]).with([n -> n - 7]).run());
		Say.that({ var chain:Dynamic = new HostChain([twice], 4); chain.with([twice]).run(); });
	}

	static function named(?n:Int):String return "<" + n + ">";

	public static function references():Void {
		var chain:HostChain = new HostChain([]);
		Say.that({ chain.listener = named; chain.heard(); });
		Say.that({ chain.listener = (?n:Int) -> n == null ? "none" : "" + (n + 1); chain.heard(); });
		Say.that({ chain.listener = function(n:Int = 9):String return "" + n; chain.heard(); });
		Say.that(chain.listener(8));
		Say.that({ HostChain.anyone = (text, ?half) -> text + half; HostChain.everyone(); });
		Say.that({ HostChain.anyone = (text:String, half:Float = 0.25) -> text + half * 2; HostChain.everyone(); });
		Say.that(chain.telling((?half, ?flag) -> half + "/" + flag + ";"));
		Say.that(chain.telling((half:Float = 1.5, flag:Bool = false) -> half + "/" + flag + ";"));
		Say.that(chain.maybe());
		Say.that(chain.maybe((?n) -> n + ";"));
		Say.that(chain.maybe(named));
	}

	public static function imported():Void {
		Say.that(between(1, 2, "c"));
		Say.that(counted(1, 2, 3));
		Say.that(counted());
	}

	public static function extended():Void {
		Say.that("ext".behind(1, 2, 3));
		Say.that("ext".behind());
	}

	public static function asValues():Void {
		Say.that({ var f = HostGathering.count; f(1, 2, 3); });
		Say.that({ var f = HostGathering.halves; f(1, 2); });
		Say.that({ var one = new HostGathering("v"); var f = one.joined; f("+", "a", "b"); });
		Say.that({ var f = between; f(1, 2, "a", "b"); });
		Say.that([[1, 2], [3]].map(list -> HostGathering.count(...list)).join(","));
	}

	public static function inherited():Void {
		Say.that(new Gathering().seen);
		Say.that(new Gathering().joined("*", "a", "b"));
		Say.that(new Gathering().asked());
		Say.that(new GatheringNone().seen);
		Say.that(new GatheringList([8, 9]).seen);
		Say.that(new GatheringUp().twice());
	}
}
