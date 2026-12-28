package twins.generics;

/** Types with type parameters, given an abstract that converts. */
class Till {
	public var gen:Gen<Cents> = null;
	public var spots:Gen<Spot> = null;
	public var list:Array<Gen<Cents>> = [];
	public function new() {}
	public function show(g:Gen<Cents>):String return g.v.show();
	public function first<T>(l:Array<T>):T return l[0];
	public function same<T>(v:T):T return v;
	public static function pair<A, B>(a:A, b:B):Pair<A, B> return {a: a, b: b};
	public static function make(v:Cents):Gen<Cents> return new Gen<Cents>(v);
}
typedef Pair<A, B> = {a:A, b:B};
typedef Many<T> = Array<T>;
typedef Named<T> = Map<String, T>;
typedef Maps<T> = T->T;
typedef Both<T> = {list:Array<T>, ?one:T};
typedef Tills = Gen<Cents>;
class Gen<T> {
	public var v:T;
	public var l:Array<T> = [];
	public var m:Map<String, T> = new Map();
	public var f:T->T = null;
	public function new(v:T, ?l:Array<T>) { this.v = v; if (l != null) this.l = l; }
	public function put(v:T):Gen<T> { this.v = v; return this; }
	public function puts(l:Array<T>):Int { this.l = l; return l.length; }
	public function get():T return v;
	public function all():Array<T> return l;
	public function each(f:T->T):T return f(v);
	public function add(v:T):Void l.push(v);
	public function name(n:String, v:T):T { m.set(n, v); return m.get(n); }
}
class Sub extends Gen<Cents> {
	public function new() { super(2.5); }
	public function set():String { v = 3.5; return v.show(); }
	public function pushes():String { l.push(4.5); return l[0].show(); }
	public function whole():String { l = [1.5, 2]; return l[0].show() + l[1].show(); }
	override public function put(v:Cents):Gen<Cents> { this.v = v + 1; return this; }
}
class Two<K, V> extends Gen<V> { public var k:K; public function new(k:K, v:V) { super(v); this.k = k; } }
class Last extends Two<Spot, Cents> { public function new() { super({x: 7}, 1.5); } }
interface Holds<T> { function hold(v:T):String; }
class Holder implements Holds<Cents> { public function new() {} public function hold(v:Cents):String return v.show(); }
enum Maybe<T> { Some(v:T); None; }
@:structInit class Spot { public var x:Int; public var c:Cents = 5; public function text():String return x + "/" + c.show(); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
class Grid<T> {
	var cells:Array<T> = [];
	var wide:Int;
	public var last(get, never):T;
	public function new(w:Int, h:Int, first:T) { wide = w; for (i in 0...w * h) cells.push(first); }
	public function set(x:Int, y:Int, v:T):Void cells[y * wide + x] = v;
	public function get(x:Int, y:Int):T return cells[y * wide + x];
	public function row(y:Int):Array<T> return cells.slice(y * wide, (y + 1) * wide);
	public function map<S>(f:T->S):Array<S> return [for (c in cells) f(c)];
	public function find(f:T->Bool):Null<T> { for (c in cells) if (f(c)) return c; return null; }
	function get_last():T return cells[cells.length - 1];
	public function iterator():Iterator<T> return cells.iterator();
}
class Colors extends Grid<Cents> {
	public function new() super(2, 2, 1.5);
	public function sum():Int { var s = 0; for (c in cells) s += c.raw(); return s; }
	public function one():String return get(1, 1).show() + last.show();
	public function change():String { set(0, 0, 4); cells[1] = 2.5; return cells[0].show() + get(1, 0).show(); }
}
class Pool<T:Spot> { var free:Array<T> = []; var make:Void->T; public function new(make:Void->T) this.make = make; public function get():T return free.length > 0 ? free.pop() : make(); public function put(v:T):Void free.push(v); public function size():Int return free.length; }
