package twins.lists;

/** Fields and functions that take lists of every kind. */
class Till {
	public var list:Array<Cents> = [];
	public var ints:Array<Int> = [];
	public var floats:Array<Float> = [];
	public var texts:Array<String> = [];
	public var flags:Array<Bool> = [];
	public var any:Array<Dynamic> = [];
	public var spots:Array<Spot> = [];
	public var one:Cents = 1;
	public var spot:Spot = null;
	public static var last:Spot = {x: 1, y: 2};
	public static var all:Array<Cents> = [];
	public function new() {}
	public static function total(list:Array<Cents>):Cents { var sum:Cents = 0; for (one in list) sum = sum + one; return sum; }
	public static function raw(list:Array<Cents>):String return Std.string([for (v in list) v.raw()]);
	public static function sum(s:Spot):Int return s.x + s.y;
	public static function sums(s:Array<Spot>):Int { var n = 0; for (o in s) n += o.x * 10 + o.y; return n; }
	public static function half(list:Array<Float>):Float { var n = 0.0; for (v in list) n += v / 2; return n; }
}
@:structInit class Spot { public var x:Int; public var y:Int = 5; public function text():String return x + "/" + y; }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
