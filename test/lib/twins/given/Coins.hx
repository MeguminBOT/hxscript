package twins.given;

/** An amount a script counts in whole cents and writes as a number with a fraction. */
abstract Cents(Int) {
	public inline function new(v:Int) this = v;

	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));

	public static function make(v:Float):Cents return new Cents(Math.round(v * 100));

	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());

	public function raw():Int return this;

	public function show():String return "c" + this;
}

/** An amount that has a text of its own. */
abstract Pence(Int) {
	public inline function new(v:Int) this = v;

	@:to function text():String return "p" + this;

	public function toString():String return "p" + this;
}

/** Something that holds a value of any type and lists of it. */
class Purse<T> {
	public var v:T;
	public var l:Array<T> = [];

	public function new(v:T) this.v = v;

	public function all(?g:T->T):Array<T> return [for (one in l.concat([v])) g == null ? one : g(one)];

	public function plain():Array<T> return [v];

	public function same():String return "" + plain().map(x -> x)[0];

	public function made():String return "" + plain().map(x -> new Pence(1))[0];

	public function twice():String return "" + plain().map(x -> x).map(x -> x)[0];

	public function other():String return plain().map(x -> x).map(x -> "" + x)[0];

	public function after():String return plain().map(x -> new Pence(1)).map(x -> "" + x)[0];

	public function wrapped():String return "" + plain().map(x -> new Purse(x))[0].v;

	public function wrappedMade():String return "" + plain().map(x -> new Purse(new Pence(1)))[0].v;

	public function with<S>(f:T->S):Purse<S> return new Purse(f(v));

	public function withSame():String return "" + this.with(x -> x).v;

	public function withMade():String return "" + this.with(x -> new Pence(1)).v;

	static public function of<S>(l:Array<S>):String return "" + l.map(x -> x)[0] + l.map(x -> new Pence(1))[0] + l.map(x -> x).map(x -> x)[0];

	static public function kept<S>(b:Purse<S>):String return "" + b.with(x -> x).v + b.with(x -> new Pence(1)).v;
}
