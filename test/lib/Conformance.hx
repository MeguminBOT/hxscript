import Question.Asked;
import Question.Source;
import cases.*;

/**
 * How a runner is handed one world of several modules.
 *
 * @param label How to name it in the report.
 * @param modules The source of each module, in the order they are added. Each starts with its
 *        `package world...;`, and one of them declares `public static function answer():Dynamic`.
 * @param want What that function should produce.
 * @param said What the library has to report meanwhile, where that is part of it.
 */
typedef World = (label:String, modules:Array<String>, want:String, ?said:String) -> Void;

/**
 * Every program a script is asked to run, in one list, for every platform and every mode.
 *
 * The cases themselves live in `Corpus`, in `cases` and in `Frontier`. This puts them in one order, so
 * that a column can report by index and be resumed past a case that ended the process, and works out
 * what each case is asked as: once as a class, once as a loose script where it has the shape of one, and
 * a world of several modules once for every mix of compiled and interpreted modules.
 *
 * **Every question has a package of its own.** Loading compiled bytecode registers its classes by name
 * for the life of the process, so two cases declaring the same path would answer for each other. A case
 * writes `world` for that package, and `World_` in front of a type in the root package, and `named` puts
 * the question's own number in.
 */
class Conformance {
	/** The entry of a case made of one body. */
	static inline final BODY:String = 'run';

	/** The entry of a world. */
	static inline final ANSWER:String = 'answer';

	static var list:Array<Question> = [];

	static var ids:Map<String, Bool> = [];

	static var part:String = 'basics';

	/** How many questions there were when the part began. */
	static var before:Int = -1;

	static var targets:Array<String> = [];

	/** Whether the worlds that are added are started before they are compiled. */
	static var isStarted:Bool = false;

	/** @return Every question. The order is part of the interface: rows are matched to it by index. */
	public static function questions():Array<Question> {
		if (list.length > 0)
			return list;

		Corpus.run(single, section);

		section('numbers');
		Numbers.run(single);
		section('operators');
		Operators.run(single);
		section('strings');
		Strings.run(single);
		section('arrays');
		Arrays.run(single);
		section('maps');
		Maps.run(single);
		section('flow');
		Flow.run(single);
		section('functions');
		Functions.run(single);
		section('classes');
		Classes.run(single);
		section('properties');
		Properties.run(single);
		section('enums');
		Enums.run(single);
		section('abstracts');
		Abstracts.run(single);
		section('structures');
		Structures.run(single);
		StructInits.run(single);
		section('reflection');
		Reflection.run(single);
		section('exceptions');
		Exceptions.run(single);
		section('stdlib');
		Library.run(single);
		section('syntax');
		Syntax.run(single);
		section('extensions');
		Extensions.run(single);
		section('generics');
		Generics.run(single);

		section('sizes');
		Sizes.run(single);
		section('places');
		Places.run(single);
		section('nulls');
		Nulls.run(single);
		section('loosened');
		Loosened.run(single);
		section('refused nulls');
		WordNull.run(single);
		section('mixed');
		Mixed.run(single);
		section('released');
		Released.run(single);
		section('reckoning');
		Reckoning.run(single);

		section('reach');
		Reach.run(single);

		section('host arrays');
		HostArrays.run(single);
		targets = ['cpp', 'hl', 'java'];
		HostArrays.singles(single);
		targets = ['cpp'];
		HostArrays.bytes(single);
		targets = [];

		section('script arrays');
		ScriptArrays.run(single);
		targets = ['cpp', 'hl', 'java'];
		ScriptArrays.singles(single);
		targets = [];

		section('imports');
		Imports.run(world);
		section('names');
		Names.run(world, whole);
		section('inheritance');
		Inheritance.run(world);
		section('host classes');
		HostClasses.run(world);
		targets = ['cpp', 'hl'];
		HostClasses.overLibrary(world);
		targets = [];
		section('overrides');
		Overrides.run(world);
		section('host statics');
		HostStatics.run(world);
		section('statics');
		Statics.run(world);
		section('first values');
		firstValues();
		section('started first');
		isStarted = true;
		firstValues();
		isStarted = false;
		section('arguments');
		Arguments.run(world);
		section('borders');
		Borders.run(world);

		Frontier.run(single, section);

		section('twins');
		for (twin in Twins.all())
			for (test in twin.tests) {
				twinned(twin, test, twin.code, '');
				if (twin.hosted != null)
					twinned(twin, test, StringTools.replace(twin.hosted, 'package twins;', 'package twins;\n\nimport twins.${twin.name};'), ' of the host');
			}

		section(Decoys.PART);
		for (question in Decoys.all())
			add(question);

		for (test in HaxeTests.all().tests)
			borrowed(test);

		section('');
		return list;
	}

	/**
	 * @param question A question.
	 * @param target The column's Haxe target, as `target.name` spells it.
	 * @param compiled Whether the column compiles.
	 * @param form The one way of building for that target, see `Column.form`.
	 * @return Whether that column is asked it.
	 */
	public static function asks(question:Question, target:String, compiled:Bool, ?form:String):Bool {
		if (question.targets.length > 0 && !question.targets.contains(target) && (form == null || !question.targets.contains(form)))
			return false;

		return question.asked == Everywhere || (question.asked == Compiled) == compiled;
	}

