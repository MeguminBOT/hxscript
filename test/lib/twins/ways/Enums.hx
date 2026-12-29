package twins.ways;

import twins.ways.Till;

/** Values of enums where an abstract takes them in several ways. */
class Enums {
	public static function fromPlain():Void {
		Say.that({ var z:InEnum0 = Left; z.tell(); });
		Say.that({ var z:InEnum0 = Some(1); z.tell(); });
		Say.that({ var z:InEnum0 = None; z.tell(); });
		Say.that({ var z:InEnum0 = Till.side; z.tell(); });
		Say.that({ var z:InEnum1 = Left; z.tell(); });
		Say.that({ var z:InEnum1 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum1 = None; z.tell(); });
		Say.that({ var z:InEnum1 = Till.side; z.tell(); });
		Say.that({ var z:InEnum2 = Left; z.tell(); });
		Say.that({ var z:InEnum2 = Some(1); z.tell(); });
		Say.that({ var z:InEnum2 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum2 = None; z.tell(); });
		Say.that({ var z:InEnum2 = Till.side; z.tell(); });
		Say.that({ var z:InEnum3 = Left; z.tell(); });
		Say.that({ var z:InEnum3 = Till.side; z.tell(); });
	}

	public static function fromInts():Void {
		Say.that({ var z:InEnum4 = Left; z.tell(); });
		Say.that({ var z:InEnum4 = Some(1); z.tell(); });
		Say.that({ var z:InEnum4 = None; z.tell(); });
		Say.that({ var z:InEnum4 = Till.side; z.tell(); });
		Say.that({ var z:InEnum5 = Some(1); z.tell(); });
		Say.that({ var z:InEnum5 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum5 = None; z.tell(); });
		Say.that({ var z:InEnum6 = Left; z.tell(); });
		Say.that({ var z:InEnum6 = Some(1); z.tell(); });
		Say.that({ var z:InEnum6 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum6 = None; z.tell(); });
		Say.that({ var z:InEnum6 = Till.side; z.tell(); });
		Say.that({ var z:InEnum7 = Some(1); z.tell(); });
		Say.that({ var z:InEnum7 = None; z.tell(); });
	}

	public static function fromFloats():Void {
		Say.that({ var z:InEnum8 = Left; z.tell(); });
		Say.that({ var z:InEnum8 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum8 = None; z.tell(); });
		Say.that({ var z:InEnum8 = Till.side; z.tell(); });
		Say.that({ var z:InEnum9 = Some(1); z.tell(); });
		Say.that({ var z:InEnum9 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum9 = None; z.tell(); });
		Say.that({ var z:InEnum10 = Left; z.tell(); });
		Say.that({ var z:InEnum10 = Some(1); z.tell(); });
		Say.that({ var z:InEnum10 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum10 = None; z.tell(); });
		Say.that({ var z:InEnum10 = Till.side; z.tell(); });
		Say.that({ var z:InEnum11 = Some(1); z.tell(); });
		Say.that({ var z:InEnum11 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum11 = None; z.tell(); });
	}

	public static function fromAny():Void {
		Say.that({ var z:InEnum12 = Left; z.tell(); });
		Say.that({ var z:InEnum12 = Some(1); z.tell(); });
		Say.that({ var z:InEnum12 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum12 = None; z.tell(); });
		Say.that({ var z:InEnum12 = Till.side; z.tell(); });
		Say.that({ var z:InEnum13 = Left; z.tell(); });
		Say.that({ var z:InEnum13 = Some(1); z.tell(); });
		Say.that({ var z:InEnum13 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum13 = None; z.tell(); });
		Say.that({ var z:InEnum13 = Till.side; z.tell(); });
		Say.that({ var z:InEnum14 = Left; z.tell(); });
		Say.that({ var z:InEnum14 = Some(1); z.tell(); });
		Say.that({ var z:InEnum14 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum14 = None; z.tell(); });
		Say.that({ var z:InEnum14 = Till.side; z.tell(); });
		Say.that({ var z:InEnum15 = Left; z.tell(); });
		Say.that({ var z:InEnum15 = Some(1); z.tell(); });
		Say.that({ var z:InEnum15 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum15 = None; z.tell(); });
		Say.that({ var z:InEnum15 = Till.side; z.tell(); });
	}

