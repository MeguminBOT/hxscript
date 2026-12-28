package twins.overflow;

/** Functions and fields for whole numbers. */
class Till { public static function f(p:Int):Int return p; public static function g(p:Int):String return p + "|" + (p + 1); }
enum Kind { Nil; One(n:Int); Two(a:Int, s:String); }
class Holds { public static var all:Int = 1; public var n:Int = 3; public function new() {} public function up():Int { n = n + 3; return n * 3; } }
