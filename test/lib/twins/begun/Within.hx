package twins.begun;

/** What `this` is in a function of an abstract: a value of the type that lies underneath. */
class Within {
	public static function handedOut():Void {
		var a = new Outer([12]);
		Say.that(a.get().get().i);
		Say.that(a.same().get().i);
		Say.that(a.twice().get().i);
		var c:Coin = 2.5;
		Say.that(c.raw());
		Say.that(c.half());
		Say.that(c.again().show());
	}

	public static function putAmongOthers():Void {
		var c:Coin = 2.5;
		Say.that({ var l = [1]; l.push(c.raw()); l; });
		Say.that({ var l = [1.5]; l[0] = c.raw(); l.push(c.half()); l; });
		Say.that({ var l = [0.5]; l.push(c); l; });
		Say.that({ var m = ["a" => 1]; m["b"] = c.raw(); m["b"]; });
		Say.that({ var n = 1; n = c.raw(); n; });
	}
}

private abstract Outer(Inner) to Inner {
	public inline function new(x:Inner)
		this = x;

	public function get()
		return this;

	public function same()
		return this;

	public function twice() {
		var t = this;
		return t;
	}
}

private abstract Inner(Held) from Held to Held {
	public inline function new(x:Held)
		this = x;

	@:from public static inline function ofList(x:Array<Int>)
		return new Inner(new Held(x[0]));

	public function get()
		return this;
}

private class Held {
	public var i:Int;

	public function new(i:Int)
		this.i = i;
}

private abstract Coin(Int) {
	public inline function new(v:Int)
		this = v;

	@:from static function ofFloat(v:Float):Coin
		return new Coin(Math.round(v * 100));

	@:to function toFloat():Float
		return 1.5;

	public function raw()
		return this;

	public function half()
		return this / 2;

	public function again()
		return new Coin(this);

	public function show()
		return "c" + this;
}
