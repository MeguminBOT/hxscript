import hxscript.Environment;
import hxscript.Module;
#if hxscript_hl
import hxscript.compile.Compiler;
#end
import twins.followed.Emptied;
import twins.grids.nulls.ANullableResult;
import twins.grids.nulls.AResult;
import twins.grids.nulls.AResultInABlock;
import twins.grids.nulls.AnArrowFunction;
import twins.told.chosen.AnArgument;

/** Errors that functions of the host catch, which once ended programs gcc made on Windows, or took values of theirs away. */
class CaughtTest {
	public static function run():Void {
		#if hxscript_hl
		if (Compiler.available)
			load();
		#end

		Say.all();
		Emptied.toldBefore();
		TestCase.ok('goes on after an error in a long function', Say.all().length > 0);

		for (ask in [ANullableResult.asked, AResult.asked, AResultInABlock.asked, AnArrowFunction.asked, AnArgument.asked]) {
			var ended:String = 'by itself';
			try {
				ask();
			} catch (e:Dynamic) {
				ended = 'with ' + Std.string(e);
			}
			TestCase.eq('a function that catches errors ends after ${Say.all().length} answers', ended, 'by itself');
		}
	}

	#if hxscript_hl
	/** Compiles a script before any error was thrown, as the first one tells the platform which way out of errors there is. */
	static function load():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('class First { public static function go():Int return 1; }', 'First', [], 'First'));
		env.start();
		TestCase.eq('a script is compiled first', Compiler.compile(env).compiled.join(','), 'First');
	}
	#end

	static function main():Void {
		run();
		TestCase.exit();
	}
}
