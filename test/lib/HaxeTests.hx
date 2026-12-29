#if macro
import haxe.io.Path;
import haxe.macro.Context;
import haxe.macro.Expr;
import sys.FileSystem;
import sys.io.File;

using StringTools;
#end

/** One of Haxe's own tests. */
typedef HaxeTest = {
	/** Which of Haxe's collections it is from: `tests`, `issues` or `library`. */
	var from:String;

	/** The class and the method, `TestOps.testEq`. */
	var name:String;

	/** The sources it needs, by path, in the order they are loaded. */
	var sources:Array<String>;

	/** The path of its class. */
	var type:String;

	/** What to call on it, in order: the test, and what the class does before and after one. */
	var calls:Array<String>;
}

/** Haxe's own tests, and those of them no script can be asked, with the reason. */
typedef HaxeTestList = {
	var tests:Array<HaxeTest>;
	var sources:haxe.DynamicAccess<String>;
	var unasked:Array<{name:String, reason:String}>;
}

/**
 * The tests Haxe itself is released with, asked of scripts.
 *
 * `sh test/lib/haxe-tests.sh` fetches them into `bin_test/haxe-tests` for the Haxe in use. Without them the list
 * is empty. Each test method is one question: its file is loaded as a script as it is, together with the files it
 * names, on top of the `unit.Test` in `haxe/Test.hx`. The specifications of the standard library are lists of
 * comparisons, which are turned into checks on the line they stand on, the way Haxe's `UnitBuilder` does it.
 *
 * What asks the compiler rather than the program is left out, and named in `unasked`. Its method is blanked in
 * the script, so that the others of its class can still be asked. `haxe-tests.txt` names those left out one by one.
 */
class HaxeTests {
	static var list:HaxeTestList;

	/** @return The tests. */
	public static function all():HaxeTestList {
		if (list == null)
			list = haxe.Json.parse(read());

		return list;
	}

	static macro function read():ExprOf<String> {
		var root:String = 'bin_test/haxe-tests/src';

		if (!FileSystem.exists(root))
			return macro '{"tests": [], "sources": {}, "unasked": []}';

		Context.addResource('haxe tests', haxe.io.Bytes.ofString(haxe.Json.stringify(new Collector(root).collect())));
		return macro haxe.Resource.getString('haxe tests');
	}
}

#if macro
/** One source file of Haxe's tests. */
private typedef Source = {
	var path:String;
	var name:String;

	/** The file. */
	var code:String;

	/** What of it is there on this target, without comments and conditions, each letter where it is in `code`. */
	var live:String;

	/** Where in `code` the conditions are written: `#` at those letters. */
	var conditions:String;

	/** Everything it declares or is known by. */
	var declares:Array<String>;

	/** The functions left out of it that are no tests, each as `Type.function`, and why. */
	var gone:Map<String, String>;
}

/** Reads Haxe's tests from disk and works out what each needs. */
private class Collector {
	/** The head of a type. */
	static final DECLARATION:EReg = ~/\b(class|enum|interface|typedef|abstract)\s+([A-Z]\w*)/;

	/** The names of files that hold tests, all others help them. */
	static final ASKED:EReg = ~/^(Test.+|Issue.*)$/;

	/** The file that runs all tests, which none of them needs. */
	static inline final RUNNER:String = 'unit.TestMain';

	/** What only a compiler can answer. */
	static final COMPILER:EReg = ~/\bHelperMacros\b|\btypeError\w*\b|\btypeString\b|\btypedAs\b|\bgetMeta\b|\bgetErrorMessage\b|\bhaxe\.macro\b|\bmacro\b|@:(build|autoBuild|genericBuild)\b/;

