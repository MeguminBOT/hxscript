package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;

/** What an array or map comprehension has yielded so far. */
class Comprehension {
	/** The array or the map, whichever the first thing yielded made it; null until there is one. */
	public var built:Dynamic = null;

	/** What it holds, when that is of an abstract or holds such values. */
	public var held(default, null):Null<CType> = null;

	/** What its keys are, when they are of an abstract and nothing else says so. */
	public var keys(default, null):Null<CType> = null;

	/** The type expected of what it holds, or null. */
	public var of(default, null):Null<CType>;

	/** The type expected of its keys, or null. */
	public var by(default, null):Null<CType>;

	/**
	 * @param of The type expected of what it holds, or null.
	 * @param by The type expected of its keys, or null.
	 */
	public function new(of:Null<CType>, by:Null<CType>) {
		this.of = of;
		this.by = by;
	}

	/** @param v An element of an array. */
	public function add(v:Dynamic):Void {
		built ??= new Array<Dynamic>();
		(built : Array<Dynamic>).push(v);
		note(v);
	}

	/**
	 * @param key A key of a map.
	 * @param v Its value.
	 */
	public function put(key:Dynamic, v:Dynamic):Void {
		if (by == null && key is AbstractValue)
			keys ??= Shapes.ofBox(key);
		key = AbstractTools.underlying(key);
		built ??= AnyMap.forKey(key);
		(built : haxe.Constraints.IMap<Dynamic, Dynamic>).set(key, v);
		note(v);
	}

	/** Notes what the first value of an abstract among those yielded is, or what it holds. */
	function note(v:Dynamic):Void {
		if (v is AbstractValue) {
			AbstractTools.nested = true;
			held ??= Shapes.ofBox(v);
		} else if (Shapes.any) {
			held ??= Shapes.of(v);
		}
	}
}