	/**
	 * @param text Source, a path or an answer, as a case writes it.
	 * @param index The question's index.
	 * @return It with the question's own package in place of `world`.
	 */
	public static function named(text:String, index:Int):String {
		var own:String = StringTools.replace(text, 'package world;', 'package w$index;');
		return swap(swap(own, 'world.', 'w$index.'), 'World_', 'W${index}_');
	}

	/**
	 * @param text What a question answered.
	 * @param index The question's index.
	 * @return It as the case would write it, so that a type's name reads the same whatever the index.
	 */
	public static function plain(text:String, index:Int):String {
		return swap(swap(text, 'w$index.', 'world.'), 'W${index}_', 'World_');
	}

	/** @return A value on one line, so that a row stays a row. */
	public static function flat(value:String):String {
		var out:String = StringTools.replace(value, '\r', '\\r');
		out = StringTools.replace(out, '\n', '\\n');
		return StringTools.replace(out, '\t', '\\t');
	}

	/** Begins a part, once the one before it has asked something. */
	static function section(name:String):Void {
		if (list.length == before)
			throw 'the part $part asks nothing';

		before = list.length;
		part = name;
	}

	static function firstValues():Void {
		FirstValues.run(world);
		targets = ['cpp', 'hl', 'java'];
		FirstValues.early(world);
		targets = [];
	}

	/** Adds a case made of one body, and its loose form when it needs nothing around that body. */
	static function single(label:String, body:String, want:String, ?extra:String, ?before:String):Void {
		add({
			id: '$part/$label',
			part: part,
			want: want,
			modules: [{path: 'world.T', code: source(body, extra, before)}],
			entry: 'world.T',
			method: BODY,
			interpreted: [],
			asked: Everywhere,
			targets: targets
		});

		if (blank(extra) && blank(before))
			add({
				id: 'loose $part/$label',
				part: 'loose scripts',
				want: want,
				modules: [{path: 'loose', code: body}],
				entry: null,
				method: '',
				interpreted: [],
				asked: Interpreted,
				targets: targets
			});
	}

	/** Adds a world, and for the compiled columns every way of leaving some of its modules interpreted. */
	static function world(label:String, sources:Array<String>, want:String, ?said:String):Void {
		put(label, sources, want, said, true);
	}

	/** Adds a world of more modules than there could be a question for every mix of. */
	static function whole(label:String, sources:Array<String>, want:String, ?said:String):Void {
		put(label, sources, want, said, false);
	}

	/**
	 * Adds a world.
	 *
	 * @param label How to name it in the report.
	 * @param sources The source of each module.
	 * @param want What it answers.
	 * @param said What the library has to report meanwhile, or null.
	 * @param isMixed Whether the compiled columns are asked every way of leaving some of its modules interpreted too.
	 */
	static function put(label:String, sources:Array<String>, want:String, said:Null<String>, isMixed:Bool):Void {
		var modules:Array<Source> = [for (code in sources) {path: pathOf(code), code: code}];
		var entry:Null<String> = null;

		for (module in modules)
			if (module.code.indexOf('public static function $ANSWER():Dynamic') >= 0)
				entry = module.path;

		if (entry == null)
			throw '$part/$label has no $ANSWER()';

		function ask(left:Array<String>, mix:String):Void {
			add({
				id: '$part/$label$mix',
				part: part,
				want: want,
				said: said,
				modules: modules,
				entry: entry,
				method: ANSWER,
				interpreted: left,
				asked: left.length == 0 && !isStarted ? Everywhere : Compiled,
				targets: targets,
				isStarted: isStarted
			});
		}

		if (isMixed)
			mixed(modules, ask);
		else
			ask([], '');
	}

	/**
	 * Asks for a question about several modules, and for one more for every way of leaving some of them interpreted.
	 *
	 * @param modules The modules.
	 * @param put Takes the paths of those that stay interpreted, and what to add to the question's name for them.
	 */
	static function mixed(modules:Array<Source>, put:(left:Array<String>, mix:String) -> Void):Void {
		put([], '');

		if (modules.length > 1)
			for (mask in 1...(1 << modules.length) - 1) {
				var left:Array<String> = [for (i in 0...modules.length) if (mask & (1 << i) != 0) modules[i].path];
				var short:Array<String> = [for (path in left) swap(swap(path, 'world.', ''), 'World_', '')];
				put(left, ' (interpreted: ${short.join(', ')})');
			}
	}

	/** Adds one function of a file that is a script and a part of this program both. */
	static function twinned(twin:Twins.Twin, test:Twins.TwinTest, code:String, whose:String):Void {
		function moved(code:String):String {
			return StringTools.replace(StringTools.replace(code, 'package twins;', 'package world;'), 'twins.', 'world.');
		}

		var modules:Array<Source> = [for (file in twin.beside) {path: 'world.${file.name}', code: moved(file.code)}];
		modules.push({path: 'world.${twin.name}', code: whose == '' ? moved(code) : StringTools.replace(code, 'package twins;', 'package world;')});

		mixed(modules, (left:Array<String>, mix:String) -> add({
			id: '$part/${twin.name}$whose.${test.name}$mix',
			part: part,
			want: 'as Haxe',
			modules: modules,
			entry: 'world.${twin.name}',
			method: test.name,
			interpreted: left,
			asked: left.length == 0 ? Everywhere : Compiled,
			targets: Twins.JUDGES,
			haxe: test.run
		}));
	}

