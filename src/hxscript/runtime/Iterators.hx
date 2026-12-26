package hxscript.runtime;

import haxe.Constraints.IMap;

/**
 * Iterators of the standard library's own types.
 *
 * Their methods are inline, so a build only keeps them where something typed asks for them, and reflection finds
 * none otherwise. Asking here is what keeps them.
 */
class Iterators {
	/**
	 * @param v Something walked with `for`.
	 * @return Its iterator, or null when it is of none of the types known here.
	 */
	public static function of(v:Dynamic):Null<Iterator<Dynamic>> {
		if (v is String)
			return cast toIterator(new haxe.iterators.StringIterator(v));
		if (v is haxe.ds.List)
			return toIterator((v : haxe.ds.List<Dynamic>).iterator());
		if (v is IMap)
			return (v : IMap<Dynamic, Dynamic>).iterator();

		return null;
	}

	/**
	 * @param v Something walked with `for (key => value in v)`.
	 * @return Its iterator, or null when it is of none of the types known here.
	 */
	public static function ofPairs(v:Dynamic):Null<KeyValueIterator<Dynamic, Dynamic>> {
		if (v is IMap)
			return (v : IMap<Dynamic, Dynamic>).keyValueIterator();
		if (v is Array)
			return (v : Array<Dynamic>).keyValueIterator();
		if (v is String)
			return cast toIterator(new haxe.iterators.StringKeyValueIterator(v));
		if (v is haxe.ds.List)
			return toIterator((v : haxe.ds.List<Dynamic>).keyValueIterator());

		return null;
	}

	/** Gives an iterator the type every other has, which is what keeps its methods in a build. */
	static inline function toIterator<T>(it:Iterator<T>):Iterator<T> {
		return it;
	}
}
