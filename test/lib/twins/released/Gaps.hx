package twins.released;

/** Holds nothing yet, in a member of each kind. */
class Gaps<T> {
	public static var intGone:Null<Int>;
	public static var floatGone:Null<Float>;
	public static var boolGone:Null<Bool>;
	public static var stringGone:String;

	public var own:Null<T>;
	public var kept(get, set):Null<T>;

	var held:Null<T>;

	public function new() {}

	@:aside public static function reset():Void {
		intGone = null;
		floatGone = null;
		boolGone = null;
		stringGone = null;
	}

	function get_kept():Null<T> return held;

	function set_kept(v:Null<T>):Null<T> return held = v;
}
