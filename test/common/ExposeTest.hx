import hxscript.Config;
import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.macro.Expose;
import hxscript.types.ScriptedClass;

/** A host type a script may name, with statics it may reach by a bare name. */
@:scriptAmbient
class Armoury {
	@:scriptStatic('armoury')
	public static var shared:Armoury = new Armoury();

	@:scriptStatic
	public static var version:Int = 3;

	public var stock:Int = 12;

	public function new() {}

	public function take(n:Int):Int {
		stock -= n;
		return stock;
	}
}

/** Not marked, so the emitter should not be told where it lives. */
class Hidden {
	public static var secret:Int = 99;

	public function new() {}
}

/** Checks the macro finds what is marked, and that a script reaches it by the name it was given, interpreted and compiled. */
class ExposeTest {
	/** `armoury`, `version` and `Armoury` are bare names here: no import, no declaration. */
	static final RAID:String = 'package s;\nclass Raid {\n\tpublic static function go():String {\n'
		+ '\t\tvar left:Int = armoury.take(5);\n\t\tvar other:Armoury = new Armoury();\n\t\treturn left + version + "," + other.take(2);\n\t}\n}\n';

	/** Names what is not marked. */
	static final THIEF:String = 'package s;\nclass Thief {\n\tpublic static function go():Int return secret;\n}\n';

	public static function run():Void {
		var types:Array<String> = Expose.ambient();
		var binds:Array<String> = Expose.statics();

		TestCase.ok('a marked type is found', types.contains('Armoury'));
		TestCase.ok('one that is not marked is left out', !types.contains('Hidden'));
		TestCase.ok('a static with a name of its own', binds.contains('armoury=Armoury::shared'));
		TestCase.ok('a static under its own name', binds.contains('version=Armoury::version'));
		TestCase.ok('one that is not marked is left out of them', !Lambda.exists(binds, bind -> bind.indexOf('Hidden') >= 0));

		var wasAmbient:Array<String> = Compiler.ambient;
		var wasStatics:Array<String> = Compiler.statics;
		Expose.apply();
		TestCase.eq('the compiler is told the types', Compiler.ambient.join(','), types.join(','));
		TestCase.eq('the interpreter is told the statics', Config.globalStatics.get('armoury'), 'Armoury::shared');

		Compiler.reset();
		var env:Environment = new Environment();
		env.addModule(new Module(RAID, 'Raid', ['s'], 'Raid.hx'));
		env.addModule(new Module(THIEF, 'Thief', ['s'], 'Thief.hx'));
		env.start();

		Armoury.shared.stock = 12;
		TestCase.eq('interpreted', go(env, 's.Raid'), '10,10');
		TestCase.eq('it is the object of the host', Armoury.shared.stock, 7);
		TestCase.ok('interpreted, what is not marked is not known', told(env).indexOf('secret') >= 0);

		Armoury.shared.stock = 12;
		var report:Report = Compiler.compile(env);
		TestCase.eq('it is compiled', report.compiled.join(','), 's.Raid');
		TestCase.eq('compiled', go(env, 's.Raid'), '10,10');
		TestCase.eq('it is the object of the host, compiled', Armoury.shared.stock, 7);
		TestCase.eq('what is not marked is not known to the compiler', [for (skip in report.skipped) skip.path + ' ' + skip.reason].join(','),
			's.Thief Unknown identifier: secret');

		Compiler.ambient = wasAmbient;
		Compiler.statics = wasStatics;
		for (bind in binds)
			Config.globalStatics.remove(bind.substr(0, bind.indexOf('=')));
		Compiler.reset();
	}

	/** @return What `go` of a class answers, compiled when the class is. */
	static function go(env:Environment, path:String):Dynamic {
		var native:Null<Dynamic> = Compiler.substitute(path);
		var fn:Dynamic = native == null ? (cast env.resolve(path) : ScriptedClass).reflectGetField('go') : Reflect.field(native, 'go');
		return Reflect.callMethod(null, fn, []);
	}

	/** @return What `Thief` throws, or what it answers. */
	static function told(env:Environment):String {
		return try 'answers ' + go(env, 's.Thief') catch (e:Dynamic) Std.string(e);
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
