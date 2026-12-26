/** A base for scripts to extend whose own code calls the methods a script overrides, as a game's update loop does. */
class HostActor {
	public var count:Int = 0;
	public var members:Array<HostItem> = [];
	public var nums:Array<Int> = [];
	public var scope:String = 'host-scope';
	public var copy:Int = 9;

	/** What ran, in order. */
	public var trail:Array<String> = [];

	public function new() {
		trail.push('host-new');
		setup();
	}

	public function setup():Void {
		trail.push('host-setup');
	}

	public function update(elapsed:Float):Void {
		count++;
		trail.push('host-update');
	}

	public function describe():String {
		return 'host:' + count;
	}

	public function tick():String {
		update(0.5);
		return trail.join(',');
	}

	public function add(o:HostItem):HostItem {
		members.push(o);
		return o;
	}

	/** Calls what it is given and answers the error that raises, or `none`. */
	public static function tries(f:Void->Void):String {
		try {
			f();
		} catch (e:Dynamic) {
			return Std.string(e);
		}

		return 'none';
	}

	/** Answers the function that called it, as Haxe fills it in. */
	public static function where(?pos:haxe.PosInfos):String {
		return pos == null ? 'nowhere' : pos.methodName;
	}
}
