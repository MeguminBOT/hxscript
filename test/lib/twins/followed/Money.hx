package twins.followed;

/** Shows whether it is still one of its own type: `t6` as a text, `c6` when it is asked. */
abstract Cents(Int) {
	public inline function new(v:Int) this = v;

	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));

	public function show():String return 'c$this';

	public function toString():String return 't$this';
}

/** Takes one to be made. */
class Coined {
	public function new(v:Null<Cents>) {}
}

/** Does not say what it takes to be made, or for its field. */
class Minted {
	public var v = new Cents(5);

	public function new(q) v = q;

	public function put(q):Void v = q;
}

/** Keeps what it is given in every kind of place that does not say what that is. */
class Kept {
	public var l = [null];
	public var m = new Map();
	public var h = {a: null};
	public var v = null;

	public function new() {}

	public function put(v) l[0] = v;

	public function key(v) m['a'] = v;

	public function field(v) h.a = v;

	public function own(v) this.v = v;
}
