package twins.widened;

/** Takes numbers with a part in every way an enum can. */
enum Few {
	None;
	Some(n:Float);
	More(a:Array<Float>);
	Two(i:Int, n:Float);
	Maybe(?n:Float);
}

interface Timing {
	function times(x:Float):Array<Float>;
}

/** Another name for a number with a part. */
typedef Part = Float;

/** Has a number with a part in every kind of member, and whole ones to put there. */
class Wide implements Timing {
	public static var g:Float->Array<Float>;
	public static var s:Float = 0.5;

	public var i = 3;
	public var n:Float = 0.5;
	public var f:Float->Array<Float>;
	public var p(never, set):Float;

	public function new() {}

	function set_p(v:Float):Float {
		n = v;
		return v;
	}

	/** @return What is reckoned with one, past what an Int holds, with its sign and with nought. */
	public function times(x:Float):Array<Float> return [x * 2000000000 * 2, x + 2147483647, -2147483647 - x, 1 / -x, x % 0];
}

/** Holds one by its type parameter. */
class Holder<T> {
	public var v:T;

	public function new(v:T) this.v = v;

	public function put(v:T):Void this.v = v;
}

class Above {
	public var n:Float;

	public function new(n:Float) this.n = n;
}

class Below extends Above {
	public function new(x:Float) super(x);
}

@:structInit
class Made {
	public var n:Float;
}
