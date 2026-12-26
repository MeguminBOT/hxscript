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
 * The refusal path is reached from a script by one construct the emitter writes and the loader
 * rejects: a value of a host enum abstract with no wrapper. Otherwise it is tested where it can be:
 * the guard is proved against bytecode that is definitely bad, and the skip path is proved against a
 * construct the emitter definitely refuses.
 */
class LoadFailureTest {
	/** Read by a script's static initialiser, which throws once this is set. */
	public static var armed:Bool = false;

	public static function run():Void {
		guarded();
		skipping();
		bootThrow();
		narrowing();
		twoFaults();
		narrowingPastThrow();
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

	/**
	 * A module the loader refuses is found and left out, and the rest still compiles as one batch.
	 *
	 * Reading a value of a host enum abstract with no wrapper is a construct the emitter writes and the
	 * loader refuses: the static it names does not link. Split in halves to find it, the batch lost its
	 * references across the cut, so users of a library in the other half were left interpreted as
	 * `compiled elsewhere`. Several users of one library are what makes a split strand some of them.
	 */
	static function narrowing():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('package nlink;\nclass Lib {\n\tpublic static function two():Int { return 2; }\n}\n', 'Lib',
			['nlink'], 'Lib.hx'));
		for (i in 0...6)
			env.addModule(new Module('package nlink;\nimport nlink.Lib;\nclass User$i {\n\tpublic static function go():Int { return Lib.two(); }\n}\n',
				'User$i', ['nlink'], 'User$i.hx'));
		env.addModule(new Module('package nlink;\nclass Bad {\n\tpublic static function go():Int { return HostAutoSize.RIGHT; }\n}\n', 'Bad',
			['nlink'], 'Bad.hx'));
		env.addModule(new Module('package nlink;\nclass BadUser {\n\tpublic static function go():Int { return Bad.go(); }\n}\n', 'BadUser',
			['nlink'], 'BadUser.hx'));
		env.start();

		// The JIT is not what is wrong here, and a batch refused with it off too would leave it off for
		// every test after this one.
		var jit:Bool = Backend.jit;
		Backend.jit = false;
		var report:Report = Compiler.compile(env);
		Backend.jit = jit;

		var refused:Array<String> = [for (entry in report.failed) entry.name];
		TestCase.ok('the loader refused the one module   ' + refused.join(', '), refused.length == 1 && refused[0] == 'Bad');

		var users:Int = 0;
		for (i in 0...6)
			if (report.compiled.indexOf('nlink.User$i') >= 0)
				users++;
		if (users != 6 || report.compiled.indexOf('nlink.Lib') < 0)
			TestCase.bad('narrowing', users + ' of 6 users of the library compiled, the library '
				+ (report.compiled.indexOf('nlink.Lib') >= 0 ? 'did' : 'did not'));
		else
			TestCase.ok('the library and every user of it still compiled', true);

		// It names the refused module without an import, as a class of its package, so it has to stay
		// interpreted with it rather than compile a call to nothing.
		TestCase.ok('the module using the refused one is left interpreted', report.compiled.indexOf('nlink.BadUser') < 0);

		var answer:Dynamic = call(env, 'nlink.User3');
		if (answer != 2)
			TestCase.bad('narrowing', 'a user gave ' + answer + ', expected 2');
		else
			TestCase.ok('a user still answers   ' + answer, true);
	}

	/**
	 * Two modules the loader refuses in one batch: leaving either out alone does not load, so the batch
	 * is split as before, and both are refused.
	 *
	 * Only the modules the complaint names are left out, so the attempts are the two culprits', not one
	 * per module of the batch.
	 */
	static function twoFaults():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('package nboth;\nclass Lib {\n\tpublic static function two():Int { return 2; }\n}\n', 'Lib',
			['nboth'], 'Lib.hx'));
		for (i in 0...4)
			env.addModule(new Module('package nboth;\nclass User$i {\n\tpublic static function go():Int { return Lib.two(); }\n}\n',
				'User$i', ['nboth'], 'User$i.hx'));
		env.addModule(new Module('package nboth;\nclass BadRight {\n\tpublic static function go():Int { return HostAutoSize.RIGHT; }\n}\n',
			'BadRight', ['nboth'], 'BadRight.hx'));
		env.addModule(new Module('package nboth;\nclass BadCenter {\n\tpublic static function go():Int { return HostAutoSize.CENTER; }\n}\n',
			'BadCenter', ['nboth'], 'BadCenter.hx'));
		env.start();

		var jit:Bool = Backend.jit;
		Backend.jit = false;
		var report:Report = Compiler.compile(env);
		Backend.jit = jit;

		var refused:Array<String> = [for (entry in report.failed) entry.name];
		refused.sort(Reflect.compare);
		TestCase.ok('both modules the loader refuses are refused   ' + refused.join(', '),
			refused.length == 2 && refused[0] == 'BadCenter' && refused[1] == 'BadRight');

		var answer:Dynamic = call(env, 'nboth.User2');
		if (answer != 2)
			TestCase.bad('two faults', 'a user gave ' + answer + ', expected 2');
		else
			TestCase.ok('a user still answers   ' + answer, true);
	}

	/**
	 * The module the loader refuses is found with another beside it whose static threw when it started.
	 *
	 * That one is never offered to the loader, and the attempts without the culprit must not offer it
	 * either: its initialiser would throw again as the module boots, and refuse the batch that was
	 * about to load.
	 */
	static function narrowingPastThrow():Void {
		armed = true;

		var env:Environment = new Environment();
		env.addModule(new Module('package npast;\nclass Lib {\n\tpublic static function two():Int { return 2; }\n}\n', 'Lib',
			['npast'], 'Lib.hx'));
		for (i in 0...6)
			env.addModule(new Module('package npast;\nimport npast.Lib;\nclass User$i {\n\tpublic static function go():Int { return Lib.two(); }\n}\n',
				'User$i', ['npast'], 'User$i.hx'));
		env.addModule(new Module('package npast;\nclass Bad {\n\tpublic static function go():Int { return HostAutoSize.RIGHT; }\n}\n', 'Bad',
			['npast'], 'Bad.hx'));
		env.addModule(new Module('package npast;\nclass Threw {\n\tstatic var v:Int = LoadFailureTest.armed ? throw "boot" : 1;\n\tpublic static function go():Int { return 1; }\n}\n',
			'Threw', ['npast'], 'Threw.hx'));

		env.start();

		var jit:Bool = Backend.jit;
		Backend.jit = false;
		var report:Report = Compiler.compile(env);
		Backend.jit = jit;
		armed = false;

		var users:Int = 0;
		for (i in 0...6)
			if (report.compiled.indexOf('npast.User$i') >= 0)
				users++;

		var refused:Array<String> = [for (entry in report.failed) entry.name];
		TestCase.ok('the loader refused the one module, past the one that threw   ' + refused.join(', '),
			refused.length == 1 && refused[0] == 'Bad');
		if (users != 6)
			TestCase.bad('narrowing past a throw', users + ' of 6 users of the library compiled');
		else
			TestCase.ok('every user of the library still compiled', true);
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
