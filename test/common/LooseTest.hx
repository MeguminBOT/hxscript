import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.error.Sink;

/**
 * A loose script and the host around it: what each hands the other, before, during and after a run.
 *
 * What a loose script answers is asked by the conformance list. This is about the rest of the object: its
 * variables, its functions once it has run, running it again and giving it other source.
 */
class LooseTest {
	/** One value of every kind a variable can hold, as source, and what it reads as. */
	static final KINDS:Array<Array<String>> = [
		['null', 'null'],
		['1', '1'],
		['1.5', '1.5'],
		['true', 'true'],
		['"text"', 'text'],
		['[1, 2]', '[1,2]'],
		['{a: 1}.a', '1'],
		['["k" => 3]["k"]', '3'],
		['(function() return 7)()', '7']
	];

	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;

		kinds();
		structures();
		variables();
		functions();
		again();
		errors();
		world();
		numbers();

		Sink.printing = wasPrinting;
	}

	/**
	 * @param source A loose script.
	 * @param given What the world it runs in holds, by name.
	 * @return The script's value as text, or `failed`.
	 */
	public static function value(source:String, ?given:Map<String, Dynamic>):String {
		var script:Script = new Script(source, 'loose', given == null ? null : having(given));
		var out:Dynamic = script.start();
		return script.failed ? 'failed' : Std.string(out);
	}

	/** @return A world with these variables. */
	static function having(given:Map<String, Dynamic>):Environment {
		var env:Environment = new Environment();

		for (name => held in given)
			env.variables.set(name, held);

		return env;
	}

	/** A variable without a type takes a value of any kind after any other. */
	static function kinds():Void {
		for (first in KINDS) {
			var wrong:Array<String> = [];

			for (second in KINDS) {
				var got:String = value('var x = ${first[0]}; x = ${second[0]}; x;');
				if (got != second[1])
					wrong.push('${second[0]} gives $got');
			}

			TestCase.eq('a variable holding ${first[0]} takes any other value', wrong.join(', '), '');
		}

		TestCase.eq('a variable changing kind in a loop',
			value('var x = null; var s = ""; for (v in [1, "a", 2.5, true, null, 3]) { x = v; s += x + ","; } s;'),
			'1,a,2.5,true,null,3,');
		TestCase.eq('an argument changing kind',
			value('function f(x) { x = "a" + x; x = x.length; return x; } f(12);'), '3');
	}

	/** A structure made by the host with its types known, and one made without. */
	static function structures():Void {
		var typed:{a:Int, b:String} = {a: 1, b: 'x'};
		var loose:Dynamic = {a: 1, b: 'x'};
		var source:String = 'o.a = o.a + 1; o.c = "new"; o.a + o.b + o.c;';

		TestCase.eq('a structure the host typed', value(source, ['o' => typed]), '2xnew');
		TestCase.eq('the host sees what was written to it', typed.a, 2);
		TestCase.eq('a structure the host did not type', value(source, ['o' => loose]), '2xnew');
		TestCase.eq('its fields',
			value('var f = Reflect.fields(o); f.sort(Reflect.compare); f.join(",");', ['o' => loose]), 'a,b,c');
	}

	static function variables():Void {
		var list:Array<Int> = [1, 2];
		var script:Script = new Script('list.push(3); var made = [4]; seen = list.length + given;', 'variables',
			having(['list' => list, 'given' => 10]));
		script.start();

		TestCase.eq('the host sees a variable the script set', script.variables.get('seen'), 13);
		TestCase.eq('an array of the host is the same array', list.join(','), '1,2,3');
		TestCase.eq('a function of the host is called',
			value('twice(4) + twice(0.5);', ['twice' => function(n:Float):Float return n * 2]), '9');
		TestCase.eq('a function of the host is given one of the script',
			value('later(function(n) return n + 1);', ['later' => function(f:Dynamic):Int return f(5)]), '6');
	}

	static function functions():Void {
		TestCase.eq('an error of the host caught by the script',
			value('try { fail(); "no"; } catch (e:Dynamic) { "caught " + e; }', ['fail' => function():Void throw 'it']),
			'caught it');

		var script:Script = new Script('var count = 0; function up(by = 1) { count += by; return count; } function pair(a, ?b) return a + ":" + b;',
			'functions');
		script.start();

		TestCase.eq('a function called after the script has ended', script.call('up'), 1);
		TestCase.eq('it keeps what it changed', script.call('up', [4]), 5);
		TestCase.eq('an optional argument left out', script.call('pair', [1]), '1:null');
		TestCase.eq('an optional argument given', script.call('pair', [1, 2]), '1:2');
	}

	static function again():Void {
		var script:Script = new Script('var n = 0; for (i in 0...3) n += i; n;', 'again');

		TestCase.eq('a script run once', script.start(), 3);
		TestCase.eq('and once more', script.start(), 3);

		script.parse('var n = "other"; n + 1;');
		TestCase.eq('and with other source', script.start(), 'other1');
	}

	static function errors():Void {
		var heard:Array<String> = [];
		var script:Script = new Script('var o = null; o.f();', 'errors');
		script.onProgramError = function(e:haxe.Exception):Void heard.push(e.message);

		TestCase.eq('a script that fails answers nothing', script.start(), null);
		TestCase.ok('it says so', script.failed);
		TestCase.eq('its hook hears it once', heard.length, 1);

		script.parse('5;');
		TestCase.eq('it runs again with source that works', script.start(), 5);
		TestCase.ok('and no longer says it failed', !script.failed);

		var broken:Script = new Script('var = ;', 'broken');
		TestCase.ok('source that does not parse leaves no program', broken.program == null);
		TestCase.eq('running it answers nothing', broken.start(), null);
		TestCase.ok('and counts as failed', broken.failed);
	}

	/** A loose script inside a world sees its variables and its modules. */
	static function world():Void {
		var env:Environment = new Environment();
		env.variables.set('shared', 40);
		env.addModule(new Module('package tools;\nclass Adder {\n\tpublic static function add(n:Int):Int return n + 2;\n}\n',
			'Adder',
			['tools'], 'Adder.hx'));
		env.start();

		TestCase.eq('a class of its world by its path', new Script('tools.Adder.add(shared);', 'inside', env).start(),
			42);
		TestCase.eq('a class of its world imported',
			new Script('import tools.Adder; Adder.add(shared) + 1;', 'inside', env).start(), 43);
	}

	static function numbers():Void {
		TestCase.eq('a NaN of the host',
			value('[v == v, v != v, v < 1, v > 1, Math.isNaN(v)].join(",");', ['v' => Math.NaN]),
			'false,true,false,false,true');
		TestCase.eq('an infinity of the host',
			value('[v > 1, v == v, Math.isFinite(v)].join(",");', ['v' => Math.POSITIVE_INFINITY]), 'true,true,false');
		TestCase.eq('two equal numbers of the host',
			value('[a == b, a != b, a >= b, a == c].join(",");', ['a' => 100000, 'b' => 100000, 'c' => 100000.0]),
			'true,false,true,true');
		TestCase.eq('two equal texts of the host',
			value('[a == b, a < c].join(",");', ['a' => 'x' + Std.string(1), 'b' => 'x1', 'c' => 'x2']), 'true,true');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
