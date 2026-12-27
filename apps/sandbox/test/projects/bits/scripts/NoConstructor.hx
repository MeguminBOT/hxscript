import flixel.FlxState;

class NoConstructor extends FlxState {
	public var n:Int = 5;

	static function go():Void {
		var s:NoConstructor = new NoConstructor();
		Sys.println('state ' + s.n + ' ' + s.length);
	}
}
