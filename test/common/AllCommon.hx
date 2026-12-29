import TestCase;

/**
 * Every portable test, in one program, for one target.
 *
 * Building each test separately would be one compilation per test and target, most of the cost being the
 * library itself compiled every time. Aggregating makes it one per target.
 *
 * It also gives the matrix a single exit code per target, which is what `run.sh` reads. Each test
 * remains runnable on its own; `main` here does what each test's own `main` does, once, at the end.
 */
class AllCommon {
	/** Each test's name paired with the entry point that runs it. */
	static var tests:Array<{name:String, run:Void->Void}> = [
		{name: 'AbstractTest', run: AbstractTest.run},
		{name: 'AccessTest', run: AccessTest.run},
		{name: 'ArgsTest', run: ArgsTest.run},
		{name: 'BitwiseTest', run: BitwiseTest.run},
		{name: 'BoundTest', run: BoundTest.run},
		{name: 'ClassProbe', run: ClassProbe.run},
		{name: 'DiagnosticTest', run: DiagnosticTest.run},
		{name: 'ErrorTest', run: ErrorTest.run},
		{name: 'FieldBindTest', run: FieldBindTest.run},
		{name: 'GapProbe', run: GapProbe.run},
		{name: 'HandoverTest', run: HandoverTest.run},
		{name: 'ImportTest', run: ImportTest.run},
		{name: 'InstanceScopeTest', run: InstanceScopeTest.run},
		{name: 'InheritedScopeTest', run: InheritedScopeTest.run},
		{name: 'OverrideCallTest', run: OverrideCallTest.run},
		{name: 'NullShadowTest', run: NullShadowTest.run},
		{name: 'StdProbe', run: StdProbe.run},
		{name: 'InterpStringTest', run: InterpStringTest.run},
		{name: 'LoopTest', run: LoopTest.run},
		{name: 'LooseTest', run: LooseTest.run},
		{name: 'ParentTest', run: ParentTest.run},
		{name: 'ParserTest', run: ParserTest.run},
		{name: 'PrinterTest', run: PrinterTest.run},
		{name: 'RangeTest', run: RangeTest.run},
		{name: 'RegexTest', run: RegexTest.run},
		{name: 'ReturnTest', run: ReturnTest.run},
		{name: 'ScriptedAbstractTest', run: ScriptedAbstractTest.run},
		{name: 'ShimTest', run: ShimTest.run},
		{name: 'StartTest', run: StartTest.run},
		{name: 'StressTest', run: StressTest.run},
		{name: 'StructTest', run: StructTest.run},
		{name: 'SweepProbe', run: SweepProbe.run},
		{name: 'TypedTest', run: TypedTest.run},
		{name: 'UsingTest', run: UsingTest.run},
		#if js
		{name: 'JsTest', run: JsTest.run},
		#elseif neko
		{name: 'NekoTest', run: NekoTest.run},
		#elseif python
		{name: 'PythonTest', run: PythonTest.run},
		#end
	];

	public static function main():Void {
		for (test in tests) {
			TestCase.section(test.name);

			// One test throwing must not take the others with it, or a single regression hides the state
			// of everything after it.
			try {
				test.run();
			} catch (e:Dynamic) {
				TestCase.bad(test.name, 'threw ' + Std.string(e));
			}
		}

		TestCase.finish();
	}
}
