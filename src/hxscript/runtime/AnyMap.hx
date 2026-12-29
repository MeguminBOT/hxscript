package hxscript.runtime;

import haxe.Constraints.IMap;
import haxe.ds.IntMap;
import haxe.ds.ObjectMap;
import haxe.ds.StringMap;
import Reflect as HaxeReflect;
import hxscript.proxy.TypeProxy.ICustomEnumValueType;

/**
 * The map a bare `new Map()` produces, where the key type was never written.
 */
@:keep
class AnyMap implements IMap<Dynamic, Dynamic> {
	/** The real map, chosen from the first key written and null until then. */
	var inner:IMap<Dynamic, Dynamic>;

	/** Creates an empty map whose kind is decided by the first key written to it. */
	public function new() {}

	/**
	 * Makes the map Haxe would for a type of key.
	 *
	 * The order matches the compiler's: `String` and `Int` win outright, an enum value takes the
	 * structural map that compares its parameters, and anything else is matched by identity.
	 *
	 * @param key One key.
	 * @return An empty map for keys like it.
	 */
	public static function forKey(key:Dynamic):IMap<Dynamic, Dynamic> {
		if (key is String)
			return cast new StringMap<Dynamic>();
		if (key is Int)
			return cast new IntMap<Dynamic>();
		if (key is ICustomEnumValueType || HaxeReflect.isEnumValue(key))
			return new ScriptedEnumMap();

		return cast new ObjectMap<Dynamic, Dynamic>();
	}

	/**
	 * Settles which concrete map backs this one, from the first key written.
	 *
	 * @param key The key being written.
	 * @return The backing map.
	 */
	function pick(key:Dynamic):IMap<Dynamic, Dynamic> {
		return inner ??= forKey(key);
	}

	/** @return The map its keys made of it, or null as long as none was written. */
	public function made():Null<IMap<Dynamic, Dynamic>> {
		return inner;
	}

	/**
	 * Settles which map backs this one by the type of a place it is put into, where no key was written yet.
	 *
	 * @param empty A map with nothing in it for the keys that type names, or null when it names none.
	 */
	public function settle(empty:Dynamic):Void {
		if (inner == null && empty != null && !(empty is AnyMap))
			inner = empty;
	}

	/**
	 * @param t A class.
	 * @return Whether the map its keys made of it is one of that class.
	 */
	public function isOf(t:Dynamic):Bool {
		return inner != null && Std.isOfType(inner, t);
	}

	/**
	 * @param k The key.
	 * @return Its value, or null when the key is absent or nothing has been written yet.
	 */
	public function get(k:Dynamic):Dynamic {
		return inner == null ? null : inner.get(k);
	}

	/**
	 * Writes a value, settling which concrete map backs this one if it is the first write.
	 *
	 * @param k The key.
	 * @param v The value.
	 */
	public function set(k:Dynamic, v:Dynamic):Void {
		pick(k).set(k, v);
	}

	/**
	 * @param k The key.
	 * @return Whether it has a value.
	 */
	public function exists(k:Dynamic):Bool {
		return inner == null ? false : inner.exists(k);
	}

	/**
	 * @param k The key to drop.
	 * @return Whether it was there.
	 */
	public function remove(k:Dynamic):Bool {
		return inner == null ? false : inner.remove(k);
	}

	/** @return Every key, or an empty iterator before the first write. */
	public function keys():Iterator<Dynamic> {
		return inner == null ? [].iterator() : inner.keys();
	}

	/** @return Every value, or an empty iterator before the first write. */
	public function iterator():Iterator<Dynamic> {
		return inner == null ? [].iterator() : inner.iterator();
	}

	/** @return Every key and value together, which is what `for (k => v in m)` walks. */
	public function keyValueIterator():KeyValueIterator<Dynamic, Dynamic> {
		return inner == null ? new haxe.iterators.MapKeyValueIterator(this) : inner.keyValueIterator();
	}

	/**
	 * Copies into a map of the same concrete kind, so the copy keeps the original's key semantics
	 * rather than re-deciding them. A copy taken before the first write is still undecided.
	 *
	 * @return A map of the same kind holding the same entries.
	 */
	public function copy():IMap<Dynamic, Dynamic> {
		var out:AnyMap = new AnyMap();
		if (inner != null)
			out.inner = inner.copy();
		return out;
	}

	/** Empties the map, and forgets which kind it had settled on. */
	public function clear():Void {
		if (inner != null)
			inner.clear();
	}

	/** @return The delegate's own rendering, or `{}` before the first write. */
	public function toString():String {
		return inner == null ? '[]' : inner.toString();
	}
}
