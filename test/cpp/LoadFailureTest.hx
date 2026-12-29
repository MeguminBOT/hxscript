import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.cppia.Backend;
import hxscript.compile.Report;
import hxscript.compile.Result;

/**
 * What happens when compiling does not go well.
 *
 * Refusals from the emitter are expected: some constructs have no bytecode spelling, the module keeps
 * running interpreted, and everything around it still compiles. The loader *refusing* a module is not
 * expected, is a defect below the script, and used to end the host process, throwing a bare string naming
 * the fault and nothing inside the module, with nothing catching it.
 *
 * No script reaches the refusal path: nothing of one runs while its bytecode is loaded. So it is tested
 * where it can be: the guard is proved against bytecode that is definitely bad, what is done with the
 * loader's complaint against one that is made up, and the skip path against a construct the emitter
 * definitely refuses.
 */
@:access(hxscript.cppia.Backend)
class LoadFailureTest {
	/** @return A world of a library, some users of it, and modules of other names with a user of the first. */
	static function world(pack:String, users:Int, others:Array<String>):Environment {
		var env:Environment = new Environment();
		function add(name:String, code:String):Void
			env.addModule(new Module('package $pack;\nclass $name {\n\tpublic static function go():Int { return $code; }\n}\n', name, [pack], '$name.hx'));

		add('Lib', '2');
		for (i in 0...users)
			add('User$i', 'Lib.go()');
		for (name in others)
			add(name, '3');
		add('OtherUser', others[0] + '.go()');
		env.start();
		return env;
	}

	public static function run():Void {
		guarded();
		skipping();
		refusedTwice();
		narrowing();
		suspected();
		clean();
	}

	/**
	 * Bytecode the loader cannot read is caught rather than thrown at the host.
	 *
	 * The catch has to be two clauses, and this is what says so: hxcpp raises a loader fault by
	 * throwing a bare string, which is not a `haxe.Exception`, so a single typed catch lets it
	 * straight through. Being alive on the line after the try is the whole assertion.
	 */
	static function guarded():Void {
		var junk:haxe.io.Bytes = haxe.io.Bytes.ofString('CPPIA nonsense that is not a module at all');

		var caught:String = null;

		try {
			var loaded = cpp.cppia.Module.fromData(junk.getData());
			loaded.boot();
		} catch (e:haxe.Exception) {
			caught = e.message;
		} catch (e:Dynamic) {
			caught = Std.string(e);
		}

		TestCase.ok('a bad module is caught, not fatal', caught != null);

		if (caught == null)
			TestCase.bad('bad module', 'the loader accepted junk');
	}

	/**
	 * A module the emitter refuses is reported with its position and leaves the rest compiling.
	 *
	 * An accessor that names nothing is the refusal used, because it is short, has a position, and is the one
	 * kind of refusal that cannot stop being one: every construct picked here before was supported later, and
	 * a property whose accessor is not a spelling the language has can only ever be turned down. Nothing reads
	 * it, so the module still answers interpreted and the fallback can be checked by its answer rather than
	 * only by not throwing. What is being checked is that a refusal carries where it was and does not take the
	 * batch with it.
	 */
	static function skipping():Void {
		var good:String = 'package w;\nclass Good {\n\tpublic static function go():Int { return 41 + 1; }\n}\n';

		var bad:String = 'package w;\n'
			+ 'class Bad {\n'
			+ '\tpublic var v(nonesuch, never):Int = 1;\n'
			+ '\tpublic function new() {}\n'
			+ '\tpublic static function go():Int { return 1; }\n'
			+ '}\n';

		var env:Environment = new Environment();
		env.addModule(new Module(good, 'Good', ['w'], 'Good.hx'));
		env.addModule(new Module(bad, 'Bad', ['w'], 'Bad.hx'));
		env.start();

		var report:Report = Compiler.compile(env);

		TestCase.ok('the refusal is reported', report.skipped.length > 0);
		TestCase.ok('the loader refused nothing', report.failed.length == 0);

		var positioned:Bool = false;
		for (entry in report.skipped)
			if (entry.origin != null && entry.line > 0)
				positioned = true;

		TestCase.ok('the refusal carries a position', positioned);

		var compiled:Bool = report.compiled.indexOf('w.Good') >= 0;
		TestCase.ok('the module beside it still compiled', compiled);

		var answer:Dynamic = call(env, 'w.Bad');
		if (answer != 1)
			TestCase.bad('interpreted fallback', 'gave ' + answer + ', expected 1');
		else
			TestCase.ok('the refused module still runs interpreted   ' + answer, true);
	}

