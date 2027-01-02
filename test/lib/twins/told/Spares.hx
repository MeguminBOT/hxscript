package twins.told;

/** Functions and classes whose type parameter is told by an argument that may be left out, or that may be null. */
class Spares {
	public static var gone:Null<Int> = null;
	public static var there:Null<Int> = 4;
	public static var goneNumber:Null<Float> = null;
	public static var goneTruth:Null<Bool> = null;

	public static function maybe<T>(?v:T):T {
		return v;
	}

	public static function perhaps<T>(v:Null<T>):T {
		return v;
	}

	public static function again<T>(?v:T):Null<T> {
		return v;
	}

	public static function listed<T>(?v:T):Array<T> {
		return [v];
	}

	public static function held<T>(v:Null<T>):Array<T> {
		return [v];
	}

	public static function inside<T>(?v:T):{v:T} {
		return {v: v};
	}

	public static function made<T>(?v:T):Spare<T> {
		return new Spare(v);
	}
}

/** An object that may be made with nothing. */
class Spare<T> {
	public var v:T;

	public function new(?v:T) {
		this.v = v;
	}

	public function get():T {
		return v;
	}

	public function all():Array<T> {
		return [v];
	}

	public function pair():{a:T, b:T} {
		return {a: v, b: v};
	}
}

/** An object that is made with what may be null. */
class SpareNull<T> {
	public var v:T;

	public function new(v:Null<T>) {
		this.v = v;
	}

	public function get():T {
		return v;
	}
}

/** What makes such objects by its functions. */
class SpareMaker {
	public function new() {}

	public function make<T>(?v:T):Spare<T> {
		return new Spare<T>(v);
	}

	public function give<T>(v:Null<T>):T {
		return v;
	}
}

abstract SpareBox<T>(Array<T>) {
	public function new(?v:T) {
		this = [v];
	}

	public function get():T {
		return this[0];
	}
}
