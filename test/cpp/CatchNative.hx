import hxscript.Environment;
import hxscript.Module;
import hxscript.cppia.Backend;
import hxscript.compile.Compiler;
import hxscript.compile.Result;
import hxscript.types.ScriptedClass;

/**
 * Checks whether a native failure inside compiled code can be caught by the script that caused it.
 *
 * A script's own `throw` is a value the interpreter and cppia both understand. Calling something that
 * turned out to be null is not: it fails inside the runtime, and whether that unwinds into a script's
 * `catch` or straight past it decides whether a guard around risky code is worth anything.
 */
class CatchNative {
	static var SRC:String = 'package p;
class T {
	public static function run(f:Dynamic):Dynamic {
		try {
			f();
			return "called";
		} catch (e:Dynamic) {
			return "caught";
		}
	}
}
';

	public static function run():Void {
		cpp.cppia.Host.enableJit(Compiler.jit);

		var env = new Environment();
		var m = new Module(SRC, 'T', ['p'], 'probe');
		env.addModule(m);
		m.init(env);
		m.start(env);
		m.startTypes(env);

		var cls:ScriptedClass = cast env.resolve('p.T');
		TestCase.eq('interpreted, a null function called by a script', safely(cls.reflectGetField('run'), null), 'caught');
		TestCase.eq('interpreted, one that is there', safely(cls.reflectGetField('run'), () -> {}), 'called');

		var decls = new hxscript.syntax.Parser().parseModule(SRC, 'T', 0, ['p']);
		var r:Result = Backend.compile([{name: 'p.T', decls: decls}]);
		if (r.bytes == null) {
			TestCase.bad('compile', 'refused: ' + r.skipped[0].reason);
			return;
		}

		var mod = cpp.cppia.Module.fromData(r.bytes.getData());
		mod.boot();
		var run:Dynamic = Reflect.field(mod.resolveClass('p.T'), 'run');
		TestCase.eq('compiled, a null function called by a script', safely(run, null), 'caught');
		TestCase.eq('compiled, one that is there', safely(run, () -> {}), 'called');
	}

	/** @return What the script answers when it is given a function to call, or what escaped. */
	static function safely(fn:Dynamic, called:Null<Void->Void>):String {
		try {
			return Std.string(Reflect.callMethod(null, fn, [called]));
		} catch (e:Dynamic) {
			return 'ESCAPED: ' + e;
		}
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
