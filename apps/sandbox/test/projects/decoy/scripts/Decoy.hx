import flixel.group.FlxGroup;

/**
 * Does something else as a script than as a part of the program, so that `test/sandbox.sh` can show that it notices.
 */
class Decoy {
	/** Says something else. */
	static function differs():Void {
		Sys.println(#if decoy 'the script' #else 'the program' #end);
	}

	/** Says less. */
	static function stops():Void {
		Sys.println('one');
		#if !decoy
		Sys.println('two');
		#end
	}

	/** Says all of it and throws. */
	static function throws():Void {
		Sys.println('one');
		#if decoy
		throw 'an error on purpose';
		#end
	}

	/** Says all of it, and the host calls something that throws, which the app reports. */
	static function reports():Void {
		var group:FlxGroup = new FlxGroup();
		group.add(new Failing());
		group.update(0);
		Sys.println('one');
	}
}
