package twins.absent;

/** Operators of abstracts between values of which one or both may be null. */
class Till {
	public static var log:String = "";
	public static function note(s:String):Void log += "," + s;
	@:aside public static function reset():Void log = "";
	public static function text(p:Null<Point>):String return p == null ? "-" : "" + p.x;
	public static function flag(b:Bool, s:String):Bool { note(s); return b; }
}
class Point { public var x:Int; public function new(x:Int) this.x = x; public function toString():String return "p" + x; }
class Hold<T> {
	public var none:T;
	public var some:T;
	public var maybe:Null<T>;
	public function new(v:T) { some = v; none = null; maybe = null; }
	public function gives():T return none;
}
abstract Both(Point) from Point to Point {
	public inline function new(x:Int) this = new Point(x);
	@:op(A == B) static function same(a:Both, b:Both):Bool return Till.flag(Till.text(a) == Till.text(b), "same");
	@:op(A != B) static function other(a:Both, b:Both):Bool return Till.flag(Till.text(a) != Till.text(b), "other");
	@:op(A + B) static function add(a:Both, b:Both):String return Till.text(a) + "+" + Till.text(b);
	@:op(A < B) static function less(a:Both, b:Both):Bool return Till.flag(Till.text(a) < Till.text(b), "less");
}
abstract Loose(Point) from Point to Point {
	public inline function new(x:Int) this = new Point(x);
	@:op(A == B) static function same1(a:Loose, b:Loose):String return "same1";
	@:op(A == B) static function same2(a:Loose, b:Null<Loose>):String return "same2";
	@:op(A == B) static function same3(a:Null<Loose>, b:Loose):String return "same3";
	@:op(A != B) static function other1(a:Loose, b:Loose):String return "other1";
	@:op(A != B) static function other2(a:Loose, b:Null<Loose>):String return "other2";
	@:op(A + B) static function add(a:Loose, b:Null<Loose>):String return Till.text(a) + "+" + Till.text(b);
}
abstract Own(Point) {
	public inline function new(x:Int) this = new Point(x);
	@:op(A == B) function same(b:Own):Bool return Till.flag(Till.text(this) == b.text(), "same");
	@:op(A + B) function add(b:Own):String return Till.text(this) + "+" + b.text();
	public function text():String return Till.text(this);
}
abstract Bare(Point) from Point to Point {
	public inline function new(x:Int) this = new Point(x);
}
abstract Num(Int) from Int to Int {
	public inline function new(x:Int) this = x;
	@:op(A == B) static function same(a:Num, b:Num):Bool return Till.flag(a.raw() == b.raw(), "same");
	@:op(A != B) static function other(a:Num, b:Num):Bool return Till.flag(a.raw() != b.raw(), "other");
	public inline function raw():Int return this;
}
abstract Word(String) from String to String {
	public inline function new(x:Int) this = "w" + x;
	@:op(A == B) static function same(a:Word, b:String):Bool return Till.flag(a.raw() == b, "same");
	@:op(A + B) static function add(a:Word, b:String):Word return new Word(b == null ? 0 : b.length);
	public inline function raw():String return this;
}
enum abstract Sort(Int) {
	var A = 1;
	var B = 2;
	@:op(X == Y) static function same(a:Sort, b:Sort):Bool return Till.flag(false, "same");
	@:op(X != Y) static function other(a:Sort, b:Sort):Bool return Till.flag(false, "other");
	@:op(X < Y) static function less(a:Sort, b:Sort):Bool return Till.flag(true, "less");
}
enum abstract Tone(String) to String {
	var Low = "low";
	var High = "high";
	@:op(X == Y) static function same(a:Tone, b:Null<Tone>):Bool return Till.flag(true, "same");
}
