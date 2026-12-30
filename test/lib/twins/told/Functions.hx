package twins.told;

import twins.told.Till;
import twins.told.Till.*;

/** Functions without types that an abstract has to choose by: Haxe tells an argument by its first use. */
class Functions {
	public static function reckoned():Void {
		Say.that(told(q -> q + 1));
		Say.that(told(q -> q + 1.5));
		Say.that(told(q -> 1.5 + q));
		Say.that(told(q -> 1 + q));
		Say.that(told(q -> q * 2));
		Say.that(told(q -> q * 2.5));
		Say.that(told(q -> 2.5 * q));
		Say.that(told(q -> q - 0.5));
		Say.that(told(q -> q / 2));
		Say.that(told(q -> q / 0.5));
		Say.that(told(q -> q % 2));
		Say.that(told(q -> q % 0.5));
		Say.that(told(q -> -q));
		Say.that(told(q -> ~q));
		Say.that(told(q -> q & 1));
		Say.that(told(q -> q << 1));
		Say.that(told(q -> q++));
		Say.that(told(q -> --q));
		Say.that(told(q -> (q + 1) * 0.5));
		Say.that(told(q -> (q) + 1.5));
	}

	public static function written():Void {
		Say.that(told(q -> q += 1));
		Say.that(told(q -> q += 0.5));
		Say.that(told(q -> q += "s"));
		Say.that(told(q -> q = 3));
		Say.that(told(q -> q = "t"));
		Say.that(told(q -> { q = 2.5; return q; }));
		Say.that(told(q -> { n = q; return q; }));
		Say.that(told(q -> { x = q; return q; }));
		Say.that(told(q -> { var r:Int = q; return r; }));
		Say.that(told(q -> { var r:Float = q; return r; }));
		Say.that(told(q -> { var r = q; return r + 1; }));
		Say.that(told(q -> { var r = q; r = 1.5; return r; }));
		Say.that(told(q -> n = q));
		Say.that(told(q -> x = q));
	}

	public static function compared():Void {
		Say.that(told(q -> q > 1));
		Say.that(told(q -> q > 1.5));
		Say.that(told(q -> 1.5 > q));
		Say.that(told(q -> q <= 1));
		Say.that(told(q -> q == 1));
		Say.that(told(q -> q == "a"));
		Say.that(told(q -> "a" == q));
		Say.that(told(q -> q != 1.5));
		Say.that(told(q -> q == true));
		Say.that(told(q -> q == names[0]));
		Say.that(told(q -> q == n ? "a" : "b"));
		Say.that(told(q -> if (q == "x") 1 else 2));
	}

	public static function texts():Void {
		Say.that(told(q -> q + "a"));
		Say.that(told(q -> "a" + q));
		Say.that(told(q -> '$q'));
		Say.that(told(q -> '${q}!'));
		Say.that(told(q -> 'a${q}b'));
		Say.that(told(q -> "a" + (q + 1)));
		Say.that(told(q -> q + names[0]));
	}

	public static function truths():Void {
		Say.that(told(q -> !q));
		Say.that(told(q -> q && true));
		Say.that(told(q -> true || q));
		Say.that(told(q -> q ? 1 : 2));
		Say.that(told(q -> if (q) "a" else "b"));
		Say.that(told(q -> { if (q) return 1; return 2; }));
		Say.that(told(function(q) { while (q) q = false; }));
		Say.that(told(function(q) { do {} while (q); }));
		Say.that(told(q -> !(q)));
	}

	public static function handedOn():Void {
		Say.that(told(q -> whole(q)));
		Say.that(told(q -> part(q)));
		Say.that(told(q -> text(q)));
		Say.that(told(q -> truth(q)));
		Say.that(told(q -> maybe(q)));
		Say.that(told(q -> Std.int(q)));
		Say.that(told(q -> Math.sqrt(q)));
		Say.that(told(q -> StringTools.trim(q)));
		Say.that(told(q -> whole((q))));
		Say.that(told(q -> whole(q + 1)));
		Say.that(told(q -> Till.whole(q)));
		Say.that(told(q -> { whole(q); }));
		Say.that(told(function(q) { text(q); }));
		Say.that(told(q -> names.indexOf(q)));
		Say.that(told(q -> names.join(q)));
		Say.that(told(q -> { names.remove(q); return 1; }));
	}

	public static function switched():Void {
		Say.that(told(q -> switch (q) { case 1: "a"; case _: "b"; }));
		Say.that(told(q -> switch (q) { case "a": 1; case _: 2; }));
		Say.that(told(q -> switch (q) { case 1 | 2: true; case _: false; }));
		Say.that(told(q -> switch (q) { case 1.5: true; case _: false; }));
		Say.that(told(q -> switch (q) { case true: 1; case false: 2; }));
		Say.that(told(q -> switch (q) { case -1: 1; case _: 2; }));
		Say.that(told(q -> switch (q) { case _ if (q > 1.5): 1; case _: 2; }));
	}

