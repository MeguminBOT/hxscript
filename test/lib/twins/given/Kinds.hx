package twins.given;

/** Which map a `new Map()` makes: the one for the type of its keys, wherever that type is written. */
class Kinds {
	static var held:Map<Int, String>;

	static function kind(m:Dynamic):String {
		return (m is haxe.ds.IntMap ? "i" : "") + (m is haxe.ds.StringMap ? "s" : "") + (m is haxe.ds.ObjectMap ? "o" : "") + (m is haxe.ds.EnumValueMap ? "e" : "");
	}

	static function ints(m:Map<Int, String>):String return kind(m);
	static function texts(m:Map<String, String>):String return kind(m);
	static function things(m:Map<Thing, String>):String return kind(m);
	static function states(m:Map<State, String>):String return kind(m);
	static function make():Map<String, Int> { var m = new Map(); return m; }

	public static function declared():Void {
		Say.that({ var m:Map<Int, String> = new Map(); kind(m); });
		Say.that({ var m = new Map<String, Int>(); kind(m); });
		Say.that({ var m:Map<Thing, Int> = new Map(); kind(m); });
		Say.that({ var m:Map<State, Int> = new Map(); kind(m); });
		Say.that({ var m:Map<Int, String> = []; kind(m); });
		Say.that({ var o = {m: new Map<Int, Int>()}; kind(o.m); });
		Say.that(kind(new Map<Int, Int>()) + kind(new haxe.ds.Map<String, Int>()));
		Say.that({ var m:Null<Map<Int, String>> = null; m = new Map(); kind(m); });
		Say.that({ var m:Null<Map<Int, String>> = null; m ??= new Map(); kind(m); });
	}

	public static function used():Void {
		Say.that({ var m = new Map(); ints(m); kind(m); });
		Say.that({ var m = new Map(); texts(m); kind(m); });
		Say.that({ var m = new Map(); things(m); kind(m); });
		Say.that({ var m = new Map(); states(m); kind(m); });
		Say.that({ var m = new Map(); held = m; kind(m) + kind(held); });
		Say.that({ var m = new Map(); m.set("a", 1); kind(m); });
		Say.that({ var m = new Map(); m.set(1, 2); kind(m); });
		Say.that({ var m = new Map(); m["a"] = 1; kind(m); });
		Say.that(ints(new Map()) + texts(new Map()) + things(new Map()) + states(new Map()));
		Say.that(kind(make()));
	}

	public static function fields():Void {
		var h = new Holder();
		Say.that(kind(h.m) + kind(h.n));
		h.m = new Map();
		h.n = new Map();
		Say.that(kind(h.m) + kind(h.n));
	}
}

class Thing { public function new() {} }
enum State { On; Off; }

class Holder {
	public var m:Map<Int, Int> = new Map();
	public var n:Map<String, Thing>;

	public function new() n = new Map();
}
