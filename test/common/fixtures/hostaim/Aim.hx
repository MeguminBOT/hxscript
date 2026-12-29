package hostaim;

/** A class of a host whose members take and give values of an enum and of an enum abstract. */
class Aim {
	public static var last:Axes = Axes.None;

	public var axes:Axes;
	public var mode:Mode;
	public var maybe:Null<Axes> = null;
	public var watched(default, set):Axes = Axes.None;

	public function new(axes:Axes = Axes.Both, ?mode:Mode) {
		this.axes = axes;
		this.mode = mode == null ? Mode.Idle : mode;
	}

	function set_watched(v:Axes):Axes {
		last = v;
		return watched = v;
	}

	public function told():String {
		return 'axes ' + (cast axes : Int) + (axes.isFlat ? ' flat ' : ' ') + mode + ' last ' + (cast last : Int);
	}

	public function center(axes:Axes = Axes.Both):Aim {
		this.axes = axes;
		return this;
	}

	public function follow(name:String, ?mode:Mode, lerp:Float = 1):Aim {
		this.mode = mode;
		return this;
	}

	public function current():Axes {
		return axes;
	}

	public static function named(axes:Axes, ?mode:Null<Mode>):String {
		return new Aim(axes, mode).told();
	}

	public static function several(list:Array<Axes>):Int {
		var sum:Int = 0;
		for (one in list)
			sum += (cast one : Int);
		return sum;
	}
}
