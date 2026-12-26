import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * The step from source to compiled classes, on whichever back end the build has: what is refused, what
 * that costs the rest, and what the host sees of the result.
 *
 * What a compiled script answers is asked by the conformance list.
 */
class CompiledTest {
	/** Read by a script's static initialiser, which throws while this is set. */
	public static var armed:Bool = false;

	/** Read by a compiled script after the host has changed it. */
	public static var level:Int = 1;

	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;

		TestCase.ok('this build has a compiler', Compiler.available);

		refused();
		threw();
		reloaded();
		homes();
		errors();

		Sink.printing = wasPrinting;
	}

	/** Puts modules, each in package `p` and named after the class it starts with, into a world and starts it. */
	static function world(sources:Array<String>):Environment {
		var env:Environment = new Environment();

		for (source in sources) {
			var name:String = source.split(' ')[1];
			env.addModule(new Module('package p;\n' + source, name, ['p'], name + '.hx'));
		}

		env.start();
		return env;
	}

	/** Calls a static of a class of a world, through the class that stands in for it when there is one. */
	static function call(env:Environment, path:String, ?args:Array<Dynamic>):Dynamic {
		var native:Null<Dynamic> = Compiler.substitute(path);
		var fn:Null<Dynamic> = native == null ? null : Reflect.field(native, 'go');

		if (fn == null)
			fn = (cast env.resolve(path) : ScriptedClass).reflectGetField('go');

		return Reflect.callMethod(null, fn, args ?? []);
	}

	/** A module that has no compiled form is named with a reason and a line, and costs no other module. */
	static function refused():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Good {\n\tpublic static function go():Int return 41 + 1;\n}\n',
			'class Bad {\n\tpublic var v(nonesuch, never):Int = 1;\n\tpublic static function go():Int return 1;\n}\n'
		]);
		var report:Report = Compiler.compile(env);

		TestCase.eq('one module is refused', [for (skip in report.skipped) skip.name].join(','), 'Bad');
		TestCase.ok('it says why', report.skipped.length > 0 && report.skipped[0].reason != null && report.skipped[0].reason != '');
		TestCase.eq('it says where',
			report.skipped.length > 0 ? report.skipped[0].origin + ':' + report.skipped[0].line : '', 'Bad.hx:3');
		TestCase.ok('the one beside it is compiled', report.compiled.indexOf('p.Good') >= 0);
		TestCase.eq('both answer', call(env, 'p.Good') + ',' + call(env, 'p.Bad'), '42,1');
	}

	/** A module whose static initialiser throws costs no other module, whenever it throws. */
	static function threw():Void {
		var sources:Array<String> = [
			'class Odd {\n\tstatic var v:Int = CompiledTest.armed ? throw "boot" : 1;\n\tpublic static function go():Int return v;\n}\n',
			'class Fine {\n\tpublic static function go():Int return 5;\n}\n'
		];

		Compiler.reset();
		armed = true;
		var env:Environment = world(sources);
		var report:Report = Compiler.compile(env);
		armed = false;

		TestCase.ok('thrown as the world starts, the one beside it is compiled',
			report.compiled.indexOf('p.Fine') >= 0);
		TestCase.eq('and answers', call(env, 'p.Fine'), 5);

		Compiler.reset();
		env = world(sources);
		armed = true;
		report = Compiler.compile(env);
		armed = false;

		TestCase.ok('thrown as the bytecode starts, the one beside it is compiled',
			report.compiled.indexOf('p.Fine') >= 0);
		TestCase.eq('and answers too', call(env, 'p.Fine'), 5);
	}

	/** The same names with other source: what was made before keeps its code, what is made now has the new. */
	static function reloaded():Void {
		function source(text:String):Array<String> {
			return [
				'class Held {\n\tpublic static var made:Int = 0;\n\tpublic var n:Int;\n\tpublic function new() { n = ++made; }\n\tpublic function tell():String return "$text:" + n + ":" + made;\n}\n',
				'class Maker {\n\tpublic static function go():Dynamic return new Held();\n}\n'
			];
		}

		Compiler.reset();
		var before:Environment = world(source('one'));
		Compiler.compile(before);
		var first:Dynamic = call(before, 'p.Maker');
		var firstTells:Dynamic = Reflect.field(first, 'tell');

		TestCase.eq('an object of the first world', Reflect.callMethod(first, firstTells, []), 'one:1:1');

		Compiler.reset();
		var after:Environment = world(source('two'));
		Compiler.compile(after);
		call(after, 'p.Maker');
		var second:Dynamic = call(after, 'p.Maker');

		TestCase.eq('an object of the second', Reflect.callMethod(second, Reflect.field(second, 'tell'), []),
			'two:2:2');
		TestCase.eq('the first keeps its code and its statics',
			Reflect.callMethod(first, Reflect.field(first, 'tell'), []), 'one:1:1');
	}

	/** A static has one home: the host, the compiled class and the scripted one read and write the same value. */
	static function homes():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Store {\n\tpublic static var n:Int = 1;\n\tpublic static function go(by:Int):Int { n += by; return n * CompiledTest.level; }\n}\n'
		]);
		Compiler.compile(env);

		var scripted:ScriptedClass = cast env.resolve('p.Store');

		TestCase.eq('compiled code writes its static', call(env, 'p.Store', [4]), 5);
		TestCase.eq('the scripted class reads it', scripted.reflectGetField('n'), 5);

		scripted.reflectSetField('n', 10);
		TestCase.eq('and what the scripted class was given, compiled code reads', call(env, 'p.Store', [1]), 11);

		level = 3;
		TestCase.eq('a static of the host is read when it is used', call(env, 'p.Store', [0]), 33);
		level = 1;
	}

	/** An error in compiled code reaches the host, which goes on, and so does the script. */
	static function errors():Void {
		Compiler.reset();

		var env:Environment = world(['class Fails {\n\tpublic static function go(how:Int):String {\n'
			+
			'\t\tswitch (how) {\n\t\t\tcase 0: throw "thrown";\n\t\t\tcase 1: var o:Fails = null; o.tell();\n\t\t\tcase 2: var a:Array<Int> = null; a.push(1);\n'
			+
			'\t\t\tcase 3: var o:Fails = null; o.n = 1;\n\t\t\tcase 4: CompiledTest.fail();\n\t\t\tcase _:\n\t\t}\n\t\treturn "went on";\n\t}\n'
			+ '\tpublic var n:Int;\n\tpublic function new() {}\n\tpublic function tell():Void {}\n}\n']);
		var report:Report = Compiler.compile(env);

		TestCase.ok('it is compiled', report.compiled.indexOf('p.Fails') >= 0);

		for (how => what in [
			'a thrown text',
			'a method called through null',
			'a method of an array called through null',
			'a field written through null',
			'an error of the host'
		]) {
			var got:String = 'no error';
			try {
				call(env, 'p.Fails', [how]);
			} catch (e:Dynamic) {
				got = 'an error';
			}

			TestCase.eq('$what reaches the host', got, 'an error');
			TestCase.eq('and the class answers afterwards', call(env, 'p.Fails', [9]), 'went on');
		}
	}

	/** Called by a compiled script. */
	public static function fail():Void {
		throw new haxe.Exception('of the host');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
