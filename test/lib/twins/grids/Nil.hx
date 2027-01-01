package twins.grids;

/** Has every kind of member, and each of them says something for null as well. */
abstract Nil(String) from String {
	public var long(get, never):Int;

	public function new(v:String) this = v;

	function get_long():Int return this == null ? -1 : this.length;

	public function said():String return this == null ? 'nothing' : this;

	public function with(k:Nil):String return said() + '/' + k.said();

	@:op(A + B) static function add(a:Nil, b:String):Nil return new Nil(a.said() + '+' + b);

	@:op(A - B) function less(b:Nil):String return said() + '-' + b.said();

	@:op(A < B) static function under(a:Nil, b:Nil):Bool return a.said() < b.said();

	@:op(A == B) static function same(a:Nil, b:Nil):Bool return a.said() == b.said();

	@:op(-A) function turned():String return 'minus ' + said();

	@:op(a.b) function named(name:String):String return said() + '.' + name;

	@:arrayAccess function at(i:Int):String return said() + i;

	@:to function toBool():Bool return this == null;

	@:to function toInt():Int return this == null ? 7 : this.length;

	public function iterator():Iterator<Int> return [1, 2, said().length].iterator();
}

enum Telling {
	Told(k:Nil);
}

/** Holds a null of it in every kind of member. */
class Kept {
	public static var none:Nil = null;
	public static var st = none;

	public var fd = none;
	public var typed:Nil;

	public function new() {}

	public function give() return typed;

	public static function make() return none;

	public static function given():Nil return null;
}
