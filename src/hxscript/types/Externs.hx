package hxscript.types;

import hxscript.syntax.Expr;
import hxscript.syntax.Parser;

/**
 * What the members of the types everybody uses take and answer. A running program does not know that of its classes, so
 * it is written down here, the way Haxe has it.
 */
class Externs {
	/** The types, as a script would declare them. */
	static final WRITTEN:String = '
extern class String {
	var length:Int;
	function toUpperCase():String;
	function toLowerCase():String;
	function charAt(index:Int):String;
	function charCodeAt(index:Int):Null<Int>;
	function indexOf(str:String, ?startIndex:Int):Int;
	function lastIndexOf(str:String, ?startIndex:Int):Int;
	function split(delimiter:String):Array<String>;
	function substr(pos:Int, ?len:Int):String;
	function substring(startIndex:Int, ?endIndex:Int):String;
	function toString():String;
	static function fromCharCode(code:Int):String;
}
extern class Array<T> {
	var length:Int;
	function concat(a:Array<T>):Array<T>;
	function join(sep:String):String;
	function pop():Null<T>;
	function push(x:T):Int;
	function reverse():Void;
	function shift():Null<T>;
	function slice(pos:Int, ?end:Int):Array<T>;
	function sort(f:(T, T) -> Int):Void;
	function splice(pos:Int, len:Int):Array<T>;
	function toString():String;
	function unshift(x:T):Void;
	function insert(pos:Int, x:T):Void;
	function remove(x:T):Bool;
	function contains(x:T):Bool;
	function indexOf(x:T, ?fromIndex:Int):Int;
	function lastIndexOf(x:T, ?fromIndex:Int):Int;
	function copy():Array<T>;
	function map<S>(f:T -> S):Array<S>;
	function filter(f:T -> Bool):Array<T>;
	function resize(len:Int):Void;
	function iterator():Iterator<T>;
	function keyValueIterator():KeyValueIterator<Int, T>;
}
extern class Map<K, V> {
	function set(key:K, value:V):Void;
	function get(key:K):Null<V>;
	function exists(key:K):Bool;
	function remove(key:K):Bool;
	function copy():Map<K, V>;
	function toString():String;
	function clear():Void;
	function keys():Iterator<K>;
	function iterator():Iterator<V>;
	function keyValueIterator():KeyValueIterator<K, V>;
}
extern class Math {
	static var PI:Float;
	static var NEGATIVE_INFINITY:Float;
	static var POSITIVE_INFINITY:Float;
	static var NaN:Float;
	static function abs(v:Float):Float;
	static function min(a:Float, b:Float):Float;
	static function max(a:Float, b:Float):Float;
	static function sin(v:Float):Float;
	static function cos(v:Float):Float;
	static function tan(v:Float):Float;
	static function asin(v:Float):Float;
	static function acos(v:Float):Float;
	static function atan(v:Float):Float;
	static function atan2(y:Float, x:Float):Float;
	static function exp(v:Float):Float;
	static function log(v:Float):Float;
	static function pow(v:Float, exp:Float):Float;
	static function sqrt(v:Float):Float;
	static function round(v:Float):Int;
	static function floor(v:Float):Int;
	static function ceil(v:Float):Int;
	static function random():Float;
	static function ffloor(v:Float):Float;
	static function fceil(v:Float):Float;
	static function fround(v:Float):Float;
	static function isFinite(f:Float):Bool;
	static function isNaN(f:Float):Bool;
}
extern class Std {
	static function string(s:Dynamic):String;
	static function int(x:Float):Int;
	static function parseInt(x:String):Null<Int>;
	static function parseFloat(x:String):Float;
	static function random(x:Int):Int;
	static function isOfType(v:Dynamic, t:Dynamic):Bool;
	static function is(v:Dynamic, t:Dynamic):Bool;
}
extern class StringTools {
	static function urlEncode(s:String):String;
	static function urlDecode(s:String):String;
	static function htmlEscape(s:String, ?quotes:Bool):String;
	static function htmlUnescape(s:String):String;
	static function contains(s:String, value:String):Bool;
	static function startsWith(s:String, start:String):Bool;
	static function endsWith(s:String, end:String):Bool;
	static function isSpace(s:String, pos:Int):Bool;
	static function ltrim(s:String):String;
	static function rtrim(s:String):String;
	static function trim(s:String):String;
	static function lpad(s:String, c:String, l:Int):String;
	static function rpad(s:String, c:String, l:Int):String;
	static function replace(s:String, sub:String, by:String):String;
	static function hex(n:Int, ?digits:Int):String;
	static function fastCodeAt(s:String, index:Int):Int;
	static function unsafeCodeAt(s:String, index:Int):Int;
	static function isEof(c:Int):Bool;
}
extern class Lambda {
	static function array<A>(it:Iterable<A>):Array<A>;
	static function list<A>(it:Iterable<A>):haxe.ds.List<A>;
	static function map<A, B>(it:Iterable<A>, f:(item:A) -> B):Array<B>;
	static function mapi<A, B>(it:Iterable<A>, f:(index:Int, item:A) -> B):Array<B>;
	static function flatten<A>(it:Iterable<Iterable<A>>):Array<A>;
	static function flatMap<A, B>(it:Iterable<A>, f:(item:A) -> Iterable<B>):Array<B>;
	static function has<A>(it:Iterable<A>, elt:A):Bool;
	static function exists<A>(it:Iterable<A>, f:(item:A) -> Bool):Bool;
	static function foreach<A>(it:Iterable<A>, f:(item:A) -> Bool):Bool;
	static function iter<A>(it:Iterable<A>, f:(item:A) -> Void):Void;
	static function filter<A>(it:Iterable<A>, f:(item:A) -> Bool):Array<A>;
	static function fold<A, B>(it:Iterable<A>, f:(item:A, result:B) -> B, first:B):B;
	static function foldi<A, B>(it:Iterable<A>, f:(item:A, result:B, index:Int) -> B, first:B):B;
	static function count<A>(it:Iterable<A>, ?pred:(item:A) -> Bool):Int;
	static function empty<A>(it:Iterable<A>):Bool;
	static function indexOf<A>(it:Iterable<A>, v:A):Int;
	static function find<A>(it:Iterable<A>, f:(item:A) -> Bool):Null<A>;
	static function findIndex<A>(it:Iterable<A>, f:(item:A) -> Bool):Int;
	static function concat<A>(a:Iterable<A>, b:Iterable<A>):Array<A>;
}
extern class List<T> {
	var length:Int;
	function add(item:T):Void;
	function push(item:T):Void;
	function first():Null<T>;
	function last():Null<T>;
	function pop():Null<T>;
	function isEmpty():Bool;
	function clear():Void;
	function remove(v:T):Bool;
	function iterator():Iterator<T>;
	function keyValueIterator():KeyValueIterator<Int, T>;
	function toString():String;
	function join(sep:String):String;
	function filter(f:T -> Bool):haxe.ds.List<T>;
	function map<X>(f:T -> X):haxe.ds.List<X>;
}
extern class GenericStack<T> {
	function add(item:T):Void;
	function first():Null<T>;
	function pop():Null<T>;
	function isEmpty():Bool;
	function remove(v:T):Bool;
	function iterator():Iterator<T>;
	function toString():String;
}
extern class BalancedTree<K, V> {
	function set(key:K, value:V):Void;
	function get(key:K):Null<V>;
	function remove(key:K):Bool;
	function exists(key:K):Bool;
	function iterator():Iterator<V>;
	function keyValueIterator():KeyValueIterator<K, V>;
	function keys():Iterator<K>;
	function copy():haxe.ds.BalancedTree<K, V>;
	function toString():String;
	function clear():Void;
}
extern class ArraySort {
	static function sort<T>(a:Array<T>, cmp:(T, T) -> Int):Void;
}
extern class Iterator<T> {
	function hasNext():Bool;
	function next():T;
}
extern class Iterable<T> {
	function iterator():Iterator<T>;
}
extern class KeyValueIterator<K, V> {
	function hasNext():Bool;
	function next():{key:K, value:V};
}
extern class KeyValueIterable<K, V> {
	function keyValueIterator():KeyValueIterator<K, V>;
}
extern class Reflect {
	static function hasField(o:Dynamic, field:String):Bool;
	static function field(o:Dynamic, field:String):Dynamic;
	static function setField(o:Dynamic, field:String, value:Dynamic):Void;
	static function getProperty(o:Dynamic, field:String):Dynamic;
	static function setProperty(o:Dynamic, field:String, value:Dynamic):Void;
	static function callMethod(o:Dynamic, func:Dynamic, args:Dynamic):Dynamic;
	static function fields(o:Dynamic):Array<String>;
	static function isFunction(f:Dynamic):Bool;
	static function compare(a:Dynamic, b:Dynamic):Int;
	static function compareMethods(f1:Dynamic, f2:Dynamic):Bool;
	static function isObject(v:Dynamic):Bool;
	static function isEnumValue(v:Dynamic):Bool;
	static function deleteField(o:Dynamic, field:String):Bool;
	static function copy(o:Dynamic):Dynamic;
}
extern class Type {
	static function typeof(v:Dynamic):ValueType;
	static function getClassName(c:Dynamic):String;
	static function getEnumName(e:Dynamic):String;
	static function getInstanceFields(c:Dynamic):Array<String>;
	static function getClassFields(c:Dynamic):Array<String>;
	static function getEnumConstructs(e:Dynamic):Array<String>;
	static function enumConstructor(e:Dynamic):String;
	static function enumIndex(e:Dynamic):Int;
	static function enumEq(a:Dynamic, b:Dynamic):Bool;
}
extern class EReg {
	function match(s:String):Bool;
	function matched(n:Int):String;
	function matchedLeft():String;
	function matchedRight():String;
	function matchSub(s:String, pos:Int, ?len:Int):Bool;
	function split(s:String):Array<String>;
	function replace(s:String, by:String):String;
	static function escape(s:String):String;
}
extern class StringBuf {
	var length:Int;
	function add(x:Dynamic):Void;
	function addChar(c:Int):Void;
	function addSub(s:String, pos:Int, ?len:Int):Void;
	function toString():String;
}
extern class Date {
	function getTime():Float;
	function getHours():Int;
	function getMinutes():Int;
	function getSeconds():Int;
	function getFullYear():Int;
	function getMonth():Int;
	function getDate():Int;
	function getDay():Int;
	function toString():String;
}
enum Option<T> {
	Some(v:T);
	None;
}
enum Either<L, R> {
	Left(v:L);
	Right(v:R);
}
';

