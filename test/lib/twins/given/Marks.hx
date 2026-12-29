package twins.given;

import twins.given.Coins;

/** A name of a place. */
abstract Seat(String) {
	inline function new(v:String) this = v;

	@:from static function named(v:String):Seat return new Seat("s" + v);

	public function show():String return this;
}

/** A whole number, both ways. */
abstract Spot(Int) from Int to Int {}

/** Something that becomes a whole number. */
abstract Turn(Int) {
	public inline function new(v:Int) this = v;

	@:to function toInt():Int return this;
}

/** Something that becomes a text by a function. */
abstract Tag(Int) {
	public inline function new(v:Int) this = v;

	@:to function toText():String return "l" + this;
}

/** Reads and writes its elements by a name of a place. */
abstract Row(Map<String, Int>) {
	public inline function new(m:Map<String, Int>) this = m;

	@:arrayAccess function get(s:Seat):Int return this[s.show()];

	@:arrayAccess function put(s:Seat, v:Int):Int return this[s.show()] = v;
}

/** Reads its elements by a number or by a text. */
abstract Drawer(Array<Int>) {
	public inline function new(l:Array<Int>) this = l;

	@:arrayAccess function at(i:Int):Int return this[i] * 10;

	@:arrayAccess function named(s:String):Int return this[Std.parseInt(s)] * 100;

	@:arrayAccess function set(i:Int, v:Int):Int return this[i] = v;
}

/** Holds maps. */
class Shelf {
	public static var all:Map<Cents, String> = [0.01 => "one"];

	public var marks:Map<Seat, Int> = ["a" => 1];

	public function new() {}
}

/** Where to go. */
enum abstract Way(String) {
	var Up = "up";
	var Down = "down";
	var Left = "left";

	public function first():String return this.charAt(0);
}

/** What a script adds to values of these. */
class Helps {
	public static function twice(c:Cents):Cents return c + c;

	public static function beside(c:Cents, with:Seat):String return c.show() + with.show();

	public static function wide(s:Seat, n:Int = 2):String return [for (_ in 0...n) s.show()].join("");

	public static function half(p:Spot):Int return Std.int(p / 2);

	public static function back(w:Way):Way {
		return switch (w) {
			case Up: Down;
			case Down: Up;
			case Left: Left;
		}
	}

	public static function sum(l:Array<Cents>):Cents {
		var all:Cents = 0.0;
		for (c in l)
			all = all + c;
		return all;
	}
}
