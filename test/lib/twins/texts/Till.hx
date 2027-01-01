package twins.texts;

/** Functions that say what they are asked. */
class Till {
	public static var log:Array<String> = [];
	public static function say(s:String):String { log.push(s); return s; }
	public static function num(n:Int):Int { log.push("" + n); return n; }
	public static function flush():String { var l = log.join(","); log = []; return l; }
	public static function none():Null<String> return null;
	public static function nothing():Null<Int> return null;
}

/** Types whose own text is asked. */
enum Shade {
	Ink;
	Fade(by:Int);
}

interface Spoken {}

class Worded implements Spoken {
	public function new() {}
}

class Telling {
	#if !cpp
	public static function toString():String return "mine";
	#end
}
