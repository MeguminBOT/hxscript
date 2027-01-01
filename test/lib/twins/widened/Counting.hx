package twins.widened;

/** Has a number with a part in every kind of member that can be changed. */
class Counting {
	public static var s:Float = 0.5;
	public static var t = 0.5;

	public var n:Float = 0.5;
	public var m = 0.5;
	public var u:Null<Float> = 0.5;
	public var p(default, set):Float = 0.5;
	public var q(get, set):Float;

	var held:Float = 0.5;

	public function new() {}

	function set_p(v:Float):Float return p = v;

	function get_q():Float return held;

	function set_q(v:Float):Float return held = v;
}

/** Holds something by its type parameter. */
class Holding<T> {
	public var v:T;

	public function new(v:T) this.v = v;
}
