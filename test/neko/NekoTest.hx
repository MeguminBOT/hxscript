/** Text with accents: neko's texts are bytes, and a script has to see the ones the host sees. */
class NekoTest {
	static function value(source:String):String {
		return LooseTest.value(source, ['s' => 'hé']);
	}

	public static function run():Void {
		var s:String = 'hé';

		TestCase.eq('length', value('s.length;'), '${s.length}');
		TestCase.eq('length of a literal', value('"hé".length;'), '${s.length}');
		TestCase.eq('a literal is the host\'s text', value('s == "hé";'), 'true');
		TestCase.eq('charCodeAt', value('s.charCodeAt(1);'), '${s.charCodeAt(1)}');
		TestCase.eq('split into letters', value('s.split("").length;'), '${s.split('').length}');
		TestCase.eq('indexOf', value('"aé".indexOf("é");'), '${'aé'.indexOf('é')}');
		TestCase.eq('toUpperCase', value('s.toUpperCase();'), s.toUpperCase());
		TestCase.eq('walked', value('[for (c in s) c].join(",");'),
			[for (i in 0...s.length) s.charCodeAt(i)].join(','));
		TestCase.eq('matched', value('~/é/.match(s);'), '${~/é/.match(s)}');
		TestCase.eq('an escape', value('"\\u00e9";'), '\u00e9');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
