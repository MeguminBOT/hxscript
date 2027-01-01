package twins.released;

/** Is a whole number underneath, and says so. */
abstract Coin(Int) {
	public function new(v:Int) this = v;

	public function show():String return 'c$this';
}

/** Has whole numbers in a member of each kind. */
class Whole {
	public static var s:Int = 1;

	public var n:Int;

	public function new(n:Int) this.n = n;
}

enum Purse {
	Empty;
	Amount(n:Int);
}
