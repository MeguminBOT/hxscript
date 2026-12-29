#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;

using StringTools;
#end

/** A source file that is part of this program and is given to it as a script too. */
typedef Twin = {
	/** The class both of them declare, by its path inside `twins`. */
	var name:String;

	/** The source, as the script gets it. */
	var code:String;

	/** Its first class alone, for a script that takes every other type of the file from the program, or null. */
	var hosted:Null<String>;

	/** The files of `twins` it names, which are modules of their own for the script as well. */
	var beside:Array<{name:String, code:String}>;

	/** The static functions to call, in the order they are written. */
	var tests:Array<TwinTest>;
}

/** One function of a twin, as Haxe compiled it. */
typedef TwinTest = {
	var name:String;
	var run:Void->Void;

	/** The Haxe targets whose own answer counts. */
	var targets:Array<String>;
}

/**
 * Tests nobody writes answers for.
 *
 * A file in `twins` is compiled into the program by Haxe, and the same file is run as a script in the same
 * program. Whatever both of them hand to `Say.that` has to be the same, line by line: Haxe is asked on the very
 * platform the script runs on. So a file may go through thousands of values, and a new check is one more line.
 *
 * Every `public static function name():Void` of the class the file is named after is one question of the list. With
 * `@:judges(cpp, hl)` in front only those targets are asked: eval, for one, leaves an `Int` in a variable declared
 * `Float` an `Int`, and is no judge of what such a variable does. `hl` means HashLink in both forms, `hlvm` only the
 * virtual machine: what C leaves undefined, a program made through C answers in its own way.
 *
 * With `@:hosted` in front of that class every question is asked a second time, of a script that has only the class
 * and takes the other types of the file from the program.
 *
 * A folder of `twins` is a package of its own. A file in it that names another one, in an import or by its path, is
 * asked as a world of several modules, and where scripts are compiled once for every mix of compiled and interpreted modules.
 */
class Twins {
	/** The targets asked where a test names none: those the library supports. */
	static final JUDGES:Array<String> = ['eval', 'cpp', 'hl'];

	/**
	 * @return Every twin. On a platform that is no judge there is nothing of theirs to call, and they are not built.
	 *         The list is filled one by one: Haxe runs out of stack when it writes them for neko as one literal.
	 */
	public static macro function all():ExprOf<Array<Twin>> {
		var isJudge:Bool = JUDGES.contains(Context.definedValue('target.name'));
		var folder:String = Path.join([Path.directory(Context.resolvePath('Twins.hx')), 'twins']);
		var twins:Array<Expr> = [];
		var declared:EReg = ~/(@:judges\(([\w, ]+)\)\s*)?public static function (\w+)\(\):Void/;

		for (name in named(folder, '')) {
			var path:String = Path.join([folder, name.replace('.', '/') + '.hx']);
			var code:String = File.getContent(path).replace('\r', '');
			var tests:Array<Expr> = [];
			var rest:String = code;
			var hosted:Null<String> = isHosted(code) ? code.substr(0, code.indexOf('\n}\n') + 3) : null;

			while (declared.match(rest)) {
				var test:String = declared.matched(3);
				var named:Null<String> = declared.matched(2);
				var judges:Array<String> = named == null ? JUDGES : [for (target in named.split(',')) target.trim()];
				var run:Expr = isJudge ? macro $p{['twins'].concat(name.split('.')).concat([test])} : macro () -> {};
				tests.push(macro {name: $v{test}, run: $run, targets: $v{judges}});
				rest = declared.matchedRight();
			}

			var beside:Array<Expr> = [
				for (other in mentioned(code, folder, name))
					macro {name: $v{other}, code: haxe.Resource.getString($v{'twin $other'})}
			];

			Context.addResource('twin $name', haxe.io.Bytes.ofString(code));
			Context.registerModuleDependency('Twins', path);
			twins.push(macro all.push({
				name: $v{name},
				code: haxe.Resource.getString($v{'twin $name'}),
				hosted: $v{hosted},
				beside: $a{beside},
				tests: $a{tests}
			}));
		}

		return macro {
			var all:Array<Twins.Twin> = [];
			$b{twins};
			all;
		};
	}

	#if macro
	/** @return The files of a folder by their paths inside `twins`, and after them those of the folders in it. */
	static function named(dir:String, pack:String):Array<String> {
		var names:Array<String> = FileSystem.readDirectory(dir);
		names.sort(Reflect.compare);

		var files:Array<String> = [for (name in names) if (name.endsWith('.hx')) pack + Path.withoutExtension(name)];
		for (name in names)
			if (FileSystem.isDirectory('$dir/$name'))
				files = files.concat(named('$dir/$name', '$pack$name.'));

		return files;
	}

	/** @return The other files of `twins` a file names. */
	static function mentioned(code:String, folder:String, name:String):Array<String> {
		var written:EReg = ~/\btwins\.((?:[a-z]\w*\.)*[A-Z]\w*)/;
		var files:Array<String> = [];

		while (written.match(code)) {
			var other:String = written.matched(1);
			if (other != name && !files.contains(other) && FileSystem.exists('$folder/${other.replace('.', '/')}.hx'))
				files.push(other);
			code = written.matchedRight();
		}

		return files;
	}

	/** @return Whether scripts take the types of a file from the program too. */
	public static function isHosted(code:String):Bool {
		return code.indexOf('\n@:hosted\nclass ') >= 0;
	}
	#end
}
