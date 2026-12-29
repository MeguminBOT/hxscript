package twins.ways;

import twins.ways.Till;

/** Functions where an abstract takes them in several ways. */
class Functions {
	public static function fromWhole():Void {
		Say.that({ var z:InFunction0 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction0 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction0 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction1 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction1 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction1 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction2 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction2 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction2 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction2 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction3 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction3 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction3 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction3 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction4 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction4 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction4 = (q:Float) -> 1; z.tell(); });
	}

	public static function withoutTypes():Void {
		Say.that({ var z:InFunction0 = q -> q; z.tell(); });
		Say.that({ var z:InFunction1 = q -> q; z.tell(); });
		Say.that({ var z:InFunction2 = q -> q; z.tell(); });
		Say.that({ var z:InFunction3 = q -> q; z.tell(); });
		Say.that({ var z:InFunction4 = q -> q; z.tell(); });
		Say.that({ var z:InFunction5 = q -> q; z.tell(); });
		Say.that({ var z:InFunction6 = q -> q; z.tell(); });
		Say.that({ var z:InFunction7 = q -> q; z.tell(); });
		Say.that({ var z:InFunction8 = q -> q; z.tell(); });
		Say.that({ var z:InFunction9 = q -> q; z.tell(); });
		Say.that({ var z:InFunction10 = q -> q; z.tell(); });
		Say.that({ var z:InFunction11 = q -> q; z.tell(); });
		Say.that({ var z:InFunction12 = q -> q; z.tell(); });
		Say.that({ var z:InFunction15 = q -> q; z.tell(); });
		Say.that({ var z:InFunction16 = q -> q; z.tell(); });
		Say.that({ var z:InFunction18 = q -> q; z.tell(); });
		Say.that({ var z:InFunction19 = q -> q; z.tell(); });
		Say.that({ var z:InFunction20 = q -> q; z.tell(); });
		Say.that({ var z:InFunction21 = q -> q; z.tell(); });
		Say.that({ var z:InFunction23 = q -> q; z.tell(); });
		Say.that({ var z:InFunction24 = q -> q; z.tell(); });
		Say.that({ var z:InFunction25 = q -> q; z.tell(); });
		Say.that({ var z:InFunction26 = q -> q; z.tell(); });
		Say.that({ var z:InFunction27 = q -> q; z.tell(); });
		Say.that({ var z:InFunction28 = q -> q; z.tell(); });
		Say.that({ var z:InFunction29 = q -> q; z.tell(); });
		Say.that({ var z:InFunction30 = q -> q; z.tell(); });
		Say.that({ var z:InFunction31 = q -> q; z.tell(); });
		Say.that({ var z:InFunction32 = q -> q; z.tell(); });
		Say.that({ var z:InFunction34 = q -> q; z.tell(); });
	}

	public static function fromDynamic():Void {
		Say.that({ var z:InFunction5 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction5 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction5 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction5 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction6 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction6 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction6 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction6 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction7 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction7 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction7 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction7 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction8 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction8 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction8 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction8 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction9 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction9 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction9 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction9 = function(q:Int):Void {}; z.tell(); });
	}

	public static function fromWider():Void {
		Say.that({ var z:InFunction10 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction10 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction10 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction11 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction11 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction11 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction12 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction12 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction12 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction12 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction13 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction13 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction13 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction13 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction14 = (q:Float) -> 1; z.tell(); });
	}

	public static function fromVoid():Void {
		Say.that({ var z:InFunction15 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction15 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction15 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction15 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction16 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction16 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction16 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction16 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction17 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction17 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction17 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction17 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction18 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction18 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction18 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction18 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction19 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction19 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction19 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction19 = function(q:Int):Void {}; z.tell(); });
	}

	public static function fromFunction():Void {
		Say.that({ var z:InFunction20 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction20 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction20 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction20 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction21 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction21 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction21 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction21 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction22 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction22 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction22 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction22 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction23 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction23 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction23 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction23 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction24 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction24 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction24 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction24 = function(q:Int):Void {}; z.tell(); });
	}

	public static function byWhole():Void {
		Say.that({ var z:InFunction25 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction25 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction25 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction26 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction26 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction26 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction27 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction27 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction27 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction27 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction28 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction28 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction28 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction28 = function(q:Int):Void {}; z.tell(); });
	}

	public static function byDynamic():Void {
		Say.that({ var z:InFunction29 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction29 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction29 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction30 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction30 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction30 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction30 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction31 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction31 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction31 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction31 = function(q:Int):Void {}; z.tell(); });
	}

	public static function byWider():Void {
		Say.that({ var z:InFunction32 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction32 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction32 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction32 = function(q:Int):Void {}; z.tell(); });
		Say.that({ var z:InFunction33 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction33 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction33 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction33 = function(q:Int):Void {}; z.tell(); });
	}

