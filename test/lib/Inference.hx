import hxscript.Environment;
import hxscript.Module;
import hxscript.runtime.Origin;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Outline;
import hxscript.syntax.Spot;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;

using StringTools;

/** A type as text, taken apart: a function is `()` with what it answers last, a structure `{}` with its fields. */
private typedef Part = {
	var name:String;
	var parts:Array<Part>;
}

/** A variable or an argument in a script. */
private typedef Asked = {
	/** Asks the library for its type. */
	var ask:Origin->Null<CType>;

	/** Whether that is written there, so that nothing has to be found out. */
	var isWritten:Bool;
}

/**
 * Holds what the library takes every variable, every argument and every member of the twins for against what Haxe takes
 * them for, see `Inferred`. Nothing of the twins runs.
 *
 * One line for each that is another type here, tab separated: where it is, what it is here and what in Haxe. The same for
 * each class in which the library finds values of several sorts in one place, as Haxe refuses those and takes all twins,
 * and `#mixed` with the id of each written case that has such a class, which Haxe has to refuse then. Then `#types` with
 * how many were asked, how many the library does not know, how many could not be told apart in the text and how many
 * written cases were looked at, `#blind` with the first pair of different types that this takes for the same, if there is
 * one, and `#unseen` with the first class Haxe refuses for its sorts and the library does not.
 */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.runtime.Origin)
class Inference {
	/** Types that are not the same, one of them in place of the other has to be found out. */
	static final APART:Array<Array<String>> = [
		['Int', 'Float'],
		['Dynamic', 'String'],
		['Array<Int>', 'Array<Float>'],
		['Array<Dynamic>', 'Array<Int>'],
		['Array<Int>', 'haxe.ds.List<Int>'],
		['Map<String, Int>', 'Map<Int, Int>'],
		['Map<String, Array<Int>>', 'Map<String, Array<Null<Float>>>'],
		['{x:Int}', '{x:Float}'],
		['{x:Int}', '{x:Int, y:Int}'],
		['{x:Int, y:Int}', '{x:Int}'],
		['(Int)->Int', '(Int)->Float'],
		['(Int)->Int', '(String)->Int'],
		['(Int)->Int', '(Int, Int)->Int'],
		['()->Void', '()->Dynamic'],
		['twins.A', 'twins.B'],
		['twins.A<Int>', 'twins.A<String>'],
		['Null<Int>', 'Int'],
		['Float', 'Null<Float>'],
		['Null<<?>>', 'Bool'],
		['Array<Null<Float>>', 'Array<Float>'],
		['Map<String, Bool>', 'Map<String, Null<Bool>>'],
		['{x:Null<Bool>}', '{x:Bool}'],
		['(Null<Int>)->Int', '(Int)->Int'],
		['(Int)->Null<Int>', '(Int)->Int'],
		['(Null<Int>)->Int', '(haxe.Rest<Int>)->Int']
	];

	/** What may be null in Haxe only where its type says so. */
	static final PLAIN:Array<String> = ['Int', 'Float', 'Bool'];

	/** Members of classes that Haxe refuses, as each puts values of several sorts into one place. */
	static final SEVERAL:Array<String> = [
		'static function id(v) return v; static function go() { id(1); id("a"); }',
		'static function go() { var l = []; l.push(1); l.push("a"); }',
		'static function go() { var l = [1]; l[0] = "a"; }',
		'static function go() { var x = 1; x = "a"; }',
		'static function go() { var x = 1; x = null; }',
		'static function go(first:Bool) { if (first) return 1; return "a"; }'
	];

	/** What Haxe says of the variables, by where they are, in the order they are written in. */
	final variables:Map<String, Array<{at:Int, type:String}>> = [];

	final members:Map<String, String> = [];

	/** The typedefs by path, each with the names of its type parameters. */
	final typedefs:Map<String, {params:Array<String>, type:String}> = [];

	var asked:Int = 0;
	var unknown:Int = 0;
	var unmatched:Int = 0;

	/** @param text What `Inferred` wrote. */
	public function new(text:String) {
		for (line in text.split('\n')) {
			var parts:Array<String> = line.rtrim().split('\t');
			switch (parts) {
				case ['T', path, params, type]:
					typedefs.set(path, {params: params == '' ? [] : params.split(','), type: type});
				case ['M', module, holder, name, type]:
					members.set('$module $holder.$name', type);
				case ['V', module, within, line, name, at, type]:
					var key:String = '$module $within $line $name';
					if (!variables.exists(key))
						variables.set(key, []);
					var one:{at:Int, type:String} = {at: Std.parseInt(at), type: type};
					if (!Lambda.exists(variables.get(key), other -> other.at == one.at && other.type == one.type))
						variables.get(key).push(one);
				case _:
			}
		}
		for (list in variables)
			haxe.ds.ArraySort.sort(list, (a, b) -> a.at - b.at);
	}

