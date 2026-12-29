package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
/** What something holds of which that is not written down, such as an empty list, until its first use tells. */
class Slot {
	/** Whether there is one so far. */
	public static var any(default, null):Bool = false;

	/** What was told, or null. */
	public var kind(default, null):Null<Kind> = null;

	/** The function that makes what it belongs to, as it is read now. */
	public var frame:Null<Frame> = null;

	var world:World;

	/** @param world What is done again when something is told. */
	public function new(world:World) {
		this.world = world;
		any = true;
	}

	/**
	 * Takes note of what is put there, where that is of an abstract, or holds such values or something left open.
	 *
	 * @param given What it is.
	 */
	public function tell(given:Kind):Void {
		if (kind != null || !world.isLearning || !(Types.holdsAbstract(given) || Types.holdsOpen(given)) || Types.leadsTo(given, this))
			return;
		kind = given;
		if (frame != null && !frame.isOver)
			frame.redo();
		else
			world.relearn();
	}
}
#end
