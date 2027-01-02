import twins.followed.Emptied;

/** Calls the functions of one twin again and again, to see where the process ends on HashLink/C on Windows. */
class Crash {
	static function note(text:String):Void {
		Sys.stderr().writeString(text + '\n');
		Sys.stderr().flush();
	}

	static function main():Void {
		var times:Int = Std.parseInt(Sys.args()[0]);
		note('begins');

		for (i in 0...times) {
			if (i < 3) note('$i a variable');
			Emptied.aVariable();
			Say.all();
			if (i < 3) note('$i an argument');
			Emptied.anArgument();
			Say.all();
			if (i < 3) note('$i another name');
			Emptied.anotherNameOfIt();
			Say.all();
			if (i < 3) note('$i told before');
			Emptied.toldBefore();
			Say.all();
		}

		note('done');
	}
}
