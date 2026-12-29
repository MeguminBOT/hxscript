package twins.collections;

/** Lists and maps of an abstract, and functions for the library to call. */
class Till {
	public var l:Array<Cents> = [1.5, 2.5];
	public var m:Map<String, Cents> = ["a" => 1.5, "b" => 2.5];
	public var n:Map<Int, Cents> = [3 => 1.5];
	public var k:List<Cents>;
	public var ll:Array<Array<Cents>> = [[1.5], [2.5, 3.5]];
	public var s:Array<{c:Cents}> = [{c: 1.5}, {c: 2.5}];
	public function new() { k = new List(); k.add(1.5); k.add(2.5); }
	public static function list():Array<Cents> return [1.5, 2.5];
	public static function map():Map<String, Cents> return ["a" => 1.5];
	public static function twice(c:Cents):Cents return c + c;
	public static function isBig(c:Cents):Bool return c > 2;
	public static function plus(c:Cents, sum:Cents):Cents return sum + c;
	public static function text(c:Cents):String return c.show();
	public static function cmp(a:Cents, b:Cents):Int return a > b ? -1 : 1;
	public static function made(v:Float):Cents return v;
	public static function each(l:Iterable<Cents>):String { var s = ""; for (c in l) s += c.show(); return s; }
	public static function shown(l:Array<Cents>):String return [for (c in l) c.show()].join(",");
}
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	@:op(A > B) static function more(a:Cents, b:Cents):Bool return a.raw() > b.raw();
	@:op(A == B) static function same(a:Cents, b:Cents):Bool return a.raw() == b.raw();
	public function show():String return "c" + this;
	public function raw():Int return this;
}
