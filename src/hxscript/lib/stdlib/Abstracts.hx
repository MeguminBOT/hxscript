package hxscript.lib.stdlib;

import hxscript.Module;
import hxscript.types.IScriptedType;

/** An abstract of the host as a script has it. */
typedef Declared = {
	var path:String;

	/** Its declaration. */
	var source:String;

	/** The class its functions are in, or null when there are none. */
	var host:Dynamic;
}

/**
 * The abstracts of the standard library and those a host lends, as scripts have them.
 *
 * Each is declared the way a script would declare it, over the value the host uses, and calls the host for what its
 * members do. `macro.Library` writes most declarations down. Those whose members work on what a script made itself, a
 * value of its own enum or an object with a method of its own, are written out here. One is only read once a script
 * names it.
 */
class Abstracts {
	/** The declarations known so far, by path. */
	static final declared:Map<String, Declared> = [for (one in declare()) one.path => one];

	/** The paths that have been asked for, each with what is there: null for one that is no abstract of the host. */
	static final read:Map<String, Null<IScriptedType>> = [];

	/**
	 * @param path The path of a type.
	 * @return The type at that path that nothing is left of in a compiled program, or null when there is none.
	 */
	public static function resolve(path:String):Null<IScriptedType> {
		var known:Null<IScriptedType> = read.get(path);
		if (known != null || !has(path))
			return known;

		var entry:Declared = declared.get(path);
		var pack:Array<String> = path.split('.');
		var module:Module = new Module(entry.source, pack.pop(), pack, path);
		var found:Null<IScriptedType> = module.types.get(path);
		if (found == null)
			return null;

		read.set(path, found);
		hxscript.runtime.Shapes.expect();
		module.init();
		module.variables.set(hxscript.macro.Library.HOST, entry.host);
		module.startType(found);
		return found;
	}

	/** @return Whether there is one at a path. Its declaration is not read for that. */
	public static function has(path:String):Bool {
		if (read.exists(path))
			return read.get(path) != null;
		if (declared.exists(path))
			return true;

		var lender:Dynamic = Type.resolveClass(hxscript.macro.Library.lender(path));
		var lent:Array<Declared> = lender == null ? [] : Reflect.field(lender, 'entries');
		for (one in lent) {
			declared.set(one.path, one);
			read.remove(one.path);
		}

		if (declared.exists(path))
			return true;
		read.set(path, null);
		return false;
	}

	/** @return Whether a type is one of these. */
	public static inline function owns(type:IScriptedType):Bool {
		return read.get(type.path) == type;
	}

	static function declare():Array<Declared> {
		var all:Array<Declared> = hxscript.macro.Library.declare([
			'haxe.CallStack',
			'haxe.DynamicAccess',
			'haxe.Int32',
			'haxe.Int64',
			#if (target.atomics && (!hl || hl_ver >= version("1.13.0")))
			'haxe.atomic.AtomicBool',
			'haxe.atomic.AtomicInt',
			#if !(js || cpp)
			'haxe.atomic.AtomicObject',
			#end
			#end
			'haxe.ds.ReadOnlyArray',
			'haxe.http.HttpMethod',
			'haxe.http.HttpStatus',
			'haxe.io.ArrayBufferView',
			'haxe.io.Float32Array',
			'haxe.io.Float64Array',
			'haxe.io.Int32Array',
			'haxe.io.Mime',
			'haxe.io.Scheme',
			'haxe.io.UInt16Array',
			'haxe.io.UInt32Array',
			'haxe.io.UInt8Array',
			'haxe.xml.Access',
			'UnicodeString'
		], ['UInt', 'haxe.EnumFlags', 'haxe.Rest', 'haxe.ds.HashMap', 'haxe.ds.Vector', 'haxe.extern.EitherType']);

		all.push({path: 'UInt', source: UINT, host: UInts});
		all.push({path: 'haxe.EnumFlags', source: FLAGS, host: null});
		all.push({path: 'haxe.Rest', source: REST, host: null});
		all.push({path: 'haxe.ds.HashMap', source: HASH_MAP, host: HashMaps});
		all.push({path: 'haxe.ds.Vector', source: VECTOR, host: Vectors});
		all.push({path: 'haxe.extern.EitherType', source: 'package haxe.extern; typedef EitherType<T1, T2> = Dynamic;', host: null});
		return all;
	}

