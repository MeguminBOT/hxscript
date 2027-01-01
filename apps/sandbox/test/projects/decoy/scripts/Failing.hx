import flixel.FlxBasic;

/** Throws when it is a script. */
class Failing extends FlxBasic {
	override public function update(elapsed:Float):Void {
		#if decoy
		throw 'an error on purpose';
		#end
		super.update(elapsed);
	}
}
