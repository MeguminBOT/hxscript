import TestCase;

/** What only a HashLink program made through C has: the bytecode compiler. */
class AllHlc {
	/** Each test's name paired with the entry point that runs it. */
	static var tests:Array<{name:String, run:Void->Void}> = [
		{name: 'CaughtTest', run: CaughtTest.run},
		{name: 'BlacklistTest', run: BlacklistTest.run},
		{name: 'CompilerTest', run: CompilerTest.run},
		{name: 'CompiledTest', run: CompiledTest.run},
		{name: 'ExposeTest', run: ExposeTest.run},
		{name: 'StressTest', run: StressTest.run},
		{name: 'CaughtTest again', run: CaughtTest.again}
	];

	public static function main():Void {
		TestCase.all(tests);
	}
}
