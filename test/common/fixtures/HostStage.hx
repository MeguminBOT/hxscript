/** Statics of a host that scripts reach by a bare name, see `Config.globalStatics`. */
@:keep
class HostStage {
	/** What a game would switch while it runs. */
	public static var current:String = 'menu';

	/** A number to reckon with. */
	public static var score:Int = 1;

	/** Something with accessors, which tell how often they ran. */
	public static var volume(get, set):Float;

	/** How often the accessors of `volume` ran. */
	public static var asked:Int = 0;

	static var level:Float = 0.5;

	static function get_volume():Float {
		asked++;
		return level;
	}

	static function set_volume(v:Float):Float {
		asked++;
		return level = v > 1 ? 1 : v;
	}

	/** Puts everything back. */
	public static function reset():Void {
		current = 'menu';
		score = 1;
		level = 0.5;
		asked = 0;
	}
}