	/** What is written in the language of one platform. */
	static final PLATFORM:EReg = ~/\buntyped\b(?! ')|\b__(?!init__)\w+__\b|(?<![\w.])(cpp|hl|js|cs|java|jvm|php|lua|python|eval|neko|flash)\.\w/;

	var root:String;
	var sources:Map<String, Source> = [];
	var known:Map<String, Array<Source>> = [];
	var answers:Map<String, Bool> = [];

	/** The tests left out by name, and why. */
	var named:Map<String, String> = [];

	/** The classes Haxe itself runs on this target. */
	var run:Array<String> = [];

	/** The `import.hx` of the specifications of the library. */
	var prelude:Array<String> = [];

	var directives:StringBuf;
	var out:HaxeTests.HaxeTestList = {tests: [], sources: {}, unasked: []};

	public function new(root:String) {
		this.root = root;
	}

	public function collect():HaxeTests.HaxeTestList {
		var folder:String = Path.directory(Context.resolvePath('HaxeTests.hx'));
		for (line in File.getContent('$folder/haxe-tests.txt').split('\n'))
			if (line.indexOf('|') > 0)
				named.set(line.substr(0, line.indexOf('|')), line.substr(line.indexOf('|') + 1).trim());

		add('RootEnum', 'package world; ' + File.getContent('$root/RootEnum.hx'));
		add('unit.Test', File.getContent('$folder/haxe/Test.hx'));
		add('utest.Assert', File.getContent('$folder/haxe/Assert.hx'));

		for (path in ['unit', 'unit/spec', 'unit/issues', 'unit/issues/misc', 'unit/issues/misc/issue8543/hx', 'unit/hxcpp_issues', 'misc', 'scripthost'])
			folderOf(path);

		var asked:EReg = ~/\bnew (Test\w+)\(\)/;
		var rest:String = sources.get(RUNNER).live;
		while (asked.match(rest)) {
			run.push(asked.matched(1));
			rest = asked.matchedRight();
		}

		var names:Array<String> = [for (path in sources.keys()) path];
		names.sort(Reflect.compare);

		for (path in names)
			helpers(sources.get(path));
		for (path in names)
			tests(sources.get(path), false);
		for (path in names)
			tests(sources.get(path), true);

		var shared:String = 'unit/spec/import';
		if (FileSystem.exists('$root/$shared.hx')) {
			prelude = [shared.replace('/', '.')];
			out.sources.set(prelude[0], File.getContent('$root/$shared.hx').replace('\r', ''));
		}
		specifications('unitstd', []);
		return out;
	}

	function folderOf(folder:String):Void {
		if (!FileSystem.exists('$root/$folder'))
			return;

		for (file in FileSystem.readDirectory('$root/$folder'))
			if (file.endsWith('.hx') && file != 'Test.hx' && file != 'UnitBuilder.hx')
				add('$folder/${Path.withoutExtension(file)}'.replace('/', '.'), File.getContent('$root/$folder/$file'));
	}

	function add(path:String, code:String):Source {
		code = code.replace('\r', '');
		var name:String = path.substr(path.lastIndexOf('.') + 1);
		var live:String = active(code);
		var declares:Array<String> = [name];
		var rest:String = live;

		/** What a macro builds is no declaration of the file. */
		if (~/\bimport\s+haxe\.macro\b/.match(live))
			rest = '';

		while (DECLARATION.match(rest)) {
			if (!declares.contains(DECLARATION.matched(2)))
				declares.push(DECLARATION.matched(2));
			rest = DECLARATION.matchedRight();
		}

		var source:Source = {path: path, name: name, code: code, live: live, conditions: directives.toString(), declares: declares, gone: []};
		sources.set(path, source);

		if (!isAsked(source) && path != RUNNER)
			for (name in declares)
				known.set(name, (known.get(name) ?? []).concat([source]));

		return source;
	}

	/** @return Whether a file holds tests. The others help them, whatever they are called. */
	static function isAsked(source:Source):Bool {
		return ASKED.match(source.name) && ~/\bextends\s+(unit\.)?Test\b/.match(source.live);
	}

	/**
	 * @param declaration What stands from the end of the declaration before a function up to its name.
	 * @param name The name.
	 * @param params Its parameters as written.
	 * @return Whether Haxe runs it as a test.
	 */
	static function isTest(declaration:String, name:String, params:String):Bool {
		return ~/^(test|spec)/.match(name) && !~/\bstatic\b/.match(declaration) && ~/^\s*(\w+\s*:\s*([\w.]+\.)?Async\s*)?$/.match(params);
	}

	/** Puts Haxe's packages below the one a question has to itself. */
	static function inWorld(code:String):String {
		return ~/(?<![\w.])(unit|utest|misc|scripthost)(?=[.;])/g.replace(code, 'world.$1');
	}

	/** Leaves out of one file every function no script can have that is no test, and what it imports for them. */
	function helpers(source:Source):Void {
		var method:EReg = ~/\bfunction\s+(\w+)\s*(?:<[^(]*>)?\(/;
		var at:Int = 0;

		while (method.matchSub(source.live, at)) {
			var place:{pos:Int, len:Int} = method.matchedPos();
			var name:String = method.matched(1);
			var first:Int = beginning(source.live, place.pos);
			var open:Int = place.pos + place.len - 1;
			var close:Int = closing(source.live, open);
			var end:Int = bodyEnd(source.live, close);
			var why:Null<String> = reasonFor(source.live.substring(first, end));
			at = end;

			if (why != null && !(isAsked(source) && isTest(source.live.substring(first, place.pos), name, source.live.substring(open + 1, close - 1)))) {
				source.gone.set(typeAround(source.live, first) + '.' + name, why);
				blank(source, first, end);
			}
		}

		var imported:EReg = ~/\b(import|using)\s+[\w.*]*(HelperMacros|haxe\.macro)\b[^;]*;/;
		while (imported.match(source.live)) {
			var place:{pos:Int, len:Int} = imported.matchedPos();
			blank(source, place.pos, place.pos + place.len);
		}
	}

	/** @return The type the letter at `at` belongs to. */
	static function typeAround(code:String, at:Int):String {
		var around:String = '';
		var from:Int = 0;
		while (DECLARATION.matchSub(code, from) && DECLARATION.matchedPos().pos < at) {
			around = DECLARATION.matched(2);
			from = DECLARATION.matchedPos().pos + DECLARATION.matchedPos().len;
		}
		return around;
	}

	/**
	 * @param text A test.
	 * @param lost A function left out, as `Type.function`.
	 * @param near Whether it is in the test's own file or one brought in with `using`, where any value may have it.
	 * @return Whether the test calls it.
	 */
	static function calls(text:String, lost:String, near:Bool):Bool {
		var name:String = lost.substr(lost.indexOf('.') + 1);
		var full:String = lost.replace('.', '\\.');
		return new EReg('\\b$full\\s*\\(', '').match(text)
			|| (near && new EReg('\\.$name\\s*\\(', '').match(text))
			|| (!new EReg('\\bfunction\\s+$name\\b', '').match(text) && new EReg('(?<![.\\w])$name\\s*\\(', '').match(text));
	}

	static function reasonFor(text:String):Null<String> {
		return COMPILER.match(text) ? 'asks the compiler' : PLATFORM.match(text) ? 'is written for one platform' : null;
	}

	/** @return Where the declaration begins that holds `from`: behind the one before it. */
	static function beginning(code:String, from:Int):Int {
		var first:Int = from;
		while (first > 0 && [';'.code, '}'.code, '{'.code].indexOf(code.fastCodeAt(first - 1)) < 0)
			first--;
		return first;
	}

	/** Goes through the tests of the classes in one file: once to leave out what no script can be asked, once to add the others. */
	function tests(source:Source, adding:Bool):Void {
		var from:String = source.path.startsWith('unit.issues.') || source.path.startsWith('unit.hxcpp_issues.') ? 'issues' : 'tests';
		var header:EReg = ~/\bclass\s+(\w+)[^{]*?\bextends\s+(?:unit\.)?Test\b/;
		var at:Int = 0;

		while (header.matchSub(source.live, at)) {
			var found:{pos:Int, len:Int} = header.matchedPos();
			var type:String = header.matched(1);
			var end:Int = closing(source.live, source.live.indexOf('{', found.pos + found.len - 1));
			methods(source, from, type, found.pos + found.len, end, adding);
			at = end;
		}
	}

	function methods(source:Source, from:String, type:String, start:Int, stop:Int, adding:Bool):Void {
		var method:EReg = ~/\bfunction\s+((?:test|spec)\w*)\s*(?:<[^(]*>)?\(([^)]*)\)/;
		var body:String = source.live.substring(start, stop);
		var at:Int = 0;
		var reason:Null<String> = null;
		var needed:Array<Source> = needs(source);

		if (adding) {
			if (from == 'tests' && !run.contains(type))
				reason = 'is not run by Haxe on this target';
			else if (type == 'TestResource')
				reason = 'needs what Haxe\'s own build puts into the program';
			for (each in needed)
				reason = reason ?? (COMPILER.match(each.live) ? 'asks the compiler: ${COMPILER.matched(0)} in ${each.path}' : null);
			for (each in needed)
				reason = reason ?? (PLATFORM.match(each.live) ? 'is written for one platform: ${PLATFORM.matched(0)} in ${each.path}' : null);
		}

		while (method.matchSub(body, at)) {
			var place:{pos:Int, len:Int} = method.matchedPos();
			var test:String = method.matched(1);
			var name:String = '$type.$test';
			var params:String = method.matched(2);
			var end:Int = bodyEnd(body, place.pos + place.len);
			var text:String = body.substring(place.pos, end);
			at = end;

			if (!isTest(body.substring(beginning(body, place.pos), place.pos), test, params))
				continue;

			if (!adding) {
				var why:Null<String> = params.indexOf('Async') >= 0 ? 'waits for something' : named.get('$from/$name') ?? named.get('$from/$type') ?? reasonFor(text);

				for (each in needed) {
					var near:Bool = each == source || new EReg('\\busing\\s+[\\w.]*\\b${each.name}\\b', '').match(source.live);
					for (lost => reason in each.gone)
						if (why == null && Collector.calls(text, lost, near))
							why = '$reason: $lost in ${each.path}';
				}

				if (why != null) {
					out.unasked.push({name: name, reason: why});
					blank(source, start + beginning(body, place.pos), start + end);
				}

				continue;
			}

			if (reason != null) {
				out.unasked.push({name: name, reason: reason});
				continue;
			}

			for (each in needed)
				out.sources.set(each.path, inWorld(each.code));

			var calls:Array<String> = [test];
			if (~/\bfunction\s+setup\s*\(\s*\)/.match(body))
				calls.unshift('setup');
			if (~/\bfunction\s+teardown\s*\(\s*\)/.match(body))
				calls.push('teardown');

			out.tests.push({
				from: from,
				name: name,
				sources: [for (each in needed) each.path],
				type: 'world.' + source.path.substr(0, source.path.lastIndexOf('.') + 1) + type,
				calls: calls
			});
		}
	}

	/** Blanks a part of a file, its conditions excepted. Lines stay where they are. */
	static function blank(source:Source, from:Int, to:Int):Void {
		var code:StringBuf = new StringBuf();
		var live:StringBuf = new StringBuf();

		for (i in from...to) {
			var c:Int = source.code.fastCodeAt(i);
			code.addChar(c == '\n'.code || source.conditions.fastCodeAt(i) == '#'.code ? c : ' '.code);
			live.addChar(c == '\n'.code ? c : ' '.code);
		}

		source.code = source.code.substr(0, from) + code.toString() + source.code.substr(to);
		source.live = source.live.substr(0, from) + live.toString() + source.live.substr(to);
	}

	/** @return Where the body of a function ends that starts after `from`, whether it is a block or not. */
	static function bodyEnd(code:String, from:Int):Int {
		var result:EReg = ~/^\s*(:\s*[\w.<>]+)?\s*/;
		var i:Int = result.match(code.substr(from)) ? from + result.matchedPos().len : from;

		if (code.charAt(i) == '{')
			return closing(code, i);

		var depth:Int = 0;
		while (i < code.length) {
			switch (code.fastCodeAt(i)) {
				case '{'.code | '('.code | '['.code:
					depth++;
				case '}'.code | ')'.code | ']'.code:
					depth--;
				case ';'.code:
					if (depth == 0)
						return i + 1;
				case '"'.code | "'".code:
					i = pastText(code, i) - 1;
				case _:
			}
			i++;
		}

		return code.length;
	}

	/** @return The files a file names, those they name before them, and itself last. */
	function needs(source:Source):Array<Source> {
		var list:Array<Source> = [];
		var seen:Map<String, Bool> = [];

		function visit(one:Source):Void {
			if (seen.exists(one.path))
				return;

			seen.set(one.path, true);

			var brought:EReg = ~/\bimport\s+(unit\.[\w.]+)\s*;/;
			var rest:String = one.live;
			while (brought.match(rest)) {
				if (sources.exists(brought.matched(1)))
					visit(sources.get(brought.matched(1)));
				rest = brought.matchedRight();
			}

			var word:EReg = ~/\b([A-Z]\w*)\b/;
			rest = one.live;

			while (word.match(rest)) {
				for (other in known.get(word.matched(1)) ?? [])
					if (one.path == source.path || !one.declares.contains(word.matched(1)))
						visit(other);
				rest = word.matchedRight();
			}

			list.push(one);
		}

		visit(sources.get('unit.Test'));
		visit(source);
		return list;
	}

	/** Adds the specifications of the standard library. */
	function specifications(folder:String, pack:Array<String>):Void {
		var files:Array<String> = FileSystem.readDirectory('$root/$folder');
		files.sort(Reflect.compare);

		for (file in files) {
			var path:String = '$root/$folder/$file';

			if (FileSystem.isDirectory(path)) {
				specifications('$folder/$file', pack.concat([file]));
				continue;
			}

			if (!file.endsWith('.unit.hx'))
				continue;

			var name:String = pack.concat([file.substr(0, file.indexOf('.'))]).join('.');

			if (named.exists('library/$name')) {
				out.unasked.push({name: name, reason: named.get('library/$name')});
				continue;
			}

			if (pack.contains('macro')) {
				out.unasked.push({name: name, reason: 'asks the compiler'});
				continue;
			}

			if (pack.contains('net') || name == 'Ssl') {
				out.unasked.push({name: name, reason: 'needs a network'});
				continue;
			}

			if (pack.contains('atomic') && !holds('(target.atomics && (!hl || hl_ver >= version("1.13.0")))')) {
				out.unasked.push({name: name, reason: 'needs what this target does not have'});
				continue;
			}

			var type:String = 'Test' + file.substr(0, file.indexOf('.'));
			var code:String = 'package unit.spec; import unit.spec.TestSpecification; class $type extends unit.Test { function test() {'
				+ checked(path, File.getContent(path).replace('\r', '')) + '\n}}\n';
			var source:Source = add('unit.spec.${pack.concat([type]).join('_')}', code);
			sources.remove(source.path);

			var needed:Array<Source> = needs(source);
			for (each in needed)
				out.sources.set(each.path, inWorld(each.code));

			out.tests.push({
				from: 'library',
				name: name,
				sources: prelude.concat([for (each in needed) each.path]),
				type: 'world.unit.spec.$type',
				calls: ['test']
			});
		}
	}

	/** Turns the comparisons of a specification into checks, each on its own line and each with its own `try`. */
	function checked(path:String, code:String):String {
		var edits:Array<{from:Int, to:Int, text:String}> = [];
		var block:Expr = Context.parseInlineString('{' + code + '\n}', Context.makePosition({min: 0, max: 0, file: path}));

		function text(e:Expr):String {
			var pos:{min:Int, max:Int} = Context.getPosInfos(e.pos);
			return code.substring(pos.min - 1, pos.max - 1);
		}

		function put(e:Expr, check:String):Void {
			var pos:{min:Int, max:Int} = Context.getPosInfos(e.pos);
			edits.push({from: pos.min - 1, to: pos.max - 1, text: COMPILER.match(text(e)) ? '{}' : 'try $check catch (e:Dynamic) Verdict.threw(e)'});
		}

		function walk(list:Array<Expr>):Void {
			for (e in list)
				switch (e.expr) {
					case EBinop(OpEq, a, {expr: EArrayDecl(items)}) | EBinop(OpEq, {expr: EArrayDecl(items)}, a):
						put(e, items.length == 0 ? 'eq((${text(a)}).length, 0)' : '{ '
							+ [for (i in 0...items.length) 'eq((${text(a)})[$i], ${text(items[i])});'].join(' ') + ' }');
					case EBinop(OpEq, a, b):
						put(e, 'eq(${text(a)}, ${text(b)})');
					case EBinop(OpNotEq | OpGt | OpGte | OpLt | OpLte, _, _):
						put(e, 't(${text(e)})');
					case EBinop(OpIn, a, {expr: EArrayDecl(items)}):
						put(e, 't(' + [for (item in items) '${text(a)} == ${text(item)}'].join(' || ') + ')');
					case EThrow(thrown):
						put(e, 'exc(function() ${text(thrown)})');
					case EFor(_, {expr: EBlock(inner)}):
						walk(inner);
					case ECall({expr: EField({expr: EConst(CIdent('HelperMacros'))}, _)}, _):
						put(e, '{}');
					case _:
				}
		}

		switch (block.expr) {
			case EBlock(list): walk(list);
			case _: walk([block]);
		}

		edits.sort((a, b) -> b.from - a.from);
		var out:String = code;
		for (edit in edits)
			out = out.substr(0, edit.from) + edit.text + out.substr(edit.to);
		return out;
	}

	/** @return Where the bracket opened at `open` is closed, which is one behind it. */
	static function closing(code:String, open:Int):Int {
		var opens:Int = code.fastCodeAt(open);
		var closes:Int = opens == '('.code ? ')'.code : '}'.code;
		var depth:Int = 0;
		var i:Int = open;

		while (i < code.length) {
			switch (code.fastCodeAt(i)) {
				case c if (c == opens):
					depth++;
				case c if (c == closes):
					if (--depth == 0)
						return i + 1;
				case '"'.code | "'".code:
					i = pastText(code, i) - 1;
				case _:
			}
			i++;
		}

		return code.length;
	}

	/** @return The index behind the text that starts at `from`. */
	static function pastText(code:String, from:Int):Int {
		var quote:Int = code.fastCodeAt(from);
		var i:Int = from + 1;

		while (i < code.length && code.fastCodeAt(i) != quote)
			i += code.fastCodeAt(i) == '\\'.code ? 2 : 1;

		return i + 1;
	}

	/** Blanks comments, and whatever a condition leaves out on this target. Lines stay where they are. */
	function active(code:String):String {
		var out:StringBuf = new StringBuf();
		var live:Array<Bool> = [true];
		var taken:Array<Bool> = [true];
		var i:Int = 0;
		directives = new StringBuf();

		function pass(to:Int, show:Bool, condition:Bool = false):Void {
			for (at in i...to) {
				var c:Int = code.fastCodeAt(at);
				out.addChar(c == '\n'.code || (show && live[live.length - 1]) ? c : ' '.code);
				directives.addChar(condition ? '#'.code : ' '.code);
			}
			i = to;
		}

		function past(what:String):Int {
			var found:Int = code.indexOf(what, i + 2);
			return found < 0 ? code.length : found + what.length;
		}

		while (i < code.length) {
			var c:String = code.charAt(i);
			var two:String = code.substr(i, 2);

			if (two == '//')
				pass(past('\n') - 1, false);
			else if (two == '/*')
				pass(past('*/'), false);
			else if (c == '"' || c == "'")
				pass(pastText(code, i) < code.length ? pastText(code, i) : code.length, true);
			else if (c == '#' && ~/^#(if|elseif|else|end)\b/.match(code.substr(i, 8))) {
				var word:String = ~/^#(\w+)/.match(code.substr(i, 8)) ? code.substring(i + 1, i + 1 + wordAt(code, i + 1)) : '';
				pass(i + 1 + word.length, false, true);
				var condition:String = '';

				if (word == 'if' || word == 'elseif') {
					var end:Int = conditionEnd(code, i);
					condition = code.substring(i, end).trim();
					pass(end, false, true);
				}

				switch (word) {
					case 'if':
						var here:Bool = live[live.length - 1] && holds(condition);
						taken.push(here || !live[live.length - 1]);
						live.push(here);
					case 'elseif':
						var here:Bool = !taken[taken.length - 1] && holds(condition);
						live[live.length - 1] = here;
						taken[taken.length - 1] = taken[taken.length - 1] || here;
					case 'else':
						live[live.length - 1] = !taken[taken.length - 1];
						taken[taken.length - 1] = true;
					case _:
						if (live.length > 1) {
							live.pop();
							taken.pop();
						}
				}
			} else
				pass(i + 1, true);
		}

		return out.toString();
	}

	static function wordAt(code:String, from:Int):Int {
		var i:Int = from;
		while (i < code.length && isWord(code.fastCodeAt(i)))
			i++;
		return i - from;
	}

	static function isWord(c:Int):Bool {
		return (c >= 'a'.code && c <= 'z'.code) || (c >= 'A'.code && c <= 'Z'.code) || (c >= '0'.code && c <= '9'.code) || c == '_'.code;
	}

	/** @return Where the condition that starts at `from` ends: a name or something in brackets, with `!` before it. */
	static function conditionEnd(code:String, from:Int):Int {
		var i:Int = from;

		while (i < code.length && (code.isSpace(i) || code.charAt(i) == '!'))
			i++;

		if (code.charAt(i) != '(') {
			while (i < code.length && (isWord(code.fastCodeAt(i)) || code.charAt(i) == '.'))
				i++;
			return i;
		}

		var depth:Int = 0;
		do {
			if (code.charAt(i) == '(')
				depth++;
			else if (code.charAt(i) == ')')
				depth--;
			i++;
		} while (depth > 0 && i < code.length);
		return i;
	}

	/** Asks the compiler whether a condition holds. */
	function holds(condition:String):Bool {
		if (!answers.exists(condition))
			answers.set(condition, switch (Context.parseInlineString('#if $condition true #else false #end', Context.currentPos()).expr) {
				case EConst(CIdent(name)): name == 'true';
				case _: false;
			});

		return answers.get(condition);
	}
}
#end
