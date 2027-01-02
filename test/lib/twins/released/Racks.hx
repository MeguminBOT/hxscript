package twins.released;

/** Keeps what it is given in lists that are declared with its type parameter. */
class Rack<T> {
	public var v:T;
	public var list:Array<T>;
	public var rows:Array<Array<T>>;
	public var byName:Map<String, Array<T>>;
	public var packed:{list:Array<T>};
	public var inner:Rack<T>;
	public var seen(get, never):Array<T>;

	public function new(v:T, isInner:Bool = false) {
		this.v = v;
		list = [v];
		rows = [[v]];
		byName = ['a' => [v]];
		packed = {list: [v]};
		if (!isInner)
			inner = new Rack<T>(v, true);
	}

	function get_seen():Array<T> return list;

	public function all():Array<T> return [list[0]];

	public function table():Array<Array<T>> return rows;

	public function pack():{list:Array<T>} return packed;

	public function slot():RackSlot<T> return Filled(list);

	public function each(f:Array<T>->Void):Void f(list);

	public function one(f:T->Void):Void {
		for (x in list)
			f(x);
	}

	public function pairs():Array<{v:T}> return [{v: list[0]}];

	public function racks():Array<Rack<T>> return [this];

	public function linked():List<T> {
		var made = new List<T>();
		made.add(list[0]);
		return made;
	}

	public function vector():haxe.ds.Vector<T> {
		var made = new haxe.ds.Vector<T>(1);
		made[0] = list[0];
		return made;
	}

	public function single():Map<String, T> return ['a' => list[0]];

	public function walk():Iterator<T> return list.iterator();

	public function iterator():Iterator<T> return list.iterator();

	public static function again<U>(from:Rack<U>):Array<U> return from.list;

	public static function listed<T>(like:T, v:T):Array<T> return [v];

	public static function plain<T>(v:T):Array<T> return [v];
}

/** One whose type parameter is told. */
class RackOfNumbers extends Rack<Int> {
	public function own():Array<Int> return list;

	public function ownFirst():Int return list[0];

	public function ownText():String return Std.string(list);

	public function sum():Int return list[0] + 1;

	public function loop():String {
		var s = '';
		for (x in list)
			s += x;
		return s;
	}

	public function text():String return Std.string(list);

	public function above():String return Std.string(super.all());
}

/** Keeps what it is given in a vector. */
class RackOfFew<T> {
	public var kept:haxe.ds.Vector<T>;

	public function new(v:T) kept = of(v);

	public function copied():haxe.ds.Vector<T> return haxe.ds.Vector.fromArrayCopy([kept[0]]);

	public function empty():haxe.ds.Vector<T> return new haxe.ds.Vector<T>(1);

	public static function of<U>(v:U):haxe.ds.Vector<U> {
		var made = new haxe.ds.Vector<U>(1);
		made[0] = v;
		return made;
	}
}

/** Keeps a list of whole numbers. */
class RackKeeper {
	public static var all:Array<Int>;

	public var list:Array<Int>;

	public function new() {}
}

/** What a rack gives away. */
enum RackSlot<T> {
	Filled(list:Array<T>);
	Free;
}

/** Another name for a whole number. */
typedef RackCount = Int;

/** A whole number with a meaning. */
abstract RackSize(Int) from Int to Int {}

/** A number with a meaning. */
abstract RackWeight(Float) from Float to Float {}

/** What is over one of these. */
abstract RackDepth(RackSize) from RackSize to RackSize {}

/** Hands on what was given. */
class RackHands {
	public static var kept:Array<Int>;

	public static function given<T>(l:T):T return l;

	public static function first(l:Array<Int>):Int return l[0];

	public static function rest(...l:Int):Int return l[0];

	public static function shown(n:Int):String return 'got ' + n;
}
