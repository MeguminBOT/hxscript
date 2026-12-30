/** Functions of the host that a call may leave out an argument of in the middle, each telling what it was given. */
class HostSparing {
	public var told:String = "";

	public function new(?by:() -> Void, ?name:String, ?row:Map<String, Int>, ?n:Int) {
		told = 'by ${by != null} name $name row ${row != null} n $n';
	}

	public static function made(?type:Class<HostBase>, ?by:() -> HostBase, again:Bool = false, alive:Bool = true):String {
		return 'type ${type != null} by ${by == null ? -1 : by().kept} again $again alive $alive';
	}

	public static function drawn(?style:HostSparingStyle, ?name:String, ?by:Float):String {
		return 'style ${style == null ? -1 : style.width} name $name by ${by != null && by > 1.25}';
	}

	public static function opened(?options:{?loud:Bool, ?size:Int}, ?name:String, ?n:Int):String {
		return 'options ${options == null ? -1 : options.size} name $name n $n';
	}

	public static function named(?names:Map<String, Int>, ?row:Array<Int>, ?n:Int):String {
		return 'names ${names == null ? -1 : names.get("a")} row ${row == null ? -1 : row.length} n $n';
	}

	public static function chosen(?axes:HostAxes, ?name:String, ?isLast:Bool):String {
		return 'axes ${axes == null ? -1 : (axes : Int)} name $name last $isLast';
	}

	public static function placed(?at:HostVec, ?on:HostItem, ?name:String):String {
		return 'at ${at != null && at.x > 2} on ${on == null ? -1 : on.n} name $name';
	}

	public static function called(?first:Int -> Int, ?name:String, ?last:() -> Int):String {
		return 'first ${first == null ? -1 : first(1)} name $name last ${last == null ? -1 : last()}';
	}

	public static function ways(?kind:Enum<HostSparingWay>, ?way:HostSparingWay, ?type:Class<HostItem>, ?n:Int):String {
		return 'kind ${kind != null} way ${way == null ? "none" : way.getName()} type ${type != null} n $n';
	}

	public static function first<T:HostItem>(?one:T, ?rate:Float, ?by:T -> Int, ?name:String):String {
		return 'one ${one == null ? -1 : one.n} rate ${rate != null && rate > 0.25} by ${by == null || one == null ? -1 : by(one)} name $name';
	}

	public function drawnBy(?style:HostSparingStyle, ?by:() -> Int, ?names:Array<String>, ?n:Int):String {
		return 'style ${style == null ? -1 : style.width} by ${by == null ? -1 : by()} names ${names == null ? -1 : names.length} n $n';
	}
}

/** How something is drawn. */
typedef HostSparingStyle = {
	var width:Int;
	var ?color:Int;
}

enum HostSparingWay {
	Straight;
	Around(n:Int);
}

/** A group that makes its members, as those of a game library do. */
class HostSparingGroup<T:HostBase> {
	public var members:Array<T> = [];
	public var told:String = "";

	public function new() {}

	public function recycle(?type:Class<T>, ?by:() -> T, again:Bool = false, alive:Bool = true):T {
		var one:T = by != null ? by() : type == null ? null : Type.createInstance(type, []);
		members.push(one);
		told = 'type ${type != null} by ${by != null} again $again alive $alive';
		return one;
	}
}

/** A class whose constructor may be given one of what its type parameter stands for, or not. */
class HostSparingOf<T:HostItem> {
	public var told:String;

	public function new(?one:T, ?rate:Float, ?by:T -> Int, ?name:String) {
		told = 'one ${one == null ? -1 : one.n} rate ${rate != null && rate > 0.25} by ${by == null || one == null ? -1 : by(one)} name $name';
	}
}
