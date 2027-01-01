import hxscript.Script;
#if hxs_compiled
import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.error.Phase;
import hxscript.error.Sink;
#end

/**
 * A script that fails in a program whose output is closed, as that of a game started without a console is.
 *
 * Nothing it prints can be seen, so its exit code says how it went, see `test/closed-output.sh`.
 */
class ClosedOutput {
	/** What it ends with when the error of the script was only that. */
	static inline final SURVIVED:Int = 42;

	static function main():Void {
		var fails:Script = new Script('trace("said"); nowhere();', 'closed');
		fails.start();

		var after:Dynamic = new Script('trace("said"); 40 + 2;', 'closed').start();
		var isRight:Bool = fails.failed && after == 42;
		#if hxs_compiled
		isRight = isRight && compiled();
		#end
		Shell.exit(isRight ? SURVIVED : 3);
	}

	#if hxs_compiled
	/** @return Whether a script fails after it was compiled, too, and goes on once the host has reported that. */
	static function compiled():Bool {
		var world:Environment = new Environment();
		world.addModule(new Module('class T {
			static var none:Array<Int> = null;
			public static function fails():Void { trace("said"); none.push(1); }
			public static function goes():Int { trace("said"); return 42; }
		}', 'T', [], 'closed'));
		Compiler.compile(world);

		var made:Dynamic = Compiler.substitute('T');
		if (made == null)
			return false;

		var hasFailed:Bool = false;
		try {
			Reflect.callMethod(null, Reflect.field(made, 'fails'), []);
		} catch (e:haxe.Exception) {
			hasFailed = true;
			Sink.caught(e, PRun, 'a compiled script');
		}

		return hasFailed && Reflect.callMethod(null, Reflect.field(made, 'goes'), []) == 42;
	}
	#end
}
