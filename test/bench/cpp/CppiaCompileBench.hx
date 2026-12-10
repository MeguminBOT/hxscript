import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;

/**
 * Measures what compiling a world costs as it grows.
 *
 * A host that loads every mod or every level script into one world offers all of it to one compile,
 * so the cost per module is what decides whether a large world starts in a second or in ten. Each row
 * is a world of that many modules in one package, every one naming the one before it, compiled once.
 * A cost that grows with the world shows as a rising ms/module column.
 *
 * Run from the repository root:
 *
 *   haxe -cp src -cp test/bench/cpp -D scriptable -D hxscript_cppia -dce no \
 *     --macro hxscript.macro.Keep.run() -main CppiaCompileBench -cpp bin_test/bench/compile
 *   ./bin_test/bench/compile/CppiaCompileBench
 */
class CppiaCompileBench {
	static var SOURCE:String = 'package %P%;
class %C% {
	public var hp:Int = %I%;
	public var name:String = "%C%";

	public function new() {}

	public function hit(n:Int):Int {
		var total:Int = 0;
		for (k in 0...n)
			total += k * hp;
		return total;
	}

	public static function base():Int {
		return %I%;
	}

	public static function make():%C% {
		var made:%C% = new %C%();
		made.hp += %PREV%;
		return made;
	}
}
';

	public static function main():Void {
		cpp.cppia.Host.enableJit(true);

		Sys.println('');
		Sys.println('  modules      compile ms     ms/module   compiled');
		Sys.println('  -------------------------------------------------');

		for (size in [25, 50, 100, 200])
			measure(size);

		Sys.println('');
	}

	/**
	 * Builds a world of `size` modules, starts it and compiles it.
	 *
	 * @param size How many modules.
	 */
	static function measure(size:Int):Void {
		var pack:String = 'w' + size;
		var env:Environment = new Environment();

		for (i in 0...size) {
			var name:String = 'M' + i;
			var source:String = SOURCE.split('%P%').join(pack)
				.split('%C%').join(name)
				.split('%I%').join(Std.string(i))
				.split('%PREV%').join(i == 0 ? '0' : 'M' + (i - 1) + '.base()');

			env.addModule(new Module(source, name, [pack], name + '.hx'));
		}

		env.start();

		var started:Float = haxe.Timer.stamp();
		var report:Report = Compiler.compile(env);
		var ms:Float = (haxe.Timer.stamp() - started) * 1000;

		Sys.println('  ' + pad(Std.string(size), 7) + pad(fixed(ms), 15) + pad(fixed(ms / size), 14) + '   '
			+ report.compiled.length + '/' + size);
	}

	static function fixed(v:Float):String {
		return Std.string(Math.round(v * 100) / 100);
	}

	static function pad(s:String, width:Int):String {
		while (s.length < width)
			s = ' ' + s;
		return s;
	}
}
