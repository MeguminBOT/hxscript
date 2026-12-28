package twins.functions;

/** Functions that take and give functions. */
class Till {
	public var n:Int = 10;
	public var f:Int->Int = null;
	public var g = (a:Int) -> a * 3;
	public dynamic function swap(a:Int):Int return a + 1;
	public static dynamic function sswap(a:Int):Int return a + 2;
	public static var made:Int = 0;
	public var on:Array<Int->Void> = [];
	public function new(?n:Int) { if (n != null) this.n = n; made++; }
	public function add(a:Int):Int return n + a;
	public function opt(a:Int, ?b:Int, c:Int = 3):String return a + "," + b + "," + c;
	public function rest(a:Int, ...r:Int):Int { var s = a; for (x in r) s += x; return s; }
	public static function twice(a:Int):Int return a * 2;
	public static function sopt(?a:String, b:Bool = true, ?c:Float):String return a + "," + b + "," + c;
	public static function apply(f:Int->Int, v:Int):Int return f(v);
	public static function all(l:Array<Int->Int>, v:Int):String return [for (f in l) f(v)].join(",");
	public static function adder(by:Int):Int->Int return v -> v + by;
	public static function counter():()->Int { var n = 0; return () -> ++n; }
	public static function pair():{inc:()->Int, get:()->Int} { var n = 0; return {inc: () -> n += 2, get: () -> n}; }
	public static function late(f:(Int, ?Int)->String):String return f(1) + f(1, 2);
	public static function curry(f:(Int, Int)->Int):Int->(Int->Int) return a -> b -> f(a, b);
	public static function none(f:()->Void):Int { f(); return made; }
	public static function str(f:String->String, s:String):String return f(s);
	public static function gen<T>(f:T->T, v:T):T return f(f(v));
	public function bump():Int->Int { return v -> { n += v; return n; }; }
	public function me():Till return this;
	public function fire(v:Int):Void for (f in on) f(v);
}
class Low extends Till {
	override public function add(a:Int):Int return super.add(a) * 2;
	public function both():String { var g = add; return super.add(1) + "," + g(1); }
	public function inner():Int->Int { var s = super.add(2); return v -> s + add(v); }
}