	/** Those among them that are in `haxe.ds`. */
	static final STRUCTURES:Array<String> = ['List', 'GenericStack', 'BalancedTree', 'ArraySort'];

	/** The types that are known, by name. */
	static var classes:Null<Map<String, ClassDecl>> = null;

	/** The enums that are known and in the program, which are those with type parameters. All of them are in `haxe.ds`. */
	static var enums(default, never):Array<{type:Enum<Dynamic>, decl:EnumDecl}> = [];

	/** The types of the members asked for so far that mention a type parameter, by the type and then by name. */
	static var members(default, never):Map<String, Map<String, Null<CType>>> = [];

	/**
	 * @param path The path of a type.
	 * @return It as a script would declare it, or null when it is not known.
	 */
	public static function find(path:String):Null<ClassDecl> {
		if (classes == null)
			read();
		return classes.get(path);
	}

	/** Reads what is written down here. */
	static function read():Void {
		classes = [];
		for (decl in new Parser().parseModule(WRITTEN, 'known'))
			switch (decl.d) {
				case DClass(c):
					classes.set(STRUCTURES.contains(c.name) ? 'haxe.ds.${c.name}' : c.name, c);
				case DEnum(e):
					var type:Null<Enum<Dynamic>> = Type.resolveEnum('haxe.ds.${e.name}');
					if (type != null)
						enums.push({type: type, decl: e});
				case _:
			}
	}

