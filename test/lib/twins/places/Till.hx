package twins.places;

/** Values of abstracts that become something else where they go, and null for each. */
class Till {
	public static function same<T>(v:T, w:T):T return w;
	public static var yes:Bool = true;
	public static var i:Int = 4;
	public static var ni:Null<Int> = null;
	public static var f:Float = 4.5;
	public static var s:String = "s";
	public static var nos:String = null;
	public static var dyn:Dynamic = 8;
	public static var nodyn:Dynamic = null;
	public static var cents:Cents = new Cents(7);
	public static var nocents:Null<Cents> = null;
	public static var word:Word = new Word("w");
	public static var noword:Word = null;
	public static var tens:Tens = new Tens(2.5);
	public static var notens:Null<Tens> = null;
	public static var flag:Flag = new Flag(0);
	public static var noflag:Null<Flag> = null;
	public static var open:Open = new Open(1);
	public static var noopen:Null<Open> = null;
	public static var spot:Spot = new Spot("o");
	public static var nospot:Spot = null;
	public static var turn:Turn = new Turn(1);
	public static var noturn:Null<Turn> = null;
	public static var many:Many = new Many(1);
	public static var nomany:Null<Many> = null;
	public static var shape:Shape = new Shape(1);
	public static var noshape:Null<Shape> = null;
	public static var act:Act = new Act(1);
	public static var noact:Null<Act> = null;
}
enum Side { Left; Right; }
class Point { public var x:Int; public function new(x:Int) this.x = x; public function tell():String return "p" + x; }
class Purse<T> { public var held:T; public function new(v:T) held = v; public function put(v:T):Void held = v; }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:to function toFloat():Float return 1.5;
	@:to function toText():String return "cents";
	@:to function toOther():Other return new Other("fromcents");
}
abstract Word(String) {
	public inline function new(v:String) this = v;
	@:to function toText():String return "word";
}
abstract Tens(Float) { public inline function new(v:Float) this = v; @:to function toInt():Int return 10; }
abstract Flag(Int) { public inline function new(v:Int) this = v; @:to function toBool():Bool return true; }
abstract Open(Int) { public inline function new(v:Int) this = v; @:to function toAny():Dynamic return "any"; }
abstract Spot(String) { public inline function new(v:String) this = v; @:to function toPoint():Point return new Point(7); }
abstract Turn(Int) { public inline function new(v:Int) this = v; @:to function toSide():Side return Right; }
abstract Many(Int) { public inline function new(v:Int) this = v; @:to function toList():Array<Int> return [1, 2]; }
abstract Shape(Int) { public inline function new(v:Int) this = v; @:to function toShape():{x:Int} return {x: 8}; }
abstract Act(Int) { public inline function new(v:Int) this = v; @:to function toAct():Int->Int return q -> q + 5; }
abstract Other(String) {
	public function new(v:String) this = v;
	@:from static function ofWord(v:Word):Other return new Other("fromword");
	@:from static function ofInt(v:Int):Other return new Other("fromint");
	@:from static function ofFloat(v:Float):Other return new Other("fromfloat");
	@:from static function ofText(v:String):Other return new Other("fromtext");
	@:from static function ofAny(v:Dynamic):Other return new Other("fromany");
	public function tell():String return this;
}
