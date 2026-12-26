import TestCase;

/** What only a HashLink program made through C has: the bytecode compiler. */
class AllHlc {
	/** Each test's name paired with the entry point that runs it. */
	static var tests:Array<{name:String, run:Void->Void}> = [
		{name: 'CompiledTest', run: CompiledTest.run},
		{name: 'StressTest', run: StressTest.run}
	];

	public static function main():Void {
		for (test in tests) {
			TestCase.section(test.name);

			try {
				test.run();
			} catch (e:Dynamic) {
				TestCase.bad(test.name, 'threw ' + Std.string(e));
			}
		}

		TestCase.finish();
	}
}
