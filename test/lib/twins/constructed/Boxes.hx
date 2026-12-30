package twins.constructed;

/** Classes whose type parameters are told by what an object of them is used for first. */
class Boxes {
	public static function putIn<T>(b:Bin<T>, v:T):Bin<T> return b.put(v);
	public static function second<K, V>(p:Both<K, V>, v:V):Both<K, V> { p.v = v; return p; }
	public static function made<T>():Bin<T> return new Bin();
}

class Bin<T> {
	public var v:T;
	public var l:Array<T> = [];
	public function new() {}
	public function put(v:T):Bin<T> { this.v = v; l.push(v); return this; }
	public function get():T return v;
	public function all():Array<T> return l;
}

class Both<K, V> {
	public var k:K;
	public var v:V;
	public var many:Map<String, V> = new Map();
	public function new(k:K) this.k = k;
	public function put(v:V):Both<K, V> { this.v = v; many["v"] = v; return this; }
	public function key():K return k;
	public function value():V return v;
}

class Kept<V> extends Both<Int, V> {
	public function new() super(1);
}

abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function raw():Int return this;
	public function show():String return "c" + this;
	public function toString():String return "t" + this;
}
