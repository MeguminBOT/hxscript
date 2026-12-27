import flixel.FlxSprite;

class ShortSuper extends FlxSprite {
	public function new() {
		super(3, 4);
	}

	static function go():Void {
		var s:ShortSuper = new ShortSuper();
		Sys.println('at ' + s.x + ' ' + s.y);
	}
}
