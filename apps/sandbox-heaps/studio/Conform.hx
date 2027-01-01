package studio;

import host.Sandbox;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.error.Diagnostic;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * Runs a project's cases interpreted and compiled, and compares both with what Haxe itself answers.
 *
 * The shared list in `test/lib` asks the language against a bare host. This asks a real one: every case here is an
 * ordinary script reaching heaps. Extending `h2d.Object` goes through a generated bridge, `x` of one is a property of
 * the host with a setter, and `hxd.Math.iabs` is `inline`, so whether it exists at runtime is a question about the
 * build.
 *
 * A case is a static function without arguments, and a class names its own: `cases():Array<String>` is what is read
 * here, so that adding one is editing a script. The scripts are part of this program too, see `Own`, and what they
 * answer there is what is wanted.
 *
 * A case is right when Haxe, the interpreter and the compiled script give one answer, which is no error, and when it was
 * compiled code that gave the last: a module the compiler refuses is interpreted, which answers right and compares
 * the interpreter with itself.
 */
class Conform {
	static inline final RIGHT:String = 'right';

	/** The cases as `Class.method`, in the order they were first run. */
	static var ordered:Array<String> = [];

	/** What Haxe's own program answers, by case. */
	static var own:Map<String, String> = [];

	/** The cases that compiled code answered. */
	static var reached:Array<String> = [];

	/**
	 * Loads a project twice and ends the program with 0 when every case of it is right.
	 *
	 * @param name The project folder's name.
	 */
	public static function run(name:String):Void {
		Sink.listen(function(d:Diagnostic):Void say('  ' + d.toString().split('\n').join('\n  ')));

		/** The examples too, since every case this runs lives in one of them. */
		var project:ProjectInfo = Projects.find(name);

		if (project == null) {
			say('no project or example named "$name"');
			Sys.exit(2);
		}

		say('-- host interop: Haxe, interpreted, compiled --');
		say('project   ${project.name}, ${project.scripts.length} script(s)');

		if (!proven()) {
			say('== a wrong answer is not found out ==');
			Sys.exit(1);
		}

		#if (hxscript_hl && sandbox_tests)
		if (!Compiler.available) {
			say('no compiler in this build: ' + (Compiler.unavailable() ?? 'no reason given'));
			Sys.exit(1);
		}

		Sandbox.load(project, false);
		var interpreted:Map<String, String> = answers(false);

		Sandbox.load(project, false);
		var report:Report = Compiler.compile(Sandbox.world);
		say('compiled  ${report.compiled.length} class(es), ${report.skipped.length} skipped, '
			+ '${report.failed.length} failed, ${report.bytes} bytes');
		var compiled:Map<String, String> = answers(true);
		var wrong:Int = report.skipped.length + report.failed.length;

		for (left in report.skipped.concat(report.failed))
			say('  not compiled: $left');

		say('');

		for (label in ordered) {
			var found:String = verdict(own.get(label), interpreted.get(label), compiled.get(label), reached.contains(label));
			say(pad(label, 30) + pad(found, 16) + clip(own.get(label) ?? 'nothing'));

			if (found != RIGHT) {
				wrong++;
				say('    Haxe         ' + own.get(label));
				say('    interpreted  ' + interpreted.get(label));
				say('    compiled     ' + compiled.get(label));
			}
		}

		say('');
		say('== ${ordered.length} cases, $wrong wrong ==');
		Sys.exit(wrong == 0 && ordered.length > 0 ? 0 : 1);
		#else
		say('this build carries no HashLink backend, or not the scripts as Haxe compiles them: ./build.sh --with-tests');
		Sys.exit(1);
		#end
	}

	/**
	 * @param own What Haxe answers, or null when its program has no such case.
	 * @param was What the interpreter answers.
	 * @param now What the script answers after it was compiled.
	 * @param isCompiled Whether it was compiled code that did.
	 * @return `right`, or what is wrong with the case.
	 */
	static function verdict(own:Null<String>, was:Null<String>, now:Null<String>, isCompiled:Bool):String {
		if (own == null)
			return 'not in Haxe';
		if (StringTools.startsWith(own, 'threw '))
			return 'throws in Haxe';
		if (was != own || now != own)
			return 'DIFFERS';
		return isCompiled ? RIGHT : 'not compiled';
	}

	/** @return Whether each kind of wrong answer is found out, and a right one is not. */
	static function proven():Bool {
		return verdict('1', '1', '1', true) == RIGHT
			&& verdict('1', '2', '1', true) != RIGHT
			&& verdict('1', '1', '2', true) != RIGHT
			&& verdict('2', '1', '1', true) != RIGHT
			&& verdict('1', null, '1', true) != RIGHT
			&& verdict('1', '1', null, true) != RIGHT
			&& verdict(null, '1', '1', true) != RIGHT
			&& verdict('threw 1', 'threw 1', 'threw 1', true) != RIGHT
			&& verdict('1', '1', '1', false) != RIGHT;
	}

	/**
	 * Runs every case the loaded world declares.
	 *
	 * @param isCompiled Whether to call what was compiled, where a class was.
	 * @return Each case's answer.
	 */
	static function answers(isCompiled:Bool):Map<String, String> {
		var out:Map<String, String> = [];

		for (module in Sandbox.world.modules) {
			for (type in module.types) {
				if (!(type is ScriptedClass))
					continue;

				var cls:ScriptedClass = cast type;
				var native:Dynamic = isCompiled ? Compiler.substitute(cls.path) : null;

				for (method in names(cls)) {
					var label:String = cls.path + '.' + method;

					if (!isCompiled) {
						var asked:Null<Void->Dynamic> = #if sandbox_tests Own.of(Sandbox.current.name, cls.path, method) #else null #end;
						if (asked != null)
							own.set(label, call(asked));
						ordered.push(label);
					} else if (native != null)
						reached.push(label);

					out.set(label, call(native == null ? cls.reflectGetField(method) : Reflect.field(native, method)));
				}
			}
		}

		return out;
	}

	/**
	 * @param cls A class the project declares.
	 * @return The names of its cases.
	 */
	static function names(cls:ScriptedClass):Array<String> {
		var lister:Dynamic = cls.reflectGetField('cases');
		return lister == null ? [] : Reflect.callMethod(null, lister, []);
	}

	/**
	 * @param fn What answers a case.
	 * @return What it answered, or what went wrong, on one line.
	 */
	static function call(fn:Null<Dynamic>):String {
		if (fn == null)
			return 'threw no such case';

		try {
			return flatten(Std.string(Reflect.callMethod(null, fn, [])));
		} catch (e:Dynamic) {
			return 'threw ' + flatten(Std.string(e));
		}
	}

	/** @return A value on one line, however long that line is. */
	static function flatten(v:String):String {
		var flat:String = StringTools.replace(v, '\r', ' ');
		flat = StringTools.replace(flat, '\n', ' ');
		return StringTools.replace(flat, '\t', ' ');
	}

	/** @return Short enough that a row stays a row. */
	static function clip(v:String):String {
		return v.length > 60 ? v.substr(0, 57) + '...' : v;
	}

	static function pad(v:String, width:Int):String {
		return StringTools.rpad(v, ' ', width) + ' ';
	}

	static function say(what:String):Void {
		Sys.println(what);
		Sys.stdout().flush();
	}
}
