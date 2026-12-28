package twins.ways;

import twins.ways.Till;

/** Maps where an abstract takes them in several ways. */
class Maps {
	public static function fromInts():Void {
		Say.that({ var z:InMap0 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap0 = Till.map; z.tell(); });
		Say.that({ var z:InMap0 = new Map(); z.tell(); });
		Say.that({ var z:InMap1 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap1 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap1 = Till.map; z.tell(); });
		Say.that({ var z:InMap1 = new Map(); z.tell(); });
		Say.that({ var z:InMap2 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap2 = Till.map; z.tell(); });
		Say.that({ var z:InMap2 = new Map(); z.tell(); });
		Say.that({ var z:InMap3 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap3 = Till.map; z.tell(); });
		Say.that({ var z:InMap3 = new Map(); z.tell(); });
	}

	public static function fromFloats():Void {
		Say.that({ var z:InMap4 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap4 = Till.map; z.tell(); });
		Say.that({ var z:InMap4 = new Map(); z.tell(); });
		Say.that({ var z:InMap5 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap5 = new Map(); z.tell(); });
		Say.that({ var z:InMap6 = new Map(); z.tell(); });
		Say.that({ var z:InMap7 = new Map(); z.tell(); });
	}

	public static function fromByNumber():Void {
		Say.that({ var z:InMap8 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap8 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap8 = Till.map; z.tell(); });
		Say.that({ var z:InMap8 = new Map(); z.tell(); });
		Say.that({ var z:InMap9 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap9 = new Map(); z.tell(); });
		Say.that({ var z:InMap10 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap10 = new Map(); z.tell(); });
		Say.that({ var z:InMap11 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap11 = new Map(); z.tell(); });
	}

	public static function besideInterface():Void {
		Say.that({ var z:InMap12 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap12 = Till.map; z.tell(); });
		Say.that({ var z:InMap12 = new Map(); z.tell(); });
		Say.that({ var z:InMap13 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap13 = Till.map; z.tell(); });
		Say.that({ var z:InMap13 = new Map(); z.tell(); });
		Say.that({ var z:InMap14 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap14 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap14 = Till.map; z.tell(); });
		Say.that({ var z:InMap14 = new Map(); z.tell(); });
	}

	public static function fromInterface():Void {
		Say.that({ var z:InMap15 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap15 = Till.map; z.tell(); });
	}

	public static function byInts():Void {
		Say.that({ var z:InMap16 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap16 = Till.map; z.tell(); });
		Say.that({ var z:InMap16 = new Map(); z.tell(); });
		Say.that({ var z:InMap17 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap17 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap17 = Till.map; z.tell(); });
		Say.that({ var z:InMap17 = new Map(); z.tell(); });
		Say.that({ var z:InMap18 = ["a" => 1]; z.tell(); });
		Say.that({ var z:InMap18 = Till.map; z.tell(); });
		Say.that({ var z:InMap18 = new Map(); z.tell(); });
	}

	public static function byFloats():Void {
		Say.that({ var z:InMap19 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap19 = new Map(); z.tell(); });
		Say.that({ var z:InMap20 = new Map(); z.tell(); });
	}

	public static function byByNumber():Void {
		Say.that({ var z:InMap21 = [1 => 2]; z.tell(); });
		Say.that({ var z:InMap21 = new Map(); z.tell(); });
	}
}

abstract InMap0(Dynamic) from Map<String, Int> { @:from static function via(v:Map<String, Float>):InMap0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap1(Dynamic) from Map<String, Int> { @:from static function via(v:Map<Int, Int>):InMap1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap2(Dynamic) from Map<String, Int> { @:from static function via(v:haxe.Constraints.IMap<String, Int>):InMap2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap3(Dynamic) from Map<String, Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap4(Dynamic) from Map<String, Float> { @:from static function via(v:Map<String, Int>):InMap4 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap5(Dynamic) from Map<String, Float> { @:from static function via(v:Map<Int, Int>):InMap5 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap6(Dynamic) from Map<String, Float> { @:from static function via(v:haxe.Constraints.IMap<String, Int>):InMap6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap7(Dynamic) from Map<String, Float> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap8(Dynamic) from Map<Int, Int> { @:from static function via(v:Map<String, Int>):InMap8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap9(Dynamic) from Map<Int, Int> { @:from static function via(v:Map<String, Float>):InMap9 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap10(Dynamic) from Map<Int, Int> { @:from static function via(v:haxe.Constraints.IMap<String, Int>):InMap10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap11(Dynamic) from Map<Int, Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap12(Dynamic) from haxe.Constraints.IMap<String, Int> { @:from static function via(v:Map<String, Int>):InMap12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap13(Dynamic) from haxe.Constraints.IMap<String, Int> { @:from static function via(v:Map<String, Float>):InMap13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap14(Dynamic) from haxe.Constraints.IMap<String, Int> { @:from static function via(v:Map<Int, Int>):InMap14 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap15(Dynamic) from haxe.Constraints.IMap<String, Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InMap16(Dynamic) { @:from static function one(v:Map<String, Int>):InMap16 return cast "one"; @:from static function two(v:Map<String, Float>):InMap16 return cast "two"; public function tell():String return this; }
abstract InMap17(Dynamic) { @:from static function one(v:Map<String, Int>):InMap17 return cast "one"; @:from static function two(v:Map<Int, Int>):InMap17 return cast "two"; public function tell():String return this; }
abstract InMap18(Dynamic) { @:from static function one(v:Map<String, Int>):InMap18 return cast "one"; @:from static function two(v:haxe.Constraints.IMap<String, Int>):InMap18 return cast "two"; public function tell():String return this; }
abstract InMap19(Dynamic) { @:from static function one(v:Map<String, Float>):InMap19 return cast "one"; @:from static function two(v:Map<Int, Int>):InMap19 return cast "two"; public function tell():String return this; }
abstract InMap20(Dynamic) { @:from static function one(v:Map<String, Float>):InMap20 return cast "one"; @:from static function two(v:haxe.Constraints.IMap<String, Int>):InMap20 return cast "two"; public function tell():String return this; }
abstract InMap21(Dynamic) { @:from static function one(v:Map<Int, Int>):InMap21 return cast "one"; @:from static function two(v:haxe.Constraints.IMap<String, Int>):InMap21 return cast "two"; public function tell():String return this; }
