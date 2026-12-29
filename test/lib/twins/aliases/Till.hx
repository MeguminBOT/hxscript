package twins.aliases;

/** Typedefs of lists, maps, functions and structures that hold an abstract. */
class Till {
	public var row:Row = [];
	public var bag:Bag = new Map();
	public var two:Two = {first: 1, second: 2};
	public var turn:Turn = null;
	public var rows:Rows = [];
	public var inner:{row:Array<Cents>, ?more:{one:Cents}} = {row: []};
	public var spots:Spots = [];
	public var opt:Opt = {};
	public var any:Dynamic = null;
	public var gen:Gen<Cents> = null;
	public var genspot:Gen<Spot> = null;
	public var made:Void->Cents = null;
	public var makes:Array<Void->Cents> = [];
	public function new() {}
	public function puts(c:Array<Cents>):String return [for (v in c) v.show()].join("|");
	public function wheres(s:Array<Spot>):String return [for (v in s) v.text()].join("|");
	public function call(f:Cents->Cents, v:Cents):String return f(v).show();
	public function many(...l:Array<Cents>):String return [for (v in l) puts(v)].join(";");
	public function opt2(?c:Array<Cents>, ?two:Two):String return (c == null ? "none" : puts(c)) + (two == null ? "" : two.first.show());
	public static function read(o:{first:Cents, ?second:Cents}):String return o.first.show() + (o.second == null ? "-" : o.second.show());
}
typedef Row = Array<Cents>;
typedef Rows = Array<Row>;
typedef Bag = Map<String, Cents>;
typedef Two = {first:Cents, second:Cents};
typedef Turn = Cents->Cents;
typedef Spots = Array<Spot>;
typedef Opt = {?one:Cents, ?list:Array<Cents>, ?spot:Spot, ?turn:Cents->Cents};
class Gen<T> { public var v:T; public var l:Array<T> = []; public function new(v:T, ?l:Array<T>) { this.v = v; if (l != null) this.l = l; } public function put(v:T):Gen<T> { this.v = v; return this; } public function puts(l:Array<T>):Int { this.l = l; return l.length; } }
@:structInit class Spot { public var x:Int; public var c:Cents = 5; public function text():String return x + "/" + c.show(); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
