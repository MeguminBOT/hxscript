package twins.bounds;

/** A mark that is made of numbers and texts and shows how. */
abstract Mark(String) {
	inline function new(s:String) this = s;

	@:from static function ofInt(i:Int):Mark return new Mark("i" + i);

	@:from static function ofText(s:String):Mark return new Mark("t" + s);

	@:to function toFloat():Float return this.length + 0.5;

	public var size(get, never):Int;

	function get_size():Int return this.length;

	public function show():String return "<" + this + ">";

	@:op(A + B) static function add(a:Mark, b:Mark):Mark return new Mark(a.show() + b.show());
}

/** Something that shows itself. */
interface IShown {
	var tag:Mark;
	function shown(by:Mark, ?more:Mark):String;
}

/** Something that has a name. */
interface INamed {
	function named(?by:Mark):Mark;
}

/** A shelf of marks. */
class Shelf implements IShown implements INamed {
	public var marks:Array<Mark> = [];
	public var tag:Mark = "shelf";
	public var scale:Float = 1;
	public var last(get, set):Mark;
	public var count(get, never):Int;

	public function new() {}

	function get_last():Mark return marks[marks.length - 1];

	function set_last(m:Mark):Mark {
		marks.push(m);
		return m;
	}

	function get_count():Int return marks.length;

	public function put(m:Mark, times:Int = 1):Shelf {
		for (_ in 0...times)
			marks.push(m);
		return this;
	}

	public function first():Mark return marks[0];

	public function scaled(by:Float):Float return scale * by;

	public function shown(by:Mark, ?more:Mark):String return tag.show() + by.show() + (more == null ? "-" : more.show());

	public function named(?by:Mark):Mark return by == null ? tag : by;

	public function each(f:Mark->Void):Void for (m in marks) f(m);

	public function all(...more:Mark):String return [for (m in more) m.show()].join("");

	public inline function isNone():Bool return this == null;

	public var state(get, never):Mark;

	inline function get_state():Mark return this == null ? "none" : tag;
}

/** One above it. */
class Wide extends Shelf {
	public var wide:Mark = 8;

	override function put(m:Mark, times:Int = 2):Shelf return super.put(m, times);
}

typedef Shelfish = Shelf;

/** Something of any type. */
class Box<T> {
	public var value:T;

	public function new(value:T) this.value = value;

	public function get():T return value;

	public function set(v:T):Box<T> {
		value = v;
		return this;
	}
}

/** A class with a bound of its own. */
class Keeper<B:Shelf> {
	var held:B;

	public function new(held:B) this.held = held;

	public function fill():Int {
		held.put(1);
		held.put("a", 2);
		held.last = 7;
		return held.marks.length;
	}

	public function told():String return held.first().show() + held.last.show() + held.tag.size;

	public function same():B return held;
}

enum Leaning {
	Left;
	Right(by:Int);
}

/** Something that is put in order with others of its own type. */
interface IOrdered<T> {
	function before(other:T):Bool;
	function better(other:T):T;
}

/** A number that is put in order. */
class Num implements IOrdered<Num> {
	public var n:Mark;
	public var at:Int;

	public function new(at:Int) {
		this.at = at;
		n = at;
	}

	public function before(other:Num):Bool return at < other.at;

	public function better(other:Num):Num return before(other) ? other : this;
}

/** A chain of its own type. */
class Link<T:Link<T>> {
	public var next:T;
	public var mark:Mark = 1;

	public function new() {}

	public function then(next:T):T {
		this.next = next;
		next.mark = 2;
		return next;
	}

	public function marks():String return mark.show() + (next == null ? "" : next.marks());
}

class Ring extends Link<Ring> {
	public var own:Mark = "ring";
}
