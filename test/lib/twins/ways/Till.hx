package twins.ways;

/** Values of every kind to give to an abstract that takes them in several ways. */
class Till {
	public static var i:Int = 4;
	public static var f:Float = 4.5;
	public static var ni:Null<Int> = 5;
	public static var u:UInt = 6;
	public static var level:Level = Low;
	public static var cents:Cents = new Cents(7);
	public static var dyn:Dynamic = 8;
	public static var s:String = "s";
	public static var word:Word = Bye;
	public static var b:B = new B();
	public static var base:A = new B();
	public static var point:{x:Int} = {x: 1};
	public static var far:Far = {x: 1};
	public static var ints:Array<Int> = [1];
	public static var floats:Array<Float> = [1, 2];
	public static var bs:Array<B> = [new B()];
	public static var side:Side = Right;
	public static var map:Map<String, Int> = ["b" => 2];
	public static function plus(q:Int):Int return q + 1;
}
interface I { public var n:Int; }
class A implements I { public var n:Int = 1; public function new() {} public function toString():String return "A"; }
class B extends A { public function new() { super(); n = 2; } override public function toString():String return "B"; }
class C extends B { public function new() { super(); n = 3; } override public function toString():String return "C"; }
typedef Far = {x:Int, ?y:Int, ?z:Int};
enum Side { Left; Right; }
enum Opt<T> { None; Some(v:T); }
enum abstract Level(Int) to Int { var Low = 1; var High = 9; }
enum abstract Word(String) to String { var Hello = "hello"; var Bye = "bye"; }
abstract Cents(Int) to Float { public inline function new(v:Int) this = v; @:to function whole():Int return this; }
