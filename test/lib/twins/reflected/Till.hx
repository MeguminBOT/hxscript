package twins.reflected;

/** Types to ask about. */
class Till { public static function any(v:Dynamic):Dynamic return v; public var n:Int = 1; public var s:String; public function new() {} public function go(a:Int):Int return a + n; public static function st(a:Int):Int return a; }
class Low extends Till { public var more:Float = 2.5; }
interface Can { public function can():String; }
class Does implements Can { public function new() {} public function can():String return "can"; }
enum Kind { Nil; One(n:Int); Two(a:Int, s:String); }
typedef Pair = { var a:Int; @:optional var b:String; }