	/** Adds one of Haxe's own tests, with a module that runs it. */
	static function borrowed(test:HaxeTests.HaxeTest):Void {
		var sources:haxe.DynamicAccess<String> = HaxeTests.all().sources;
		var modules:Array<Source> = [for (path in test.sources) {path: 'world.$path', code: sources.get(path)}];
		var calls:String = [for (call in test.calls) '@:privateAccess test.$call();'].join(' ');

		section('haxe ${test.from}');
		modules.push({
			path: 'world.Run',
			code: 'package world;\n\nclass Run {\n\tpublic static function answer():Dynamic {\n'
				+ '\t\tvar test = new ${test.type}();\n\t\ttry { $calls } catch (e:Dynamic) Verdict.threw(e);\n\t\treturn Verdict.all();\n\t}\n}\n'
		});

		add({
			id: '$part/${test.name}',
			part: part,
			want: 'ok',
			modules: modules,
			entry: 'world.Run',
			method: ANSWER,
			interpreted: [],
			asked: Everywhere,
			targets: ['eval', 'cpp', 'hl'],
			borrowed: true
		});
	}

	static function add(question:Question):Void {
		if (ids.exists(question.id))
			throw 'two cases are called ${question.id}';

		ids.set(question.id, true);
		list.push(question);
	}

	/** Builds the module one body runs in. */
	static function source(body:String, ?extra:String, ?before:String):String {
		return 'package world;\n'
			+ (before == null ? '' : before) + '\n'
			+ 'class T {\n'
			+ (extra == null ? '' : extra) + '\n'
			+ '\tpublic static function $BODY():Dynamic {\n\t\t' + body + '\n\t}\n'
			+ '}\n';
	}

	static function blank(text:Null<String>):Bool {
		return text == null || StringTools.trim(text).length == 0;
	}

	/** Replaces a prefix wherever a name starts with it. */
	static function swap(text:String, from:String, to:String):String {
		var out:StringBuf = new StringBuf();
		var at:Int = 0;

		while (true) {
			var next:Int = text.indexOf(from, at);
			if (next < 0)
				break;

			out.add(text.substring(at, next));
			out.add(next > 0 && inName(StringTools.fastCodeAt(text, next - 1)) ? from : to);
			at = next + from.length;
		}

		out.add(text.substr(at));
		return out.toString();
	}

	static function inName(code:Int):Bool {
		return (code >= 'a'.code && code <= 'z'.code)
			|| (code >= 'A'.code && code <= 'Z'.code)
			|| (code >= '0'.code && code <= '9'.code)
			|| code == '_'.code
			|| code == '.'.code;
	}

	/**
	 * The path a module is loaded under: its package and the first type it declares. A module without a
	 * type names its path on its first line, after `//!`.
	 */
	static function pathOf(code:String):String {
		if (StringTools.startsWith(code, '//!'))
			return StringTools.trim(code.substring(3, code.indexOf('\n')));

		var words:Array<String> = outerWords(code);
		var pack:String = '';

		for (i in 0...words.length) {
			if (words[i] == 'package' && i + 1 < words.length && words[i + 1] != ';')
				pack = words[i + 1] + '.';

			if (declares(words[i]) && i + 1 < words.length && !declares(words[i + 1]))
				return pack + words[i + 1];
		}

		throw 'no type in: $code';
	}

	static function declares(word:String):Bool {
		return switch (word) {
			case 'class' | 'interface' | 'enum' | 'abstract' | 'typedef': true;
			case _: false;
		}
	}

	/** @return The dotted names and semicolons outside every brace, text and comment. */
	static function outerWords(code:String):Array<String> {
		var out:Array<String> = [];
		var depth:Int = 0;
		var word:String = '';
		var i:Int = 0;

		while (i < code.length) {
			var c:String = code.charAt(i);

			if (inName(StringTools.fastCodeAt(code, i))) {
				word += c;
				i++;
				continue;
			}

			if (word != '' && depth == 0)
				out.push(word);

			word = '';

			if (c == '"' || c == "'") {
				i++;
				while (i < code.length && code.charAt(i) != c)
					i += code.charAt(i) == '\\' ? 2 : 1;
			} else if (c == '/' && code.charAt(i + 1) == '/') {
				while (i < code.length && code.charAt(i) != '\n')
					i++;
			} else if (c == '/' && code.charAt(i + 1) == '*') {
				var end:Int = code.indexOf('*/', i + 2);
				i = end < 0 ? code.length : end + 1;
			} else if (c == '{') {
				depth++;
			} else if (c == '}') {
				depth--;
			} else if (c == ';' && depth == 0) {
				out.push(';');
			}

			i++;
		}

		return out;
	}
}