	public static function gathered():Void {
		Say.that(told(q -> [q, 1]));
		Say.that(told(q -> [1, q]));
		Say.that(told(q -> ["a", q]));
		Say.that(told(q -> names[q]));
		Say.that(told(q -> { var s = 0; for (i in 0...q) s += i; return s; }));
		Say.that(told(q -> [for (i in 0...q) i]));
		Say.that(told(q -> [q + 1]));
		Say.that(told(q -> [for (i in 0...2) q + 'a']));
		Say.that(told(q -> [q].length + q));
	}

	public static function inside():Void {
		Say.that(told(q -> { var f = () -> q + 1; return f(); }));
		Say.that(told(q -> { var f = function() return q == "a"; return f(); }));
		Say.that(told(q -> { { q > 1.5; } return 1; }));
		Say.that(told(q -> [for (i in 0...2) q * i]));
		Say.that(told(q -> { try whole(q) catch (e) 0; }));
		Say.that(told(q -> { return (q : Int); }));
		Say.that(told(q -> { var q2 = q; var q3 = q2; return q3 + 0.5; }));
		Say.that(told(q -> { for (q in 0...3) {} return q + 0.5; }));
		Say.that(told(q -> { var r = 1; r += q; return r; }));
		Say.that(told(q -> { var r = 1.5; r += q; return r; }));
		Say.that(told(q -> { var r = 1.5; r = q; return r; }));
	}

	public static function firstOfSeveral():Void {
		Say.that(told(q -> { whole(q); return q + 1.5; }));
		Say.that(told(q -> { open(q); return q + 1.5; }));
		Say.that(told(q -> { open(1); return q == 1.5; }));
		Say.that(told(q -> { if (q == null) return 1; return whole(q); }));
		Say.that(told(q -> { var t = Std.string(q); return q + 1; }));
		Say.that(told(q -> { same(q); return q + 0.5; }));
		Say.that(told(q -> same(q) + 1));
		Say.that(told(q -> { q > 1; return q / 2; }));
		Say.that(told(q -> { q + ""; return 1; }));
	}

	public static function answered():Void {
		Say.that(told((q:Int) -> q + 1));
		Say.that(told((q:Int) -> q + 1.5));
		Say.that(told((q:Int) -> q > 1));
		Say.that(told((q:Float) -> q > 1));
		Say.that(told((q:Float) -> q + 1));
		Say.that(told((q:String) -> q + 1));
		Say.that(told((q:String) -> q.length));
		Say.that(told((q:Int) -> "" + q));
		Say.that(told((q:Int) -> [q]));
		Say.that(told((q:String) -> [q]));
		Say.that(told(function(q:Int) { whole(q); }));
		Say.that(told(function(q:Int) return whole(q)));
		Say.that(told(function(q:Int) { if (q > 1) return "a"; return "b"; }));
		Say.that(told(function(q:Float) { var r = q > 1; return r; }));
		Say.that(told((q:Int) -> { var r = 1.5; r; }));
		Say.that(told((q:Int) -> Std.string(q)));
		Say.that(told((q:Int) -> Std.int(q)));
		Say.that(told((q:Int) -> names[q]));
		Say.that(told((q:Int) -> names.length));
		Say.that(told((q:String) -> names.indexOf(q) >= 0));
		Say.that(told((q:Bool) -> q ? 1 : 1.5));
		Say.that(told((q:Bool) -> q ? 1.5 : 1));
		Say.that(told((q:Int) -> q / 2));
		Say.that(told((q:Int) -> q * 2));
	}

	public static function typedAnswers():Void {
		Say.that(told(function(q):Int return q));
		Say.that(told(function(q):Float return q));
		Say.that(told(function(q):String return q));
		Say.that(told(function(q):Bool return q));
		Say.that(told(function(q):Void {}));
		Say.that(told(function(q):Float return q + 1));
		Say.that(told(function(q):String return "" + q));
		Say.that(told(function(q):Int { return q; }));
		Say.that(told(function(q):Float { var r = q; return r; }));
	}

	public static function ofTwo():Void {
		Say.that(both((a, b) -> a + b));
		Say.that(both((a, b) -> a * b));
		Say.that(both((a, b) -> a > b));
		Say.that(both((a, b) -> a - b));
		Say.that(both((a, b) -> a / b));
		Say.that(both((a, b) -> a + b + 0.5));
		Say.that(both((a, b) -> a + b + "s"));
		Say.that(both((a, b) -> '$a$b'));
		Say.that(both((a, b) -> a + 1.5 > b));
		Say.that(both((a, b) -> { whole(a); return a == b; }));
		Say.that(both((a, b) -> { text(b); return a == b; }));
		Say.that(both((a, b) -> names[a] + b));
		Say.that(both((a, b) -> a + names[b]));
		Say.that(both((a, b) -> { a = b; return b + 1.5; }));
		Say.that(both((a:Int, b) -> a == b));
		Say.that(both((a:Float, b) -> a < b));
		Say.that(both((a, b:String) -> a == b));
		Say.that(both((a, b:Int) -> a + b));
	}
}
