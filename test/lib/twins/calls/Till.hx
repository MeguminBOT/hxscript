package twins.calls;

/** Functions and constructors with arguments that may be left out. */
class Till {
	public static function made(a:Int, b:Float = 1.5, ?c:String, d:Bool = true):String return a + "," + b + "," + c + "," + d;
	public static function text(?a:Int, s:String = "s", ?o:Till):String return a + "," + s + "," + (o == null);
	public static function rest(a:Int, ...r:Int):String return a + ":" + [for (x in r) x].join(" ");
	public static var held:(Int, ?String) -> String = function(a, ?b) return a + "/" + b;
	public var n:Int;
	public var f:Float;
	public function new(n:Int, f:Float = 1.5) { this.n = n; this.f = f; }
	public function say(by:Int = 2, ?s:String):String return n + "*" + by + s;
	public function pick(?i:Int, s:String):String return i + s;
}
class Low extends Till { public function more(?a:Int, ?b:Bool):String return a + "" + b; }
class Skip { public var t:String; public function new(?i:Int, s:String = "d", ?b:Bool) t = i + s + b; }
class Rest { public var t:String; public function new(a:Int, ...r:String) t = a + r.toArray().join(""); }
class Bare { public var t:String = "bare"; public function new(?e:Kind) if (e != null) t += e; }
class Under extends Skip { public function new(?s:String) super(s); }
enum Kind { Nil; One(a:Int, ?b:String); }
