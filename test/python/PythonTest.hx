/** What a script makes of errors only python raises. */
class PythonTest {
	static function value(source:String, name:String, held:Dynamic):String {
		return LooseTest.value(source, [name => held]);
	}

	public static function run():Void {
		var divide:Dynamic = python.Syntax.code('(lambda: 1 // 0)');
		var look:Dynamic = python.Syntax.code('(lambda: {}["none"])');

		TestCase.eq('a division python refuses',
			value('try { fail(); "no"; } catch (e:Dynamic) { "caught"; }', 'fail', divide), 'caught');
		TestCase.eq('a key python does not find',
			value('try { fail(); "no"; } catch (e:String) { "text"; } catch (e:Dynamic) { "caught"; }', 'fail', look),
			'caught');
		TestCase.eq('an int past 32 bits from python', value('n + 1;', 'n', python.Syntax.code('2147483647')),
			'-2147483648');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
