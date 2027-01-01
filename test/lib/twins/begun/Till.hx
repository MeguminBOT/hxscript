package twins.begun;

/** Values that are null and values of abstracts that become something else where they go. */
@:aside
class Till {
	public static var yes:Bool = true;
	public static var no:Bool = false;
	public static var whole:Null<Int> = null;
	public static var part:Null<Float> = null;
	public static var flag:Null<Bool> = null;
	public static var cents:Cents = new Cents(7);
	public static var nocents:Null<Cents> = null;
	public static var tens:Tens = new Tens(2.5);
	public static var notens:Null<Tens> = null;
	public static var sign:Sign = new Sign(0);
	public static var nosign:Null<Sign> = null;
	public static var word:Word = new Word("w");
	public static var noword:Word = null;
	public static var spot:Spot = new Spot("o");
	public static var nospot:Spot = null;
	public static var turn:Turn = new Turn(1);
	public static var many:Many = new Many(1);
	public static var nomany:Null<Many> = null;
	public static var act:Act = new Act(1);
	public static var one:One = new One(0);
	public static var both:Both = new Both(7);

	public static function none():Null<Int>
		return null;

	public static function same<T>(v:T):T
		return v;

	public static function put<T>(l:Array<T>, v:T):Array<T> {
		l.push(v);
		return l;
	}
}

enum Side {
	Left;
	Right;
}

enum Box<T> {
	Full(v:T);
	Pair(a:T, b:Int);
	Empty;
}

class Point {
	public var x:Int;

	public function new(x:Int)
		this.x = x;
}

abstract Cents(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toFloat():Float
		return 1.5;
}

abstract Tens(Float) {
	public inline function new(v:Float)
		this = v;

	@:to function toInt():Int
		return 10;
}

abstract Sign(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toBool():Bool
		return true;
}

abstract Word(String) {
	public inline function new(v:String)
		this = v;

	@:to function toText():String
		return "word";
}

abstract Spot(String) {
	public inline function new(v:String)
		this = v;

	@:to function toPoint():Point
		return new Point(7);
}

abstract Turn(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toSide():Side
		return Right;
}

abstract Many(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toList():Array<Int>
		return [1, 2];
}

abstract Act(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toAct():Int->Int
		return q -> q + 5;
}

abstract One(Int) {
	public inline function new(v:Int)
		this = v;

	@:to function toInt():Int
		return 1;
}

/** Is made of a number and makes another one of itself. */
abstract Both(Int) {
	public inline function new(v:Int)
		this = v;

	@:from static function ofFloat(v:Float):Both
		return new Both(Math.round(v * 100));

	@:to function toFloat():Float
		return 1.5;

	public function show():String
		return "c" + this;
}

abstract Other(String) {
	public function new(v:String)
		this = v;

	@:from static function ofInt(v:Int):Other
		return new Other("fromint");

	@:from static function ofText(v:String):Other
		return new Other("fromtext");

	public function tell():String
		return this;
}
