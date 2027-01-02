package hxscript.types;

/** The structures that were compared with a type already while one is that they are in or that is inside itself. */
class Looked {
	/** How many structures inside each other are looked at. */
	static inline var DEPTH:Int = 32;

	/** Each of them, followed by what it was compared with. */
	final all:Array<Dynamic> = [];

	/** How many the current one is in. */
	var depth:Int = 0;

	/** Whether any number or truth value will do for a part that is declared as one, since it becomes that where it is read. */
	public final isReading:Bool;

	/**
	 * @param v The first structure, or null when that is still to be entered.
	 * @param as What it is compared with.
	 * @param isReading Whether any number or truth value will do for a part that is declared as one.
	 */
	public function new(v:Dynamic, as:Dynamic, isReading:Bool = false) {
		this.isReading = isReading;
		if (v != null)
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
