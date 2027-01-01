package hxscript.types;

import hxscript.macro.Index;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;

/** What is known of the members of a class, an enum or a structure of the host. */
private typedef Known = {
	/** Its type parameters. */
	var params:Array<String>;

	/** What it extends. */
	var above:Array<CType>;

	/** Its members by name, those found further up included. */
	var fields:Map<String, Null<CType>>;

	/** Its statics by name. The constructors of an enum are among them. */
	var statics:Map<String, Null<CType>>;
}

/** What the members of the host's classes take and hold, as `macro.Members` wrote it down. Each class is read once it is asked for. */
class Members {
	static inline var DIGITS:String = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

	/** The names that types are written with, by their place. */
	static var names:Null<Array<String>> = null;

	/** The names of members that give a value of an abstract. */
	static var boxed(default, never):Map<String, Bool> = [];

	/** The names of members that take or hold a value of an abstract which functions of that can make, or a class. */
	static var making(default, never):Map<String, Bool> = [];

	/** What was written of each type, by its path. That of a structure begins with `=`. */
	static var lines(default, never):Map<String, String> = [];

	/** The types read so far. */
	static var known(default, never):Map<String, Known> = [];

	/** The structures being written out, which one that holds itself is not again. */
	static var open(default, never):Array<String> = [];

	/** What is being read, and how far. */
	static var text:String = '';

	static var at:Int = 0;

	static final ANY:CType = CTPath(['Dynamic'], null);

	static function start():Void {
		var meta:Dynamic<Array<Dynamic>> = haxe.rtti.Meta.getType(Index);
		var all:Array<String> = meta.members == null ? ['', '', ''] : (meta.members[0] : String).split('\n');
		names = all[0].split(',');
		for (name in all[1].split(','))
			boxed.set(name, true);
		for (name in all[2].split(','))
			making.set(name, true);
		for (i in 3...all.length) {
			var path:String = all[i].substr(0, all[i].indexOf(';'));
			if (Externs.named(path.split('.'), []) == null)
				lines.set(path, all[i]);
		}
	}

	/**
	 * Takes note of the name of a member a script reads. Where the host has one called so that gives a value of an abstract,
	 * such values are told apart from then on.
	 *
	 * @param name The name.
	 */
	public static function meet(name:String):Void {
		if (Shapes.any)
			return;
		if (names == null)
			start();
		if (boxed.exists(name))
			Shapes.expect();
	}

	/** @return Whether a member called so, or a constructor for `new`, may take or hold what is made of the value it is given. */
	public static inline function isMaking(name:String):Bool {
		if (names == null)
			start();
		return making.exists(name);
	}

	/**
	 * @param type A class of the host.
	 * @param name One of its members, or of those it extends.
	 * @param isStatic Whether that is a static.
	 * @return The type of the member with full paths, or null when it is not known.
	 */
	public static function of(type:Class<Dynamic>, name:String, isStatic:Bool = false):Null<CType> {
		var above:Null<Class<Dynamic>> = type;
		while (above != null) {
			var path:String = Type.getClassName(above);
			if (find(path) != null)
				return sought(path, name, isStatic);
			if (isStatic)
				return null;
			above = Type.getSuperClass(above);
		}
		return null;
	}

	/**
	 * @param o An object or a class.
	 * @param name One of its members.
	 * @return The type of the member with full paths where that is one of the host's, or null. Those of
	 * lists and maps and statics with type parameters that `Externs` has are left to that, which can tell what they are given.
	 */
	public static function on(o:Dynamic, name:String):Null<CType> {
		if (o is Class)
			return Externs.openType(Type.getClassName(o), name, true) != null ? null : of(cast o, name, true);

		var type:Null<Class<Dynamic>> = Type.getClass(o);
		return type == null || type == String || type == Array ? null : of(type, name);
	}

	/**
	 * @param path The path of a class, an interface or an enum of the host.
	 * @param name One of its members, or of those it extends.
	 * @param isStatic Whether that is a static, or a constructor of an enum.
	 * @param given What is given for its type parameters, with full paths, or null.
	 * @return The type of the member with full paths, or null when it is not known.
	 */
	public static function member(path:String, name:String, isStatic:Bool, ?given:Array<CType>):Null<CType> {
		var type:Null<Known> = find(path);
		if (type == null)
			return null;

		var t:Null<CType> = sought(path, name, isStatic);
		return t == null || given == null || given.length == 0 || given.length != type.params.length ? t : TypeParams.filled(t, type.params, given);
	}

	/**
	 * @param type An enum of the host.
	 * @param name One of its constructors.
	 * @param args What that is given.
	 * @return The same with null for the optional arguments that were left out.
	 */
	public static function whole(type:Dynamic, name:String, args:Array<Dynamic>):Array<Dynamic> {
		return switch (member(Type.getEnumName(type), name, true)) {
			case CTFun(takes, _) if (takes.length > args.length && takes[args.length].match(CTOpt(_))):
				var all:Array<Dynamic> = args.copy();
				while (all.length < takes.length && takes[all.length].match(CTOpt(_)))
					all.push(null);
				all;
			case _: args;
		}
	}

	/** @return The type parameters of a type of the host. */
	public static function params(path:String):Array<String> {
		return find(path)?.params ?? [];
	}

	/** @return The type parameters of a class of the host, or of the one that a class made for scripts stands for. */
	public static function paramsOf(type:Class<Dynamic>):Array<String> {
		var above:Null<Class<Dynamic>> = type;
		while (above != null) {
			var known:Null<Known> = find(Type.getClassName(above));
			if (known != null)
				return known.params;
			above = Type.getSuperClass(above);
		}
		return [];
	}

