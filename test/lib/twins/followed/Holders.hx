package twins.followed;

interface Source<T> {
	function take():T;
}

/** Keeps what it is given, in a field and in a list. */
class Holder<T> implements Source<T> {
	public var v:T;
	public var l:Array<T> = [];

	public function new(?v:T) this.v = v;

	public function put(q:T):Void {
		v = q;
		l.push(q);
	}

	public function add(q:T):Holder<T> {
		l.push(q);
		return this;
	}

	public function take():T return v;

	public function all():Array<T> return l;

	public function each(f:T->Void):Void for (q in l) f(q);

	public function turn<R>(f:T->R):Holder<R> {
		var h = new Holder<R>();
		for (q in l)
			h.put(f(q));
		return h;
	}

	public function same():Holder<T> return this;

	public function from(o:Holder<T>):Holder<T> {
		for (q in o.l)
			l.push(q);
		return this;
	}

	public function fill(o:Array<T>):Void for (q in o) l.push(q);

	public static function of<T>(q:T):Holder<T> {
		var h = new Holder<T>();
		h.put(q);
		return h;
	}

	public static function none<T>():Holder<T> return new Holder<T>();
}

class Named<T> extends Holder<T> {
	public var name:String = 'n';
}

class Floats extends Holder<Float> {}

class Piles<T> extends Holder<Array<T>> {}

class Keyed<K, T> extends Holder<T> {
	public var k:K;

	public function key(k:K):Void this.k = k;

	public function keys():Array<K> return [k];
}

class Pair<A, B> {
	public var a:A;
	public var b:B;

	public function new(a:A, b:B) {
		this.a = a;
		this.b = b;
	}

	public function swap():Pair<B, A> return new Pair(b, a);

	public function first():Array<A> return [a];

	public function second():Array<B> return [b];
}

/** Takes a number with a part to be made. */
class Parted {
	public function new(v:Null<Float>) {}
}

/** Does not say what it takes to be made. */
class Lax {
	public var v = 0.5;

	public function new(q) v = q;

	public function put(q):Void v = q;
}

/** Takes two of one type to be made. */
class Both<T> {
	public var l:Array<T>;

	public function new(a:T, b:T) l = [a, b];
}

typedef Wholes = Holder<Int>;
typedef Held<T> = Holder<T>;

abstract Wrap<T>(Array<T>) {
	public function new() this = [];

	public function add(q:T):Void this.push(q);

	public function all():Array<T> return this;
}

@:forward
abstract Over<T>(Holder<T>) from Holder<T> to Holder<T> {
	public inline function new(h:Holder<T>) this = h;
}

/** Functions with type parameters that take or give such an object. */
class Uses {
	public static function same<T>(q:T):T return q;

	public static function both<T>(a:Holder<T>, v:T):Holder<T> {
		a.put(v);
		return a;
	}

	public static function pour<T>(a:Holder<T>, l:Array<T>):Void for (q in l) a.put(q);

	public static function listed<T>(a:Holder<T>):Array<T> return a.all();

	public static function made<T>():Array<T> return [];

	public static function open<T>(?q:T):Holder<T> return new Holder(q);

	public static function each<T>(a:Holder<T>, f:T->Void):Void for (q in a.l) f(q);

	public static function floats(a:Holder<Float>):Void {}
}
