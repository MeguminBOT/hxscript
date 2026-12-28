package twins.converted;

/** Everything that can hold an abstract that converts. */
class Till {
	public static var sc:Cents = 1;
	public static var sg:Gen<Cents> = new Gen<Cents>(1);
	public var c:Cents = 1;
	public var l:Array<Cents> = [1, 2];
	public var m:Map<String, Cents> = ["a" => 1];
	public var s:Held = {c: 1, l: [3, 4]};
	public var g:Gen<Cents> = new Gen<Cents>(1);
	public var p(default, set):Cents = 1;
	public var q(get, set):Cents;
	public var n:Null<Cents> = null;
	public var u = new Cents(7);
	public var o:Opt<Cents> = Some(6.5);
	public var os:Array<Opt<Cents>> = [Some(1.5), None];
	var under:Cents = 3;
	function set_p(v:Cents):Cents { p = v + 1; return p; }
	function get_q():Cents return under;
	function set_q(v:Cents):Cents { under = v + 2; return v; }
	public function new() {}
	public static function takes(c:Cents):String return c.show();
	public static function text(l:Array<Cents>):String return [for (c in l) c.show()].join(",");
	public static function id<T>(v:T):T return v;
	public static function gen(v:Cents):Gen<Cents> return new Gen<Cents>(v);
	public static function list(v:Cents):Array<Cents> return [v, 2];
	public static function some(v:Cents):Opt<Cents> return Some(v);
	public static function held(v:Cents):Held return {c: v, l: [v]};
}
typedef Held = {c:Cents, ?l:Array<Cents>, ?o:Opt<Cents>};
class Gen<T> {
	public var v:T;
	public var l:Array<T> = [];
	public var o:Opt<T> = None;
	public function new(v:T) { this.v = v; l.push(v); o = Some(v); }
	public function get():T return v;
	public function put(v:T):Gen<T> { this.v = v; return this; }
	public function each(f:T->T):T return f(v);
	public function some():Opt<T> return Some(v);
	public function pair<S>(s:S):Two<T, S> return Both(v, s);
}
enum Opt<T> { Some(v:T); None; }
enum Two<A, B> { Both(a:A, b:B); Left(a:A); Right(b:B); Lists(a:Array<A>, s:{b:B}); Deep(o:Opt<A>, b:B); Again(t:Two<B, A>); }
enum Plain { Cost(c:Cents); Costs(l:Array<Cents>, ?h:Held); Nested(o:Opt<Cents>); Asks(f:Cents->Cents); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	@:op(A - B) static function sub(a:Cents, b:Cents):Cents return new Cents(a.raw() - b.raw());
	@:op(A < B) static function less(a:Cents, b:Cents):Bool return a.raw() < b.raw();
	@:op(A == B) static function same(a:Cents, b:Cents):Bool return a.raw() == b.raw();
	public function show():String return "c" + this;
	public function raw():Int return this;
}
