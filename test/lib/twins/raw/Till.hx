package twins.raw;

/** An abstract over a number that turns into one and back. */
class Till {}
abstract Pt(Int) from Int to Int {
	public inline function new(v:Int) this = v;
	public function twice():Int return this * 2;
	@:op(A + B) public function add(b:Pt):Pt return new Pt(this + (b : Int) + 1);
	@:op(A * B) static function by(a:Pt, b:Int):Pt return new Pt((a : Int) * b);
}