	/** Adds an interface of the host and those it extends, by their paths, to a list that has not got them. */
	public static function gather(path:String, into:Array<String>):Void {
		if (into.contains(path))
			return;

		into.push(path);
		for (one in find(path)?.above ?? [])
			switch (one) {
				case CTPath(path, _): gather(path.join('.'), into);
				case _:
			}
	}

	/** @return What a class or an interface of the host extends, with what it gives for the type parameters of that. */
	public static function basesOf(path:String):Array<CType> {
		return find(path)?.above ?? [];
	}

	/** @return Whether an interface of the host is another one or extends it, both named by their paths. */
	public static function leads(from:String, to:String):Bool {
		if (from == to)
			return true;

		var type:Null<Known> = find(from);
		if (type != null)
			for (one in type.above)
				switch (one) {
					case CTPath(path, _) if (leads(path.join('.'), to)):
						return true;
					case _:
				}
		return false;
	}

	/** @return The type of a member of a type that is known, looked for in what that extends too. */
	static function sought(path:String, name:String, isStatic:Bool):Null<CType> {
		var type:Known = known.get(path);
		var own:Map<String, Null<CType>> = isStatic ? type.statics : type.fields;
		if (own.exists(name))
			return own.get(name);

		var t:Null<CType> = null;
		if (!isStatic)
			for (one in type.above)
				switch (one) {
					case CTPath(path, given) if (t == null): t = member(path.join('.'), name, false, given);
					case _:
				}
		if (t == null && (StringTools.startsWith(name, 'get_') || StringTools.startsWith(name, 'set_'))) {
			var held:Null<CType> = sought(path, name.substr(4), isStatic);
			if (held != null)
				t = CTFun(StringTools.startsWith(name, 'get_') ? [] : [held], held);
		}
		own.set(name, t);
		return t;
	}

	/** @return What is known of a type of the host, or null when nothing is. */
	static function find(path:String):Null<Known> {
		if (names == null)
			start();
		if (known.exists(path))
			return known.get(path);

		var line:Null<String> = lines.get(path);
		if (line == null)
			return null;

		var type:Known = {params: [], above: [], fields: [], statics: []};
		known.set(path, type);
		read(line, path.length + 1, () -> {
			type.params = parameters();
			while (!passes(';'))
				type.above.push(next());
			while (at < text.length) {
				var name:String = word();
				var into:Map<String, Null<CType>> = text.charAt(at++) == '!' ? type.statics : type.fields;
				var t:CType = next();
				into.set(name, t);
			}
		});
		return type;
	}

	/** Reads something while something else may be being read. */
	static function read(line:String, from:Int, by:Void->Void):Void {
		var before:String = text;
		var place:Int = at;
		text = line;
		at = from;
		by();
		text = before;
		at = place;
	}

	static function parameters():Array<String> {
		var end:Int = text.indexOf(';', at);
		var names:String = text.substring(at, end);
		at = end + 1;
		return names.length == 0 ? [] : names.split(',');
	}

	/** @return Whether a character stands here, which is stepped over then. */
	static function passes(mark:String):Bool {
		if (text.charAt(at) != mark)
			return false;
		at++;
		return true;
	}

	/** @return The name of a member. */
	static function word():String {
		var from:Int = at;
		while (at < text.length && text.charAt(at) != '.' && text.charAt(at) != '!')
			at++;
		return text.substring(from, at);
	}

	/** @return The name that stands at the place written here. */
	static function name():String {
		var place:Int = 0;
		while (!passes(';'))
			place = place * DIGITS.length + DIGITS.indexOf(text.charAt(at++));
		return names[place];
	}

	/** @return The types up to a mark. */
	static function list(end:String):Array<CType> {
		return [while (!passes(end)) passes('?') ? CTOpt(next()) : next()];
	}

	static function next():CType {
		return switch (text.charAt(at++)) {
			case 'i': CTPath(['Int'], null);
			case 'f': CTPath(['Float'], null);
			case 'b': CTPath(['Bool'], null);
			case 's': CTPath(['String'], null);
			case 'v': CTPath(['Void'], null);
			case 'y': CTPath(['Any'], null);
			case 'n': CTPath(['Null'], [next()]);
			case 'a': CTPath(['Array'], [next()]);
			case 'c': CTPath(name().split('.'), null);
			case 'C':
				var path:Array<String> = name().split('.');
				CTPath(path, list('>'));
			case 'p': CTPath(['Dynamic'], [CTNamed(name(), ANY)]);
			case 't': structure(name(), []);
			case 'T':
				var path:String = name();
				structure(path, list('>'));
			case '(':
				var takes:Array<CType> = list(')');
				CTFun(takes, next());
			case '{': CTAnon(fields());
			case _: ANY;
		}
	}

	static function fields():Array<{name:String, t:CType, ?meta:Metadata}> {
		return [
			while (!passes('}')) {
				var isOptional:Bool = passes('?');
				var name:String = word();
				at++;
				isOptional ? {name: name, t: next(), meta: [{name: ':optional', params: []}]} : {name: name, t: next()};
			}
		];
	}

	/** @return A structure of the host, written out. */
	static function structure(path:String, given:Array<CType>):CType {
		var line:Null<String> = open.contains(path) ? null : lines.get('=$path');
		if (line == null)
			return ANY;

		var t:CType = ANY;
		open.push(path);
		read(line, path.length + 2, () -> {
			var params:Array<String> = parameters();
			t = next();
			if (given.length > 0 && given.length == params.length)
				t = TypeParams.filled(t, params, given);
		});
		open.pop();
		return t;
	}
}
