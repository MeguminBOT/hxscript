import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * Many modules, and the same ones loaded again and again.
 *
 * Where the build has a compiler, what is loaded is compiled as well. More of everything inside one module is
 * asked by the `sizes` part of the conformance list, which survives a script that ends the process.
 */
class StressTest {
	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;

		modules();
		reloading();

		Sink.printing = wasPrinting;
	}

	/** Runs a class that has a static `go` and answers what it gave, or the error. */
	static function answer(env:Environment, path:String):String {
		try {
			var fn:Null<Dynamic> = null;

			#if (hxscript_cppia || hxscript_hl)
			var native:Null<Dynamic> = Compiler.substitute(path);
			if (native != null)
				fn = Reflect.field(native, 'go');
			#end

			if (fn == null)
				fn = (cast env.resolve(path) : ScriptedClass).reflectGetField('go');

			return Std.string(Reflect.callMethod(null, fn, []));
		} catch (e:Dynamic) {
			return 'threw ' + Std.string(e);
		}
	}

	/** Loads modules, compiled where that is possible, and answers the last one's `go`. */
	static function world(sources:Array<{path:String, code:String}>):String {
		var env:Environment = new Environment();

		for (source in sources) {
			var pack:Array<String> = source.path.split('.');
			var name:String = pack.pop();
			env.addModule(new Module(source.code, name, pack, source.path));
		}

		env.start();

		if (Compiler.available) {
			Compiler.reset();

			var report:Report = Compiler.compile(env);
			if (report.skipped.length + report.failed.length > 0)
				return 'not compiled: ' + report.skipped.concat(report.failed)[0].reason;
		}

		return answer(env, sources[sources.length - 1].path);
	}

	/** A hundred modules, each using the one before. */
	static function modules():Void {
		var sources:Array<{path:String, code:String}> = [
			{
				path: 'chain.m0.C0',
				code: 'package chain.m0;\nclass C0 {\n\tpublic static function go():Int return 1;\n}\n'
			}
		];

		for (i in 1...100)
			sources.push({
				path: 'chain.m$i.C$i',
				code: 'package chain.m$i;\nimport chain.m${i - 1}.C${i - 1};\nclass C$i {\n\tpublic static function go():Int return C${i - 1}.go() + 1;\n}\n'
			});

		TestCase.eq('100 modules in a chain', world(sources), '100');
	}

	/** The same names loaded again and again, as a host does when a script changes on disk. */
	static function reloading():Void {
		var wrong:Array<String> = [];

		for (i in 0...100) {
			var got:String = world([
				{
					path: 'again.Held',
					code: 'package again;\nclass Held {\n\tpublic static var n:Int = $i;\n\tpublic var own:Int = $i;\n\tpublic function new() { n++; }\n}\n'
				},
				{
					path: 'again.Go',
					code: 'package again;\nclass Go {\n\tpublic static function go():String { var h = new Held(); return Held.n + ":" + h.own; }\n}\n'
				}
			]);

			if (got != (i + 1) + ':' + i)
				wrong.push('$i gave $got');
		}

		TestCase.eq('the same two modules loaded 100 times',
			wrong.length == 0 ? '' : wrong.length + ' wrong, first ' + wrong[0], '');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
