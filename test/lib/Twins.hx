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
	/** The class both of them declare. */
	var name:String;

	/** The source, as the script gets it. */
	var code:String;

	/** Its first class alone, for a script that takes every other type of the file from the program, or null. */
	var hosted:Null<String>;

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
 * `Float` an `Int`, and is no judge of what such a variable does.
 *
 * With `@:hosted` in front of that class every question is asked a second time, of a script that has only the class
 * and takes the other types of the file from the program.
 */
class Twins {
	/** The targets asked where a test names none: those the library supports. */
	static final JUDGES:Array<String> = ['eval', 'cpp', 'hl'];

	/** @return Every twin. */
	public static macro function all():ExprOf<Array<Twin>> {
		var folder:String = Path.join([Path.directory(Context.resolvePath('Twins.hx')), 'twins']);
		var files:Array<String> = FileSystem.readDirectory(folder).filter(file -> file.endsWith('.hx'));
		files.sort(Reflect.compare);

		var twins:Array<Expr> = [];
		var declared:EReg = ~/(@:judges\(([\w, ]+)\)\s*)?public static function (\w+)\(\):Void/;

		for (file in files) {
			var name:String = Path.withoutExtension(file);
			var path:String = Path.join([folder, file]);
			var code:String = File.getContent(path).replace('\r', '');
			var tests:Array<Expr> = [];
			var rest:String = code;
			var hosted:Null<String> = isHosted(code) ? code.substr(0, code.indexOf('\n}\n') + 3) : null;

			while (declared.match(rest)) {
				var test:String = declared.matched(3);
				var named:Null<String> = declared.matched(2);
				var judges:Array<String> = named == null ? JUDGES : [for (target in named.split(',')) target.trim()];
				tests.push(macro {name: $v{test}, run: $p{['twins', name, test]}, targets: $v{judges}});
				rest = declared.matchedRight();
			}

			Context.addResource('twin $name', haxe.io.Bytes.ofString(code));
			Context.registerModuleDependency('Twins', path);
			twins.push(macro {
				name: $v{name},
				code: haxe.Resource.getString($v{'twin $name'}),
				hosted: $v{hosted},
				tests: $a{tests}
			});
		}

		return macro ($a{twins} : Array<Twins.Twin>);
	}

	#if macro
	/** @return Whether scripts take the types of a file from the program too. */
	public static function isHosted(code:String):Bool {
		return code.indexOf('\n@:hosted\nclass ') >= 0;
	}
	#end
}