	/**
	 * @param type Any type.
	 * @return How an enum of the library that has type parameters is declared, or null for every other type.
	 */
	public static function enumOf(type:Dynamic):Null<EnumDecl> {
		if (classes == null)
			read();
		if (type != null)
			for (one in enums)
				if (one.type == type)
					return one.decl;
		return null;
	}

	/**
	 * @param of How an enum is declared, see `enumOf`.
	 * @param constructor The name of a constructor.
	 * @param at Which of its arguments.
	 * @return The type that is declared with, or null when there is none.
	 */
	public static function takenBy(of:EnumDecl, constructor:String, at:Int):Null<CType> {
		var args:Null<Array<Argument>> = of.constructs.get(constructor)?.arguments;
		return args == null || at >= args.length ? null : args[at].t;
	}

	/**
	 * @param path The path of a type.
	 * @param name One of its members.
	 * @param isStatic Whether that is a static.
	 * @return The type of the member, or null when it is not known or mentions no type parameter.
	 */
	public static function openType(path:String, name:String, isStatic:Bool):Null<CType> {
		var asked:Null<Map<String, Null<CType>>> = members.get(path);
		if (asked == null)
			members.set(path, asked = []);
		if (asked.exists(name))
			return asked.get(name);

		var t:Null<CType> = null;
		for (field in find(path)?.fields ?? [])
			if (field.name == name && field.access.contains(AStatic) == isStatic)
				t = typeOf(field);
		asked.set(name, t = TypeParams.mentions(t) ? t : null);
		return t;
	}

