package twins.taken;

/** Methods, constructors and functions to take as values. */
class Till {
	public static function stay<T>(v:T):T return v;
	public static function show(v:Cents):String return v.show();
	public static function call(f:Cents->String):String return f(2.5);
	public static function callAny<T>(f:T->String, v:T):String return f(v);
	public static function keep<T>(v:T):T return v;
	public static function text(v:Dynamic):String return Std.isOfType(v, String) ? v : "?";
}
class Vb<T> { public var t:T; public var cb:T->String; public var made:T->Vb<T>; public function new(v:T) this.t = v; public function get():T return t; public function set(v:T):Vb<T> { t = v; return this; } public function list(v:T):Array<T> return [t, v]; public function text(v:T, f:T->String):String return f(v); public function own():T->Vb<T> return set; public function self():T->Vb<T> return this.set; public static function make<T>(v:T):Vb<T> return new Vb(v); }
class Vc { public var t:Cents; public var cb:Cents->String; public var made:Cents->Cents; public static var all:Cents->Cents; public function new(v:Cents) this.t = v; public function get():Cents return t; public function set(v:Cents):Vc { t = v; return this; } public function list(v:Cents):Array<Cents> return [t, v]; public function two(v:Cents, ?w:Cents):String return v.show() + (w == null ? "" : w.show()); public function own():Cents->Vc return set; public static function twice(v:Cents):Cents return v + v; }
class Vd extends Vb<Cents> { public function more(v:Cents):Cents return v + t; }
abstract Va<T>(T) { public inline function new(v:T) this = v; public function get():T return this; public function set(v:T):Va<T> return new Va(v); public function list(v:T):Array<T> return [this, v]; }
enum Opt<T> { Some(v:T); None; }
enum Paid { By(c:Cents); No; }
class Keeps { public var f:Cents->String; public function new(f:Cents->String) this.f = f; public function go():String return f(2.5); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
