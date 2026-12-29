package twins.forwarded;

/** Abstracts that hand on the members of what they are declared over. */
class Till {}
@:forward abstract Lf<T>(Array<T>) from Array<T> to Array<T> { public inline function new(l:Array<T>) this = l; public function first():T return this[0]; public function all():String { var s = ""; for (v in this) s += Std.string(v); return s; } }
@:forward @:arrayAccess abstract Lc(Array<Cents>) from Array<Cents> to Array<Cents> { public function first():Cents return this[0]; public function sum():Cents { var s:Cents = new Cents(0); for (v in this) s = s + v; return s; } public function add(v:Cents):Lc { this.push(v); return this; } public function texts():Array<String> return [for (v in this) v.show()]; public function top():Cents return this[this.length - 1]; public function inc():Void this[0] = this[0] + 1; }
@:forward abstract Mf<T>(Map<String, T>) from Map<String, T> to Map<String, T> { public function first():T { for (v in this) return v; return null; } }
@:forward abstract Mc(Map<String, Cents>) from Map<String, Cents> to Map<String, Cents> { public function at(k:String):Cents return this[k]; public function add(k:String, v:Cents):Void this[k] = v; public function texts():String return [for (k => v in this) k + v.show()].join(","); }
@:forward abstract Sf<T>({x:T, l:Array<T>}) from {x:T, l:Array<T>} { public function both():Array<T> return [this.x, this.l[0]]; }
@:forward abstract Sc({x:Cents, l:Array<Cents>}) from {x:Cents, l:Array<Cents>} { public function both():Array<Cents> return [this.x, this.l[0]]; public function up():Void { this.x = this.x + 1; this.l.push(this.x); } public function set(v:Cents):Void this.x = v; }
@:forward abstract Cf<T>(Box<T>) from Box<T> to Box<T> { public inline function new(v:T) this = new Box(v); public function twice():Array<T> return [this.v, this.get()]; }
@:forward abstract Cc(Box<Cents>) from Box<Cents> to Box<Cents> { public inline function new(v:Cents) this = new Box<Cents>(v); public function up():Cents { this.v = this.v + 1; return this.v; } public function put(v:Cents):Void this.v = v; }
@:forward(show) abstract Ov(Cents) from Cents to Cents { public inline function new(v:Cents) this = v; public function twice():Cents return this + this; public function raw2():Int return this.raw() * 2; }
@:forward abstract Of<T>(Lf<T>) from Lf<T> to Lf<T> { public function last():T return this.first(); }
class Box<T> { public var v:T; public var l:Array<T>; public function new(v:T) { this.v = v; l = [v]; } public function get():T return v; public function list():Array<T> return l; public function put(v:T):T { this.v = v; return v; } public function map<S>(f:T->S):Box<S> return new Box(f(v)); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