	static inline var UINT:String = '
@:transitive abstract UInt(Int) from Int to Int {
	@:op(A + B) static function add(a:UInt, b:UInt):UInt return a.toInt() + b.toInt();
	@:op(A / B) static function div(a:UInt, b:UInt):Float return a.toFloat() / b.toFloat();
	@:op(A * B) static function mul(a:UInt, b:UInt):UInt return a.toInt() * b.toInt();
	@:op(A - B) static function sub(a:UInt, b:UInt):UInt return a.toInt() - b.toInt();
	@:op(A > B) static function gt(a:UInt, b:UInt):Bool return __host.above(a.toInt(), b.toInt());
	@:op(A >= B) static function gte(a:UInt, b:UInt):Bool return !__host.above(b.toInt(), a.toInt());
	@:op(A < B) static function lt(a:UInt, b:UInt):Bool return __host.above(b.toInt(), a.toInt());
	@:op(A <= B) static function lte(a:UInt, b:UInt):Bool return !__host.above(a.toInt(), b.toInt());
	@:op(A & B) static function and(a:UInt, b:UInt):UInt return a.toInt() & b.toInt();
	@:op(A | B) static function or(a:UInt, b:UInt):UInt return a.toInt() | b.toInt();
	@:op(A ^ B) static function xor(a:UInt, b:UInt):UInt return a.toInt() ^ b.toInt();
	@:op(A << B) static function shl(a:UInt, b:Int):UInt return a.toInt() << b;
	@:op(A >> B) static function shr(a:UInt, b:Int):UInt return a.toInt() >>> b;
	@:op(A >>> B) static function ushr(a:UInt, b:Int):UInt return a.toInt() >>> b;
	@:op(A % B) static function mod(a:UInt, b:UInt):UInt return __host.remainder(a.toInt(), b.toInt());
	@:commutative @:op(A + B) static function addWithFloat(a:UInt, b:Float):Float return a.toFloat() + b;
	@:commutative @:op(A * B) static function mulWithFloat(a:UInt, b:Float):Float return a.toFloat() * b;
	@:op(A / B) static function divFloat(a:UInt, b:Float):Float return a.toFloat() / b;
	@:op(A / B) static function floatDiv(a:Float, b:UInt):Float return a / b.toFloat();
	@:op(A - B) static function subFloat(a:UInt, b:Float):Float return a.toFloat() - b;
	@:op(A - B) static function floatSub(a:Float, b:UInt):Float return a - b.toFloat();
	@:op(A > B) static function gtFloat(a:UInt, b:Float):Bool return a.toFloat() > b;
	@:commutative @:op(A == B) static function equalsInt(a:UInt, b:Int):Bool return a.toInt() == b;
	@:commutative @:op(A != B) static function notEqualsInt(a:UInt, b:Int):Bool return a.toInt() != b;
	@:commutative @:op(A == B) static function equalsFloat(a:UInt, b:Float):Bool return a.toFloat() == b;
	@:commutative @:op(A != B) static function notEqualsFloat(a:UInt, b:Float):Bool return a.toFloat() != b;
	@:op(A >= B) static function gteFloat(a:UInt, b:Float):Bool return a.toFloat() >= b;
	@:op(A > B) static function floatGt(a:Float, b:UInt):Bool return a > b.toFloat();
	@:op(A >= B) static function floatGte(a:Float, b:UInt):Bool return a >= b.toFloat();
	@:op(A < B) static function ltFloat(a:UInt, b:Float):Bool return a.toFloat() < b;
	@:op(A <= B) static function lteFloat(a:UInt, b:Float):Bool return a.toFloat() <= b;
	@:op(A < B) static function floatLt(a:Float, b:UInt):Bool return a < b.toFloat();
	@:op(A <= B) static function floatLte(a:Float, b:UInt):Bool return a <= b.toFloat();
	@:op(A % B) static function modFloat(a:UInt, b:Float):Float return a.toFloat() % b;
	@:op(A % B) static function floatMod(a:Float, b:UInt):Float return a % b.toFloat();
	@:op(~A) function negBits():UInt return ~this;
	@:op(++A) function prefixIncrement():UInt return ++this;
	@:op(A++) function postfixIncrement():UInt return this++;
	@:op(--A) function prefixDecrement():UInt return --this;
	@:op(A--) function postfixDecrement():UInt return this--;
	function toString():String return "" + __host.toFloat(this);
	function toInt():Int return this;
	@:to function toFloat():Float return __host.toFloat(this);
}';

