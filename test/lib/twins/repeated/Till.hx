package twins.repeated;

/** Functions with type parameters that begin with something empty, called with one type and then another. */
class Till {
	public static function gather<T>(v:T, w:T):Array<T> { var l = []; l.push(v); l.push(w); return l; }
	public static function mapped<T>(v:T):Map<String, T> { var m = new Map(); m.set("a", v); m["b"] = v; return m; }
	public static function wrapped<T>(v:T):Array<Array<T>> { var l = []; l.push([v]); return l; }
	public static function kept<T>(v:T):{v:T} { var o = {v: null}; o.v = v; return o; }
	public static function each<T, R>(l:Array<T>, f:T->R):Array<R> { var out = []; for (v in l) out.push(f(v)); return out; }
	public static function group<T>(l:Array<T>, by:T->String):Map<String, Array<T>> { var m = new Map(); for (v in l) { if (!m.exists(by(v))) m.set(by(v), []); m.get(by(v)).push(v); } return m; }
	public static function texts(n:Int):String { var l = []; for (i in 0...n) l.push(new Cents(i)); return l.join(","); }
	public static function sums(n:Int):Cents { var l = []; for (i in 0...n) l.push(new Cents(i)); var s = new Cents(0); for (c in l) s += c; return s; }
	public static function grid(n:Int):String { var g = [for (x in 0...n) []]; for (x in 0...n) g[x].push(new Cents(x)); return [for (r in g) r[0].show()].join(""); }
	public static function bins<T>(v:T):T { var b = new Bin(); b.put(v); return b.v; }
}
class Bin<T> {
	public var v:T;
	public var l:Array<T> = [];
	public function new() {}
	public function put(v:T):Bin<T> { this.v = v; l.push(v); return this; }
	public function copy():Bin<T> { var b = new Bin(); for (x in l) b.put(x); return b; }
}
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function raw():Int return this;
	public function show():String return "c" + this;
	public function toString():String return "t" + this;
}
