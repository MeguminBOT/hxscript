import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.FlxBasic;

class GroupByName {
	static function go():Void {
		var g:FlxTypedGroup<FlxBasic> = new FlxTypedGroup<FlxBasic>();
		Sys.println('group ' + g.length);
	}
}
