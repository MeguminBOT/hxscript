package hxscript.types;

/** The structures that were compared with a type already while one is that they are in or that is inside itself. */
class Looked {
	/** How many structures inside each other are looked at. */
	static inline var DEPTH:Int = 32;

	/** Each of them, followed by what it was compared with. */
	final all:Array<Dynamic> = [];

	/** How many the current one is in. */
	var depth:Int = 0;

	/**
	 * @param v The first structure.
	 * @param as What it is compared with.
	 */
	public function new(v:Dynamic, as:Dynamic) {
		enter(v, as);
	}

	/**
	 * @param v A structure.
	 * @param as What it is to be compared with.
	 * @return Whether that has to be done, and `leave` be called after it.
	 */
	public function enter(v:Dynamic, as:Dynamic):Bool {
		if (depth == DEPTH)
			return false;

		var i:Int = all.length;
		while (i > 0) {
			i -= 2;
			if (all[i] == v && all[i + 1] == as)
				return false;
		}
		all.push(v);
		all.push(as);
		depth++;
		return true;
	}

	/** Goes back to the structure the current one is in. */
	public inline function leave():Void {
		depth--;
	}
}
