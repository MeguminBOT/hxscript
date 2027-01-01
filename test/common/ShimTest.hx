import hxscript.Config;
import hxscript.Script;
import TestCase.eq;

/**
 * Call shims, which stand in for members with no runtime form, reached every way a script names one:
 * on a receiver, on the class, by bare name in a script bound to an object, and, where the build
 * generates bridges, by bare name, through `this` and through `super` inside a scripted subclass.
 *
 * The bare and `super` forms are the ones worth pinning down. A call on a receiver asked the shim
 * table from the start and the other two never reached it, so inside a subclass `bump(2)` was a null
 * function and `super.bump(2)` an unknown name, while `this.bump(2)` worked. ceramic's `scale`,
 * `hits` and input polling are all of this kind.
 */
class ShimTest {
	/** The shims, registered for the length of the test only. */
	static function register():Void {
		Config.callShims.set('HostShimmed.bump', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var host:HostShimmed = o;
			host.bump(args[0]);
			return null;
		});

		Config.callShims.set('HostShimmed.twice', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			return HostShimmed.twice(args[0]);
		});
	}

	static function unregister():Void {
		Config.callShims.remove('HostShimmed.bump');
		Config.callShims.remove('HostShimmed.twice');
	}

	/**
	 * Calls the script's `run` with a fresh host.
	 *
	 * @param source The script, declaring `run(h)`.
	 * @return What `run` returned, or what it threw.
	 */
	static function result(source:String):String {
		var script:Script = new Script(source, 'ShimTest.hxs');
		script.onProgramError = function(e:haxe.Exception):Void {};
		script.start();

		try {
			return Std.string(script.call('run', [new HostShimmed()]));
		} catch (e:Dynamic) {
			return 'threw ' + Std.string(e);
		}
	}

	/**
	 * Runs a script bound to a fresh host, as `Interp.parent`.
	 *
	 * @param body The script.
	 * @return What the host's `total` came to.
	 */
	static function bound(body:String):Int {
		var host:HostShimmed = new HostShimmed();
		var script:Script = new Script(body, 'ShimTest.hxs');

		script.interp.parent = host;
		script.onProgramError = function(e:haxe.Exception):Void TestCase.bad(body, e.message);
		script.start();

		return host.total;
	}

	public static function run():Void {
		register();

		eq('on a receiver', result('function run(h) { h.bump(3); return h.total; }'), '3');
		eq('on the class', result('function run(h) return HostShimmed.twice(5);'), '10');

		eq('by bare name, bound to an object', bound('bump(4);'), 4);
		eq('twice by bare name, bound to an object', bound('bump(4); bump(1);'), 5);
		eq('a script function of the same name wins', bound('function bump(n:Int) {} bump(4);'), 0);

		var sub:String = 'class Sub extends HostShimmed {\n'
			+ '\tpublic function new() super();\n'
			+ '\tpublic function bare() bump(2);\n'
			+ '\tpublic function self() this.bump(3);\n'
			+ '\tpublic function above() super.bump(4);\n'
			+ '}\n';

		var after:String->String = function(call:String):String {
			return result(sub + 'function run(h) { var s = new Sub(); ' + call + '; return s.total; }');
		};

		eq('by bare name in a subclass', after('s.bare()'), '2');
		eq('through this in a subclass', after('s.self()'), '3');
		eq('through super in a subclass', after('s.above()'), '4');
		eq('on a subclass instance from outside', after('s.bump(5)'), '5');

		unregister();
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
