package twins.renamed;

import twins.renamed.Nothing.Amount as Renamed;

/** Null put into places whose type is a typedef for a number or a truth value, which cannot hold it. */
class Nothing {
	static var none:Null<Int> = null;
	static var count:Count = 3;
	static var amount:Amount = 1.5;
	static var maybe:Perhaps = 4;

	static function takes(n:Count, f:Amount, b:Flag):String {
		return n + ' ' + f + ' ' + b;
	}

	static function gives():Count {
		return cast none;
	}

	static function givesFlag():Flag {
		return cast none;
	}

	static function takesMaybe(n:Perhaps):Perhaps {
		return n;
	}

	public static function locals():Void {
		var c:Count = cast none;
		Say.that(c + 1);
		var f:Amount = cast none;
		Say.that(f + 0.5);
		var b:Flag = cast none;
		Say.that(!b);
		var again:Twice = cast none;
		Say.that(again + 1);
		var other:Renamed = cast none;
		Say.that(other + 0.5);
		var m:Perhaps = none;
		Say.that(m);
		Say.that(m == null);
	}

	public static function assigned():Void {
		var c:Count = 5;
		c = cast none;
		Say.that(c);
		count = cast none;
		Say.that(count);
		count = 3;
		amount = cast none;
		Say.that(amount + 0.5);
		amount = 1.5;
		maybe = none;
		Say.that(maybe);
		maybe = 4;
	}

	public static function passed():Void {
		Say.that(takes(cast none, cast none, cast none));
		Say.that(gives() + 1);
		Say.that(!givesFlag());
		Say.that(takesMaybe(none));
	}

	public static function inObjects():Void {
		var o:NothingHeld = new NothingHeld();
		o.count = cast none;
		Say.that(o.count + 1);
		o.flag = cast none;
		Say.that(!o.flag);
		o.maybe = none;
		Say.that(o.maybe);
	}
}

/** Something with such places. */
class NothingHeld {
	public var count:Count = 2;
	public var flag:Flag = true;
	public var maybe:Perhaps = 2;

	public function new() {}
}

typedef Count = Int;
typedef Amount = Float;
typedef Flag = Bool;
typedef Twice = Count;
typedef Perhaps = Null<Int>;
