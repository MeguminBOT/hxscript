package twins.grids;

/** Takes a number, a text or a truth value, and says as what it was given. */
abstract One(String) {
	public function new(said:String) this = said;

	@:from static function ofWhole(v:Int):One return new One('Int $v');

	@:from static function ofPart(v:Float):One return new One('Float $v');

	@:from static function ofText(v:String):One return new One('String $v');

	@:from static function ofTruth(v:Bool):One return new One('Bool $v');

	@:op(A + B) static function add(a:One, b:One):One return new One(a.said() + ' and ' + b.said());

	public function said():String return this == null ? 'nothing' : this;
}

/** Takes a list. */
abstract Many(String) {
	function new(said:String) this = said;

	@:from static function ofWholes(v:Array<Int>):Many return new Many('Int $v');

	@:from static function ofParts(v:Array<Float>):Many return new Many('Float $v');

	@:from static function ofTexts(v:Array<String>):Many return new Many('String $v');

	public function said():String return this;
}

/** Takes a map. */
abstract Chart(String) {
	function new(said:String) this = said;

	@:from static function ofWholes(v:Map<String, Int>):Chart return new Chart('Int ${v['k']}');

	@:from static function ofParts(v:Map<String, Float>):Chart return new Chart('Float ${v['k']}');

	public function said():String return this;
}

/** Takes a structure. */
abstract Box(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:{x:Int}):Box return new Box('Int ${v.x}');

	@:from static function ofPart(v:{x:Float}):Box return new Box('Float ${v.x}');

	public function said():String return this;
}

/** Takes a function. */
abstract Maker(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:Void->Int):Maker return new Maker('Int ${v()}');

	@:from static function ofPart(v:Void->Float):Maker return new Maker('Float ${v()}');

	public function said():String return this;
}

/** Has numbers with a part in every kind of member. All of them are whole when they are read. */
class Held {
	public static var fixed:Float = 1;
	public static var first = 0.5;

	public var part:Float = 1;
	public var began = 0.5;
	public var got(get, never):Float;

	public function new() {
		began = 1;
		first = 1;
	}

	function get_got():Float return 1;

	public function gives():Float return 1;

	public function untold() return part;

	public static function makes():Float return 1;

	public static function same<T>(v:T):T return v;
}

/** Has every kind of member that is declared as `One`. */
class Keep {
	public static var it:Keep = new Keep('');
	public static var s:One;

	public var k:One;
	public var p(default, set):One;
	public var call:One->String = k -> k.said();

	public function new(k:One) this.k = k;

	function set_p(v:One):One return p = v;

	public function take(k:One):String return k.said();
}

/** The same with a type parameter. */
class Holder<T> {
	public var v:T;

	public function new(v:T) this.v = v;

	public function swap(v:T):T {
		var was:T = this.v;
		this.v = v;
		return was;
	}
}

@:structInit
class Shaped {
	public var k:One;
	public var other:One = '';
}

interface Taking {
	function take(k:One):String;
}

class Taker implements Taking {
	public function new() {}

	public function take(k:One):String return k.said();
}

enum Tag {
	Tag(k:One);
	Tags(l:Array<One>);
}

abstract Shelf(Array<String>) {
	public function new() this = [];

	@:arrayAccess function at(k:One):String return k.said();

	@:arrayAccess function put(i:Int, k:One):One {
		this[i] = k.said();
		return k;
	}

	public function first():String return this[0];
}

/** Says only as what it was given, so that one of it equals another that was given the same kind of value. */
abstract Kind(String) {
	public function new(said:String) this = said;

	@:from static function ofWhole(v:Int):Kind return new Kind('Int');

	@:from static function ofPart(v:Float):Kind return new Kind('Float');

	@:from static function ofText(v:String):Kind return new Kind('String');

	@:from static function ofTruth(v:Bool):Kind return new Kind('Bool');

	public function said():String return this;

	/** @return One of each. */
	public static function all():Array<Kind> return [for (name in ['Int', 'Float', 'String', 'Bool']) new Kind(name)];
}
