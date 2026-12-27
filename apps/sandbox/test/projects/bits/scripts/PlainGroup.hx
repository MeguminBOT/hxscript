import flixel.group.FlxGroup;

class PlainGroup {
	static function go():Void {
		var g:FlxGroup = new FlxGroup();
		Sys.println('group ' + g.length);
	}
}