	/** Asks for everything there is. */
	public function run():Void {
		var seen:Map<String, Bool> = [];
		for (i => twin in Twins.all()) {
			var env:Environment = new Environment();
			var modules:Array<{module:Module, name:String}> = [];
			for (one in [{name: twin.name, code: twin.code}].concat(twin.beside)) {
				var pack:Array<String> = ['w$i'].concat(one.name.split('.'));
				var name:String = pack.pop();
				var code:String = ~/^package twins/m.replace(one.code, 'package w$i');
				code = ~/\btwins\.(?=[a-z]+\.[A-Z]|[A-Z])/g.replace(code, 'w$i.');
				var module:Module = new Module(code, name, pack, one.name);
				env.addModule(module);
				modules.push({module: module, name: one.name});
			}
			env.start();

			for (one in modules)
				for (type in one.module.inOrder()) {
					var held:Null<ScriptedClass> = classOf(type);
					if (held != null && isMixed(held))
						Shell.line('twins.${one.name} ${type.name} beside ${twin.name}\tone that puts values of several sorts into one place\tone that does not');
				}

			for (one in modules) {
				if (seen.exists(one.name))
					continue;
				seen.set(one.name, true);
				for (type in one.module.types)
					if (type is ScriptedClass)
						look('twins.${one.name}', cast type, (cast type : ScriptedClass).name);
					else if (type is ScriptedAbstract && (cast type : ScriptedAbstract).impl != null)
						look('twins.${one.name}', (cast type : ScriptedAbstract).impl, (cast type : ScriptedAbstract).name + '_Impl_');
			}
		}

		var written:Int = cases(Twins.all().length);
		Shell.line('#types\t$asked\t$unknown\t$unmatched\t$written');
		for (pair in APART)
			if (isSame(pair[0], pair[1])) {
				Shell.line('#blind\t${pair[0]}\t${pair[1]}');
				return;
			}
		for (members in SEVERAL)
			if (!isMixed(sample(members))) {
				Shell.line('#unseen\t$members');
				return;
			}
	}

	/**
	 * Names the written cases with a class in which the library finds values of several sorts in one place.
	 *
	 * @param from The number of the first world.
	 * @return How many of them started and were looked at.
	 */
	static function cases(from:Int):Int {
		var seen:Map<String, Bool> = [];
		var count:Int = 0;
		var number:Int = from;
		for (question in Conformance.questions()) {
			var code:String = [for (source in question.modules) source.code].join('\n');
			if (question.entry == null || question.haxe != null || question.isDecoy == true || seen.exists(code))
				continue;
			seen.set(code, true);

			var env:Environment = new Environment();
			env.variables.set('hostBound', 'bound');
			number++;
			for (source in question.modules) {
				var pack:Array<String> = Conformance.named(source.path, number).split('.');
				var name:String = pack.pop();
				env.addModule(new Module(Conformance.named(source.code, number), name, pack, source.path));
			}

			try {
				env.start();
			} catch (e:haxe.Exception) {
				continue;
			}

			count++;
			if (Lambda.exists(env.modules, module -> Lambda.exists(module.inOrder(), type -> {
				var held:Null<ScriptedClass> = classOf(type);
				return held != null && isMixed(held);
			})))
				Shell.line('#mixed\t${question.id}');
		}
		return count;
	}

	/** @return The class the members of a type are in, or null. */
	static function classOf(type:IScriptedType):Null<ScriptedClass> {
		return type is ScriptedClass ? cast type : type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : null;
	}

	/** @return Whether the library finds values of several sorts in one place of a class. */
	static function isMixed(type:ScriptedClass):Bool {
		var outline:Outline = type.outline();
		return outline.pieces.length > 0 && type.telling().isMixed(outline.whole(outline.pieces[0]));
	}

	/** @return A class with these members, in a world of its own. */
	static function sample(members:String):ScriptedClass {
		var env:Environment = new Environment();
		var module:Module = new Module('package sample; class Sample { $members }', 'Sample', ['sample']);
		env.addModule(module);
		env.start();
		return classOf(module.inOrder()[0]);
	}

