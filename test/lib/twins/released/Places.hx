package twins.released;

/** A number with a function of its own. */
abstract Cents(Int) from Int to Int {
	public function shown():String return this + "c";
}

/** Numbers with names. */
enum abstract Shade(Int) from Int to Int {
	var Dark = 1;
	var Light = 2;
}

enum Paid {
	Whole(v:Int);
	Part(v:Float);
	Is(v:Bool);
}

/** Places for numbers and truth values, some with a written type and some whose first value tells it. */
class Places {
	public var whole:Int = 9;
	public var part:Float = 9.5;
	public var truth:Bool = true;
	public var toldWhole = 9;
	public var toldPart = 9.5;
	public var toldTruth = true;
	public var wholes:Array<Int> = [9];
	public var toldWholes = [9];
	public var heard(default, set):Int;

	public static var ofAll:Int = 9;
	public static var ofAllPart:Float = 9.5;
	public static var ofAllTruth:Bool = true;
	public static var toldOfAll = 9;

	public function new(?whole:Int, part:Float = 9.5) {
		if (whole != null)
			this.whole = whole;
		this.part = part;
	}

	function set_heard(v:Int):Int return heard = v;

	public function byThis(d:Dynamic):String {
		this.whole = d;
		this.toldWhole = d;
		return "" + this.whole + this.toldWhole;
	}

	public function byName(d:Dynamic):String {
		whole = d;
		toldWhole = d;
		heard = d;
		return "" + whole + toldWhole + heard;
	}

	public static function allByName(d:Dynamic):String {
		ofAll = d;
		toldOfAll = d;
		return "" + ofAll + toldOfAll;
	}

	public function takes(v:Int):String return "" + v;
	public function may(?v:Int):String return "" + v;
	public function has(v:Int = 8):String return "" + v;
	public function hasTold(v = 8):String return "" + v;
	public function all(...v:Int):String return "" + v.toArray();
	public static function takesPart(v:Float):String return "" + (v + 0.25);
	public static function takesTruth(v:Bool):String return v ? "yes" : "no";
	public static function hasTruth(v = true):String return v ? "yes" : "no";
	public static function takesCents(v:Cents):String return v.shown();
	public static function takesShade(v:Shade):String return v == Light ? "light" : "" + (v : Int);

	public function gives(d:Dynamic):Int return d;
	public function givesPart(d:Dynamic):Float return d;
	public function givesTruth(d:Dynamic):Bool return d;
	public static function either(isFirst:Bool, d:Dynamic) {
		if (isFirst)
			return 9;
		return d;
	}
	public static function loose(d:Dynamic):Dynamic return d;

	public static function shown(paid:Paid):String {
		return switch (paid) {
			case Whole(v): "whole " + v;
			case Part(v): "part " + (v + 0.25);
			case Is(v): v ? "yes" : "no";
		}
	}
}
