import TestCase;
import hxscript.compile.Compiler;

/**
 * Every hxcpp-only test, in one program.
 *
 * These need what only hxcpp has: cppia needs `-D scriptable`, and the DCE probe is asking a question
 * about a static target's build. Running them beside the portable suite would mean the other eight
 * targets could not build it at all.
 *
 * The manual tools are deliberately not here: the timings live in `test/bench/cpp` and `SwitchProbe`
 * is one too, `CppiaDump` and `CppiaOne` print bytecode for a human to read, and
 * `FieldFormProbe` walks a directory named on the command line. None of them asserts anything a
 * runner could check, and folding a 200,000-iteration timing into the suite would make it slow for
 * no signal.
 */
class AllCpp {
	/** Each test's name paired with the entry point that runs it. */
	static var tests:Array<{name:String, run:Void->Void}> = [
		{name: 'CppiaTest', run: CppiaTest.run},
		{name: 'CppiaWorldTest', run: CppiaWorldTest.run},
		{name: 'LoadFailureTest', run: LoadFailureTest.run},
		{name: 'StaticInitTest', run: StaticInitTest.run},
		{name: 'StressTest', run: StressTest.run},
		{name: 'SweepTest', run: SweepTest.run},
		{name: 'BlacklistTest', run: BlacklistTest.run},
		{name: 'CompilerTest', run: CompilerTest.run},
		{name: 'CompiledTest', run: CompiledTest.run},
		{name: 'ExposeTest', run: ExposeTest.run},
		{name: 'PropTest', run: PropTest.run},
		{name: 'StaticPropTest', run: StaticPropTest.run},
		{name: 'GlobalsTest', run: GlobalsTest.run},
		{name: 'CatchNative', run: CatchNative.run},
		{name: 'DceProbe', run: DceProbe.run},
		{name: 'SafeHookTest', run: SafeHookTest.run},
		{name: 'Jit', run: jit}
	];

	/** What ran before was made machine code of, or was not, as this run was told. */
	static function jit():Void {
		TestCase.ok('the C++ runtime tells whether machine code is made', Jit.tells());
		TestCase.eq('machine code is made', Jit.runs(), Sys.getEnv('HXSCRIPT_NO_JIT') != '1');
	}

	/** `HXSCRIPT_NO_JIT=1` in the environment runs everything without the JIT. */
	public static function main():Void {
		Compiler.jit = Sys.getEnv('HXSCRIPT_NO_JIT') != '1';
		TestCase.all(tests);
	}
}