	function look(module:String, type:ScriptedClass, named:String):Void {
		for (piece in type.outline().pieces) {
			var isMaking:Bool = piece.name == ScriptedAbstract.CTOR;
			var within:String = '$module $named.' + (isMaking ? '_new' : piece.name);
			var whole:Null<String> = members.get(within);
			if (whole != null && !isMaking)
				compare(within, type, by -> by.member(piece.name), whole);

			for (key => ours in variablesOf(type.outline().whole(piece), within)) {
				var theirs:Null<Array<{at:Int, type:String}>> = variables.get(key);
				if (theirs == null || theirs.length != ours.length) {
					unmatched++;
					continue;
				}
				for (i => one in ours)
					if (!one.isWritten)
						compare(key, type, one.ask, theirs[i].type);
			}
		}
	}

	/** @return The variables and arguments in a piece of a class, by where they are. */
	static function variablesOf(whole:Spot, within:String):Map<String, Array<Asked>> {
		var out:Map<String, Array<Asked>> = [];
		function put(name:String, at:Spot, isWritten:Bool, ask:Origin->Null<CType>):Void {
			var key:String = '$within ${at.e.pos.line} $name';
			if (!out.exists(key))
				out.set(key, []);
			out.get(key).push({ask: ask, isWritten: isWritten});
		}
		function go(at:Spot):Void {
			switch (at.e.e) {
				case EVar(name, t, _, _, _, _, _) if (!at.isWhole):
					put(name, at, t != null, by -> by.variable(at));
				case EFunction(args, _, _, _, _):
					for (arg in args)
						if (arg.name != 'this')
							put(arg.name, at, arg.t != null || arg.value != null, by -> by.argument(arg, at));
				case EFor(name, over, _):
					put(name, at, false, by -> by.step(by.of(at.at(over)), false));
				case _:
			}
			ExprTools.iter(at.e, part -> go(at.at(part)));
		}
		go(whole);
		return out;
	}

	function compare(where:String, type:ScriptedClass, ask:Origin->Null<CType>, theirs:String):Void {
		asked++;
		var t:Null<CType> = ask(new Origin(type.interp, type));
		if (t == null) {
			unknown++;
			return;
		}

		var ours:String = ~/\bw[0-9]+\./g.replace(show(t), 'twins.');
		if (!isSame(ours, theirs))
			Shell.line('$where\t$ours\t$theirs');
	}

	/** @return A type of the library as `Inferred` writes one of Haxe. What is missing in one is like no type of that. */
	static function show(t:Null<CType>):String {
		return switch (t) {
			case null: 'nothing';
			case CTPath(['Dynamic'], [CTNamed(name, _)]): '<$name>';
			case CTPath(['haxe', 'ds', 'Map'], params): show(CTPath(['Map'], params));
			case CTPath(path, null | []): path.join('.');
			case CTPath(path, params): path.join('.') + '<' + params.map(show).join(', ') + '>';
			case CTFun(args, ret): '(' + args.map(show).join(', ') + ')->' + show(ret);
			case CTOpt(of): '?' + show(of);
			case CTAnon(fields): '{' + [for (field in fields) field.name + ':' + show(isLeftOut(field) ? CTPath(['Null'], [field.t]) : field.t)].join(', ') + '}';
			case CTParent(of) | CTNamed(_, of): show(of);
			case CTExpr(_): '<?>';
			case _: Std.string(t);
		}
	}

	/** @return Whether a field of a structure may be left out, which is what Haxe writes as one that may be null. */
	static function isLeftOut(field:{name:String, t:CType, ?meta:Metadata}):Bool {
		return Lambda.exists(field.meta ?? [], one -> one.name == ':optional');
	}

	/**
	 * @return Whether two types are the same, as far as both are known. A number or a truth value that may be null is not the
	 *         same as one that may not. Everything else may be null anyway, whatever its type says.
	 */
	function isSame(ours:String, theirs:String):Bool {
		return ours == theirs || isLike(partOf(ours), partOf(theirs));
	}

	static function partOf(text:String):Part {
		return take(words(text));
	}

