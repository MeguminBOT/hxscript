package twins.classes;

/** Classes over classes, with interfaces, statics and default arguments. */
class Till {
	public static var log:String = "";
	public var a:Int = 1;
	public var b:String = say("b");
	public var c:Array<Int>;
	public static function say(s:String):String { log += s; return s; }
	@:aside public static function begin():Void log = "";
	public static function read(m:Mid):String return m.a + m.b + m.tell();
	public function new(a:Int) { say("T"); this.a = a; c = [a]; init(); }
	function init():Void say("i");
	public function tell():String return "Till" + a;
	public function same(o:Till):Bool return o == this;
	public function chain():Till { a++; return this; }
	public function call():String return tell() + "!";
	public static function make(kind:Int):Till return switch (kind) { case 0: new Till(1); case 1: new Mid(2); case _: new Low(3, "x"); };
	public function toString():String return "T(" + a + ")";
}
class Mid extends Till {
	public var d:Int = 7;
	public var e:String = Till.say("e");
	public function new(a:Int) { Till.say("m"); super(a * 2); Till.say("M"); d += a; }
	override function init():Void { super.init(); Till.say("I"); }
	override public function tell():String return "Mid" + d + super.tell();
	override public function chain():Mid { super.chain(); d++; return this; }
	public function only():Int return d;
}
class Low extends Mid {
	var f:String;
	public function new(a:Int, f:String) { this.f = f; super(a + 1); Till.say("L"); }
	override public function tell():String return "Low" + f + super.tell();
	public function grand():String return super.call();
	override function init():Void { super.init(); Till.say(f == null ? "null" : f); }
}
abstract class Shape { public var n:Int = 2; public function new() {} public abstract function area():Int; public function twice():Int return area() * 2; }
class Sq extends Shape { var w:Int; public function new(w:Int) { super(); this.w = w; } public function area():Int return w * w; }
interface Can { function can():String; }
interface More extends Can { function more(n:Int):Int; }
class Doer implements More { public function new() {} public function can():String return "can"; public function more(n:Int):Int return n + 1; }
class Doer2 extends Doer { override public function can():String return "2" + super.can(); }
class Counted { public static var count = 0; public static final list:Array<Counted> = []; public final id:Int; public function new() { id = count++; list.push(this); } public static function clear() { count = 0; list.resize(0); } }
class Tree { public var kids:Array<Tree> = []; public var up:Tree; public var v:Int; public function new(v:Int, ?up:Tree) { this.v = v; this.up = up; if (up != null) up.kids.push(this); } public function sum():Int { var s = v; for (k in kids) s += k.sum(); return s; } public function depth():Int return up == null ? 0 : up.depth() + 1; }
