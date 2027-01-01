package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
/** What something holds of which that is not written down, such as an empty list, until its first use tells. */
class Slot {
	/** Whether there is one so far. */
	public static var any(default, null):Bool = false;

	/** What was told, or null. */
	public var kind(default, null):Null<Kind> = null;

	/** What is put there first, where that is something nothing else is told of: a number, a text and the like. */
	var first:Null<Kind> = null;

	/** What that was when it was read before. */
	var before:Null<Kind> = null;

	/** Whether somebody asked. */
	var isAsked:Bool = false;

	/** The function that makes what it belongs to, as it is read now. */
	var frame:Null<Frame> = null;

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

	/** Takes note of that what it belongs to is read, once more or for the first time. */
	public function start(frame:Frame):Void {
		this.frame = frame;
		before = first ?? before;
		first = null;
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
		if (first == null && !Types.isVague(given) && !given.match(KAny | KSealed | KNothing | KNever | KVoid | KCaught(_) | KType(_))) {
			first = given;
			if (isAsked && (before == null || !Types.same(first, before)))
				again();
		}
		if (kind != null || !world.isLearning || !(Types.holdsAbstract(given) || Types.holdsOpen(given)) || Types.leadsTo(given, this))
			return;
		kind = given;
		again();
	}

	/** Takes note of what the rest of the script tells of it, where that is of an abstract or holds such values. */
	public function foretell(given:Null<Kind>):Void {
		if (kind == null && given != null && Types.holdsAbstract(given) && !Types.isOpen(given) && !Types.holdsOpen(given))
			kind = given;
	}

	/** Has what it belongs to read once more. */
	function again():Void {
		if (frame != null && !frame.isOver)
			frame.redo();
		else
			world.relearn();
	}

	/** @return What is put there first, or null when that is not known yet. */
	public function begun():Null<Kind> {
		isAsked = true;
		return first ?? before;
	}
}
#end
