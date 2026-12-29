package twins.handed;

class Place {
	public var x:Int;
	public var y:Float = 1.5;
	public var name:String = "place";

	public function new(x:Int) this.x = x;

	public function plus(n:Int):Int return x + n;
}

class Row {
	var count:Int;

	public function new(count:Int) this.count = count;

	public function iterator():Iterator<Int> return new Steps(count);
}

class Steps {
	var left:Int;

	public function new(left:Int) this.left = left;

	public function hasNext():Bool return left > 0;

	public function next():Int return left--;
}

class Trouble {
	var what:String;

	public function new(what:String) this.what = what;

	public function toString():String return "trouble " + what;
}

abstract Cents(Int) from Int to Int {
	public inline function new(n:Int) this = n;

	@:to function asText():String return "c" + this;

	@:to function asFlag():Bool return this > 3;

	@:to function asList():Iterable<Int> return [this, this];
}

enum abstract Grade(Int) to Int {
	var Low = 1;
	var High = 9;

	@:to function asText():String return "grade" + this;
}
