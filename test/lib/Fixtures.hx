/** The host classes the cases name. */
class Fixtures {
	/** Puts their statics back, so that no case reads what one before it wrote. */
	public static function reset():Void {
		#if hxs_host
		hxscript.Config.callShims.set('HostShimmed.bump', (o, args) -> {
			(o : HostShimmed).bump(args[0]);
			return null;
		});
		hxscript.Config.callShims.set('HostShimmed.twice', (o, args) -> HostShimmed.twice(args[0]));
		#end

		HostLists.reset();
		HostAccessors.reset();
		HostCallbacks.reset();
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
