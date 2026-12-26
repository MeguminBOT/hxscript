/** The host classes the cases name. */
class Fixtures {
	/** Puts their statics back, so that no case reads what one before it wrote. */
	public static function reset():Void {
		HostLists.reset();
		HostAccessors.reset();
		HostConstants.plain = 7;
		HostConstants.empty = null;
		HostCounts.held = [1, 2];
		HostDial.step = 3;
		HostDial.turns = 0;
		HostKeys.unset = null;
		HostStaticProp.plain = 5;
		HostStaticProp.scaled = 0;
		HostStaticProp.on = false;
	}
}