	/**
	 * @param path The path a type is written with.
	 * @param name One of its members.
	 * @return The type parameters that has of its own, none when it is not known.
	 */
	public static function ownParams(path:Array<String>, name:String):Array<String> {
		var path:Null<String> = named(path, [])?.path;
		var t:Null<CType> = path == null ? null : openType(path, name, false);
		if (t == null)
			return [];

		var names:Array<String> = [];
		TypeParams.name(t, names);
		var outer:Array<String> = find(path).params;
		return names.filter(one -> !outer.contains(one));
	}

	/** @return The type of a member as it is declared. What a function says nothing about is `Dynamic` in it. */
	public static function typeOf(field:FieldDecl):Null<CType> {
		return switch (field.kind) {
			case KVar(v): v.type;
			case KFunction(fn): ofFunction(fn.args, fn.ret);
		}
	}

	/** @return The type of a function that takes and answers this. */
	public static function ofFunction(args:Array<Argument>, ret:Null<CType>):CType {
		var any:CType = CTPath(['Dynamic'], null);
		return CTFun([
			for (arg in args)
				CTNamed(arg.name, arg.rest == true ? CTPath(['haxe', 'Rest'], [arg.t ?? any]) : arg.opt ? CTOpt(arg.t ?? any) : arg.t ?? any)
		], ret ?? any);
	}

	/**
	 * @param path The path a type is written with.
	 * @param params What is given for its type parameters.
	 * @return The type it is here and what that is given, or null when it is none of them.
	 */
	public static function named(path:Array<String>, params:Array<CType>):Null<{path:String, given:Array<CType>}> {
		return switch (path) {
			case ['Array'] | ['Map'] | ['Iterator'] | ['Iterable'] | ['KeyValueIterator'] | ['KeyValueIterable']: {path: path[0], given: params};
			case ['haxe', 'ds', 'Map'] | ['haxe', 'IMap'] | ['haxe', 'ds', 'ObjectMap'] | ['haxe', 'ds', 'EnumValueMap']: {path: 'Map', given: params};
			case ['haxe', 'ds', 'StringMap']: {path: 'Map', given: [CTPath(['String'], null)].concat(params)};
			case ['haxe', 'ds', 'IntMap']: {path: 'Map', given: [CTPath(['Int'], null)].concat(params)};
			case ['haxe', 'ds', name] if (STRUCTURES.contains(name)): {path: path.join('.'), given: params};
			case _: null;
		}
	}
}
