package hxscript.types;

import hxscript.runtime.Interp;

/**
 * First values of statics that need a type which needs them itself, so that neither can go first. They are worked out
 * again when every type has started, for as long as one of them gets further.
 */
class Postponed {
	/** What to run again, in the order it was met. */
	var parts:Array<Void->Void> = [];

	/** How many starts are going on, one inside of another. */
	var open:Int = 0;

	public function new() {}

	/**
	 * @param part What to run again. It throws `Defer` for as long as it has to wait.
	 */
	public function add(part:Void->Void):Void {
		parts.push(part);
	}

	/** Notes that types are about to start. */
	public function begin():Void {
		open++;
	}

	/** Notes that they have started, and runs what has waited unless another start is still going on around this one. */
	public function end():Void {
		if (--open > 0)
			return;

		open = 0;
		while (parts.length > 0) {
			var waiting:Array<Void->Void> = parts;
			parts = [];

			Interp.deferring++;
			for (part in waiting)
				try {
					part();
				} catch (d:Defer) {
					parts.push(part);
				}
			Interp.deferring--;

			if (parts.length < waiting.length)
				continue;

			waiting = parts;
			parts = [];
			for (part in waiting)
				part();
		}
	}
}
