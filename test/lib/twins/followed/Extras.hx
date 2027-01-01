package twins.followed;

import twins.followed.Holders;

/** Brings functions for whole numbers that are named like those the types they are for have themselves. */
class Extras {
	public static function push(l:Array<Int>, q:Int):Int return 7;

	public static function pop(l:Array<Int>):Int return 7;

	public static function map(l:Array<Int>, f:Int->Int):Array<Int> return l;

	public static function indexOf(l:Array<Int>, q:Int):Int return 7;

	public static function set(m:Map<String, Int>, k:String, v:Int):Void {}

	public static function get(m:Map<String, Int>, k:String):Int return 7;

	public static function add(l:List<Int>, q:Int):Void {}

	public static function first(l:List<Int>):Int return 7;

	public static function put(h:Holder<Int>, q:Int):Void {}

	public static function take(h:Holder<Int>):Int return 7;

	public static function each(h:Holder<Int>, f:Int->Void):Void {}
}
