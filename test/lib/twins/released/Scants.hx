package twins.released;

/** An object that holds one of whatever its type parameter stands for, and functions that take two of the same. */
class Scants<T> {
	public var v:T;

	public function new(?v:T) {
		this.v = v;
	}

	public function put(v:T):Void {
		this.v = v;
	}

	public function get():T {
		return v;
	}

	public static function second<T>(a:T, b:T):T {
		return b;
	}

	public static function first<T>(a:T, b:T):T {
		return a;
	}

	public static function inside<T>(all:Array<T>):Array<T> {
		return all;
	}

	public static function named<T>(a:{v:T}, b:{v:T}):T {
		return b.v;
	}

	public static function optional<T>(a:T, ?b:T):T {
		return b;
	}

	public static function last<T>(...all:T):T {
		return all[all.length - 1];
	}
}

abstract Scant(Int) from Int to Int {}
