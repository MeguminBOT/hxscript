package twins.access;

import haxe.PosInfos;

/** Functions that are told where the call is written. */
class Told {
	public var made:String;

	public function new(?p:PosInfos) {
		made = named(p);
	}

	/** @return What a position says, or that there is none. */
	public static function named(p:Null<PosInfos>):String {
		return p == null ? 'none' : p.className.split('.').pop() + ' ' + p.methodName;
	}

	public static function alone(?p:PosInfos):String {
		return named(p);
	}

	public static function last(a:Int, ?p:PosInfos):String {
		return a + ' ' + named(p);
	}

	public static function afterOne(a:Int, ?b:Int, ?p:PosInfos):String {
		return a + ' ' + b + ' ' + named(p);
	}

	public static function first(?p:PosInfos, ?s:String):String {
		return named(p) + ' ' + s;
	}

	public static function given(a:Int = 3, ?p:PosInfos):String {
		return a + ' ' + named(p);
	}

	public function ofObject(?p:PosInfos):String {
		return named(p);
	}

	public static function calling(f:Void->String):String {
		return f();
	}
}

/** The same with a constructor and a function from above. */
class ToldToo extends Told {
	public function new() {
		super();
	}

	public function here():String {
		return ofObject();
	}
}
