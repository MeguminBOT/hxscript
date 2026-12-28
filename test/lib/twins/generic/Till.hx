package twins.generic;

/** Functions with type parameters of their own, and types they take and give. */
class Till {
	public function new() {}
	public static function list():Array<Cents> return [1.5, 2.5];
	public static function pick<T>(a:T, b:T):T return b;
	public static function first<T>(l:Array<T>):T return l[0];
	public static function pair<T>(a:T, b:T):Array<T> return [a, b];
	public static function wrap<T>(a:T):{v:T} return {v: a};
	public static function both<A, B>(a:A, b:B):{a:A, b:B} return {a: a, b: b};
	public static function swap<A, B>(p:{a:A, b:B}):{a:B, b:A} return {a: p.b, b: p.a};
	public static function map<A, B>(l:Array<A>, f:A->B):Array<B> return [for (a in l) f(a)];
	public static function fold<A, B>(l:Array<A>, f:(A, B)->B, b:B):B { for (a in l) b = f(a, b); return b; }
	public static function keyed<T>(k:String, v:T):Map<String, T> return [k => v];
	public static function some<T>(v:T):Opt<T> return Some(v);
	public static function or<T>(o:Opt<T>, d:T):T return switch (o) { case Some(v): v; case None: d; };
	public static function box<T>(v:T):Box<T> return new Box(v);
	public static function open<T>(b:Box<T>):T return b.v;
	public static function fn<T>(v:T):()->T return () -> v;
	public static function twice<T>(f:T->T):T->T return v -> f(f(v));
	public static function maybe<T>(v:Null<T>, d:T):T return v == null ? d : v;
	public static function opt<T>(v:T, ?l:Array<T>):Array<T> { var r = l == null ? [] : l; r.push(v); return r; }
	public static function rest<T>(...v:T):Array<T> return v.toArray();
	public static function it<T>(l:Iterable<T>):Null<T> { for (v in l) return v; return null; }
	public static function deep<T>(v:T):Array<Array<T>> return [[v], [v, v]];
	public static function stay<T>(v:T):T { var w = v; var l = [w]; var m = ["k" => l[0]]; return m["k"]; }
	public static function text<T>(v:T, f:T->String):String return f(v);
	public static function same<T>(a:T, b:T):Bool return a == b;
	public function mine<T>(a:T):Array<T> return [a, a];
	public function own():String return mine((1.5 : Cents))[1].show() + this.mine((2.5 : Cents))[0].show() + pick((1.5 : Cents), 2.5).show();
	public function id<T>(v:T):T return v;
}
class Box<T> {
	public var v:T;
	public function new(v:T) this.v = v;
	public function get():T return v;
	public function put(v:T):Box<T> { this.v = v; return this; }
	public function map<S>(f:T->S):Box<S> return new Box(f(v));
	public function with<S>(s:S):{v:T, s:S} return {v: v, s: s};
	public function list<S>(s:S, t:T):Array<T> return [v, t];
	public function zip<S>(o:Box<S>):{a:T, b:S} return {a: v, b: o.v};
	public static function of<T>(v:T):Box<T> return new Box(v);
}
enum Opt<T> { Some(v:T); None; }
abstract Few<T>(Array<T>) from Array<T> {
	public inline function new(v:T) this = [v];
	public function put(v:T):Int return this.push(v);
	public function at(i:Int):T return this[i];
	public function map<S>(f:T->S):Few<S> return this.map(f);
	public static function of<T>(v:T):Few<T> return new Few(v);
	@:arrayAccess function get(i:Int):T return this[i];
	@:to function toArray():Array<T> return this;
	public var length(get, never):Int;
	function get_length():Int return this.length;
}
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	@:op(A == B) static function same(a:Cents, b:Cents):Bool return a.raw() == b.raw();
	public function show():String return "c" + this;
	public function raw():Int return this;
}
