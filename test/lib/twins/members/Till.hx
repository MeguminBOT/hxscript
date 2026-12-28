package twins.members;

/** Classes, an enum and an abstract of another module. */
class Till {}
enum Kind { Nil; One(n:Int); Two(a:Int, s:String); }
class Node {
	public static var made:Int = 0;
	public var i:Int;
	public var f:Float;
	public var s:String;
	public var list:Array<Int>;
	public var prop(get, set):Int;
	var under:Int = 3;
	function get_prop():Int return under + 1;
	function set_prop(v:Int):Int { under = v * 2; return v; }
	public function new(i:Int, f:Float = 1.5) { this.i = i; this.f = f; s = "n" + i; list = [i, 1, 2, 3]; made++; }
	public function sum(by:Int):Int return i + by;
	public function half():Float return f / 2;
	public function tell():String return "Node" + i;
}
class Leaf extends Node {
	var more:Int = 2;
	override public function sum(by:Int):Int { more++; return super.sum(by) * more; }
	override public function tell():String return "Leaf" + more + super.tell();
}
abstract Pt(Int) from Int to Int {
	public inline function new(v:Int) this = v;
	public function twice():Int return this * 2;
	@:op(A + B) public function add(b:Pt):Pt return new Pt(this + (b : Int) + 1);
	@:op(A * B) static function by(a:Pt, b:Int):Pt return new Pt((a : Int) * b);
}
