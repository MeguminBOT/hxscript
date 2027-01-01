package twins.brought;

import twins.brought.Types;

/** Has a function for each kind of value. */
class ForTypes {
	public static function called(p:Plain, n:Int):String return 'plain ${p.side} $n';

	public static function calledFreely(p:Plain, ?n:Int, s = 's'):String return 'plain $n $s';

	public static function calledAble(p:Able, n:Int):String return 'able ${p.side} $n';

	public static function calledUpon(p:Upon, n:Int):String return 'upon $n';

	public static function calledHost(p:HostBase, n:Int):String return 'host $n';

	public static function calledHue(p:Hue, n:Int):String return 'hue $p $n';

	public static function calledRank(p:Rank, n:Int):String return 'rank $p $n';

	public static function calledWeight(p:Weight, n:Int):String return 'weight $n';

	public static function calledPack(p:Pack, n:Int):String return 'pack ${p.side} $n';

	public static function calledClass(p:Class<Dynamic>, n:Int):String return 'class $n';

	public static function calledPlains(p:Class<Plain>, n:Int):String return 'plains $n';

	public static function calledEnum(p:Enum<Dynamic>, n:Int):String return 'enum $n';

	public static function calledList(p:Array<Int>, n:Int):String return 'list ${p.length} $n';

	public static function calledMap(p:Map<String, Int>, n:Int):String return 'map $n';

	public static function calledText(p:String, n:Int):String return 'text $p $n';

	public static function calledInt(p:Int, n:Int):String return 'int ${p + n}';

	public static function calledFloat(p:Float, n:Int):String return 'float ${p + n}';

	public static function calledBool(p:Bool, n:Int):String return 'bool $p $n';

	public static function calledFunction(p:Int->Int, n:Int):String return 'function ${p(n)}';

	public static function calledAny(p:Dynamic, n:Int):String return 'any $n';

	public static function calledOf<T>(p:T, n:Int):String return 'of $n';

	public static function calledBox<T>(p:Box<T>, v:T):String return 'box $v';

	public static function calledTied(p:Tied, n:Int):String return 'tied by name ${p == null} $n';

	public static function several(p:Plain, n:Int):String return 'several plain $n';
}

/** Has one of them for a class below. */
class ForBelow {
	public static function several(p:Below, n:Int):String return 'several below $n';
}

/** Takes anything. Haxe asks a function that takes `Dynamic` before what a value has itself that is declared so. */
class ForAnything {
	public static function shownAny(p:Dynamic, n:Int):String return 'any $n';

	public static function shownOf<T>(p:T, n:Int):String return 'of $n';

	public static function shownNull<T>(p:Null<T>, n:Int):String return 'null $n';

	public static function shownText(p:String, n:Int):String return 'text $n';

	public static function kind(p:Plain, n:Int):String return 'first $n';

	public static function kindOf(p:Plain, n:Int):String return 'first $n';

	public static function kindBy(p:Plain, n:Int):String return 'first $n';
}

/** Has functions that a `using` may not bring, and one that it brings here only. */
class Withheld {
	@:noUsing public static function kind(p:Plain, n:Int):String return 'last $n';

	static function kindOf(p:Plain, n:Int):String return 'last $n';

	@:allow(twins.brought) static function kindBy(p:Plain, n:Int):String return 'last $n';
}

/** What the declarations of some types bring along. */
class Bound {
	public static function tied(p:Tied, n:Int):String return 'tied ${p == null} $n';

	public static function corded(p:Cord, n:Int):String return 'corded $p $n';

	public static function roped(p:Rope, n:Int):String return 'roped ${p.length} $n';

	public static function ropedOrNot(p:Rope, n:Int):String return 'roped ${p == null} $n';

	public static function worded(p:Word, n:Int):String return 'worded $p $n';

	public static function tying(p:Tying, n:Int):String return 'tying ${p == null} $n';

	public static function ownly(p:Both, n:Int):String return 'brought $n';

	public static function also(p:Both, n:Int):String return 'also ${p == null} $n';

	public static function sacked<T>(p:Sack<T>, n:Int):String return 'sacked ${p == null} $n';

	public static function sorted<T>(p:Sort<T>, n:Int):String return 'sorted $p $n';
}
