package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.syntax.Parser;

/**
 * What the members of the types everybody uses take and answer. A running program does not know that of its classes, so
 * it is written down here, the way Haxe has it.
 */
class Known {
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
	function toString():String;
	function join(sep:String):String;
	function filter(f:T -> Bool):haxe.ds.List<T>;
	function map<X>(f:T -> X):haxe.ds.List<X>;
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
';

	/** The types that are known, by name. */
	static var classes:Null<Map<String, ClassDecl>> = null;

	static function find(path:String):Null<ClassDecl> {
		if (classes == null) {
			classes = [];
			for (decl in new Parser().parseModule(WRITTEN, 'known'))
				switch (decl.d) {
					case DClass(c): classes.set(c.name == 'List' ? 'haxe.ds.List' : c.name, c);
					case _:
				}
		}

		return classes.get(path);
	}

	/**
	 * @param kind What a value is.
	 * @param name One of its members.
	 * @return What that holds, or null when that is not known.
	 */
	public static function fieldOf(kind:Kind, name:String):Null<Kind> {
		return switch (Types.solid(kind)) {
			case KText: member('String', name, [], false);
			case KArray(of, _): member('Array', name, [of], false);
			case KMap(key, of): member('Map', name, [key, of], false);
			case KHost('haxe.ds.StringMap', [of]): member('Map', name, [KText, of], false);
			case KHost('haxe.ds.IntMap', [of]): member('Map', name, [KInt, of], false);
			case KHost('haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap', [key, of]): member('Map', name, [key, of], false);
			case KHost(path, params): member(path, name, params, false);
			case _: null;
		}
	}

	/**
	 * @param path A type.
	 * @param name One of its statics.
	 * @return What that holds, or null when that is not known.
	 */
	public static inline function staticOf(path:String, name:String):Null<Kind> {
		return member(path, name, [], true);
	}

	static function member(path:String, name:String, params:Array<Kind>, isStatic:Bool):Null<Kind> {
		var type:Null<ClassDecl> = find(path);
		if (type == null)
			return null;

		var bound:Map<String, Kind> = Types.bind(type.params, [for (param in params) Types.kept(param)]);
		for (field in type.fields)
			if (field.name == name && field.access.contains(AStatic) == isStatic)
				return switch (field.kind) {
					case KVar(v): Types.kindOf(v.type, null, bound);
					case KFunction(fn): KCallable(Types.parameters(fn.args, null, bound), Types.kindOf(fn.ret, null, bound));
				}

		return null;
	}

	/**
	 * @param kind What a value is.
	 * @return Whether everything it has is known, so that a name that is not known is none of its members.
	 */
	public static function isWhole(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KText | KInt | KFloat | KBool | KArray(_, _) | KMap(_, _): true;
			case _: false;
		}
	}
}
#end
