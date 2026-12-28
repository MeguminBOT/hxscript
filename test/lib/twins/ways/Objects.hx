package twins.ways;

import twins.ways.Till;

/** Objects where an abstract takes them in several ways. */
class Objects {
	public static function fromBase():Void {
		Say.that({ var z:InObject0 = new A(); z.tell(); });
		Say.that({ var z:InObject0 = new B(); z.tell(); });
		Say.that({ var z:InObject0 = new C(); z.tell(); });
		Say.that({ var z:InObject0 = Till.b; z.tell(); });
		Say.that({ var z:InObject0 = Till.base; z.tell(); });
		Say.that({ var z:InObject0 = null; z.tell(); });
		Say.that({ var z:InObject1 = new A(); z.tell(); });
		Say.that({ var z:InObject1 = new B(); z.tell(); });
		Say.that({ var z:InObject1 = new C(); z.tell(); });
		Say.that({ var z:InObject1 = Till.b; z.tell(); });
		Say.that({ var z:InObject1 = Till.base; z.tell(); });
		Say.that({ var z:InObject1 = null; z.tell(); });
		Say.that({ var z:InObject2 = new A(); z.tell(); });
		Say.that({ var z:InObject2 = new B(); z.tell(); });
		Say.that({ var z:InObject2 = new C(); z.tell(); });
		Say.that({ var z:InObject2 = Till.b; z.tell(); });
		Say.that({ var z:InObject2 = Till.base; z.tell(); });
		Say.that({ var z:InObject2 = null; z.tell(); });
		Say.that({ var z:InObject3 = new A(); z.tell(); });
		Say.that({ var z:InObject3 = new B(); z.tell(); });
		Say.that({ var z:InObject3 = new C(); z.tell(); });
		Say.that({ var z:InObject3 = Till.b; z.tell(); });
		Say.that({ var z:InObject3 = Till.base; z.tell(); });
		Say.that({ var z:InObject3 = null; z.tell(); });
		Say.that({ var z:InObject4 = new A(); z.tell(); });
		Say.that({ var z:InObject4 = new B(); z.tell(); });
		Say.that({ var z:InObject4 = new C(); z.tell(); });
		Say.that({ var z:InObject4 = Till.b; z.tell(); });
		Say.that({ var z:InObject4 = Till.base; z.tell(); });
		Say.that({ var z:InObject4 = null; z.tell(); });
		Say.that({ var z:InObject5 = new A(); z.tell(); });
		Say.that({ var z:InObject5 = new B(); z.tell(); });
		Say.that({ var z:InObject5 = new C(); z.tell(); });
		Say.that({ var z:InObject5 = Till.b; z.tell(); });
		Say.that({ var z:InObject5 = Till.base; z.tell(); });
		Say.that({ var z:InObject5 = null; z.tell(); });
	}

