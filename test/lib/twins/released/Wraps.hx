package twins.released;

import haxe.Int64;

/** Abstracts over their own type parameter, over each other and over what may be null, in statics and in fields nobody sets. */
class Wraps {
	public static var whole:Wrap<Int>;
	public static var part:Wrap<Float>;
	public static var truth:Wrap<Bool>;
	public static var long:Wrap<Int64>;
	public static var over:WrapOver<Int>;
	public static var longOver:WrapOver<Int64>;
	public static var twice:Wrap<Wrap<Int>>;
	public static var named:WrapWhole;
	public static var called:WrapOf<Int>;
	public static var unsure:WrapUnsure;
	public static var maybe:WrapMaybe<Int>;
	public static var text:Wrap<String>;

	public var ownWhole:Wrap<Int>;
	public var ownPart:Wrap<Float>;
	public var ownTruth:Wrap<Bool>;
	public var ownLong:Wrap<Int64>;
	public var ownOver:WrapOver<Int>;
	public var ownLongOver:WrapOver<Int64>;
	public var ownTwice:Wrap<Wrap<Int>>;
	public var ownNamed:WrapWhole;
	public var ownCalled:WrapOf<Int>;
	public var ownUnsure:WrapUnsure;
	public var ownMaybe:WrapMaybe<Int>;
	public var ownText:Wrap<String>;

	public function new() {}
}

/** An object that holds one of whatever its type parameter stands for. */
class WrapHolder<T> {
	public var v:T;

	public function new() {}

	public function put(v:T):WrapHolder<T> {
		this.v = v;
		return this;
	}

	public function get():T {
		return v;
	}
}

abstract Wrap<T>(T) from T to T {
	public inline function same():T {
		return this;
	}

	public function given():T {
		return this;
	}

	public function lacks():Bool {
		return (this : Dynamic) == null;
	}
}

abstract WrapOver<T>(Wrap<T>) from Wrap<T> to Wrap<T> {
	public inline function same():Wrap<T> {
		return this;
	}

	public function given():T {
		return this.given();
	}

	public function lacks():Bool {
		return this.lacks();
	}
}

abstract WrapMaybe<T>(Null<T>) from Null<T> to Null<T> {
	public inline function same():Null<T> {
		return this;
	}

	public function given():Null<T> {
		return this;
	}

	public function lacks():Bool {
		return this == null;
	}
}

abstract WrapLong(Int64) from Int64 to Int64 {
	public inline function same():Int64 {
		return this;
	}

	public function given():Int64 {
		return this;
	}

	public function lacks():Bool {
		return (this : Dynamic) == null;
	}
}

abstract WrapSmall(Int) from Int to Int {}

typedef WrapWhole = Wrap<Int>;
typedef WrapOf<T> = Wrap<T>;
typedef WrapUnsure = Null<Wrap<Int>>;
