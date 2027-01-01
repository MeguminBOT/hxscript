import hxscript.Environment;
import hxscript.Module;
import hxscript.cppia.Backend;
import hxscript.compile.Compiler;
import hxscript.compile.Result;
import hxscript.types.ScriptedClass;

/**
 * Checks that a host class's static property with no storage reads and writes the same compiled as
 * interpreted.
 *
 * A static was read by name, which is a read of its storage: such a property has none, so it read
 * as null on hxcpp, and libhxcpp's loader refuses the module over it. Haxe goes through the accessor,
 * and so does the interpreter.
 */
class StaticPropTest {
	static var SRC:String = 'package p;
import HostStaticProp;
import HostStaticAlias;
class T {
	public static function readOnly():Dynamic {
		return HostStaticProp.answer;
	}

	public static function written():Dynamic {
		HostStaticProp.scaled = 21;
		return HostStaticProp.scaled;
	}

	public static function plain():Dynamic {
		return HostStaticProp.plain;
	}

	public static function throughAlias():Dynamic {
		HostStaticAlias.scaled = 4;
		return HostStaticAlias.scaled + HostStaticAlias.answer;
	}
}
';

	static var CASES:Array<{name:String, expected:Int}> = [
		{name: 'readOnly', expected: 42},
		// The setter doubles: 21 means the write skipped it, null that nothing was read
		{name: 'written', expected: 42},
		{name: 'plain', expected: 5},
		// Through a typedef of the class: 8 from the setter, 42 from the getter
		{name: 'throughAlias', expected: 50}
	];

	public static function run():Void {
		cpp.cppia.Host.enableJit(Compiler.jit);
		var env = new Environment();
		var m = new Module(SRC, 'T', ['p'], 'probe');
		env.addModule(m);
		m.init(env);
		m.start(env);
		m.startTypes(env);
		var cls:ScriptedClass = cast env.resolve('p.T');
		for (c in CASES)
			TestCase.eq('interpreted ' + c.name, Reflect.callMethod(null, cls.reflectGetField(c.name), []), c.expected);

		var decls = new hxscript.syntax.Parser().parseModule(SRC, 'T', 0, ['p']);
		var r:Result = Backend.compile([{name: 'p.T', decls: decls}]);
		if (r.bytes == null || r.skipped.length > 0) {
			TestCase.bad('compile', 'refused: ' + (r.skipped.length > 0 ? r.skipped[0].reason : 'no bytes'));
			return;
		}

		try {
			var mod = cpp.cppia.Module.fromData(r.bytes.getData());
			mod.boot();
			var built:Class<Dynamic> = mod.resolveClass('p.T');
			for (c in CASES)
				TestCase.eq('compiled ' + c.name, Reflect.callMethod(null, Reflect.field(built, c.name), []), c.expected);
		} catch (e:Dynamic) {
			TestCase.bad('compiled', 'threw ' + e);
		}
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
