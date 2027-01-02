import twins.followed.Emptied;

/** Calls the functions of one twin again and again, to see where the process ends on HashLink/C on Windows. */
class Crash {
	static function main():Void {
		var times:Int = Std.parseInt(Sys.args()[0]);
		var kept:Array<Array<String>> = [];

		for (i in 0...times) {
			for (run in [Emptied.aVariable, Emptied.anArgument, Emptied.anotherNameOfIt, Emptied.toldBefore]) {
				Say.all();
				run();
				kept.push(Say.all());
			}

			if (kept.length > 400)
				kept = [];
			if (i % 50 == 0)
				Sys.println('round $i');
		}

		Sys.println('done');
	}
}
