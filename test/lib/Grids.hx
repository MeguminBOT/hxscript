#if macro
import haxe.io.Path;
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Expr;
import sys.FileSystem;
import sys.io.File;

using StringTools;

/** One line of a table: what it is called, and its code. */
typedef GridLine = {
	var name:String;
	var code:String;
}

/** A table that is written out as twins. */
typedef Grid = {
	/** The file, by its path inside `twins`. */
	var name:String;

	/** What each twin begins with. */
	var head:String;

	/** Its other lines, by the part they are in. */
	var parts:Map<String, Array<String>>;

	/** The parts, in the order they are in. */
	var order:Array<String>;
}

/** A twin that is written out of one. */
typedef GridTwin = {
	/** Its class, by its path inside `twins`. */
	var name:String;

	var code:String;

	/** The file of the table. */
	var table:String;
}
#end

/**
 * Twins that ask for every kind of expression in every kind of place.
 *
 * A file `Name.grid` in `twins` is written out into `bin_test/grids` before anything is built, as one twin for each place, in
 * the package `name`. It begins with the imports of these twins. Its parts begin with these lines:
 *
 * - `-- functions`: static functions every twin has.
 * - `-- before`: the variables every question may name.
 * - `-- expressions`: one a line, as `what it is called: its code`.
 * - `-- places`: the same, with `%` where the expression goes, and `%%` for that sign itself. What stands in front of ` | `
 *   comes first, what stands behind it is what is asked for. Places whose names are the same up to a comma become one twin,
 *   with a function for each, called what stands behind that comma.
 * - `-- refused`: the expressions Haxe does not compile in some places, as `a place / another: one expression, another`.
 *   `everywhere` stands for every place, and `everything but` in front of the expressions for all the others.
 * - `-- unasked`: the same for what Haxe compiles and a program for HashLink then stops at or reads as something else.
 *
 * `as in Name` stands for the lines another grid has in the same part. Every expression becomes one line the twin says. What is
 * not listed as refused has to compile, and what is may not.
 *
 * A file `Name.questions` is written out as one twin. It has the imports, `-- functions` and `-- before` as well, and the types
 * of its module under `-- types`. Each of its other parts is a function of that twin and is called what that does, with one
 * question a line, as `what it is called: what comes first; | what is asked for`.
 *
 * A script notes the error a question raises and goes on with the next one. Haxe's own program ends there, and nothing can be
 * compared.
 */
class Grids {
	/** What is defined for these twins when they are read as scripts, and not when Haxe compiles them. */
	public static inline final SCRIPT:String = 'hxs_script';

	#if macro
	/** Where the twins are written to: a class path of its own. */
	public static inline final INTO:String = 'bin_test/grids';

	static inline final FUNCTIONS:String = 'functions';
	static inline final BEFORE:String = 'before';
	static inline final TYPES:String = 'types';
	static inline final EXPRESSIONS:String = 'expressions';
	static inline final PLACES:String = 'places';
	static inline final REFUSED:String = 'refused';
	static inline final UNASKED:String = 'unasked';

	static inline final GRID:String = '.grid';
	static inline final QUESTIONS:String = '.questions';

	/** In front of the expressions of a place that Haxe compiles, where it refuses the others. */
	static inline final BUT:String = 'everything but ';

	/** For an initialization macro: writes the twins, and has Haxe find them. */
	public static function write():Void {
		for (twin in all()) {
			var path:String = '$INTO/twins/${twin.name.replace('.', '/')}.hx';

			if (!FileSystem.exists(Path.directory(path)))
				FileSystem.createDirectory(Path.directory(path));
			if (!FileSystem.exists(path) || File.getContent(path) != twin.code)
				File.saveContent(path, twin.code);
		}

		Compiler.addClassPath(INTO);
	}

	/** @return The twins that are written, whether they are there or not. */
	public static function all():Array<GridTwin> {
		var folder:String = tables();
		var out:Array<GridTwin> = [];

		for (name in named(folder, '', GRID))
			out = out.concat(written(read(folder, name), folder));
		for (name in named(folder, '', QUESTIONS))
			out.push(listed(read(folder, name, QUESTIONS), folder));

		return out;
	}

	/** Whether the build looks at what is refused already. */
	static var isChecked:Bool = false;

	/** Stops the build when Haxe compiles something a grid says it refuses, once it knows the types of everything else. */
	public static function check():Void {
		if (isChecked)
			return;

		isChecked = true;
		Context.onAfterTyping(_ -> refuse());
	}

	static function refuse():Void {
		if (!isChecked)
			return;

		isChecked = false;
		var folder:String = tables();

		for (name in named(folder, '', GRID)) {
			var grid:Grid = read(folder, name);
			var before:String = lines(grid, folder, BEFORE).join(' ');
			var refused:Map<String, Array<String>> = without(grid, folder, REFUSED);

			for (place in table(grid, folder, PLACES))
				for (e in table(grid, folder, EXPRESSIONS))
					if (isWithout(refused, place, e) && isTaken(grid, '{ $before ${question(place, e)} }'))
						Context.error('twins/${name.replace('.', '/')}.grid: Haxe compiles "${e.name}" in "${place.name}", which is listed as refused', Context.currentPos());
		}
	}

