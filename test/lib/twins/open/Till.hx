package twins.open;

/** Texts and comparisons of values of abstracts that code with type parameters sees. */
class Till {
	public static function plus<T>(v:T):String return "" + v;
	public static function front<T>(v:T):String return v + "";
	public static function told<T>(v:T):String return '<$v>';
	public static function toldBlock<T>(v:T):String return '<${v}>';
	public static function std<T>(v:T):String return Std.string(v);
	public static function local<T>(v:T):String { var w = v; return "" + w; }
	public static function typed<T>(v:T):String { var w:T = v; return "" + w; }
	public static function list<T>(v:Array<T>):String return "" + v[0];
	public static function first<T>(v:Array<T>):T return v[0];
	public static function same<T>(v:T):T return v;
	public static function adds<T>(v:T):String { var s = "x"; s += v; return s; }
	public static function pick<T>(a:T, b:T, c:Bool):String return "" + (c ? a : b);
	public static function call<T>(v:T, f:T->String):String return f(v);
	public static function closed<T>(v:T):Void->String return () -> "" + v;
	public static function each<T>(v:Array<T>):String { var s = ""; for (one in v) s += one; return s; }
	public static function mapped<T>(v:Array<T>):String return v.map(one -> "" + one).join(",");
	public static function dyn(v:Dynamic):String return "" + v;
	public static function any(v:Any):String return "" + v;
	public static function cents(v:Cents):String return "" + v;
	public static function maybe<T>(?v:T):String return "" + v;
	public static function str<T>(v:{x:T}):String return "" + v.x;
	public static function eq<T>(a:T, b:T):Bool return a == b;
	public static function neq<T>(a:T, b:T):Bool return a != b;
	public static function isNull<T>(v:T):Bool return v == null;
	public static function eqFirst<T>(a:Array<T>, b:T):Bool return a[0] == b;
	public static function indexed<T>(v:Array<T>):String { var s = ""; for (i in 0...v.length) s += v[i]; return s; }
	public static function kv<T>(m:Map<String, T>):String { var s = ""; for (k => v in m) s += k + v; return s; }
	public static function mapGet<T>(m:Map<String, T>):String return m["a"] + "" + m.get("a");
	public static function deep<T>(v:Array<Array<T>>):String return "" + v[0][0];
	public static function pair<A, B>(a:A, b:B):String return a + ":" + b;
	public static function pass<T>(v:T):String return Till.plus(v);
	public static function passSame<T>(v:T):String return "" + Till.same(v);
	public static function sameThenOwn<T>(v:T):String return "" + Till.same(new Cents(5)) + v;
	public static function opt<T>(v:Null<T>):String return "" + v;
	public static function inner<T>(v:T):String { var f = function(x:T) return "" + x; return f(v); }
	public static function innerFirst<T>(v:Array<T>):String { var one = v[0]; return "" + one; }
	public static function fromSwitch<T>(v:T):String return "" + switch (0) { case _: v; };
	public static function made<T>(v:Array<T>):String return [for (x in v) "" + x].join(",");
	public static function boxed<T>(b:Box<T>):String return "" + b.v + b.get();
	public static function boxedOwn(b:Box<Cents>):String return "" + b.v + b.get();
	public static function newBox<T>(v:T):String { var b = new Box(v); return "" + b.v + b.get(); }
	public static function some<T>(o:May<T>):String return switch (o) { case Some(v): "" + v; case None: "none"; };
	public static function someOwn(o:May<Cents>):String return switch (o) { case Some(v): "" + v; case None: "none"; };
	public static function constrained<T:Cents>(v:T):String return "" + v;
	public static function changed<T>(v:T, w:T):String { var x = v; x = w; return "" + x; }
	public static function given<T>(v:T, f:T->T):String return "" + f(v);
	public static function filter<T>(v:Array<T>):String { var s = ""; for (x in v.filter(y -> ("" + y).length > 0)) s += x; return s; }
}
enum May<T> { Some(v:T); None; }
class Sub extends Box<Cents> { public function mine():String return "" + v + this.v + get(); public function both():String return plus() + mine(); }
class Pass<T> extends Box<T> { public function mine():String return "" + v + this.v + get(); public function other(b:Box<T>):String return "" + b.v; public function cents(b:Box<Cents>):String return "" + b.v; public static function stat<T>(v:T):String return "" + v; }
abstract Nest(Cents) { public inline function new(v:Cents) this = v; }
abstract Odd(Int) { public inline function new(v:Int) this = v; @:op(A == B) public static function same(a:Odd, b:Odd):Bool return true; @:op(A != B) public static function other(a:Odd, b:Odd):Bool return true; public function toString():String return "odd" + this; }
class Box<T> {
	public var v:T;
	public function new(v:T) this.v = v;
	public function plus():String return "" + v;
	public function own():String return '${this.v}';
	public function get():T return v;
	public function toString():String return "B" + v;
}
class Holds { public var c:Cents; public function new(c:Cents) this.c = c; public function text():String return "" + c; public function toString():String return "H" + c; }
abstract Over<T>(T) { public inline function new(v:T) this = v; public function plus():String return "" + this; public function get():T return this; public function toString():String return "O" + this; }
abstract OverNull<T>(Null<T>) from Null<T> { public inline function new(v:T) this = v; public function toString():String return "N" + this; }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from public static function make(v:Float):Cents return new Cents(Math.round(v * 100));
	public function toString():String return "c" + this;
	public function show():String return "s" + this;
}
abstract Plain(Int) { public inline function new(v:Int) this = v; }
abstract Opens(Int) { public inline function new(v:Int) this = v; @:to public function text():String return "o" + this; }
