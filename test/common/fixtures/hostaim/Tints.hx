package hostaim;

/** An abstract of a host that is made from other things by functions of its own. */
@:build(hxscript.macro.Abstract.build())
abstract Tint(Int) from Int to Int {
	public static inline var RED:Tint = 0xFF0000;

	public var red(get, never):Int;

	public inline function new(v:Int) {
		this = v;
	}

	inline function get_red():Int {
		return (this >> 16) & 0xFF;
	}

	@:from static function ofText(s:String):Tint {
		return new Tint(s == "red" ? 0xFF0000 : s.length);
	}

	@:from static function ofParts(parts:Array<Int>):Tint {
		return new Tint((parts[0] << 16) | (parts[1] << 8) | parts[2]);
	}

	@:to function asText():String {
		return "#" + StringTools.hex(this, 6);
	}
}

typedef TintOptions = {
	var tint:Tint;
	@:optional var other:Null<Tint>;
}

/** Members of a host that take and hold such values. */
class Tints {
	public static var last:Null<Tint> = 0;

	public var tint:Tint;
	public var watched(default, set):Tint = 0;
	public var by:Tint->Tint = null;

	public function new(tint:Tint, ?other:Tint) {
		this.tint = tint;
		last = other;
	}

	function set_watched(v:Tint):Tint {
		last = v;
		return watched = v;
	}

	public function paint(tint:Tint, times:Int = 1):Tints {
		this.tint = tint;
		return this;
	}

	public function several(tints:Array<Tint>):String {
		return [for (one in tints) StringTools.hex(one)].join(",");
	}

	public function start(options:TintOptions):String {
		return StringTools.hex(options.tint) + " " + (options.other == null ? "none" : StringTools.hex(options.other));
	}

	public function each(f:Tint->Tint):String {
		return StringTools.hex(f(tint));
	}

	public function told():String {
		return StringTools.hex(tint, 6) + " " + StringTools.hex(watched) + " " + (last == null ? "none" : StringTools.hex(last));
	}

	public function named(name:String):String {
		return "named " + name;
	}

	public static function mixed(a:Tint, ?b:Tint):Tint {
		return b == null ? a : new Tint((a : Int) | (b : Int));
	}
}

enum Stroke {
	Plain;
	Colored(tint:Tint, width:Int);
	Pair(tints:Array<Tint>, ?axes:Axes);
}

/** A host class with a type parameter that its constructor takes a value of. */
class Boxed<T> {
	public var held:T;

	public function new(held:T) {
		this.held = held;
	}

	public function get():T {
		return held;
	}

	public function with<R>(f:T->R):R {
		return f(held);
	}
}
