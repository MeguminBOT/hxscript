package twins.released;

/** Has functions for values of a type parameter which are called. */
class Parcels {
	public static function last<T>(a:T, b:T):T return b;

	public static function shown<T>(a:T, b:T):String return Std.string(b);

	public static function only<T>(v:T):String return Std.string(v);

	public static function put<T>(m:Map<String, T>, v:T):Void m["b"] = v;

	public static function beside<T>(a:T, b:T):String return Std.string(b);
}

/** Has the same functions, which Haxe writes out where they are called. */
class Packets {
	public static inline function last<T>(a:T, b:T):T return b;

	public static inline function shown<T>(a:T, b:T):String return Std.string(b);

	public static inline function only<T>(v:T):String return Std.string(v);

	public static inline function put<T>(m:Map<String, T>, v:T):Void m["b"] = v;

	public static inline function near<T>(a:T, b:T):String return Std.string(b);
}

/** Holds something, which functions put there that are called. */
class Parcel<T> {
	public var held:T;
	public var kept(default, set):T;
	public var list:Array<T> = [];
	public var map:Map<String, T> = [];

	public function new(v:T) held = v;

	public function put(v:T):Void held = v;

	public function shown(v:T):String return Std.string(v);

	public function add(v:T):Void list.push(v);

	public function name(v:T):Void map["b"] = v;

	public function show():String return Std.string(held);

	function set_kept(v:T):T return kept = v;
}

/** Holds something, which functions put there that Haxe writes out where they are called. */
class Packet<T> {
	public var held:T;
	public var kept(default, set):T;
	public var list:Array<T> = [];
	public var map:Map<String, T> = [];

	public inline function new(v:T) held = v;

	public inline function put(v:T):Void held = v;

	public inline function shown(v:T):String return Std.string(v);

	public inline function add(v:T):Void list.push(v);

	public inline function name(v:T):Void map["b"] = v;

	public function show():String return Std.string(held);

	inline function set_kept(v:T):T return kept = v;
}

/** Has one thing of a type parameter. */
typedef Boxed<T> = {v:T};
