import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.cppia.Backend;
import hxscript.compile.Unit;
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
 * The refusal path cannot be reached from a script, because reaching it means finding a construct
 * the emitter emits and the loader rejects, and every one of those found so far has been fixed. So
 * it is tested where it can be: the guard is proved against bytecode that is definitely bad, and the
 * skip path is proved against a construct the emitter definitely refuses.
 */
class LoadFailureTest {
	/** Read by a script's static initialiser, which throws once this is set. */
	public static var armed:Bool = false;

	public static function run():Void {
		guarded();
		skipping();
		refusedUser();
		bootThrow();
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
	 * A module that names a refused one is left interpreted with it, and the rest still compiles.
	 *
	 * The batch is written whole first, and only a refusal sends it through the module-by-module
	 * trials. What those owe the host is the same answer as before: the refused module out, the one
	 * leaning on it out with it because it could not link, and the module beside them compiled.
	 */
	static function refusedUser():Void {
		var good:String = 'package r;\nclass Good {\n\tpublic static function go():Int { return 42; }\n}\n';

		var bad:String = 'package r;\n'
			+ 'class Bad {\n'
			+ '\tpublic var v(nonesuch, never):Int = 1;\n'
			+ '\tpublic function new() {}\n'
			+ '\tpublic static function one():Int { return 1; }\n'
			+ '\tpublic static function go():Int { return 1; }\n'
			+ '}\n';

		var user:String = 'package r;\nclass User {\n\tpublic static function go():Int { return Bad.one() + 2; }\n}\n';

		var env:Environment = new Environment();
		env.addModule(new Module(good, 'Good', ['r'], 'Good.hx'));
		env.addModule(new Module(bad, 'Bad', ['r'], 'Bad.hx'));
		env.addModule(new Module(user, 'User', ['r'], 'User.hx'));
		env.start();

		var report:Report = Compiler.compile(env);

		var reasons:Map<String, String> = [for (entry in report.skipped) entry.name => entry.reason];

		TestCase.ok('the refused module is reported', reasons.exists('Bad'));
		TestCase.ok('the module naming it is left interpreted, and says why',
			reasons.exists('User') && reasons.get('User').indexOf('r.Bad') >= 0);
		TestCase.ok('the module beside them still compiled', report.compiled.indexOf('r.Good') >= 0);
		TestCase.ok('neither of them did', report.compiled.indexOf('r.Bad') < 0 && report.compiled.indexOf('r.User') < 0);
		TestCase.ok('the loader refused nothing', report.failed.length == 0);

		var answer:Dynamic = call(env, 'r.User');
		if (answer != 3)
			TestCase.bad('interpreted user', 'gave ' + answer + ', expected 3');
		else
			TestCase.ok('the module naming it still runs interpreted   ' + answer, true);
	}

	/**
	 * A static initialiser that throws only when the compiled module boots costs that module, not the
	 * JIT.
	 *
	 * The loader's refusal is retried once without the JIT, in case the JIT is what it objects to.
	 * When the retry is refused as well, the JIT was not the cause and has to be back on: it used to
	 * stay off for the rest of the process. The flag is set after the world starts, so the
	 * interpreted run of the initialiser passes and only the boot throws.
	 */
	static function bootThrow():Void {
		var odd:String = 'package u;\nclass Odd {\n\tstatic var v:Int = LoadFailureTest.armed ? throw "boot" : 1;\n'
			+ '\tpublic static function go():Int { return v; }\n}\n';
		var fine:String = 'package u;\nclass Fine {\n\tpublic static function go():Int { return 5; }\n}\n';

		var env:Environment = new Environment();
		env.addModule(new Module(odd, 'Odd', ['u'], 'Odd.hx'));
		env.addModule(new Module(fine, 'Fine', ['u'], 'Fine.hx'));
		env.start();

		armed = true;
		var report:Report = Compiler.compile(env);
		armed = false;

		TestCase.ok('the module whose boot throws is refused', report.failed.length == 1 && report.failed[0].name == 'Odd');
		TestCase.ok('the module beside it still compiled', report.compiled.indexOf('u.Fine') >= 0);
		TestCase.ok('the JIT is still on', Compiler.jit);
		TestCase.ok('the JIT retry is still there for a later batch', Reflect.field(hxscript.cppia.Backend, 'jitDropped') == false);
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
