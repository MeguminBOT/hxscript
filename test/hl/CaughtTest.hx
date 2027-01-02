import twins.followed.Emptied;
import twins.grids.nulls.AResult;
import twins.grids.nulls.AnArrowFunction;
import twins.told.chosen.AnArgument;

/** Errors that functions of the host catch, which once ended programs gcc made on Windows. */
class CaughtTest {
	/** What some functions of the host said before any script was compiled. */
	static var before:Array<String> = [];

	public static function run():Void {
		Say.all();
		Emptied.toldBefore();
		TestCase.ok('goes on after an error in a long function', Say.all().length > 0);

		before = said();
		TestCase.ok('says something', before.length > 0);
	}

	/** Asks the same once scripts were compiled, for which the platform gets another way out of errors. */
	public static function again():Void {
		var now:Array<String> = said();
		var at:Int = 0;
		while (at < now.length && at < before.length && now[at] == before[at])
			at++;
		TestCase.eq('says the same once scripts were compiled', now.slice(at, at + 1).join(''), before.slice(at, at + 1).join(''));
	}

	/** @return What functions of the host say that catch errors between numbers and truth values. */
	static function said():Array<String> {
		Say.all();
		for (ask in [AResult.asked, AnArrowFunction.asked, AnArgument.asked])
			try {
				ask();
			} catch (e:Dynamic) {
				Say.that('ended with ' + Std.string(e));
			}
		return Say.all();
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
