package hxscript.runtime;

/** What an array or map comprehension has yielded so far. */
class Comprehension {
	/** The array or the map, whichever the first thing yielded made it; null until there is one. */
	public var built:Dynamic = null;

	/** Creates one that has yielded nothing. */
	public function new() {}

	/** @param v An element of an array. */
	public function add(v:Dynamic):Void {
		built ??= new Array<Dynamic>();
		(built : Array<Dynamic>).push(v);
	}

	/**
	 * @param key A key of a map.
	 * @param v Its value.
	 */
	public function put(key:Dynamic, v:Dynamic):Void {
		built ??= AnyMap.forKey(key);
		(built : haxe.Constraints.IMap<Dynamic, Dynamic>).set(key, v);
	}
}
