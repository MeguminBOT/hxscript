package twins.literals;

/** Abstracts over lists, maps, structures and functions, and where one of them may be wanted. */
class Till {}
class Holds<T> { public var v:T; public function new(v:T) this.v = v; }
enum Opt<T> { Some(v:T); None; }
class Keep {
	public static function of0(v:Few<Cents>):Few<Cents> return v;
	public static function of1(v:Cs):Cs return v;
	public static function of2(v:Lk):Lk return v;
	public static function of3(v:Lp<Cents>):Lp<Cents> return v;
	public static function of4(v:By<Cents>):By<Cents> return v;
	public static function of5(v:ByC):ByC return v;
	public static function of6(v:Pt<Cents>):Pt<Cents> return v;
	public static function of7(v:PtC):PtC return v;
	public static function of8(v:Pm):Pm return v;
	public static function of9(v:Fn<Cents>):Fn<Cents> return v;
	public static function of10(v:FnC):FnC return v;
	public static function of11(v:Fm):Fm return v;
	public static function of12(v:Fb<Cents>):Fb<Cents> return v;
	public static function of13(v:FbC):FbC return v;
	public static function of14(v:Dd):Dd return v;
	public static function of15(v:De):De return v;
}
typedef Ty0 = Few<Cents>;
typedef Ty1 = Cs;
typedef Ty2 = Lk;
typedef Ty3 = Lp<Cents>;
typedef Ty4 = By<Cents>;
typedef Ty5 = ByC;
typedef Ty6 = Pt<Cents>;
typedef Ty7 = PtC;
typedef Ty8 = Pm;
typedef Ty9 = Fn<Cents>;
typedef Ty10 = FnC;
typedef Ty11 = Fm;
typedef Ty12 = Fb<Cents>;
typedef Ty13 = FbC;
typedef Ty14 = Dd;
typedef Ty15 = De;

abstract Few<T>(Array<T>) from Array<T> { public function at(i:Int):T return this[i]; @:arrayAccess function get(i:Int):T return this[i]; }
abstract Cs(Array<Cents>) from Array<Cents> { public function at(i:Int):Cents return this[i]; @:arrayAccess function get(i:Int):Cents return this[i]; }
abstract Lk(Array<Cents>) { public inline function new(l:Array<Cents>) this = l; @:from static function of(l:Array<Cents>):Lk return new Lk(l); public function at(i:Int):Cents return this[i]; }
abstract Lp<T>(Array<T>) { public inline function new(l:Array<T>) this = l; @:from static function of<T>(l:Array<T>):Lp<T> return new Lp(l); public function at(i:Int):T return this[i]; }
abstract By<T>(Map<String, T>) from Map<String, T> { public function at(k:String):T return this[k]; @:arrayAccess function get(k:String):T return this[k]; }
abstract ByC(Map<String, Cents>) from Map<String, Cents> { public function at(k:String):Cents return this[k]; @:arrayAccess function get(k:String):Cents return this[k]; }
@:forward abstract Pt<T>({x:T}) from {x:T} { public function gx():T return this.x; }
@:forward abstract PtC({x:Cents, ?y:Cents}) from {x:Cents, ?y:Cents} { public function gx():Cents return this.x; public function gy():String return this.y == null ? "none" : this.y.show(); }
abstract Pm({x:Cents}) { public inline function new(l:{x:Cents}) this = l; @:from static function of(l:{x:Cents}):Pm return new Pm(l); public function gx():Cents return this.x; }
abstract Fn<T>(T->String) from T->String { public function run(v:T):String return this(v); public function twice(v:T):String return this(v) + run(v); }
abstract FnC(Cents->String) from Cents->String { public function run(v:Cents):String return this(v); }
abstract Fm(Cents->String) { public inline function new(l:Cents->String) this = l; @:from static function of(l:Cents->String):Fm return new Fm(l); public function run(v:Cents):String return this(v); }
abstract Fb<T>(()->T) from ()->T { public function go():T return this(); }
abstract FbC(()->Cents) from ()->Cents { public function go():Cents return this(); }
abstract Dd(Array<Array<Cents>>) from Array<Array<Cents>> { public function at(i:Int):Cents return this[i][0]; }
abstract De(Array<{x:Cents}>) from Array<{x:Cents}> { public function at(i:Int):Cents return this[i].x; }
abstract Pn<T>({x:T}) { public inline function new(l:{x:T}) this = l; public function gx():T return this.x; }
abstract Fw<T>(T->String) { public inline function new(l:T->String) this = l; public function run(v:T):String return this(v); }
abstract Va<T>(T) { public inline function new(v:T) this = v; public function get():T return this; public function set(v:T):Va<T> return new Va(v); }
abstract Vf<T>(T) from T to T { public function get():T return this; public function map<S>(f:T->S):Vf<S> return f(this); }
typedef Tw<A> = Pt<A>;
typedef Tl<A> = Few<A>;
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
