package twins.gaps;

/** Lists that come out of functions, fields and structures, and what is done with lists somewhere else. */
class Lent {
	public static var wholes:Array<Int> = [1, 2];
	public static var parts:Array<Float> = [1.5];
	public static var truths:Array<Bool> = [true];
	public static var texts:Array<String> = ["a"];
	public static var maybes:Array<Null<Int>> = [1];
	public static var loose:Array<Dynamic> = [1];
	public static var guessed = [4, 5];
	public static var opened = [];

	public static function made():Array<Int> return [1, 2, 3];
	public static function guess() return [1, 2, 3];
	public static function none():Array<Int> return [];
	public static function noParts():Array<Float> return [];
	public static function noTexts():Array<String> return [];
	public static function empty<T>():Array<T> return [];
	public static function listOf<T>(v:T):Array<T> return [v];
	public static function like<T>(l:Array<T>):Array<T> return [];
	public static function both<T>(a:Array<T>, b:Array<T>):Void {}
	public static function at(l:Array<Int>, i:Int):Int return l[i];
	public static function partAt(l:Array<Float>, i:Int):Float return l[i];
	public static function truthAt(l:Array<Bool>, i:Int):Bool return l[i];
	public static function textAt(l:Array<String>, i:Int):String return l[i];
	public static function maybeAt(l:Array<Null<Int>>, i:Int):Null<Int> return l[i];
	public static function anyAt(l:Array<Dynamic>, i:Int):Dynamic return l[i];
	public static function looseAt(l:Dynamic, i:Int):Dynamic return l[i];
	public static function openAt(l, i) return l[i];
	public static function put(l:Array<Int>, i:Int, v:Int):Array<Int> { l[i] = v; return l; }
	public static function putPart(l:Array<Float>, i:Int, v:Float):Array<Float> { l[i] = v; return l; }
	public static function putText(l:Array<String>, i:Int, v:String):Array<String> { l[i] = v; return l; }
	public static function putAny<T>(l:Array<T>, i:Int, v:T):Array<T> { l[i] = v; return l; }
	public static function longer(l:Array<Int>, n:Int):Array<Int> { l.resize(n); return l; }
	public static function more(...rest:Int):Int return rest[7];
	public static function take(l:Array<Int>):Void {}
	public static function takeOne(v:Int):Int return v;
	public static function takeMaybe(v:Null<Int>):Bool return v == null;
	public static function takeText(v:String):Bool return v == null;
	public static function parsed(text:String):Dynamic return haxe.Json.parse(text);
}

typedef Row = {
	var cells:Array<Int>;
	var names:Array<String>;
	var parts:Array<Float>;
	var truths:Array<Bool>;
	var ?extra:Array<Int>;
}

typedef Parts = Array<Float>;
typedef Whole = Int;
typedef Maybe = Null<Int>;

class Shelf<T> {
	public var list:Array<T> = [];

	public function new() {}

	public function at(i:Int):T return list[i];

	public function put(i:Int, v:T):Shelf<T> {
		list[i] = v;
		return this;
	}
}

class Board {
	public var cells = [1, 2];
	public var rows:Array<Array<Int>> = [[1], [2, 3]];
	public var parts:Array<Float> = [];
	public var truths:Array<Bool>;
	public var names:Array<String> = [];
	public var row:Row;
	public var next:Board;
	public static var last:Array<Int> = [];

	public function new() {
		truths = [];
		row = {cells: [1], names: ["a"], parts: [0.5], truths: [true]};
	}

	public function sum(n:Int):Int {
		var s:Int = 0;
		for (i in 0...n)
			s += cells[i];
		return s;
	}

	public function grow():Void {
		cells[cells.length + 1] = 7;
		parts[2] = 2.5;
		truths[2] = true;
		names[2] = "z";
	}

	public function first() return parts[0];
}

abstract Meters(Float) from Float to Float {
	public function show():String return this + "m";
}

abstract Steps(Int) from Int {
	public inline function new(v:Int) this = v;
	public function show():String return "s" + this;
	@:op(A + B) static function add(a:Steps, b:Steps):Steps return new Steps(a.raw() + b.raw());
	public function raw():Int return this;
}

enum abstract Level(Int) {
	var Low = 0;
	var High = 1;
	public function show():String return switch (abstract) { case Low: "low"; case High: "high"; }
}

enum abstract Word(String) {
	var One = "one";
	var Two = "two";
}
