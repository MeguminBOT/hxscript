package twins.followed;

enum Opt<T> {
	Non;
	Som(v:T);
}

enum Two<A, B> {
	One(a:A);
	Other(b:B);
	Both(a:A, b:B);
}

enum Tree<T> {
	Leaf;
	Node(l:Tree<T>, v:T, r:Tree<T>);
}

typedef Slot<T> = {
	v:T,
	?l:Array<T>
};

/** Has a function for everything that holds something of its type parameter. */
class Bag<T> {
	public var l:Array<T> = [];

	public function new() {}

	public function add(q:T):Void l.push(q);

	public function iterator():Iterator<T> return l.iterator();

	public function keyValueIterator():KeyValueIterator<Int, T> return l.keyValueIterator();

	public function map<R>(f:T->R):Bag<R> {
		var b = new Bag<R>();
		for (q in l)
			b.add(f(q));
		return b;
	}

	public function fold<R>(f:(q:T, r:R) -> R, r:R):R {
		for (q in l)
			r = f(q, r);
		return r;
	}

	public function slot():Slot<T> return {v: l[0]};

	public function some():Opt<T> return l.length > 0 ? Som(l[0]) : Non;

	public function pairs():Array<{a:T, b:T}> return [for (q in l) {a: q, b: q}];

	public function byName():Map<String, T> return [for (q in l) '' + q => q];

	public function first(?or:T):T return l.length > 0 ? l[0] : or;

	public function every(...r:T):Void for (q in r) l.push(q);
}

/** An iterator of its own. */
class Walk<T> {
	var l:Array<T>;
	var i:Int = 0;

	public function new(l:Array<T>) this.l = l;

	public function hasNext():Bool return i < l.length;

	public function next():T return l[i++];
}

class Steps<T> {
	public var l:Array<T> = [];

	public function new() {}

	public function add(q:T):Void l.push(q);

	public function iterator():Walk<T> return new Walk(l);
}

interface Walked<T> {
	function iterator():Iterator<T>;
}

class Row<T> implements Walked<T> {
	public var l:Array<T> = [];

	public function new() {}

	public function iterator():Iterator<T> return l.iterator();
}

class Halves {
	public function new() {}

	public function iterator():Iterator<Float> return [2.0, 1.0].iterator();

	public function keyValueIterator():KeyValueIterator<String, Float> return ['a' => 2.0].keyValueIterator();
}

abstract Seq<T>(Array<T>) from Array<T> {
	public function iterator():Iterator<T> return this.iterator();
}
