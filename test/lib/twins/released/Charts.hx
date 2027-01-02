package twins.released;

/** Has a map in a member of each kind. */
class Charts {
	public static var told:Map<String, Int> = [];
	public static var begun = ["a" => 1];
	public static var none:Null<Int> = null;

	public var own:Map<String, Int> = [];
	public var first = ["a" => 1];

	public function new() {}

	public static function fresh():Map<String, Int> {
		told = ["a" => 1];
		return told;
	}

	public static function nothing():Null<Int> return null;
}

/** Keeps whole numbers by their names. */
abstract Scores(Map<String, Int>) {
	public function new() this = [];

	@:arrayAccess public inline function put(k:String, v:Int):Int {
		this.set(k, v);
		return v;
	}

	@:arrayAccess public inline function read(k:String):Null<Int> return this.get(k);

	public function has(k:String):Bool return this.exists(k);
}

/** Keeps whole numbers by their names, with functions that are called. */
abstract Ledger(Map<String, Int>) {
	public function new() this = [];

	@:arrayAccess public function put(k:String, v:Int):Int {
		this.set(k, v);
		return v;
	}

	@:arrayAccess public function read(k:String):Null<Int> return this.get(k);

	public function has(k:String):Bool return this.exists(k);
}

/** Keeps anything by its name. */
abstract Stock<T>(Map<String, T>) {
	public function new() this = [];

	@:arrayAccess public inline function put(k:String, v:T):T {
		this.set(k, v);
		return v;
	}

	@:arrayAccess public inline function read(k:String):Null<T> return this.get(k);

	public function has(k:String):Bool return this.exists(k);
}

/** Keeps anything by its name, with functions that are called. */
abstract Store<T>(Map<String, T>) {
	public function new() this = [];

	@:arrayAccess public function put(k:String, v:T):T {
		this.set(k, v);
		return v;
	}

	@:arrayAccess public function read(k:String):Null<T> return this.get(k);

	public function has(k:String):Bool return this.exists(k);
}

/** Keeps anything by its name, with functions that serve an operator. */
abstract Shelf<T>(Map<String, T>) {
	public function new() this = [];

	@:op([]) public function put(k:String, v:T):T {
		this.set(k, v);
		return v;
	}

	@:op([]) public function read(k:String):Null<T> return this.get(k);
}

/** Is found in a hash map by its number. */
class Coded {
	var n:Int;

	public function new(n:Int) this.n = n;

	public function hashCode():Int return n;
}

/** Is a number with a part underneath, and says so. */
abstract Length(Float) {
	public function new(v:Float) this = v;
}

/** Is a truth value underneath. */
abstract Flag(Bool) {
	public function new(v:Bool) this = v;
}

enum abstract Step(Int) {
	var Near = 1;
	var Far = 2;
}

typedef Count = Int;
