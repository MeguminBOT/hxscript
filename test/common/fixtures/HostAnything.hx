/** Places of the host declared `Any`, each beside one declared `Dynamic`. */
class HostAnything {
	public static var held:Any = "h";
	public static var heldLoose:Dynamic = "h";

	public var any:Any;
	public var loose:Dynamic;

	public function new(?any:Any, ?loose:Dynamic) {
		this.any = any;
		this.loose = loose;
	}

	public static function tell(v:Any):String {
		return Std.string(v);
	}

	public static function tellLoose(v:Dynamic):String {
		return Std.string(v);
	}

	public static function give(v:Dynamic):Any {
		return v;
	}

	public static function giveLoose(v:Dynamic):Dynamic {
		return v;
	}

	public static function texts():Array<Any> {
		return ["a", "b"];
	}

	public static function both(?v:Any, ?w:Dynamic):String {
		return Std.string(v) + "," + Std.string(w);
	}

	public static function joined(list:Array<Any>):String {
		return list.join("+");
	}

	public static function gathered(...all:Any):String {
		return all.toArray().join("+");
	}

	public static function asked(f:Any->String):String {
		return f("q");
	}

	public static function made(f:Int->Any):String {
		return Std.string(f(3));
	}

	public static function madeLoose(f:Int->Dynamic):String {
		return Std.string(f(3));
	}

	public function keep(v:Any):HostAnything {
		any = v;
		return this;
	}

	public function keepLoose(v:Dynamic):HostAnything {
		loose = v;
		return this;
	}

	public function told():String {
		return Std.string(any) + "," + Std.string(loose);
	}
}
