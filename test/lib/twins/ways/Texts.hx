package twins.ways;

import twins.ways.Till;

/** Texts where an abstract takes them in several ways. */
class Texts {
	public static function fromString():Void {
		Say.that({ var z:InText0 = "x"; z.tell(); });
		Say.that({ var z:InText0 = Till.s; z.tell(); });
		Say.that({ var z:InText0 = Till.dyn; z.tell(); });
		Say.that({ var z:InText1 = "x"; z.tell(); });
		Say.that({ var z:InText1 = Till.s; z.tell(); });
		Say.that({ var z:InText1 = Till.word; z.tell(); });
		Say.that({ var z:InText1 = Till.dyn; z.tell(); });
		Say.that({ var z:InText1 = Hello; z.tell(); });
		Say.that({ var z:InText2 = "x"; z.tell(); });
		Say.that({ var z:InText2 = Till.s; z.tell(); });
		Say.that({ var z:InText2 = Till.dyn; z.tell(); });
		Say.that({ var z:InText3 = "x"; z.tell(); });
		Say.that({ var z:InText3 = Till.s; z.tell(); });
		Say.that({ var z:InText3 = Till.word; z.tell(); });
		Say.that({ var z:InText3 = Till.dyn; z.tell(); });
		Say.that({ var z:InText3 = Hello; z.tell(); });
		Say.that({ var z:InText4 = "x"; z.tell(); });
		Say.that({ var z:InText4 = Till.s; z.tell(); });
		Say.that({ var z:InText4 = Till.dyn; z.tell(); });
	}

	public static function fromNullString():Void {
		Say.that({ var z:InText5 = "x"; z.tell(); });
		Say.that({ var z:InText5 = Till.s; z.tell(); });
		Say.that({ var z:InText5 = Till.dyn; z.tell(); });
		Say.that({ var z:InText6 = "x"; z.tell(); });
		Say.that({ var z:InText6 = Till.s; z.tell(); });
		Say.that({ var z:InText6 = Till.word; z.tell(); });
		Say.that({ var z:InText6 = Till.dyn; z.tell(); });
		Say.that({ var z:InText6 = Hello; z.tell(); });
		Say.that({ var z:InText7 = "x"; z.tell(); });
		Say.that({ var z:InText7 = Till.s; z.tell(); });
		Say.that({ var z:InText7 = Till.dyn; z.tell(); });
		Say.that({ var z:InText8 = "x"; z.tell(); });
		Say.that({ var z:InText8 = Till.s; z.tell(); });
		Say.that({ var z:InText8 = Till.word; z.tell(); });
		Say.that({ var z:InText8 = Till.dyn; z.tell(); });
		Say.that({ var z:InText8 = Hello; z.tell(); });
		Say.that({ var z:InText9 = "x"; z.tell(); });
		Say.that({ var z:InText9 = Till.s; z.tell(); });
		Say.that({ var z:InText9 = Till.dyn; z.tell(); });
	}

	public static function fromEnumAbstract():Void {
		Say.that({ var z:InText10 = "x"; z.tell(); });
		Say.that({ var z:InText10 = Till.s; z.tell(); });
		Say.that({ var z:InText10 = Till.word; z.tell(); });
		Say.that({ var z:InText10 = Till.dyn; z.tell(); });
		Say.that({ var z:InText10 = Hello; z.tell(); });
		Say.that({ var z:InText11 = "x"; z.tell(); });
		Say.that({ var z:InText11 = Till.s; z.tell(); });
		Say.that({ var z:InText11 = Till.word; z.tell(); });
		Say.that({ var z:InText11 = Till.dyn; z.tell(); });
		Say.that({ var z:InText11 = Hello; z.tell(); });
		Say.that({ var z:InText12 = Till.word; z.tell(); });
		Say.that({ var z:InText12 = Till.dyn; z.tell(); });
		Say.that({ var z:InText12 = Hello; z.tell(); });
		Say.that({ var z:InText13 = "x"; z.tell(); });
		Say.that({ var z:InText13 = Till.s; z.tell(); });
		Say.that({ var z:InText13 = Till.word; z.tell(); });
		Say.that({ var z:InText13 = Till.dyn; z.tell(); });
		Say.that({ var z:InText13 = Hello; z.tell(); });
		Say.that({ var z:InText14 = Till.word; z.tell(); });
		Say.that({ var z:InText14 = Till.dyn; z.tell(); });
		Say.that({ var z:InText14 = Hello; z.tell(); });
	}

