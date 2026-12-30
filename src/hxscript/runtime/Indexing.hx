package hxscript.runtime;

import hxscript.error.InterpException;
import hxscript.proxy.ReflectProxy;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;

/**
 * What `a[i]` means when nothing knew what `a` was.
 *
 * `a[i]` is three different operations in Haxe and which one it is depends on the value: a map is
 * keyed, an array is indexed, and an abstract may declare either through `@:arrayAccess`. The
 * interpreter decides that per evaluation, so a compiled body has to decide it the same way or the
 * two disagree about the same line.
 *
 * Shared rather than written per backend, so every backend answers `a[i]` the same way.
 */
@:keep
class Indexing {
	/**
	 * Reads at an index or a key. Of anything but a list or a map a text names a field.
	 *
	 * @param o What is being read from.
	 * @param i The index or key.
	 * @return What was there.
	 */
	public static function get(o:Dynamic, i:Dynamic):Dynamic {
		if (o is haxe.Constraints.IMap)
			return (o : haxe.Constraints.IMap<Dynamic, Dynamic>).get(i);

		if (o is AbstractValue)
			return get(AbstractTools.underlying(o), i);

		if (o is Array)
			return #if hl Elements.take(o, toIndex(i)) #else (o : Array<Dynamic>)[toIndex(i)] #end;

		if (o == null)
			throw new InterpException(null, 'Null access to element $i');

		return i is String ? ReflectProxy.field(o, i) : o[i];
	}

	/**
	 * Stores at an index or a key.
	 *
	 * @param o What is being written to.
	 * @param i The index or key.
	 * @param v What to store.
	 * @return The value stored, because an assignment is an expression.
	 */
	public static function set(o:Dynamic, i:Dynamic, v:Dynamic):Dynamic {
		if (o is haxe.Constraints.IMap) {
			(o : haxe.Constraints.IMap<Dynamic, Dynamic>).set(i, v);
			return v;
		}

		if (o is AbstractValue)
			return set(AbstractTools.underlying(o), i, v);

		if (o is Array) {
			#if hl
			Elements.put(o, toIndex(i), v);
			#else
			(o : Array<Dynamic>)[toIndex(i)] = v;
			#end
			return v;
		}

		if (o == null)
			throw new InterpException(null, 'Null access to element $i');

		if (i is String)
			ReflectProxy.setField(o, i, v);
		else
			o[i] = v;
		return v;
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * Reads an element of a list that has something else than null where nothing was put.
	 *
	 * @param list The list.
	 * @param at The index.
	 * @param gap What it has there, see `Gap`.
	 * @return The element.
	 */
	public static function element(list:Dynamic, at:Int, gap:Int):Dynamic {
		var held:Dynamic = present(list, at);
		var v:Dynamic = #if hl Elements.take(held, at) #else held[at] #end;
		return v == null ? Gaps.outside(held, at, gap) : v;
	}

	/**
	 * Reads an element of a list of numbers or truth values where a script asks for null.
	 *
	 * @param list The list.
	 * @param at The index.
	 * @return The element, or null outside of the list.
	 */
	public static function sought(list:Dynamic, at:Int):Dynamic {
		var held:Dynamic = present(list, at);
		return at >= 0 && at < (held.length : Int) ? held[at] : null;
	}

	/**
	 * Puts an element into a list that has something else than null where nothing was put.
	 *
	 * @param list The list.
	 * @param at The index.
	 * @param v The element.
	 * @param gap What the list has between its end and that, see `Gap`.
	 * @return The element.
	 */
	public static function place(list:Dynamic, at:Int, v:Dynamic, gap:Int):Dynamic {
		var held:Array<Dynamic> = present(list, at);
		Gaps.fill(held, at, gap, v);
		#if hl
		Elements.put(held, at, v);
		#else
		held[at] = v;
		#end
		return v;
	}

	/** Reads like `get`, where a list has something else than null where nothing was put. */
	public static function find(o:Dynamic, i:Dynamic, gap:Int):Dynamic {
		if (o is Array)
			return element(o, toIndex(i), gap);
		return o is AbstractValue ? find(AbstractTools.underlying(o), i, gap) : get(o, i);
	}

	/** Stores like `set`, where a list has something else than null where nothing was put. */
	public static function store(o:Dynamic, i:Dynamic, v:Dynamic, gap:Int):Dynamic {
		if (o is Array)
			return place(o, toIndex(i), v, gap);
		return o is AbstractValue ? store(AbstractTools.underlying(o), i, v, gap) : set(o, i, v);
	}

	/** Calls `resize` of a list, which fills what it gets, or of anything else. */
	public static function resize(o:Dynamic, length:Dynamic, gap:Int):Dynamic {
		if (!(o is Array))
			return Compiled.invoke(o, 'resize', [length]);

		var held:Array<Dynamic> = o;
		var count:Int = toIndex(length);
		Gaps.lengthen(held, count, gap);
		held.resize(count);
		return null;
	}

	/** @return A list that is there. */
	static inline function present(list:Dynamic, at:Int):Dynamic {
		if (list == null)
			throw new InterpException(null, 'Null access to element $at');
		return list;
	}
	#end

	/** @return An index as an `Int`, opening an abstract to what it wraps first. */
	static function toIndex(i:Dynamic):Int {
		if (i is Int)
			return (i : Int);

		if (i is AbstractValue)
			return toIndex(AbstractTools.underlying(i));

		return i == null ? 0 : Std.int((i : Float));
	}
}