	static inline var FLAGS:String = 'package haxe;
abstract EnumFlags<T>(Int) {
	public function new(i = 0) this = i;
	@:from static function from(e:EnumValue):EnumFlags return new EnumFlags(1 << Type.enumIndex(e));
	@:op(a | b) function or(f:EnumFlags):EnumFlags;
	@:op(a & b) function and(f:EnumFlags):EnumFlags;
	@:op(a ^ b) function xor(f:EnumFlags):EnumFlags;
	public function has(v:T):Bool return this & (1 << Type.enumIndex(v)) != 0;
	public function set(v:T):Void this |= 1 << Type.enumIndex(v);
	public function unset(v:T):Void this &= 0xFFFFFFFF - (1 << Type.enumIndex(v));
	public function setTo(v:T, condition:Bool):Void {
		if (condition) this |= 1 << Type.enumIndex(v);
		else this &= 0xFFFFFFFF - (1 << Type.enumIndex(v));
	}
	public static function ofInt(i:Int):EnumFlags return new EnumFlags(i);
	public function toInt():Int return this;
}';

	static inline var REST:String = 'package haxe;
abstract Rest<T>(Array<T>) {
	public var length(get, never):Int;
	function get_length():Int return this.length;
	@:from public static inline function of<T>(array:Array<T>):Rest<T> return new Rest(array);
	function new(array:Array<T>):Void this = array;
	@:arrayAccess inline function get(index:Int):T return this[index];
	@:to public inline function toArray():Array<T> return this.copy();
	public function iterator():Iterator<T> return this.iterator();
	public function keyValueIterator():KeyValueIterator<Int, T> return this.keyValueIterator();
	public function append(item:T):Rest<T> {
		var result = this.copy();
		result.push(item);
		return new Rest(result);
	}
	public function prepend(item:T):Rest<T> {
		var result = this.copy();
		result.unshift(item);
		return new Rest(result);
	}
	public function toString():String return this.toString();
}';

	static inline var HASH_MAP:String = 'package haxe.ds;
abstract HashMap<K, V>(Dynamic) {
	public function new() this = __host.create();
	@:arrayAccess public inline function set(k:K, v:V):Void __host.set(this, k.hashCode(), k, v);
	@:arrayAccess public inline function get(k:K):Null<V> return __host.get(this, k.hashCode());
	public function exists(k:K):Bool return __host.exists(this, k.hashCode());
	public function remove(k:K):Bool return __host.remove(this, k.hashCode());
	public function keys():Iterator<K> return __host.keys(this);
	public function copy():HashMap<K, V> return __host.copy(this);
	public function iterator():Iterator<V> return __host.values(this);
	public function keyValueIterator():KeyValueIterator<K, V> return __host.pairs(this);
	public function clear():Void __host.clear(this);
}';

	static inline var VECTOR:String = 'package haxe.ds;
abstract Vector<T>(Dynamic) {
	public function new(length:Int, ?defaultValue:T) this = __host.create(length, defaultValue);
	public var length(get, never):Int;
	function get_length():Int return __host.length(this);
	@:op([]) public inline function get(index:Int):T return __host.get(this, index);
	@:op([]) public inline function set(index:Int, val:T):T return __host.set(this, index, val);
	public inline function fill(value:T):Void __host.fill(this, value);
	public static function blit<T>(src:Vector<T>, srcPos:Int, dest:Vector<T>, destPos:Int, len:Int):Void __host.blit(src, srcPos, dest, destPos, len);
	public function toArray():Array<T> return __host.toArray(this);
	public function toData():Dynamic return this;
	public static function fromData<T>(data:Dynamic):Vector<T> return data;
	public static function fromArrayCopy<T>(array:Array<T>):Vector<T> return __host.fromArrayCopy(array);
	public function copy():Vector<T> return __host.copy(this);
	public function join(sep:String):String return __host.toArray(this).join(sep);
	public function map<S>(f:T->S):Vector<S> return fromArrayCopy(__host.toArray(this).map(f));
	public function sort(f:(T, T)->Int):Void __host.sort(this, f);
}';
}
