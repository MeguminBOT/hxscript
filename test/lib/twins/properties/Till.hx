package twins.properties;

/** Every kind of property, and a class that overrides their accessors. */
class Till implements Named {
	public var name(get, set):String;
	var under:String = "u";
	public static var log:String = "";
	function get_name():String { log += "g"; return under; }
	function set_name(v:String):String { log += "s"; return under = v + "."; }
	public var id(default, null):Int = 3;
	public var only(get, never):Int;
	function get_only():Int return id * 2;
	public var kept(default, set):Int = 1;
	function set_kept(v:Int):Int { log += "k"; return kept = v < 0 ? 0 : v; }
	@:isVar public var both(get, set):Int = 5;
	function get_both():Int return both + 1;
	function set_both(v:Int):Int return both = v * 2;
	public var lazy(get, null):Array<Int>;
	function get_lazy():Array<Int> { if (lazy == null) { log += "l"; lazy = [1, 2]; } return lazy; }
	public var float(get, set):Float;
	var held:Float = 0.5;
	function get_float():Float return held;
	function set_float(v:Float):Float return held = v;
	public var self(get, never):Till;
	function get_self():Till { log += "m"; return this; }
	public static var total(get, set):Int;
	static var sum:Int = 1;
	static function get_total():Int return sum;
	static function set_total(v:Int):Int { log += "t"; return sum = v; }
	public static var sid(default, null):Int = 8;
	public static var skept(default, set):Int = 2;
	static function set_skept(v:Int):Int return skept = v + 1;
	public var maybe(default, set):Null<Int> = null;
	function set_maybe(v:Null<Int>):Null<Int> { log += v; return maybe = v; }
	public var fn(get, never):Int->Int;
	function get_fn():Int->Int return v -> v + id;
	public function new() { log = ""; sum = 1; }
	public function inside():String { name = "in"; kept = 7; both = 3; id = 4; return name + kept + both + id + only; }
	public function direct():String { @:bypassAccessor kept = -5; return kept + ""; }
}
interface Named { public var name(get, set):String; public var id(default, null):Int; public var only(get, never):Int; }
class Low extends Till {
	override function get_name():String return "<" + super.get_name() + ">";
	override function set_kept(v:Int):Int return super.set_kept(v + 100);
	override function get_only():Int return super.get_only() + 1;
	public function up():String { name = "x"; return super.name + "," + name + "," + super.only; }
	public function sets():Int { super.kept = 5; return kept; }
}
abstract Wrap(Till) from Till { public var n(get, set):Int; inline function get_n():Int return this.kept; inline function set_n(v:Int):Int return this.kept = v; public var up(get, never):String; function get_up():String return this.name.toUpperCase(); }
