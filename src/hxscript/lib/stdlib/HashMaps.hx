package hxscript.lib.stdlib;

import haxe.ds.HashMap;
import haxe.ds.IntMap;

/** What `haxe.ds.HashMap` does with its data once the hash code of a key is known, which a script asks its own object for. */
@:keep
class HashMaps {
	/** @return The data of a new map, the way Haxe keeps it. */
	public static function create():Dynamic {
		return new HashMap<{function hashCode():Int;}, Dynamic>();
	}

	static function keysOf(map:Dynamic):IntMap<Dynamic> {
		return Reflect.field(map, 'keys');
	}

	static function valuesOf(map:Dynamic):IntMap<Dynamic> {
		return Reflect.field(map, 'values');
	}

	public static function set(map:Dynamic, hash:Int, key:Dynamic, value:Dynamic):Void {
		keysOf(map).set(hash, key);
		valuesOf(map).set(hash, value);
	}

	public static function get(map:Dynamic, hash:Int):Dynamic {
		return valuesOf(map).get(hash);
	}

	public static function exists(map:Dynamic, hash:Int):Bool {
		return valuesOf(map).exists(hash);
	}

	public static function remove(map:Dynamic, hash:Int):Bool {
		valuesOf(map).remove(hash);
		return keysOf(map).remove(hash);
	}

	public static function keys(map:Dynamic):Iterator<Dynamic> {
		return keysOf(map).iterator();
	}

	public static function values(map:Dynamic):Iterator<Dynamic> {
		return valuesOf(map).iterator();
	}

	/** @return The keys with their values, taken when it is asked for. */
	public static function pairs(map:Dynamic):Iterator<{key:Dynamic, value:Dynamic}> {
		var values:IntMap<Dynamic> = valuesOf(map);
		return [for (hash => key in keysOf(map)) {key: key, value: values.get(hash)}].iterator();
	}

	public static function copy(map:Dynamic):Dynamic {
		var copied:Dynamic = create();
		Reflect.setField(copied, 'keys', keysOf(map).copy());
		Reflect.setField(copied, 'values', valuesOf(map).copy());
		return copied;
	}

	public static function clear(map:Dynamic):Void {
		keysOf(map).clear();
		valuesOf(map).clear();
	}
}