	/**
	 * The loader's refusal is retried once without the JIT, in case the JIT is what it objects to.
	 * When the retry is refused as well, the JIT was not the cause and has to be back on: it used to
	 * stay off for the rest of the process.
	 */
	static function refusedTwice():Void {
		var env:Environment = world('u', 0, ['Odd']);
		var report:Report = Report.empty();
		var junk:Result = {bytes: haxe.io.Bytes.ofString('CPPIA nonsense that is not a module at all'), compiled: ['u.Odd'], skipped: []};
		var jit:Bool = Backend.jit;
		Backend.jit = Backend.jitStarted = true;

		TestCase.ok('what is refused without the JIT too is no fault of it', !Backend.retryWithoutJit(junk, [for (module in env.modules) module], env, report));
		TestCase.ok('the JIT is still on', Compiler.jit);
		TestCase.ok('the JIT retry is still there for a later batch', !Backend.jitDropped);
		TestCase.ok('the world has none of it', !env.substituting && !env.compiled.keys().hasNext());
		Backend.jit = jit;
	}

	/**
	 * A module the loader refuses is found and left out, and the rest still compiles as one batch.
	 *
	 * Split in halves to find it, the batch lost its references across the cut, so users of a library in
	 * the other half were left interpreted. Several users of one library are what makes a split strand
	 * some of them.
	 */
	static function narrowing():Void {
		var env:Environment = world('nlink', 6, ['Bad']);
		var report:Report = Report.empty();
		var modules:Array<Module> = [for (module in env.modules) module];
		var whole:Result = Backend.assemble(hxscript.compile.Assembly.units(modules), [], [], null, false);

		TestCase.ok('the rest of the batch loads', Backend.leaveOut(modules, whole, 'Could not link nlink.Bad', env, report));
		TestCase.eq('the one the loader names is left out', [for (entry in report.failed) entry.name].join(','), 'Bad');
		TestCase.eq('the library and every user of it still compiled',
			['Lib', 'User0', 'User1', 'User2', 'User3', 'User4', 'User5'].filter(name -> report.compiled.indexOf('nlink.$name') < 0).join(','), '');

		// It names the refused module without an import, as a class of its package, so it has to stay
		// interpreted with it rather than compile a call to nothing.
		TestCase.ok('the module using the refused one is left interpreted', report.compiled.indexOf('nlink.OtherUser') < 0);
		TestCase.eq('all of them answer', [for (name in ['User3', 'Bad', 'OtherUser']) call(env, 'nlink.$name')].join(','), '2,3,3');
	}

	/**
	 * Only the modules that write a name the complaint holds are tried without, so that a refusal does not
	 * cost one attempt per module of the batch.
	 */
	static function suspected():Void {
		var env:Environment = world('nboth', 4, ['BadRight', 'BadCenter']);
		var modules:Array<Module> = [for (module in env.modules) module];
		var whole:Result = Backend.assemble(hxscript.compile.Assembly.units(modules), [], [], null, false);
		function names(fault:String):String {
			var found:Array<String> = [for (module in Backend.suspects(modules, whole, fault)) module.name];
			found.sort(Reflect.compare);
			return found.join(',');
		}

		TestCase.eq('two modules the complaint names, and the one that uses them', names('neither nboth.BadRight nor nboth.BadCenter links'),
			'BadCenter,BadRight,OtherUser');
		TestCase.eq('part of a longer name is none', names('NotBadCenterAtAll is unknown'), '');
		TestCase.eq('a complaint that names nothing', names('Bad Set expr'), '');
	}

	/** A world with nothing wrong with it reports no failures at all. */
	static function clean():Void {
		var source:String = 'package v;\nclass Fine {\n\tpublic static function go():Int { return 7; }\n}\n';

		var env:Environment = new Environment();
		env.addModule(new Module(source, 'Fine', ['v'], 'Fine.hx'));
		env.start();

		var report:Report = Compiler.compile(env);

		TestCase.ok('a clean world fails nothing', report.failed.length == 0);

		var answer:Dynamic = call(env, 'v.Fine');
		if (answer != 7)
			TestCase.bad('clean world', 'gave ' + answer + ', expected 7');
		else
			TestCase.ok('a clean world still answers   ' + answer, true);
	}

	/**
	 * Calls a scripted class's `go`.
	 *
	 * @param env The world.
	 * @param path The class path.
	 * @return Whatever it returned, or the failure as a string.
	 */
	static function call(env:Environment, path:String):Dynamic {
		try {
			var cls:hxscript.types.ScriptedClass = cast env.resolve(path);
			return Reflect.callMethod(null, cls.reflectGetField('go'), []);
		} catch (e:Dynamic) {
			return 'threw: ' + e;
		}
	}
}