	public static function fromAny():Void {
		Say.that({ var z:InText15 = "x"; z.tell(); });
		Say.that({ var z:InText15 = Till.s; z.tell(); });
		Say.that({ var z:InText15 = Till.dyn; z.tell(); });
		Say.that({ var z:InText16 = "x"; z.tell(); });
		Say.that({ var z:InText16 = Till.s; z.tell(); });
		Say.that({ var z:InText16 = Till.dyn; z.tell(); });
		Say.that({ var z:InText17 = Till.word; z.tell(); });
		Say.that({ var z:InText17 = Till.dyn; z.tell(); });
		Say.that({ var z:InText17 = Hello; z.tell(); });
		Say.that({ var z:InText18 = "x"; z.tell(); });
		Say.that({ var z:InText18 = Till.s; z.tell(); });
		Say.that({ var z:InText18 = Till.word; z.tell(); });
		Say.that({ var z:InText18 = Till.dyn; z.tell(); });
		Say.that({ var z:InText18 = Hello; z.tell(); });
		Say.that({ var z:InText19 = Till.dyn; z.tell(); });
	}

	public static function fromDynamic():Void {
		Say.that({ var z:InText20 = "x"; z.tell(); });
		Say.that({ var z:InText20 = Till.s; z.tell(); });
		Say.that({ var z:InText20 = Till.word; z.tell(); });
		Say.that({ var z:InText20 = Till.dyn; z.tell(); });
		Say.that({ var z:InText20 = Hello; z.tell(); });
		Say.that({ var z:InText21 = "x"; z.tell(); });
		Say.that({ var z:InText21 = Till.s; z.tell(); });
		Say.that({ var z:InText21 = Till.word; z.tell(); });
		Say.that({ var z:InText21 = Till.dyn; z.tell(); });
		Say.that({ var z:InText21 = Hello; z.tell(); });
		Say.that({ var z:InText22 = "x"; z.tell(); });
		Say.that({ var z:InText22 = Till.s; z.tell(); });
		Say.that({ var z:InText22 = Till.word; z.tell(); });
		Say.that({ var z:InText22 = Till.dyn; z.tell(); });
		Say.that({ var z:InText22 = Hello; z.tell(); });
		Say.that({ var z:InText23 = "x"; z.tell(); });
		Say.that({ var z:InText23 = Till.s; z.tell(); });
		Say.that({ var z:InText23 = Till.word; z.tell(); });
		Say.that({ var z:InText23 = Till.dyn; z.tell(); });
		Say.that({ var z:InText23 = Hello; z.tell(); });
		Say.that({ var z:InText24 = "x"; z.tell(); });
		Say.that({ var z:InText24 = Till.s; z.tell(); });
		Say.that({ var z:InText24 = Till.word; z.tell(); });
		Say.that({ var z:InText24 = Till.dyn; z.tell(); });
		Say.that({ var z:InText24 = Hello; z.tell(); });
	}

	public static function byString():Void {
		Say.that({ var z:InText25 = "x"; z.tell(); });
		Say.that({ var z:InText25 = Till.s; z.tell(); });
		Say.that({ var z:InText26 = "x"; z.tell(); });
		Say.that({ var z:InText26 = Till.s; z.tell(); });
		Say.that({ var z:InText26 = Till.word; z.tell(); });
		Say.that({ var z:InText26 = Hello; z.tell(); });
		Say.that({ var z:InText27 = "x"; z.tell(); });
		Say.that({ var z:InText27 = Till.s; z.tell(); });
		Say.that({ var z:InText28 = "x"; z.tell(); });
		Say.that({ var z:InText28 = Till.s; z.tell(); });
		Say.that({ var z:InText28 = Till.word; z.tell(); });
		Say.that({ var z:InText28 = Till.dyn; z.tell(); });
		Say.that({ var z:InText28 = Hello; z.tell(); });
	}

	public static function byNullString():Void {
		Say.that({ var z:InText29 = "x"; z.tell(); });
		Say.that({ var z:InText29 = Till.s; z.tell(); });
		Say.that({ var z:InText29 = Till.word; z.tell(); });
		Say.that({ var z:InText29 = Hello; z.tell(); });
		Say.that({ var z:InText30 = "x"; z.tell(); });
		Say.that({ var z:InText30 = Till.s; z.tell(); });
		Say.that({ var z:InText31 = "x"; z.tell(); });
		Say.that({ var z:InText31 = Till.s; z.tell(); });
		Say.that({ var z:InText31 = Till.word; z.tell(); });
		Say.that({ var z:InText31 = Till.dyn; z.tell(); });
		Say.that({ var z:InText31 = Hello; z.tell(); });
	}

