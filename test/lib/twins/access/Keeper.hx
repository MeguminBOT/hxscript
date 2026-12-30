package twins.access;

/** Something with members of its own, which nobody is let in to from here. */
class Keeper {
	private var n:Int;
	public var r(default, null):Int = 0;
	private static var count:Int = 3;
	public static var t(default, null):Int = 1;
	private var both(get, set):Int;
	private var held:Int = 4;

	private function new(n:Int) {
		this.n = n;
	}

	public static function made(n:Int):Keeper {
		return new Keeper(n);
	}

	private function hidden():String {
		return 'hidden $n $r';
	}

	private static function kept(by:Int):String {
		return 'kept ${count + by}';
	}

	private function get_both():Int {
		return held * 2;
	}

	private function set_both(v:Int):Int {
		return held = v + 1;
	}

	public function put(other:Keeper, v:Int):String {
		other.r = v;
		other.held += v;
		return other.hidden() + ' ' + other.both + ' ' + other.r;
	}
}

/** One that has another version of a function. */
class Further extends Keeper {
	private var own:Int = 9;

	public static function madeToo(n:Int):Further {
		return new Further(n);
	}

	override private function hidden():String {
		return 'further ' + super.hidden();
	}

	private function alone():String {
		return 'alone $own';
	}

	public function putToo(other:Keeper, v:Int):String {
		other.r = v;
		other.held += v;
		return other.hidden() + ' ' + other.both + ' ' + other.r;
	}
}

/** The same for a number with a name. */
abstract Sum(Int) {
	private inline function new(n:Int) {
		this = n;
	}

	public static function of(n:Int):Sum {
		return new Sum(n);
	}

	private function hidden():String {
		return 'sum $this';
	}

	private static function kept(by:Int):String {
		return 'kept $by';
	}
}
