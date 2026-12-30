package twins.inlined;

/** A tree of which every branch may be null, as those of `haxe.ds.BalancedTree`: its inline methods run without an object too. */
class Branch<T> {
	public static var asked:Int = 0;

	public var left:Branch<T>;
	public var right:Branch<T>;
	public var value:T;

	public var depth(get, never):Int;
	public var label(get, set):String;

	var own:Int;
	var named:String = "own";

	public function new(left:Branch<T>, value:T, right:Branch<T>) {
		this.left = left;
		this.value = value;
		this.right = right;
		own = (left.height() > right.height() ? left.height() : right.height()) + 1;
	}

	public inline function height():Int return this == null ? 0 : own;

	inline function get_depth():Int return this == null ? -1 : own * 10;

	inline function get_label():String return if (this != null) named else "none";

	inline function set_label(v:String):String {
		if (this != null)
			named = v;
		return v;
	}

	public inline function three():Int return 3;

	public inline function me():Branch<T> return this;

	public inline function orElse(other:Branch<T>):Branch<T> return this ?? other;

	public inline function leftHeight():Null<Int> return this?.left.height();

	public inline function twice():Int return height() * 2;

	public inline function twiceByThis():Int return this.height() * 2;

	public inline function deeper():Int return depth - 1;

	public inline function plus(by:Int = 4, ?name:String):String return height() + by + (name ?? "-");

	public inline function counted():Int {
		asked++;
		return this == null ? -asked : asked;
	}

	public inline function ifThere(f:Branch<T>->Void):Bool {
		if (this == null)
			return false;
		f(this);
		return true;
	}

	public inline function all(out:Array<T>):Array<T> {
		collect(this, out);
		return out;
	}

	public extern inline function weight():Int return this == null ? 0 : 7;

	public inline function name(own:String = "mine"):String return this == null ? own : named + own;

	static function collect<T>(from:Branch<T>, out:Array<T>):Void {
		if (from == null)
			return;
		collect(from.left, out);
		out.push(from.value);
		collect(from.right, out);
	}
}

/** One that has inline methods of its own, which ask those above. */
class Twig extends Branch<String> {
	public function new(value:String) super(null, value, null);

	public inline function heightAndOne():Int return height() + 1;

	public inline function said():String return this == null ? "no twig" : value + height();
}

/** Something underneath which a branch lies. */
@:forward
abstract Grove(Branch<Int>) from Branch<Int> to Branch<Int> {
	public inline function new(b:Branch<Int>) this = b;

	public inline function trees():Int return this.height() + 100;
}

/** One that does something before it asks the object for anything. */
class Said {
	public static var log:Array<String> = [];

	public var size:Int = 5;

	public function new() {}

	public inline function first():Int {
		log.push("first");
		return this == null ? 1 : size;
	}

	public inline function told(by:Int):Int {
		log.push("told " + by);
		return by + 1;
	}

	public inline function cleared():Int {
		log.push("cleared");
		size = 0;
		return 1;
	}

	public function plain():Int return size;
}
