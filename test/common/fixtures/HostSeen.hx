/** What happened, in the order it did. It needs no start of its own, so a script can say something at any time. */
class HostSeen {
	static var all:Map<String, Array<String>>;

	/**
	 * @param of Who says it.
	 * @param what What happened.
	 * @return How often that one has said something by now.
	 */
	public static function note(of:String, what:String):Int {
		all ??= [];
		if (!all.exists(of))
			all.set(of, []);
		return all.get(of).push(what);
	}

	/** @return What one has said. */
	public static function told(of:String):String {
		return all == null || !all.exists(of) ? 'nothing' : all.get(of).join(' ');
	}

	/** Forgets what one has said. */
	public static function forget(of:String):Void {
		all?.remove(of);
	}
}
