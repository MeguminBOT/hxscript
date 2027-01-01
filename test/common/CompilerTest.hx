import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.types.ScriptedClass;

/**
 * One call compiles a world and puts the compiled classes in its place, and a new world over the same sources gets them
 * too. A world that has made its objects already stays as it is.
 */
class CompilerTest {
	static final BEAST:String = 'package p;
class Beast {
	public var hp:Int = 0;
	public function new(hp:Int) { this.hp = hp; }
	public function hit(n:Int):Int { hp -= n; return hp; }
}
';

	static final FIGHT:String = 'package p;
import p.Beast;
class Fight {
	public static function run():Int {
		var b:Beast = new Beast(30);
		var i:Int = 0;
		while (i < 4) { b.hit(5); i += 1; }
		return b.hp;
	}
}
';

	static function world():Environment {
		var env:Environment = new Environment();
		env.addModule(new Module(BEAST, 'Beast', ['p'], 'Beast.hx'));
		env.addModule(new Module(FIGHT, 'Fight', ['p'], 'Fight.hx'));
		env.start();
		return env;
	}

	/** @return What the host gets by asking the world for the class, whichever form runs. */
	static function fought(env:Environment):Dynamic {
		return Reflect.callMethod(null, (cast env.resolve('p.Fight') : ScriptedClass).reflectGetField('run'), []);
	}

	static function sorted(paths:Array<String>):String {
		paths = paths.copy();
		paths.sort(Reflect.compare);
		return paths.join(',');
	}

	public static function run():Void {
		Compiler.reset();
		TestCase.ok('this build can compile', Compiler.available);
		TestCase.eq('nothing says it can not', Compiler.unavailable(), null);

		var begun:Environment = world();
		TestCase.eq('interpreted', fought(begun), 10);
		TestCase.ok('nothing stands in for a class of it', !begun.substituting);

		var late:Report = Compiler.compile(begun);
		TestCase.eq('nothing is compiled once there are objects', late.compiled.length, 0);
		TestCase.eq('both are left out', sorted([for (skip in late.skipped) skip.path]), 'p.Beast,p.Fight');
		TestCase.ok('and it is said why',
			Lambda.exists(late.skipped, skip -> skip.path == 'p.Beast' && skip.reason.indexOf('was made before it could be compiled') >= 0));
		TestCase.eq('it still answers', fought(begun), 10);

		var first:Environment = world();
		TestCase.ok('nothing stands in for a class yet', !first.substituting);
		TestCase.ok('no class is compiled yet', !Compiler.isCompiled('p.Beast') && !Compiler.isCompiled('p.Fight'));
		TestCase.eq('nothing takes its place', Compiler.substitute('p.Fight'), null);

		var report:Report = Compiler.compile(first);
		TestCase.eq('both are compiled', sorted(report.compiled), 'p.Beast,p.Fight');
		TestCase.eq('none is left out', report.skipped.length + report.failed.length, 0);
		TestCase.ok('there is bytecode', report.bytes > 0);
		TestCase.ok('the report says they stand in', report.substituting);
		TestCase.ok('and so does the world', first.substituting);
		TestCase.ok('the compiler knows them', Compiler.isCompiled('p.Beast') && Compiler.isCompiled('p.Fight'));
		TestCase.eq('compiled', fought(first), 10);

		var second:Environment = world();
		var again:Report = Compiler.compile(second);
		TestCase.eq('a new world over the same sources gets them', sorted(again.compiled), 'p.Beast,p.Fight');
		TestCase.ok('they stand in there as well', second.substituting);
		TestCase.eq('and answer', fought(second), 10);

		Compiler.reset();
		TestCase.ok('a reset forgets them', !Compiler.isCompiled('p.Beast') && !Compiler.isCompiled('p.Fight'));
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