	public static function byEnumAbstract():Void {
		Say.that({ var z:InText32 = Till.word; z.tell(); });
		Say.that({ var z:InText32 = Hello; z.tell(); });
		Say.that({ var z:InText33 = "x"; z.tell(); });
		Say.that({ var z:InText33 = Till.s; z.tell(); });
		Say.that({ var z:InText33 = Till.word; z.tell(); });
		Say.that({ var z:InText33 = Till.dyn; z.tell(); });
		Say.that({ var z:InText33 = Hello; z.tell(); });
	}

	public static function byAny():Void {
		Say.that({ var z:InText34 = "x"; z.tell(); });
		Say.that({ var z:InText34 = Till.s; z.tell(); });
		Say.that({ var z:InText34 = Till.word; z.tell(); });
		Say.that({ var z:InText34 = Till.dyn; z.tell(); });
		Say.that({ var z:InText34 = Hello; z.tell(); });
	}
}

abstract InText0(Dynamic) from String { @:from static function via(v:Null<String>):InText0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText1(Dynamic) from String { @:from static function via(v:Word):InText1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText2(Dynamic) from String { @:from static function via(v:Any):InText2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText3(Dynamic) from String { @:from static function via(v:Dynamic):InText3 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText4(Dynamic) from String { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText5(Dynamic) from Null<String> { @:from static function via(v:String):InText5 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText6(Dynamic) from Null<String> { @:from static function via(v:Word):InText6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText7(Dynamic) from Null<String> { @:from static function via(v:Any):InText7 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText8(Dynamic) from Null<String> { @:from static function via(v:Dynamic):InText8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText9(Dynamic) from Null<String> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText10(Dynamic) from Word { @:from static function via(v:String):InText10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText11(Dynamic) from Word { @:from static function via(v:Null<String>):InText11 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText12(Dynamic) from Word { @:from static function via(v:Any):InText12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText13(Dynamic) from Word { @:from static function via(v:Dynamic):InText13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText14(Dynamic) from Word { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText15(Dynamic) from Any { @:from static function via(v:String):InText15 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText16(Dynamic) from Any { @:from static function via(v:Null<String>):InText16 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText17(Dynamic) from Any { @:from static function via(v:Word):InText17 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText18(Dynamic) from Any { @:from static function via(v:Dynamic):InText18 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText19(Dynamic) from Any { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText20(Dynamic) from Dynamic { @:from static function via(v:String):InText20 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText21(Dynamic) from Dynamic { @:from static function via(v:Null<String>):InText21 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText22(Dynamic) from Dynamic { @:from static function via(v:Word):InText22 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText23(Dynamic) from Dynamic { @:from static function via(v:Any):InText23 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText24(Dynamic) from Dynamic { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InText25(Dynamic) { @:from static function one(v:String):InText25 return cast "one"; @:from static function two(v:Null<String>):InText25 return cast "two"; public function tell():String return this; }
abstract InText26(Dynamic) { @:from static function one(v:String):InText26 return cast "one"; @:from static function two(v:Word):InText26 return cast "two"; public function tell():String return this; }
abstract InText27(Dynamic) { @:from static function one(v:String):InText27 return cast "one"; @:from static function two(v:Any):InText27 return cast "two"; public function tell():String return this; }
abstract InText28(Dynamic) { @:from static function one(v:String):InText28 return cast "one"; @:from static function two(v:Dynamic):InText28 return cast "two"; public function tell():String return this; }
abstract InText29(Dynamic) { @:from static function one(v:Null<String>):InText29 return cast "one"; @:from static function two(v:Word):InText29 return cast "two"; public function tell():String return this; }
abstract InText30(Dynamic) { @:from static function one(v:Null<String>):InText30 return cast "one"; @:from static function two(v:Any):InText30 return cast "two"; public function tell():String return this; }
abstract InText31(Dynamic) { @:from static function one(v:Null<String>):InText31 return cast "one"; @:from static function two(v:Dynamic):InText31 return cast "two"; public function tell():String return this; }
abstract InText32(Dynamic) { @:from static function one(v:Word):InText32 return cast "one"; @:from static function two(v:Any):InText32 return cast "two"; public function tell():String return this; }
abstract InText33(Dynamic) { @:from static function one(v:Word):InText33 return cast "one"; @:from static function two(v:Dynamic):InText33 return cast "two"; public function tell():String return this; }
abstract InText34(Dynamic) { @:from static function one(v:Any):InText34 return cast "one"; @:from static function two(v:Dynamic):InText34 return cast "two"; public function tell():String return this; }