	public static function fromDerived():Void {
		Say.that({ var z:InObject6 = new A(); z.tell(); });
		Say.that({ var z:InObject6 = new B(); z.tell(); });
		Say.that({ var z:InObject6 = new C(); z.tell(); });
		Say.that({ var z:InObject6 = Till.b; z.tell(); });
		Say.that({ var z:InObject6 = Till.base; z.tell(); });
		Say.that({ var z:InObject6 = null; z.tell(); });
		Say.that({ var z:InObject7 = new A(); z.tell(); });
		Say.that({ var z:InObject7 = new B(); z.tell(); });
		Say.that({ var z:InObject7 = new C(); z.tell(); });
		Say.that({ var z:InObject7 = Till.b; z.tell(); });
		Say.that({ var z:InObject7 = Till.base; z.tell(); });
		Say.that({ var z:InObject7 = null; z.tell(); });
		Say.that({ var z:InObject8 = new B(); z.tell(); });
		Say.that({ var z:InObject8 = new C(); z.tell(); });
		Say.that({ var z:InObject8 = Till.b; z.tell(); });
		Say.that({ var z:InObject8 = null; z.tell(); });
		Say.that({ var z:InObject9 = new A(); z.tell(); });
		Say.that({ var z:InObject9 = new B(); z.tell(); });
		Say.that({ var z:InObject9 = new C(); z.tell(); });
		Say.that({ var z:InObject9 = Till.b; z.tell(); });
		Say.that({ var z:InObject9 = Till.base; z.tell(); });
		Say.that({ var z:InObject9 = null; z.tell(); });
		Say.that({ var z:InObject10 = new A(); z.tell(); });
		Say.that({ var z:InObject10 = new B(); z.tell(); });
		Say.that({ var z:InObject10 = new C(); z.tell(); });
		Say.that({ var z:InObject10 = Till.b; z.tell(); });
		Say.that({ var z:InObject10 = Till.base; z.tell(); });
		Say.that({ var z:InObject10 = null; z.tell(); });
		Say.that({ var z:InObject11 = new B(); z.tell(); });
		Say.that({ var z:InObject11 = new C(); z.tell(); });
		Say.that({ var z:InObject11 = Till.b; z.tell(); });
		Say.that({ var z:InObject11 = null; z.tell(); });
	}

	public static function fromInterface():Void {
		Say.that({ var z:InObject12 = new A(); z.tell(); });
		Say.that({ var z:InObject12 = new B(); z.tell(); });
		Say.that({ var z:InObject12 = new C(); z.tell(); });
		Say.that({ var z:InObject12 = Till.b; z.tell(); });
		Say.that({ var z:InObject12 = Till.base; z.tell(); });
		Say.that({ var z:InObject12 = null; z.tell(); });
		Say.that({ var z:InObject13 = new A(); z.tell(); });
		Say.that({ var z:InObject13 = new B(); z.tell(); });
		Say.that({ var z:InObject13 = new C(); z.tell(); });
		Say.that({ var z:InObject13 = Till.b; z.tell(); });
		Say.that({ var z:InObject13 = Till.base; z.tell(); });
		Say.that({ var z:InObject13 = null; z.tell(); });
		Say.that({ var z:InObject14 = new A(); z.tell(); });
		Say.that({ var z:InObject14 = new B(); z.tell(); });
		Say.that({ var z:InObject14 = new C(); z.tell(); });
		Say.that({ var z:InObject14 = Till.b; z.tell(); });
		Say.that({ var z:InObject14 = Till.base; z.tell(); });
		Say.that({ var z:InObject14 = null; z.tell(); });
		Say.that({ var z:InObject15 = new A(); z.tell(); });
		Say.that({ var z:InObject15 = new B(); z.tell(); });
		Say.that({ var z:InObject15 = new C(); z.tell(); });
		Say.that({ var z:InObject15 = Till.b; z.tell(); });
		Say.that({ var z:InObject15 = Till.base; z.tell(); });
		Say.that({ var z:InObject15 = null; z.tell(); });
		Say.that({ var z:InObject16 = new A(); z.tell(); });
		Say.that({ var z:InObject16 = new B(); z.tell(); });
		Say.that({ var z:InObject16 = new C(); z.tell(); });
		Say.that({ var z:InObject16 = Till.b; z.tell(); });
		Say.that({ var z:InObject16 = Till.base; z.tell(); });
		Say.that({ var z:InObject16 = null; z.tell(); });
		Say.that({ var z:InObject17 = new A(); z.tell(); });
		Say.that({ var z:InObject17 = new B(); z.tell(); });
		Say.that({ var z:InObject17 = new C(); z.tell(); });
		Say.that({ var z:InObject17 = Till.b; z.tell(); });
		Say.that({ var z:InObject17 = Till.base; z.tell(); });
		Say.that({ var z:InObject17 = null; z.tell(); });
	}

