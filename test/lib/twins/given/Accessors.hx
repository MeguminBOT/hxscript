package twins.given;

/** Properties of classes with every form of storage. */
class Accessors {
	public static function read():Void {
		Say.that(Got.n);
		Say.that(Got.n + Got.n);
		Say.that(Counted.n);
		Say.that(Counted.n);
		Say.that({ Made.m["b"] = 2; [Made.m["a"], Made.m["b"]]; });
		Counted.start(4);
		Made.m = null;
	}

	public static function written():Void {
		Say.that({ Set.n = 5; Set.n; });
		Say.that({ Set.n += 1; Set.n; });
		Say.that(Set.n = 3);
		Say.that(Set.n++);
		Say.that(++Set.n);
	}

	public static function both():Void {
		Say.that(Both.n);
		Say.that({ Both.n = 5; Both.n; });
		Say.that(Both.n = 7);
		Say.that(Both.n);
		Say.that({ Both.n -= 3; Both.n; });
		Both.n = 2;
	}
}

class Got {
	public static var n(get, default):Int = 4;

	static function get_n():Int return n + 1;
}

class Counted {
	public static var n(get, null):Int = 4;

	static function get_n():Int {
		n++;
		return n;
	}

	public static function start(v:Int):Void n = v;
}

class Made {
	public static var m(get, default):Map<String, Int>;

	static function get_m():Map<String, Int> {
		if (m == null)
			m = ["a" => 1];
		return m;
	}
}

class Set {
	public static var n(default, set):Int = 4;

	static function set_n(v:Int):Int return n = v * 2;
}

class Both {
	@:isVar public static var n(get, set):Int = 4;

	static function get_n():Int return n + 1;

	static function set_n(v:Int):Int return n = v * 2;
}
