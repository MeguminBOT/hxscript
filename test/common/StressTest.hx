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
		forgetting();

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

	/** @return How much memory is in use when everything nobody holds is gone, in KB, or -1 where the platform does not say. */
	static function inUse():Int {
		#if cpp
		cpp.vm.Gc.run(true);
		cpp.vm.Gc.run(true);
		return Std.int(cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE) / 1024);
		#elseif hl
		hl.Gc.major();
		return Std.int(hl.Gc.stats().currentMemory / 1024);
		#elseif neko
		neko.vm.Gc.run(true);
		var said:{heap:Int, free:Int} = neko.vm.Gc.stats();
		return Std.int((said.heap - said.free) / 1024);
		#else
		return -1;
		#end
	}

	/** Loads a world whose functions are called with arguments, by the host and by each other, and drops it. */
	static function passing(i:Int):String {
		var env:Environment = new Environment();
		env.addModule(new Module('package gone;\nclass Gone {\n\tvar n:Int;\n\tpublic function new(n:Int) this.n = n;\n\tfunction more(by:Int):Int return n + by;\n\tpublic static function go(by:Int):Int return new Gone($i).more(by);\n}\n',
			'Gone', ['gone'], 'gone.Gone'));
		env.start();
		return Std.string(Reflect.callMethod(null, (cast env.resolve('gone.Gone') : ScriptedClass).reflectGetField('go'), [1]));
	}

	/** Interpreted worlds nobody holds any more, whose memory has to come back. */
	static function forgetting():Void {
		for (i in 0...40)
			passing(i);

		var before:Int = inUse();
		if (before < 0)
			return;

		var wrong:Int = 0;
		for (i in 0...200)
			if (passing(i) != Std.string(i + 1))
				wrong++;

		var more:Int = inUse() - before;
		TestCase.eq('200 worlds nobody holds are let go of', wrong + ' wrong' + (more > 6000 ? ', $more KB more' : ''), '0 wrong');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
