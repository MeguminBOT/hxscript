import hxscript.Script;

/** What a script makes of values only js has. */
class JsTest {
	static function value(source:String, name:String, held:Dynamic):String {
		return LooseTest.value(source, [name => held]);
	}

	public static function run():Void {
		var missing:Dynamic = js.Syntax.code('undefined');

		TestCase.eq('undefined is null', value('[v == null, v != null, v == 0, v == false].join(",");', 'v', missing),
			'true,false,false,false');
		TestCase.eq('undefined in a text', value('"" + v;', 'v', missing), 'null');
		TestCase.eq('undefined in a switch',
			value('switch (v) { case null: "null"; case _: "other"; }', 'v', missing), 'null');
		TestCase.eq('undefined beside ??', value('v ?? 5;', 'v', missing), '5');
		TestCase.eq('a field holding undefined',
			value('[o.a == null, o.b == null, o?.a?.c == null].join(",");', 'o', js.Syntax.code('({a: undefined})')),
			'true,true,true');

		var script:Script = new Script('function left(a, b = 2, ?c) return [a == null, b, c == null].join(",");', 'js');
		script.start();
		TestCase.eq('a function called by js with undefined',
			js.Syntax.code('{0}(1, undefined, undefined)', script.variables.get('left')), 'false,2,true');

		TestCase.eq('an error of js caught by a script',
			value('try { fail(); "no"; } catch (e:Dynamic) { "caught"; }', 'fail',
				js.Syntax.code('(function() { null.x; })')),
			'caught');
		TestCase.eq('an object of js', value('d.getTime() + d.getUTCFullYear();', 'd', new js.lib.Date(0)), '1970');
		TestCase.eq('a whole number is written without a point', value('[v, v / 2, v * 1.5].join(",");', 'v', 4),
			'4,2,6');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