	/** @return The folder the tables are in. */
	static function tables():String {
		return Path.join([Path.directory(Context.resolvePath('Grids.hx')), 'twins']);
	}

	/** @return The tables of a folder and those in it that have an extension, by their paths inside `twins`. */
	static function named(dir:String, pack:String, extension:String):Array<String> {
		var names:Array<String> = FileSystem.readDirectory(dir);
		names.sort(Reflect.compare);

		var grids:Array<String> = [for (name in names) if (name.endsWith(extension)) pack + Path.withoutExtension(name)];
		for (name in names)
			if (FileSystem.isDirectory('$dir/$name'))
				grids = grids.concat(named('$dir/$name', '$pack$name.', extension));

		return grids;
	}

	static function read(folder:String, name:String, extension:String = GRID):Grid {
		var path:String = '$folder/${name.replace('.', '/')}$extension';
		var pieces:Array<String> = ('\n' + File.getContent(path).replace('\r', '')).split('\n-- ');
		var parts:Map<String, Array<String>> = [];
		var order:Array<String> = [];

		for (piece in pieces.slice(1)) {
			var all:Array<String> = piece.split('\n');
			var part:String = all[0].trim();
			if (parts.exists(part))
				Context.error('$path has a part "$part" twice', Context.currentPos());
			parts.set(part, [for (line in all.slice(1)) if (line.trim() != '') line]);
			order.push(part);
		}

		if (extension == GRID)
			for (part in order)
				if (![FUNCTIONS, BEFORE, EXPRESSIONS, PLACES, REFUSED, UNASKED].contains(part))
					Context.error('$path has a part "$part"', Context.currentPos());

		return {name: name, head: pieces[0].trim(), parts: parts, order: order};
	}

	/** @return The lines of one part, those of other grids included. */
	static function lines(grid:Grid, folder:String, part:String):Array<String> {
		var out:Array<String> = [];

		for (line in grid.parts.get(part) ?? [])
			if (line.startsWith('as in ')) {
				var other:String = grid.name.substr(0, grid.name.lastIndexOf('.') + 1) + line.substr(6).trim();
				out = out.concat(lines(read(folder, other), folder, part));
			} else {
				out.push(line);
			}

		return out;
	}

	static function table(grid:Grid, folder:String, part:String):Array<GridLine> {
		var out:Array<GridLine> = [];

		for (line in lines(grid, folder, part)) {
			var cut:Int = line.indexOf(': ');
			if (cut < 0)
				Context.error('twins/${grid.name.replace('.', '/')}.grid: no name in front of "$line"', Context.currentPos());

			var name:String = line.substr(0, cut);
			for (other in out)
				if (other.name == name)
					Context.error('twins/${grid.name.replace('.', '/')}.grid: "$name" is there twice', Context.currentPos());
			out.push({name: name, code: line.substr(cut + 2)});
		}

		return out;
	}

	/** @return The expressions one of the last two parts lists, by the place. Every name in it is one of the grid's. */
	static function without(grid:Grid, folder:String, part:String):Map<String, Array<String>> {
		var out:Map<String, Array<String>> = [];
		var places:Array<String> = ['everywhere'].concat([for (place in table(grid, folder, PLACES)) place.name]);
		var expressions:Array<String> = [for (e in table(grid, folder, EXPRESSIONS)) e.name];

		for (line in table(grid, folder, part)) {
			var isTurned:Bool = line.code.startsWith(BUT);
			var names:Array<String> = line.code.substr(isTurned ? BUT.length : 0).split(', ');
			for (name in names)
				if (!expressions.contains(name))
					Context.error('twins/${grid.name.replace('.', '/')}.grid: there is no expression "$name"', Context.currentPos());
			if (isTurned)
				names = expressions.filter(name -> !names.contains(name));

			for (place in line.name.split(' / ')) {
				if (!places.contains(place))
					Context.error('twins/${grid.name.replace('.', '/')}.grid: there is no place "$place"', Context.currentPos());
				out.set(place, (out.get(place) ?? []).concat(names));
			}
		}

		return out;
	}

	static function isWithout(listed:Map<String, Array<String>>, place:GridLine, e:GridLine):Bool {
		return listed.get('everywhere')?.contains(e.name) == true || listed.get(place.name)?.contains(e.name) == true;
	}

	/** @return One question, as a statement. */
	static function question(place:GridLine, e:GridLine):String {
		var cut:Int = place.code.indexOf(' | ');
		var first:String = cut < 0 ? '' : place.code.substr(0, cut) + ' ';
		var asked:String = place.code.substr(cut < 0 ? 0 : cut + 3);
		return '{ ${filled(first, e)}Say.that("${e.name}: " + (${filled(asked, e)})); }';
	}

	/** @return The code of a place with an expression in it. */
	static function filled(code:String, e:GridLine):String {
		return [for (piece in code.split('%%')) piece.replace('%', e.code)].join('%');
	}

