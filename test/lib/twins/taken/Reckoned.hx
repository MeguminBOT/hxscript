package twins.taken;

import twins.taken.Till;

/** Functions that do not say what they give, which is what an operator of an abstract makes, handed through others. */
class Reckoned {
	static final mark:Mark = 2.5;
	static final note = new Note("a");

	public static function kept():Void {
		Say.that({ var f = Till.keep((v:Mark) -> v + 1); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> 1 + v); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> v * 2); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> 2 * v); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> v - 1); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> v / 2); f(mark); });
		Say.that({ var f = Till.keep((v:Mark) -> v / mark); f(mark); });
		Say.that({ var f = Till.keep((v:Mark) -> -v); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> !v); f(mark); });
		Say.that({ var f = Till.keep((v:Mark) -> v < mark); f(mark); });
		Say.that({ var f = Till.keep((v:Mark) -> v[3]); f(mark).show(); });
		Say.that({ var f = Till.keep((v:Mark) -> ~v); f(mark).say(); });
		Say.that({ var f = Till.keep((v:Mark) -> v == mark); f(mark); });
		Say.that({ var f = Till.keep(((v:Mark) -> v + 1)); f(mark).show(); });
		Say.that({ var f = Till.keep(function(v:Mark) return v + 1); f(mark).show(); });
	}

	public static function keptOfOthers():Void {
		Say.that({ var f = Till.keep((v:Note) -> v + v); f(note).say(); });
		Say.that({ var f = Till.keep((v:Note) -> v + v + v); f(note).say(); });
		Say.that({ var f = Till.keep((v:Step) -> v + 1); f(new Step(4)); });
		Say.that({ var f = Till.keep((v:Step) -> v.up()); f(new Step(4)) + 1; });
		Say.that({ var f = Till.keep((v:Row<Mark>) -> v + v); f(new Row([mark])).size(); });
		Say.that({ var f = Till.keep((v:Row<Mark>) -> v[0]); f(new Row([mark])).show(); });
	}

	public static function called():Void {
		Say.that({ var r = call((v:Mark) -> v + 1, mark); r.show(); });
		Say.that({ var r = call((v:Mark) -> v * 2, mark); r.show(); });
		Say.that({ var r = call((v:Mark) -> v, mark); r.show(); });
		Say.that({ var r = none(() -> mark + 1); (r + 1).show(); });
	}

	static function call<A, B>(f:A->B, v:A):B
		return f(v);

	static function none<T>(f:Void->T):T
		return null;
}

abstract Mark(Int) {
	public inline function new(v:Int)
		this = v;

	@:from static function ofFloat(v:Float):Mark
		return new Mark(Std.int(v * 100));

	@:op(A + B) static function add(a:Mark, b:Mark):Mark
		return new Mark((cast a : Int) + (cast b : Int));

	@:op(A * B) @:commutative static function times(a:Mark, b:Int):Mark
		return new Mark((cast a : Int) * b);

	@:op(A - B) function less(b:Mark)
		return new Mark(this - (cast b : Int));

	@:op(A / B) static function parts(a:Mark, b:Mark):Float
		return (cast a : Int) / (cast b : Int);

	@:op(A / B) static function split(a:Mark, b:Int):Mark
		return new Mark(Std.int((cast a : Int) / b));

	@:op(-A) function minus():Mark
		return new Mark(-this);

	@:op(!A) function text():String
		return "!" + this;

	@:op(A < B) static function under(a:Mark, b:Mark):Bool
		return (cast a : Int) < (cast b : Int);

	@:op([]) function at(i:Int):Mark
		return new Mark(this * i);

	@:op(~A) static function other(a:Mark):Note
		return new Note("w" + (cast a : Int));

	public function show():String
		return "m" + this;
}

abstract Note(String) {
	public function new(v:String)
		this = v;

	@:op(A + B) function and(b:Note):Note
		return new Note(this + (cast b : String));

	public function say():String
		return "<" + this + ">";
}

abstract Step(Int) to Int {
	public function new(v:Int)
		this = v;

	public function up():Step
		return new Step(this + 1);
}

abstract Row<T>(Array<T>) {
	public function new(v:Array<T>)
		this = v;

	@:op(A + B) function and(b:Row<T>):Row<T>
		return new Row(this.concat((cast b : Array<T>)));

	@:op([]) function at(i:Int):T
		return this[i];

	public function size():Int
		return this.length;
}