	public static function byVoid():Void {
		Say.that({ var z:InFunction34 = Till.plus; z.tell(); });
		Say.that({ var z:InFunction34 = (q:Int) -> q; z.tell(); });
		Say.that({ var z:InFunction34 = (q:Float) -> 1; z.tell(); });
		Say.that({ var z:InFunction34 = function(q:Int):Void {}; z.tell(); });
	}
}

abstract InFunction0(Dynamic) from Int->Int { @:from static function via(v:Int->Dynamic):InFunction0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction1(Dynamic) from Int->Int { @:from static function via(v:Float->Int):InFunction1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction2(Dynamic) from Int->Int { @:from static function via(v:Int->Void):InFunction2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction3(Dynamic) from Int->Int { @:from static function via(v:haxe.Constraints.Function):InFunction3 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction4(Dynamic) from Int->Int { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction5(Dynamic) from Int->Dynamic { @:from static function via(v:Int->Int):InFunction5 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction6(Dynamic) from Int->Dynamic { @:from static function via(v:Float->Int):InFunction6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction7(Dynamic) from Int->Dynamic { @:from static function via(v:Int->Void):InFunction7 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction8(Dynamic) from Int->Dynamic { @:from static function via(v:haxe.Constraints.Function):InFunction8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction9(Dynamic) from Int->Dynamic { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction10(Dynamic) from Float->Int { @:from static function via(v:Int->Int):InFunction10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction11(Dynamic) from Float->Int { @:from static function via(v:Int->Dynamic):InFunction11 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction12(Dynamic) from Float->Int { @:from static function via(v:Int->Void):InFunction12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction15(Dynamic) from Int->Void { @:from static function via(v:Int->Int):InFunction15 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction16(Dynamic) from Int->Void { @:from static function via(v:Int->Dynamic):InFunction16 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction18(Dynamic) from Int->Void { @:from static function via(v:haxe.Constraints.Function):InFunction18 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction19(Dynamic) from Int->Void { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction20(Dynamic) from haxe.Constraints.Function { @:from static function via(v:Int->Int):InFunction20 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction21(Dynamic) from haxe.Constraints.Function { @:from static function via(v:Int->Dynamic):InFunction21 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction23(Dynamic) from haxe.Constraints.Function { @:from static function via(v:Int->Void):InFunction23 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction24(Dynamic) from haxe.Constraints.Function { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction25(Dynamic) { @:from static function one(v:Int->Int):InFunction25 return cast "one"; @:from static function two(v:Int->Dynamic):InFunction25 return cast "two"; public function tell():String return this; }
abstract InFunction26(Dynamic) { @:from static function one(v:Int->Int):InFunction26 return cast "one"; @:from static function two(v:Float->Int):InFunction26 return cast "two"; public function tell():String return this; }
abstract InFunction27(Dynamic) { @:from static function one(v:Int->Int):InFunction27 return cast "one"; @:from static function two(v:Int->Void):InFunction27 return cast "two"; public function tell():String return this; }
abstract InFunction28(Dynamic) { @:from static function one(v:Int->Int):InFunction28 return cast "one"; @:from static function two(v:haxe.Constraints.Function):InFunction28 return cast "two"; public function tell():String return this; }
abstract InFunction29(Dynamic) { @:from static function one(v:Int->Dynamic):InFunction29 return cast "one"; @:from static function two(v:Float->Int):InFunction29 return cast "two"; public function tell():String return this; }
abstract InFunction30(Dynamic) { @:from static function one(v:Int->Dynamic):InFunction30 return cast "one"; @:from static function two(v:Int->Void):InFunction30 return cast "two"; public function tell():String return this; }
abstract InFunction31(Dynamic) { @:from static function one(v:Int->Dynamic):InFunction31 return cast "one"; @:from static function two(v:haxe.Constraints.Function):InFunction31 return cast "two"; public function tell():String return this; }
abstract InFunction32(Dynamic) { @:from static function one(v:Float->Int):InFunction32 return cast "one"; @:from static function two(v:Int->Void):InFunction32 return cast "two"; public function tell():String return this; }
abstract InFunction34(Dynamic) { @:from static function one(v:Int->Void):InFunction34 return cast "one"; @:from static function two(v:haxe.Constraints.Function):InFunction34 return cast "two"; public function tell():String return this; }
abstract InFunction13(Dynamic) from Float->Int { @:from static function via(v:haxe.Constraints.Function):InFunction13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction14(Dynamic) from Float->Int { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction17(Dynamic) from Int->Void { @:from static function via(v:Float->Int):InFunction17 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction22(Dynamic) from haxe.Constraints.Function { @:from static function via(v:Float->Int):InFunction22 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InFunction33(Dynamic) { @:from static function one(v:Float->Int):InFunction33 return cast "one"; @:from static function two(v:haxe.Constraints.Function):InFunction33 return cast "two"; public function tell():String return this; }
