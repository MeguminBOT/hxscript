import flixel.FlxState;

class WithConstructor extends FlxState {
	public var n:Int = 5;

	public function new() {
		super();
	}

	static function go():Void {
		var s:WithConstructor = new WithConstructor();
		Sys.println('state ' + s.n + ' ' + s.length);
	}
}