	public static function byPlain():Void {
		Say.that({ var z:InEnum16 = Left; z.tell(); });
		Say.that({ var z:InEnum16 = Some(1); z.tell(); });
		Say.that({ var z:InEnum16 = None; z.tell(); });
		Say.that({ var z:InEnum16 = Till.side; z.tell(); });
		Say.that({ var z:InEnum17 = Left; z.tell(); });
		Say.that({ var z:InEnum17 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum17 = None; z.tell(); });
		Say.that({ var z:InEnum17 = Till.side; z.tell(); });
		Say.that({ var z:InEnum18 = Left; z.tell(); });
		Say.that({ var z:InEnum18 = Some(1); z.tell(); });
		Say.that({ var z:InEnum18 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum18 = None; z.tell(); });
		Say.that({ var z:InEnum18 = Till.side; z.tell(); });
	}

	public static function byInts():Void {
		Say.that({ var z:InEnum19 = Some(1); z.tell(); });
		Say.that({ var z:InEnum19 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum19 = None; z.tell(); });
		Say.that({ var z:InEnum20 = Left; z.tell(); });
		Say.that({ var z:InEnum20 = Some(1); z.tell(); });
		Say.that({ var z:InEnum20 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum20 = None; z.tell(); });
		Say.that({ var z:InEnum20 = Till.side; z.tell(); });
	}

	public static function byFloats():Void {
		Say.that({ var z:InEnum21 = Left; z.tell(); });
		Say.that({ var z:InEnum21 = Some(1); z.tell(); });
		Say.that({ var z:InEnum21 = Some(1.5); z.tell(); });
		Say.that({ var z:InEnum21 = None; z.tell(); });
		Say.that({ var z:InEnum21 = Till.side; z.tell(); });
	}
}

abstract InEnum0(Dynamic) from Side { @:from static function via(v:Opt<Int>):InEnum0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum1(Dynamic) from Side { @:from static function via(v:Opt<Float>):InEnum1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum2(Dynamic) from Side { @:from static function via(v:EnumValue):InEnum2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum3(Dynamic) from Side { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum4(Dynamic) from Opt<Int> { @:from static function via(v:Side):InEnum4 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum5(Dynamic) from Opt<Int> { @:from static function via(v:Opt<Float>):InEnum5 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum6(Dynamic) from Opt<Int> { @:from static function via(v:EnumValue):InEnum6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum7(Dynamic) from Opt<Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum8(Dynamic) from Opt<Float> { @:from static function via(v:Side):InEnum8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum9(Dynamic) from Opt<Float> { @:from static function via(v:Opt<Int>):InEnum9 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum10(Dynamic) from Opt<Float> { @:from static function via(v:EnumValue):InEnum10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum11(Dynamic) from Opt<Float> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum12(Dynamic) from EnumValue { @:from static function via(v:Side):InEnum12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum13(Dynamic) from EnumValue { @:from static function via(v:Opt<Int>):InEnum13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum14(Dynamic) from EnumValue { @:from static function via(v:Opt<Float>):InEnum14 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum15(Dynamic) from EnumValue { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InEnum16(Dynamic) { @:from static function one(v:Side):InEnum16 return cast "one"; @:from static function two(v:Opt<Int>):InEnum16 return cast "two"; public function tell():String return this; }
abstract InEnum17(Dynamic) { @:from static function one(v:Side):InEnum17 return cast "one"; @:from static function two(v:Opt<Float>):InEnum17 return cast "two"; public function tell():String return this; }
abstract InEnum18(Dynamic) { @:from static function one(v:Side):InEnum18 return cast "one"; @:from static function two(v:EnumValue):InEnum18 return cast "two"; public function tell():String return this; }
abstract InEnum19(Dynamic) { @:from static function one(v:Opt<Int>):InEnum19 return cast "one"; @:from static function two(v:Opt<Float>):InEnum19 return cast "two"; public function tell():String return this; }
abstract InEnum20(Dynamic) { @:from static function one(v:Opt<Int>):InEnum20 return cast "one"; @:from static function two(v:EnumValue):InEnum20 return cast "two"; public function tell():String return this; }
abstract InEnum21(Dynamic) { @:from static function one(v:Opt<Float>):InEnum21 return cast "one"; @:from static function two(v:EnumValue):InEnum21 return cast "two"; public function tell():String return this; }
