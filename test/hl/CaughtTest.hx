import twins.followed.Emptied;

/** An error that is caught in a function of the host with many variables, which once ended programs gcc made on Windows. */
class CaughtTest {
	public static function run():Void {
		Say.all();
		Emptied.toldBefore();
		TestCase.ok('goes on after an error in a long function', Say.all().length > 0);
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
