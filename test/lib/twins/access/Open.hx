package twins.access;

/** Members that say themselves who else may use them. */
class Open {
	@:allow(twins.access.Guests) private var byClass:Int = 1;
	@:allow(twins.access.Guests.members) private var byMember:Int = 2;
	@:allow(twins.access) private var byPackage:Int = 3;
	@:allow(twins.access.Visitor) private var byOtherName:Int = 4;
	@:allow(twins.access.Older) private var byInterface:Int = 5;
	@:allow(twins.access.Family) private var byBase:Int = 6;
	@:allow(twins.access.Hidden) private var byPrivate:Int = 7;
	@:allow(twins.access.Guests) public var readable(default, null):Int = 8;
	@:allow(twins.access.Guests) private static var kept:Int = 9;
	@:allow(twins.access.Guests) public static var keptReadable(default, null):Int = 10;
	private var set:Int = 0;

	@:allow(twins.access.Guests)
	private function new() {}

	@:allow(twins.access.Guests)
	private function call(n:Int):String {
		return 'called $n $set';
	}

	@:allow(twins.access.Guests)
	private static function callStatic(n:Int):String {
		return 'called $n';
	}

	@:allow(twins.access.Guests)
	private var shown(get, set):Int;

	private function get_shown():Int {
		return set + 1;
	}

	private function set_shown(v:Int):Int {
		return set = v * 2;
	}
}

/** One whose function replaces one that lets others in. */
class OpenToo extends Open {
	@:allow(twins.access.Guests)
	private function new() {
		super();
	}

	override private function call(n:Int):String {
		return 'too ' + super.call(n);
	}
}

/** One that lets others in to everything. */
@:allow(twins.access.Guests)
class AllOpen {
	private var n:Int;
	public var r(default, null):Int = 1;

	private function new(n:Int) {
		this.n = n;
	}

	private function hidden():String {
		return 'hidden $n $r';
	}

	private static function kept():String {
		return 'kept';
	}
}

/** The same for a number with a name. */
@:allow(twins.access.Guests)
abstract OpenSum(Int) {
	private inline function new(n:Int) {
		this = n;
	}

	private function hidden():String {
		return 'sum $this';
	}

	private static function kept(by:Int):String {
		return 'kept $by';
	}
}

/** What many are, and what they do. */
interface Older {}

interface Younger extends Older {}

class Family {
	public function new() {}
}
