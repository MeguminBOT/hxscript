package twins.operators;

enum Side {
	North;
	South;
	East;
}

/** Bits that are named by the values of an enum. Its operators have no body: they work on the bits. */
abstract Mask<T:EnumValue>(Int) {
	public inline function new(bits:Int = 0) this = bits;

	@:from static function ofOne<T:EnumValue>(e:T):Mask<T> return new Mask<T>(1 << e.getIndex());

	@:op(a | b) function or(other:Mask<T>):Mask<T>;
	@:op(a & b) function and(other:Mask<T>):Mask<T>;
	@:op(a ^ b) function xor(other:Mask<T>):Mask<T>;
	@:op(~a) function not():Mask<T>;

	public function bits():Int return this;
}

/** A length. None of its operators has a body, and two of them have the same name. */
abstract Meters(Float) from Float to Float {
	@:op(A + B) static function add(a:Meters, b:Meters):Meters;
	@:op(A - B) @:commutative static function less(a:Meters, b:Inches):Meters;
	@:op(A < B) static function isLess(a:Meters, b:Meters):Bool;
	@:op(A >= B) static function isLeast(a:Meters, b:Meters):Bool;
	@:op(A == B) static function isSame(a:Meters, b:Meters):Bool;
	@:op(A != B) static function isOther(a:Meters, b:Meters):Bool;
	@:op(-A) static function turned(a:Meters):Meters;
	@:op(A * B) static function times(a:Meters, b:Int):Meters;
	@:op(A * B) static function times(a:Meters, b:Inches):Meters;
	@:op(A / B) static function parts(a:Meters, b:Meters):Float;
}

/** Becomes a length by itself, which is not what lies underneath. */
abstract Inches(Int) {
	public static var asked:Int = 0;

	public inline function new(v:Int) this = v;

	@:to function toMeters():Meters {
		asked++;
		return this * 2.5;
	}

	@:to function toYards():Yards {
		asked++;
		return new Yards(this * 0.5);
	}
}

/** A length whose operators have a body. */
abstract Yards(Float) {
	public inline function new(v:Float) this = v;

	@:op(A + B) static function add(a:Yards, b:Yards):Yards return new Yards(a.get() + b.get());
	@:op(A / B) static function parts(a:Yards, b:Yards):Float return a.get() / b.get();
	@:op(A < B) static function isLess(a:Yards, b:Yards):Bool return a.get() < b.get();
	@:op(A == B) static function isSame(a:Yards, b:Yards):Bool return a.get() == b.get();

	public inline function get():Float return this;
}

/** A text that counts otherwise. Two of its operators have the same name as another one. */
abstract Word(String) from String to String {
	public var length(get, never):Int;

	function get_length():Int return this.length * 10;

	@:op(A + B) static function add(a:Word, b:Word):Word;
	@:op(A += B) static function put(a:Word, b:Word):Word;
	@:op(A + B) @:commutative static function add(a:Word, b:String):Word;
	@:op(A += B) @:commutative static function put(a:Word, b:String):Word;
	@:op(A < B) static function isLess(a:Word, b:Word):Bool;
	@:op(A == B) static function isSame(a:Word, b:Word):Bool;
}
