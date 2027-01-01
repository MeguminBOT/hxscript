package twins.lent;

@swift(3)
class Shot extends HostBase {
	@:keep public static var speed:Int = 6;
	public static var count:Int = 0;

	public var n:Int = 3;

	public function new() {
		super();
		kept = 9;
		count++;
	}

	public function name():String {
		return 'shot $kept $n';
	}
}

class Homing extends Shot {
	public function new() {
		super();
		n = 4;
	}

	override public function name():String {
		return "homing " + super.name();
	}
}

class Foe extends HostBase {
	public var anger:Int = 7;
}

class Called extends HostBase {
	var own:String;
	var times:Int;

	public function new(own:String, times:Int = 2) {
		super();
		this.own = own;
		this.times = times;
	}

	public function name():String {
		return 'called $own $times';
	}
}
