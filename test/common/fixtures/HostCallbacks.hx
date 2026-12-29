/** Functions a host keeps in statics, which it sets and changes while scripts run. */
class HostCallbacks {
	/** Nothing until somebody sets it. */
	public static var later:Int->Int = null;

	public static var now:Int->Int = null;
	public static var maybe:Null<String->String> = null;
	public static var any:Dynamic = null;

	/** Counts how often it is read. */
	public static var watched(get, default):Int->Int = null;

	public static var reads(default, null):Int = 0;

	/** Puts every function back to what a case expects to find. */
	public static function reset():Void {
		later = null;
		now = n -> n + 1;
		maybe = null;
		any = null;
		watched = n -> n * 10;
		reads = 0;
	}

	/** Puts other functions there. */
	public static function change(by:Int):Void {
		later = n -> n + by;
		now = n -> n * by;
		maybe = s -> s + by;
		any = (n:Int) -> 'any' + (n + by);
		watched = n -> n - by;
	}

	static function get_watched():Int->Int {
		reads++;
		return watched;
	}
}
