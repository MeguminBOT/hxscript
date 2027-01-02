package twins.told;

/** Functions that take more arguments than they name, and give all those as a list. */
class Leavings {
	public function new() {}

	public static function each<T>(...r:T):Array<T> return r.toArray();

	public static function after<T>(first:T, ...r:T):Array<T> return r.toArray();

	public static function some<T:Float>(...r:T):Array<T> return r.toArray();

	public static function others<K, V>(key:K, ...r:V):Array<V> return r.toArray();

	public static function parts<T>(...r:{v:T}):Array<T> return [for (one in r) one.v];

	public static function lists<T>(...r:Array<T>):Array<T> return [for (one in r) one[0]];

	public static function both<T>(a:{v:T}, b:{v:T}):Array<T> return [a.v, b.v];

	public static function bothLists<T>(a:Array<T>, b:Array<T>):Array<T> return [a[0], b[0]];

	public static function bothWays<T>(a:{v:T}, b:T):Array<T> return [a.v, b];

	public static function otherWays<T>(a:T, b:{v:T}):Array<T> return [a, b.v];

	public static function two<T>(a:T, b:T):Array<T> return [a, b];

	public static function maybe<T>(a:T, ?b:T):Array<T> return [a, b];

	public function own<T>(...r:T):Array<T> return [for (one in r) one];
}

/** The same for what makes an object. */
class Remains<T> {
	var held:Array<T>;

	public function new(...r:T) held = r.toArray();

	public function all():Array<T> return held;
}

/** An object that is made of two structures. */
class Sides<T> {
	var a:{v:T};
	var b:{v:T};

	public function new(a:{v:T}, b:{v:T}) {
		this.a = a;
		this.b = b;
	}

	public function all():Array<T> return [a.v, b.v];
}
