import openfl.display.Sprite;

class SpriteNoConstructor extends Sprite {
	public var n:Int = 5;

	static function go():Void {
		var s:SpriteNoConstructor = new SpriteNoConstructor();
		Sys.println('sprite ' + s.n + ' ' + s.numChildren);
	}
}