	static function words(text:String):Array<String> {
		var out:Array<String> = [];
		var word:EReg = ~/^(\)->|<[?A-Za-z_][A-Za-z_0-9]*>|[A-Za-z_][A-Za-z_0-9.]*:?|[<>(){},?]|\.\.\.)/;
		var name:EReg = ~/^[A-Za-z_][A-Za-z_0-9.]*$/;
		text = text.replace(' ', '');
		while (text != '') {
			if (text.charAt(0) == '<' && out.length > 0 && name.match(out[out.length - 1])) {
				out.push('<');
				text = text.substr(1);
				continue;
			}
			if (!word.match(text))
				throw 'not a type: $text';
			out.push(word.matched(1));
			text = word.matchedRight();
		}
		return out;
	}

	/** Takes one type off the front. */
	static function take(words:Array<String>):Part {
		function all(until:String, one:Void->Part):Array<Part> {
			var parts:Array<Part> = [];
			while (words.length > 0 && words[0] != until) {
				parts.push(one());
				if (words[0] == ',')
					words.shift();
			}
			words.shift();
			return parts;
		}

		var word:String = words.shift() ?? '';
		return switch (word) {
			case '?':
				{name: '?', parts: [take(words)]};
			case '(':
				var parts:Array<Part> = all(')->', () -> take(words));
				{name: '()', parts: (parts.length == 1 && parts[0].name == 'Void' ? [] : parts).concat([take(words)])};
			case '{':
				{name: '{}', parts: all('}', function():Part {
					var name:String = words.shift();
					return {name: name, parts: [take(words)]};
				})};
			case _ if (words[0] == '<'):
				words.shift();
				{name: word, parts: all('>', () -> take(words))};
			case _:
				{name: word, parts: []};
		}
	}

	function isLike(ours:Part, theirs:Part):Bool {
		if (ours.name.charAt(0) == '<' || theirs.name.charAt(0) == '<' || ours.name == Inferred.MORE || theirs.name == Inferred.MORE)
			return true;
		if (ours.name == '?' || theirs.name == '?')
			return isLike(bare(ours), bare(theirs));
		if (theirs.name == 'haxe.Rest' && ours.name != 'haxe.Rest')
			return isLike(ours, theirs.parts[0]);
		if (ours.name == 'Null' || theirs.name == 'Null')
			return isLike(bare(ours), bare(theirs)) && (ours.name == theirs.name || !PLAIN.contains(bare(theirs).name));
		if (ours.name == '{}' && theirs.name == '{}')
			return areLike(ours.parts, theirs.parts);
		if (ours.name != theirs.name)
			return isNamed(ours, theirs);
		if (ours.parts.length != theirs.parts.length)
			return false;
		for (i => part in ours.parts)
			if (!isLike(part, theirs.parts[i]))
				return false;
		return true;
	}

	/** @return A type without what says that it may be null or left out. */
	static function bare(t:Part):Part {
		return t.name == 'Null' || t.name == '?' ? bare(t.parts[0]) : t;
	}

	/** @return Whether two structures have the same fields. One Haxe has besides, which may be left out, is no other type. */
	function areLike(ours:Array<Part>, theirs:Array<Part>):Bool {
		for (field in theirs) {
			var own:Null<Part> = Lambda.find(ours, one -> one.name == field.name);
			if (own == null ? field.parts[0].name != 'Null' : !isLike(own.parts[0], field.parts[0]))
				return false;
		}
		return !Lambda.exists(ours, one -> !Lambda.exists(theirs, field -> field.name == one.name));
	}

	/**
	 * @return Whether a type only has another name here than in Haxe, which goes by what a typedef stands for, makes a class
	 *         of each use of a generic one and knows the classes of the iterators of the library.
	 */
	function isNamed(ours:Part, theirs:Part):Bool {
		if (ours.name == 'haxe.Constraints.Function' && theirs.name == 'haxe.Function')
			return true;
		if (ours.name == 'Iterator' && (theirs.name == 'haxe.iterators.ArrayIterator' || theirs.name == 'haxe.ds._List.ListIterator'))
			return isLike(ours.parts[0], theirs.parts[0]);
		if (ours.name == 'KeyValueIterator' && theirs.name == 'haxe.iterators.ArrayKeyValueIterator')
			return ours.parts[0].name == 'Int' && isLike(ours.parts[1], theirs.parts[0]);
		if (ours.parts.length > 0 && theirs.name.startsWith(ours.name + '_'))
			return true;
		for (path => one in typedefs)
			if (path == ours.name || ours.name.indexOf('.') < 0 && path.endsWith('.' + ours.name))
				if (one.params.length == ours.parts.length && isLike(filled(partOf(one.type), one.params, ours.parts), theirs))
					return true;
		return false;
	}

	/** @return A type with others in the place of its type parameters. */
	static function filled(t:Part, params:Array<String>, given:Array<Part>):Part {
		var at:Int = t.name.charAt(0) == '<' ? params.indexOf(t.name.substring(1, t.name.length - 1)) : -1;
		return at >= 0 ? given[at] : {name: t.name, parts: [for (part in t.parts) filled(part, params, given)]};
	}
}