	public static function fromNullDerived():Void {
		Say.that({ var z:InObject18 = new A(); z.tell(); });
		Say.that({ var z:InObject18 = new B(); z.tell(); });
		Say.that({ var z:InObject18 = new C(); z.tell(); });
		Say.that({ var z:InObject18 = Till.b; z.tell(); });
		Say.that({ var z:InObject18 = Till.base; z.tell(); });
		Say.that({ var z:InObject18 = null; z.tell(); });
		Say.that({ var z:InObject19 = new B(); z.tell(); });
		Say.that({ var z:InObject19 = new C(); z.tell(); });
		Say.that({ var z:InObject19 = Till.b; z.tell(); });
		Say.that({ var z:InObject19 = null; z.tell(); });
		Say.that({ var z:InObject20 = new A(); z.tell(); });
		Say.that({ var z:InObject20 = new B(); z.tell(); });
		Say.that({ var z:InObject20 = new C(); z.tell(); });
		Say.that({ var z:InObject20 = Till.b; z.tell(); });
		Say.that({ var z:InObject20 = Till.base; z.tell(); });
		Say.that({ var z:InObject20 = null; z.tell(); });
		Say.that({ var z:InObject21 = new A(); z.tell(); });
		Say.that({ var z:InObject21 = new B(); z.tell(); });
		Say.that({ var z:InObject21 = new C(); z.tell(); });
		Say.that({ var z:InObject21 = Till.b; z.tell(); });
		Say.that({ var z:InObject21 = Till.base; z.tell(); });
		Say.that({ var z:InObject21 = null; z.tell(); });
		Say.that({ var z:InObject22 = new A(); z.tell(); });
		Say.that({ var z:InObject22 = new B(); z.tell(); });
		Say.that({ var z:InObject22 = new C(); z.tell(); });
		Say.that({ var z:InObject22 = Till.b; z.tell(); });
		Say.that({ var z:InObject22 = Till.base; z.tell(); });
		Say.that({ var z:InObject22 = null; z.tell(); });
		Say.that({ var z:InObject23 = new B(); z.tell(); });
		Say.that({ var z:InObject23 = new C(); z.tell(); });
		Say.that({ var z:InObject23 = Till.b; z.tell(); });
		Say.that({ var z:InObject23 = null; z.tell(); });
	}

	public static function fromStructure():Void {
		Say.that({ var z:InObject24 = new A(); z.tell(); });
		Say.that({ var z:InObject24 = new B(); z.tell(); });
		Say.that({ var z:InObject24 = new C(); z.tell(); });
		Say.that({ var z:InObject24 = Till.b; z.tell(); });
		Say.that({ var z:InObject24 = Till.base; z.tell(); });
		Say.that({ var z:InObject24 = null; z.tell(); });
		Say.that({ var z:InObject25 = new A(); z.tell(); });
		Say.that({ var z:InObject25 = new B(); z.tell(); });
		Say.that({ var z:InObject25 = new C(); z.tell(); });
		Say.that({ var z:InObject25 = Till.b; z.tell(); });
		Say.that({ var z:InObject25 = Till.base; z.tell(); });
		Say.that({ var z:InObject25 = null; z.tell(); });
		Say.that({ var z:InObject26 = new A(); z.tell(); });
		Say.that({ var z:InObject26 = new B(); z.tell(); });
		Say.that({ var z:InObject26 = new C(); z.tell(); });
		Say.that({ var z:InObject26 = Till.b; z.tell(); });
		Say.that({ var z:InObject26 = Till.base; z.tell(); });
		Say.that({ var z:InObject26 = null; z.tell(); });
		Say.that({ var z:InObject27 = new A(); z.tell(); });
		Say.that({ var z:InObject27 = new B(); z.tell(); });
		Say.that({ var z:InObject27 = new C(); z.tell(); });
		Say.that({ var z:InObject27 = Till.b; z.tell(); });
		Say.that({ var z:InObject27 = Till.base; z.tell(); });
		Say.that({ var z:InObject27 = null; z.tell(); });
		Say.that({ var z:InObject28 = new A(); z.tell(); });
		Say.that({ var z:InObject28 = new B(); z.tell(); });
		Say.that({ var z:InObject28 = new C(); z.tell(); });
		Say.that({ var z:InObject28 = Till.b; z.tell(); });
		Say.that({ var z:InObject28 = Till.base; z.tell(); });
		Say.that({ var z:InObject28 = null; z.tell(); });
		Say.that({ var z:InObject29 = new A(); z.tell(); });
		Say.that({ var z:InObject29 = new B(); z.tell(); });
		Say.that({ var z:InObject29 = new C(); z.tell(); });
		Say.that({ var z:InObject29 = Till.b; z.tell(); });
		Say.that({ var z:InObject29 = Till.base; z.tell(); });
		Say.that({ var z:InObject29 = null; z.tell(); });
	}

