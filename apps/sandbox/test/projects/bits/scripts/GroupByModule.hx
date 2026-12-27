import flixel.group.FlxGroup;

class GroupByModule {
	static function go():Void {
		var g:FlxTypedGroup<flixel.FlxBasic> = new FlxTypedGroup<flixel.FlxBasic>();
		Sys.println('group ' + g.length);
	}
}
