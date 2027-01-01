/** Cannot be compiled as a script, as one of its functions names something that there is not. */
class Stays {
	static function go():Void {
		Sys.println('one');
	}

	#if decoy
	static function broken():Void {
		thereIsNoSuchThing();
	}
	#end
}