	public static function fromDynamic():Void {
		Say.that({ var z:InObject30 = new A(); z.tell(); });
		Say.that({ var z:InObject30 = new B(); z.tell(); });
		Say.that({ var z:InObject30 = new C(); z.tell(); });
		Say.that({ var z:InObject30 = Till.b; z.tell(); });
		Say.that({ var z:InObject30 = Till.base; z.tell(); });
		Say.that({ var z:InObject30 = null; z.tell(); });
		Say.that({ var z:InObject31 = new A(); z.tell(); });
		Say.that({ var z:InObject31 = new B(); z.tell(); });
		Say.that({ var z:InObject31 = new C(); z.tell(); });
		Say.that({ var z:InObject31 = Till.b; z.tell(); });
		Say.that({ var z:InObject31 = Till.base; z.tell(); });
		Say.that({ var z:InObject31 = null; z.tell(); });
		Say.that({ var z:InObject32 = new A(); z.tell(); });
		Say.that({ var z:InObject32 = new B(); z.tell(); });
		Say.that({ var z:InObject32 = new C(); z.tell(); });
		Say.that({ var z:InObject32 = Till.b; z.tell(); });
		Say.that({ var z:InObject32 = Till.base; z.tell(); });
		Say.that({ var z:InObject32 = null; z.tell(); });
		Say.that({ var z:InObject33 = new A(); z.tell(); });
		Say.that({ var z:InObject33 = new B(); z.tell(); });
		Say.that({ var z:InObject33 = new C(); z.tell(); });
		Say.that({ var z:InObject33 = Till.b; z.tell(); });
		Say.that({ var z:InObject33 = Till.base; z.tell(); });
		Say.that({ var z:InObject33 = null; z.tell(); });
		Say.that({ var z:InObject34 = new A(); z.tell(); });
		Say.that({ var z:InObject34 = new B(); z.tell(); });
		Say.that({ var z:InObject34 = new C(); z.tell(); });
		Say.that({ var z:InObject34 = Till.b; z.tell(); });
		Say.that({ var z:InObject34 = Till.base; z.tell(); });
		Say.that({ var z:InObject34 = null; z.tell(); });
		Say.that({ var z:InObject35 = new A(); z.tell(); });
		Say.that({ var z:InObject35 = new B(); z.tell(); });
		Say.that({ var z:InObject35 = new C(); z.tell(); });
		Say.that({ var z:InObject35 = Till.b; z.tell(); });
		Say.that({ var z:InObject35 = Till.base; z.tell(); });
		Say.that({ var z:InObject35 = null; z.tell(); });
	}

