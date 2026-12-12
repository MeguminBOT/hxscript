import hxscript.Script;
import hxscript.Module;
import hxscript.Environment;
import TestCase.ok;

/**
 * Static extensions on script-declared classes: that a `using` on one registers at all, that the
 * right one is chosen when several share a method name, and that an error thrown inside the chosen
 * extension reaches the caller.
 *
 * The name-collision case is the point. A `using` used to be matched by method NAME alone, so
 * `(5).twice()` reached whichever extension was registered first regardless of what it accepts.
 */
class UsingTest {
	/**
	 * Runs `body` against two extension modules and returns the result, or `threw: <e>`.
	 *
	 * `StringExt` is registered FIRST and its `twice` returns a marked string, so an `Int` receiver
	 * picking it up is visible in the result rather than coincidentally producing the right number.
	 *
	 * @param body The script body to evaluate.
	 * @return The stringified result, or `threw: <error>`.
	 */
	static function evalWith(body:String):String {
		var env = new Environment();
		env.addModule(new Module("
class StringExt {
    public static function twice(s:String):String return '[' + s + s + ']';
}
", 'StringExt', [], 'StringExt.hxs'));
		env.addModule(new Module("
class IntExt {
    public static function twice(i:Int):Int return i * 2;
    public static function boom(i:Int):Int throw 'from the extension';
}
", 'IntExt', [], 'IntExt.hxs'));
		env.start();

		var out:String = 'threw: <nothing>';
		var s = new Script("
using StringExt;
using IntExt;

function run() return " + body + ";
", 'UsingTest.hxs', env);
		s.onProgramError = function(e:haxe.Exception):Void out = 'threw: ' + e.message;
		s.start();

		try {
			out = Std.string(s.call('run'));
		} catch (e:Dynamic)
			out = 'threw: ' + Std.string(e);
		return out;
	}

	public static function run():Void {
		trace('-- a using on a scripted class registers --');
		// Gating registration on `is Class` skipped scripted classes entirely, so every call through
		// one failed with `Cannot call`.
		ok('string extension resolves', evalWith("'ab'.twice()") == '[abab]');

		trace('-- the receiver type selects the extension --');
		// StringExt is registered first and also declares `twice`; picking by name alone would take it.
		ok('int receiver takes the int extension', evalWith('(5).twice()') == '10');
		ok('string receiver still takes the string one', evalWith("'x'.twice()") == '[xx]');

		trace('-- errors inside an extension are not swallowed --');
		// The resolution loop used to call every candidate inside `try { } catch {}`, so a genuine
		// error inside the matched extension was discarded and reported as `Cannot call`.
		var boom:String = evalWith('(5).boom()');
		ok('the extension error surfaces', boom.indexOf('from the extension') >= 0);
		ok('it is not reported as Cannot call', boom.indexOf('Cannot call') < 0);

		trace('-- no candidate still reports cleanly --');
		ok('unknown method reports', evalWith('(5).notAnExtension()').indexOf('threw') == 0);

		trace('-- a module\'s using on a scripted class --');
		// The class a module uses was looked up without the module's world, so the lookup fell back to
		// `TypeProxy.environment`: the world of whatever interpreter last evaluated an expression. Before
		// anything of its own world had run, the `using` and the import it implies were dropped without
		// an error; after another world had, it could take that world's class of the same name.
		for (extensionFirst in [true, false]) {
			var order:String = extensionFirst ? 'extension module first' : 'using module first';
			hxscript.proxy.TypeProxy.environment = null;
			var got:Array<String> = moduleUsing('HUB', extensionFirst);
			ok('$order: a static method reaches it   ' + got[0], got[0] == 'HUB!');
			ok('$order: an instance method reaches it   ' + got[1], got[1] == 'HUB!');
			ok('$order: so does the import it implies   ' + got[2], got[2] == 'HUB!');
		}

		hxscript.proxy.TypeProxy.environment = null;
		moduleUsing('OTHER WORLD', true);
		var got:Array<String> = moduleUsing('THIS WORLD', true);
		ok('after another world ran: its own world\'s class   ' + got[0], got[0] == 'THIS WORLD!');
	}

	static var USER:String = 'package base;
using ext.Shout;
class User {
	public function new() {}
	public static function viaStatic():String { return "hub".shout(); }
	public function viaInstance():String { return "hub".shout(); }
	public static function viaImport():String { return Shout.shout("hub"); }
}';

	/**
	 * Starts a module using a scripted class and the module declaring it, in the order given rather
	 * than the world's, and calls what reaches the extension.
	 *
	 * @param says What the extension answers, upper-cased, before its `!`: `HUB` for `hub` itself.
	 * @param extensionFirst Whether the module declaring the extension starts first.
	 * @return What a static method, an instance method and the implied import answered.
	 */
	static function moduleUsing(says:String, extensionFirst:Bool):Array<String> {
		var env:Environment = new Environment();
		var answer:String = says == 'HUB' ? 's.toUpperCase()' : '"' + says + '"';
		var ext:Module = new Module('package ext;
class Shout {
	public static function shout(s:String):String { return ' + answer + ' + "!"; }
}', 'Shout', ['ext']);
		var user:Module = new Module(USER, 'User', ['base']);
		env.addModule(ext);
		env.addModule(user);

		var order:Array<Module> = extensionFirst ? [ext, user] : [user, ext];
		for (module in order)
			module.init(env);
		for (module in order) {
			module.start(env);
			module.startTypes(env);
		}

		var cls:hxscript.types.ScriptedClass = cast env.resolve('base.User');
		var attempt = (f:() -> Dynamic) -> try Std.string(f()) catch (e:Dynamic) 'threw: ' + Std.string(e);
		var instance:Dynamic = cls.typeCreateInstance([]);
		var scripted:hxscript.types.IScriptedInstance = cast instance;
		var slots:Map<String, hxscript.runtime.Variable> = @:privateAccess scripted.__vars;
		return [
			attempt(() -> Reflect.callMethod(null, cls.reflectGetField('viaStatic'), [])),
			attempt(() -> Reflect.callMethod(instance, slots.get('viaInstance').r, [])),
			attempt(() -> Reflect.callMethod(null, cls.reflectGetField('viaImport'), []))
		];
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
