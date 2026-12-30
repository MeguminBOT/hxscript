package twins.anything;

/** Takes and gives what is declared `Any`. */
class Till {
	public static var yes:Bool = true;
	public static var held:Any = null;
	public static var texts:Array<Any> = ["a", "b"];

	public static function pass(v:Any):Any return v;
	public static function loose(v:Dynamic):Any return v;
	public static function open(v:Any):Dynamic return v;
	public static function tell(v:Any):String return Std.string(v);
	public static function maybe(?v:Any, n:Int = 1):String return Std.string(v) + n;
	public static function perhaps(v:Null<Any>):String return Std.string(v);
	public static function all(...v:Any):String return [for (one in v) Std.string(one)].join(" ");
	public static function out(n:Int):Any return new Out(n);
	public static function outEither(n:Int):Any return if (n > 1) new Out(n) else new OutAny(n);
	public static function into(v:In):String return v.show();
	public static function intoAny(v:InAny):String return v.show();
	public static function intoText(v:InText):String return v.show();
	public static function same<T>(v:T):T return v;
	public static function listOf<T>(v:T):Array<T> return [v];
}

class Holder {
	public var any:Any;
	public var loose:Dynamic;
	public var first:Any = new Out(9);
	public var given(default, set):Any;

	public function new(?v:Any) any = v;

	function set_given(v:Any):Any return given = Std.string(v) + "!";
}

typedef Row = {
	var any:Any;
	var ?more:Any;
}

/** Becomes `Dynamic` and `String` through functions. */
abstract Out(Int) {
	public inline function new(v:Int) this = v;

	@:to function toLoose():Dynamic return "loose" + this;

	@:to function toText():String return "text" + this;
}

/** Becomes `Any` through a function too. */
abstract OutAny(Int) {
	public inline function new(v:Int) this = v;

	@:to function toLoose():Dynamic return "loose" + this;

	@:to function toAny():Any return "any" + this;
}

/** Becomes `String` alone. */
abstract OutText(Int) {
	public inline function new(v:Int) this = v;

	@:to function toText():String return "text" + this;
}

/** Is made of `Dynamic` and `Int` by functions. */
abstract In(String) {
	public inline function new(v:String) this = v;

	@:from static function ofLoose(v:Dynamic):In return new In("loose" + v);

	@:from static function ofWhole(v:Int):In return new In("whole" + v);

	public function show():String return "<" + this + ">";
}

/** Is made of `Any` by a function too. */
abstract InAny(String) {
	public inline function new(v:String) this = v;

	@:from static function ofLoose(v:Dynamic):InAny return new InAny("loose" + v);

	@:from static function ofAny(v:Any):InAny return new InAny("any" + v);

	public function show():String return "<" + this + ">";
}

/** Is made of `String` alone. */
abstract InText(String) {
	public inline function new(v:String) this = v;

	@:from static function ofText(v:String):InText return new InText("text" + v);

	public function show():String return "<" + this + ">";
}