	public static function byBase():Void {
		Say.that({ var z:InObject36 = new A(); z.tell(); });
		Say.that({ var z:InObject36 = new B(); z.tell(); });
		Say.that({ var z:InObject36 = new C(); z.tell(); });
		Say.that({ var z:InObject36 = Till.b; z.tell(); });
		Say.that({ var z:InObject36 = Till.base; z.tell(); });
		Say.that({ var z:InObject36 = null; z.tell(); });
		Say.that({ var z:InObject37 = new A(); z.tell(); });
		Say.that({ var z:InObject37 = new B(); z.tell(); });
		Say.that({ var z:InObject37 = new C(); z.tell(); });
		Say.that({ var z:InObject37 = Till.b; z.tell(); });
		Say.that({ var z:InObject37 = Till.base; z.tell(); });
		Say.that({ var z:InObject37 = null; z.tell(); });
		Say.that({ var z:InObject38 = new A(); z.tell(); });
		Say.that({ var z:InObject38 = new B(); z.tell(); });
		Say.that({ var z:InObject38 = new C(); z.tell(); });
		Say.that({ var z:InObject38 = Till.b; z.tell(); });
		Say.that({ var z:InObject38 = Till.base; z.tell(); });
		Say.that({ var z:InObject38 = null; z.tell(); });
		Say.that({ var z:InObject39 = new A(); z.tell(); });
		Say.that({ var z:InObject39 = new B(); z.tell(); });
		Say.that({ var z:InObject39 = new C(); z.tell(); });
		Say.that({ var z:InObject39 = Till.b; z.tell(); });
		Say.that({ var z:InObject39 = Till.base; z.tell(); });
		Say.that({ var z:InObject39 = null; z.tell(); });
		Say.that({ var z:InObject40 = new A(); z.tell(); });
		Say.that({ var z:InObject40 = new B(); z.tell(); });
		Say.that({ var z:InObject40 = new C(); z.tell(); });
		Say.that({ var z:InObject40 = Till.b; z.tell(); });
		Say.that({ var z:InObject40 = Till.base; z.tell(); });
		Say.that({ var z:InObject40 = null; z.tell(); });
	}

	public static function byDerived():Void {
		Say.that({ var z:InObject41 = new A(); z.tell(); });
		Say.that({ var z:InObject41 = new B(); z.tell(); });
		Say.that({ var z:InObject41 = new C(); z.tell(); });
		Say.that({ var z:InObject41 = Till.b; z.tell(); });
		Say.that({ var z:InObject41 = Till.base; z.tell(); });
		Say.that({ var z:InObject41 = null; z.tell(); });
		Say.that({ var z:InObject42 = new B(); z.tell(); });
		Say.that({ var z:InObject42 = new C(); z.tell(); });
		Say.that({ var z:InObject42 = Till.b; z.tell(); });
		Say.that({ var z:InObject42 = null; z.tell(); });
		Say.that({ var z:InObject43 = new A(); z.tell(); });
		Say.that({ var z:InObject43 = new B(); z.tell(); });
		Say.that({ var z:InObject43 = new C(); z.tell(); });
		Say.that({ var z:InObject43 = Till.b; z.tell(); });
		Say.that({ var z:InObject43 = Till.base; z.tell(); });
		Say.that({ var z:InObject43 = null; z.tell(); });
		Say.that({ var z:InObject44 = new A(); z.tell(); });
		Say.that({ var z:InObject44 = new B(); z.tell(); });
		Say.that({ var z:InObject44 = new C(); z.tell(); });
		Say.that({ var z:InObject44 = Till.b; z.tell(); });
		Say.that({ var z:InObject44 = Till.base; z.tell(); });
		Say.that({ var z:InObject44 = null; z.tell(); });
	}