	/** @return A block with a question, which a script goes on behind when it raises an error. */
	static function guarded(name:String, question:String):String {
		return '#if $SCRIPT try #end $question #if $SCRIPT catch (e:Dynamic) { Say.threw("$name", e); } #end';
	}

	/** @return The twins of a grid, one for each place. */
	static function written(grid:Grid, folder:String):Array<GridTwin> {
		var name:String = grid.name.substr(grid.name.lastIndexOf('.') + 1);
		var pack:String = packed(grid);
		var functions:String = [for (line in lines(grid, folder, FUNCTIONS)) '\t$line\n'].join('');
		var before:String = [for (line in lines(grid, folder, BEFORE)) '\t\t$line\n'].join('');
		var expressions:Array<GridLine> = table(grid, folder, EXPRESSIONS);
		var refused:Map<String, Array<String>> = without(grid, folder, REFUSED);
		var unasked:Map<String, Array<String>> = without(grid, folder, UNASKED);

		var classes:Array<String> = [];
		var bodies:Map<String, String> = [];

		for (place in table(grid, folder, PLACES)) {
			var cut:Int = place.name.indexOf(', ');
			var called:String = cut < 0 ? place.name : place.name.substr(0, cut);
			var asked:Array<String> = [
				for (e in expressions)
					if (!isWithout(refused, place, e) && !isWithout(unasked, place, e)) '\t\t${guarded(e.name, question(place, e))}\n'
			];
			if (!classes.contains(called))
				classes.push(called);
			bodies.set(called, (bodies.get(called) ?? '')
				+ '\n\tpublic static function ${cut < 0 ? 'asked' : started(place.name.substr(cut + 2))}():Void {\n$before${asked.join('')}\t}\n');
		}

		return [for (called in classes) {
			name: '$pack.${joined(called)}',
			code: 'package twins.$pack;\n\n${grid.head}\n\n/** Written by `Grids` from `$name.grid`: $called. */\nclass ${joined(called)} {\n$functions${bodies.get(called)}}\n',
			table: '$folder/${grid.name.replace('.', '/')}.grid'
		}];
	}

	/** @return The twin of a list of questions, with a function for each group of them. */
	static function listed(list:Grid, folder:String):GridTwin {
		var cut:Int = list.name.lastIndexOf('.');
		var name:String = list.name.substr(cut + 1);
		var functions:String = [for (line in lines(list, folder, FUNCTIONS)) '\t$line\n'].join('');
		var before:String = [for (line in lines(list, folder, BEFORE)) '\t\t$line\n'].join('');
		var types:String = [for (line in lines(list, folder, TYPES)) '$line\n\n'].join('');
		var groups:Array<String> = [];

		for (group in list.order) {
			if (group == FUNCTIONS || group == BEFORE || group == TYPES)
				continue;

			var asked:Array<String> = [for (line in table(list, folder, group)) '\t\t${guarded(line.name, put(line))}\n'];
			groups.push('\n\tpublic static function ${started(group)}():Void {\n$before${asked.join('')}\t}\n');
		}

		return {
			name: list.name,
			code: 'package twins${cut < 0 ? '' : '.' + list.name.substr(0, cut)};\n\n${list.head}\n\n$types/** Written by `Grids` from `$name$QUESTIONS`. */\nclass $name {\n$functions${groups.join('')}}\n',
			table: '$folder/${list.name.replace('.', '/')}$QUESTIONS'
		};
	}

	/** @return A question of a list, as a statement. */
	static function put(line:GridLine):String {
		var cut:Int = line.code.lastIndexOf(' | ');
		return '{ ${cut < 0 ? '' : line.code.substr(0, cut) + ' '}Say.that("${line.name}: " + (${line.code.substr(cut < 0 ? 0 : cut + 3)})); }';
	}

	/** @return The package the twins of a grid are in, inside `twins`. */
	static function packed(grid:Grid):String {
		var at:Int = grid.name.lastIndexOf('.') + 1;
		return grid.name.substr(0, at) + grid.name.charAt(at).toLowerCase() + grid.name.substr(at + 1);
	}

	/** @return What a place is called, as the name of a class. */
	static function joined(name:String):String {
		return [for (word in name.split(' ')) word.charAt(0).toUpperCase() + word.substr(1)].join('');
	}

	/** @return The same as the name of a function. */
	static function started(name:String):String {
		var called:String = joined(name);
		return called.charAt(0).toLowerCase() + called.substr(1);
	}

	/** @return Whether Haxe compiles a block of statements where the functions and the imports of a grid are at hand. */
	static function isTaken(grid:Grid, code:String):Bool {
		var imports:Array<String> = ['twins.${written(grid, tables())[0].name}.*'];
		var usings:Array<String> = [];

		for (line in grid.head.split('\n')) {
			var words:Array<String> = line.trim().replace(';', '').split(' ');
			if (words[0] == 'import')
				imports.push(words[1]);
			else if (words[0] == 'using')
				usings.push(words[1]);
		}

		var e:Expr = Context.parse(code, Context.currentPos());
		return Context.withImports(imports, usings, function():Bool {
			try {
				Context.typeExpr(e);
				return true;
			} catch (e:haxe.Exception) {
				return false;
			}
		});
	}
	#end
}
