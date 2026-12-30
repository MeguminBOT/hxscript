/** A host class whose variables, functions and lists are of an abstract, for the classes of a script over it to name them. */
class HostPitched {
	public static var base:HostPitch = new HostPitch(7);

	public var seen:String = "";
	public var pitch:HostPitch = new HostPitch(4);
	public var tuned(default, set):HostPitch;
	public var worked(get, never):HostPitch;
	public var row:Array<HostPitch> = [new HostPitch(1), new HostPitch(2)];
	public var named:Map<String, HostPitch> = ["a" => new HostPitch(5)];
	public var perhaps:Null<HostPitch>;

	public function new() {}

	function set_tuned(to:HostPitch):HostPitch {
		seen += to.said() + ";";
		return tuned = to;
	}

	function get_worked():HostPitch {
		return new HostPitch(pitch.high);
	}

	public function higher(by:Int):HostPitch {
		return pitch + by;
	}

	public function tune(to:HostPitch):String {
		return to.said() + to.high;
	}
}

/** The same with a type parameter. */
class HostPitchedFor<T> extends HostPitched {
	public var held:T;
	public var bag:HostPitchBag<T> = new HostPitchBag<T>();
	public var bags:Array<HostPitchBag<T>> = [new HostPitchBag<T>()];

	public function new(held:T) {
		super();
		this.held = held;
	}

	public function packed():HostPitchBag<T> {
		return bag;
	}
}

/** A number whose sum, step and property are its own. */
@:build(hxscript.macro.Abstract.build())
abstract HostPitch(Int) from Int to Int {
	public var high(get, set):Int;

	public function new(n:Int) {
		this = n;
	}

	function get_high():Int {
		return this * 10;
	}

	inline function set_high(to:Int):Int {
		this = Std.int(to / 10);
		return to;
	}

	@:op(A + B) public function up(by:Int):HostPitch {
		return new HostPitch(this + by * 2);
	}

	@:op(A < B) public function under(other:HostPitch):Bool {
		return high < other.high;
	}

	public function said():String {
		return "p" + this;
	}
}

/** What a list of any type is held in. */
@:build(hxscript.macro.Abstract.build())
abstract HostPitchBag<T>(Array<T>) {
	public function new() {
		this = [];
	}

	public function put(one:T):Int {
		return this.push(one);
	}

	public function all():String {
		return this.join(",");
	}
}