	public static function byInterface():Void {
		Say.that({ var z:InObject45 = new A(); z.tell(); });
		Say.that({ var z:InObject45 = new B(); z.tell(); });
		Say.that({ var z:InObject45 = new C(); z.tell(); });
		Say.that({ var z:InObject45 = Till.b; z.tell(); });
		Say.that({ var z:InObject45 = Till.base; z.tell(); });
		Say.that({ var z:InObject45 = null; z.tell(); });
		Say.that({ var z:InObject46 = new A(); z.tell(); });
		Say.that({ var z:InObject46 = new B(); z.tell(); });
		Say.that({ var z:InObject46 = new C(); z.tell(); });
		Say.that({ var z:InObject46 = Till.b; z.tell(); });
		Say.that({ var z:InObject46 = Till.base; z.tell(); });
		Say.that({ var z:InObject46 = null; z.tell(); });
		Say.that({ var z:InObject47 = new A(); z.tell(); });
		Say.that({ var z:InObject47 = new B(); z.tell(); });
		Say.that({ var z:InObject47 = new C(); z.tell(); });
		Say.that({ var z:InObject47 = Till.b; z.tell(); });
		Say.that({ var z:InObject47 = Till.base; z.tell(); });
		Say.that({ var z:InObject47 = null; z.tell(); });
	}

	public static function byNullDerived():Void {
		Say.that({ var z:InObject48 = new A(); z.tell(); });
		Say.that({ var z:InObject48 = new B(); z.tell(); });
		Say.that({ var z:InObject48 = new C(); z.tell(); });
		Say.that({ var z:InObject48 = Till.b; z.tell(); });
		Say.that({ var z:InObject48 = Till.base; z.tell(); });
		Say.that({ var z:InObject48 = null; z.tell(); });
		Say.that({ var z:InObject49 = new A(); z.tell(); });
		Say.that({ var z:InObject49 = new B(); z.tell(); });
		Say.that({ var z:InObject49 = new C(); z.tell(); });
		Say.that({ var z:InObject49 = Till.b; z.tell(); });
		Say.that({ var z:InObject49 = Till.base; z.tell(); });
		Say.that({ var z:InObject49 = null; z.tell(); });
	}

	public static function byStructure():Void {
		Say.that({ var z:InObject50 = new A(); z.tell(); });
		Say.that({ var z:InObject50 = new B(); z.tell(); });
		Say.that({ var z:InObject50 = new C(); z.tell(); });
		Say.that({ var z:InObject50 = Till.b; z.tell(); });
		Say.that({ var z:InObject50 = Till.base; z.tell(); });
		Say.that({ var z:InObject50 = null; z.tell(); });
	}
}

