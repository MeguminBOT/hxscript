package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
/** What something holds of which that is not written down, such as an empty list, until its first use tells. */
class Slot {
	/** Whether there is one so far. */
	public static var any(default, null):Bool = false;

	/** What was told, or null. */
	public var kind(default, null):Null<Kind> = null;

	/** What was put there first, where somebody asked for that: a number or a truth value, which is told no other way. */
	var first:Null<Kind> = null;

	/** Whether somebody asked. */
	var isAsked:Bool = false;

	/** The function that makes what it belongs to, as it is read now. */
	public var frame:Null<Frame> = null;

	var world:Null<World>;

	/** Whether it stands for what a function answers that is being worked out. */
	public var isAnswer(get, never):Bool;

	inline function get_isAnswer():Bool {
		return world == null;
	}

	/** Whether somebody asked for the answer it stands for before that was known. */
	public var isGiven(default, null):Bool = false;

	/** @param world What is done again when something is told, or null when it stands for what a function answers that is worked out. */
	public function new(?world:World) {
		this.world = world;
		if (world != null)
			any = true;
	}

	/** @return What is known so far of the answer it stands for, by what the function has answered up to here. */
	public function answer():Kind {
		isGiven = true;
		any = true;
		return kind ?? KOpen(this);
	}

	/** Takes note of what the function whose answer it stands for has turned out to answer. */
	public function close(given:Kind):Void {
		kind = null;
		kind = Types.leadsTo(given, this) ? KUnknown : given;
	}

	/**
	 * Takes note of what is put there, where that is of an abstract, or holds such values or something left open.
	 *
	 * @param given What it is.
	 */
	public function tell(given:Kind):Void {
		if (isAnswer) {
			if (kind == null && !given.match(KUnknown | KNothing | KNever | KVoid | KOpen(_)) && !Types.leadsTo(given, this))
				kind = given;
			return;
		}
		if (isAsked && first == null && given.match(KInt | KFloat | KBool | KNull(KInt | KFloat | KBool))) {
			first = given;
			again();
			return;
		}
		if (kind != null || !world.isLearning || !(Types.holdsAbstract(given) || Types.holdsOpen(given)) || Types.leadsTo(given, this))
			return;
		kind = given;
		again();
	}

	/** Has what it belongs to read once more. */
	function again():Void {
		if (frame != null && !frame.isOver)
			frame.redo();
		else
			world.relearn();
	}

	/** @return The number or the truth value that is put there first, or null when that is something else or not known yet. */
	public function begun():Null<Kind> {
		isAsked = true;
		return first;
	}
}
#end