abstract InObject0(Dynamic) from A { @:from static function via(v:B):InObject0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject1(Dynamic) from A { @:from static function via(v:I):InObject1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject2(Dynamic) from A { @:from static function via(v:Null<B>):InObject2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject3(Dynamic) from A { @:from static function via(v:{n:Int}):InObject3 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject4(Dynamic) from A { @:from static function via(v:Dynamic):InObject4 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject5(Dynamic) from A { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject6(Dynamic) from B { @:from static function via(v:A):InObject6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject7(Dynamic) from B { @:from static function via(v:I):InObject7 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject8(Dynamic) from B { @:from static function via(v:Null<B>):InObject8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject9(Dynamic) from B { @:from static function via(v:{n:Int}):InObject9 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject10(Dynamic) from B { @:from static function via(v:Dynamic):InObject10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject11(Dynamic) from B { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject12(Dynamic) from I { @:from static function via(v:A):InObject12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject13(Dynamic) from I { @:from static function via(v:B):InObject13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject14(Dynamic) from I { @:from static function via(v:Null<B>):InObject14 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject15(Dynamic) from I { @:from static function via(v:{n:Int}):InObject15 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject16(Dynamic) from I { @:from static function via(v:Dynamic):InObject16 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject17(Dynamic) from I { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject18(Dynamic) from Null<B> { @:from static function via(v:A):InObject18 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject19(Dynamic) from Null<B> { @:from static function via(v:B):InObject19 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject20(Dynamic) from Null<B> { @:from static function via(v:I):InObject20 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject21(Dynamic) from Null<B> { @:from static function via(v:{n:Int}):InObject21 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject22(Dynamic) from Null<B> { @:from static function via(v:Dynamic):InObject22 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject23(Dynamic) from Null<B> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject24(Dynamic) from {n:Int} { @:from static function via(v:A):InObject24 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject25(Dynamic) from {n:Int} { @:from static function via(v:B):InObject25 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject26(Dynamic) from {n:Int} { @:from static function via(v:I):InObject26 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject27(Dynamic) from {n:Int} { @:from static function via(v:Null<B>):InObject27 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject28(Dynamic) from {n:Int} { @:from static function via(v:Dynamic):InObject28 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject29(Dynamic) from {n:Int} { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject30(Dynamic) from Dynamic { @:from static function via(v:A):InObject30 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject31(Dynamic) from Dynamic { @:from static function via(v:B):InObject31 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject32(Dynamic) from Dynamic { @:from static function via(v:I):InObject32 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject33(Dynamic) from Dynamic { @:from static function via(v:Null<B>):InObject33 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject34(Dynamic) from Dynamic { @:from static function via(v:{n:Int}):InObject34 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject35(Dynamic) from Dynamic { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InObject36(Dynamic) { @:from static function one(v:A):InObject36 return cast "one"; @:from static function two(v:B):InObject36 return cast "two"; public function tell():String return this; }
abstract InObject37(Dynamic) { @:from static function one(v:A):InObject37 return cast "one"; @:from static function two(v:I):InObject37 return cast "two"; public function tell():String return this; }
abstract InObject38(Dynamic) { @:from static function one(v:A):InObject38 return cast "one"; @:from static function two(v:Null<B>):InObject38 return cast "two"; public function tell():String return this; }
abstract InObject39(Dynamic) { @:from static function one(v:A):InObject39 return cast "one"; @:from static function two(v:{n:Int}):InObject39 return cast "two"; public function tell():String return this; }
abstract InObject40(Dynamic) { @:from static function one(v:A):InObject40 return cast "one"; @:from static function two(v:Dynamic):InObject40 return cast "two"; public function tell():String return this; }
abstract InObject41(Dynamic) { @:from static function one(v:B):InObject41 return cast "one"; @:from static function two(v:I):InObject41 return cast "two"; public function tell():String return this; }
abstract InObject42(Dynamic) { @:from static function one(v:B):InObject42 return cast "one"; @:from static function two(v:Null<B>):InObject42 return cast "two"; public function tell():String return this; }
abstract InObject43(Dynamic) { @:from static function one(v:B):InObject43 return cast "one"; @:from static function two(v:{n:Int}):InObject43 return cast "two"; public function tell():String return this; }
abstract InObject44(Dynamic) { @:from static function one(v:B):InObject44 return cast "one"; @:from static function two(v:Dynamic):InObject44 return cast "two"; public function tell():String return this; }
abstract InObject45(Dynamic) { @:from static function one(v:I):InObject45 return cast "one"; @:from static function two(v:Null<B>):InObject45 return cast "two"; public function tell():String return this; }
abstract InObject46(Dynamic) { @:from static function one(v:I):InObject46 return cast "one"; @:from static function two(v:{n:Int}):InObject46 return cast "two"; public function tell():String return this; }
abstract InObject47(Dynamic) { @:from static function one(v:I):InObject47 return cast "one"; @:from static function two(v:Dynamic):InObject47 return cast "two"; public function tell():String return this; }
abstract InObject48(Dynamic) { @:from static function one(v:Null<B>):InObject48 return cast "one"; @:from static function two(v:{n:Int}):InObject48 return cast "two"; public function tell():String return this; }
abstract InObject49(Dynamic) { @:from static function one(v:Null<B>):InObject49 return cast "one"; @:from static function two(v:Dynamic):InObject49 return cast "two"; public function tell():String return this; }
abstract InObject50(Dynamic) { @:from static function one(v:{n:Int}):InObject50 return cast "one"; @:from static function two(v:Dynamic):InObject50 return cast "two"; public function tell():String return this; }
