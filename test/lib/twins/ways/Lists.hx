package twins.ways;

import twins.ways.Till;

/** Lists where an abstract takes them in several ways. */
class Lists {
	public static function fromInts():Void {
		Say.that({ var z:InList0 = [1, 2]; z.tell(); });
		Say.that({ var z:InList0 = [1.5]; z.tell(); });
		Say.that({ var z:InList0 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList0 = []; z.tell(); });
		Say.that({ var z:InList0 = Till.ints; z.tell(); });
		Say.that({ var z:InList0 = Till.floats; z.tell(); });
		Say.that({ var z:InList1 = [1, 2]; z.tell(); });
		Say.that({ var z:InList1 = [1.5]; z.tell(); });
		Say.that({ var z:InList1 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList1 = []; z.tell(); });
		Say.that({ var z:InList1 = [new B()]; z.tell(); });
		Say.that({ var z:InList1 = [new A()]; z.tell(); });
		Say.that({ var z:InList1 = Till.ints; z.tell(); });
		Say.that({ var z:InList1 = Till.floats; z.tell(); });
		Say.that({ var z:InList1 = Till.bs; z.tell(); });
		Say.that({ var z:InList2 = [1, 2]; z.tell(); });
		Say.that({ var z:InList2 = []; z.tell(); });
		Say.that({ var z:InList2 = [new A()]; z.tell(); });
		Say.that({ var z:InList2 = Till.ints; z.tell(); });
		Say.that({ var z:InList3 = [1, 2]; z.tell(); });
		Say.that({ var z:InList3 = []; z.tell(); });
		Say.that({ var z:InList3 = [new B()]; z.tell(); });
		Say.that({ var z:InList3 = Till.ints; z.tell(); });
		Say.that({ var z:InList3 = Till.bs; z.tell(); });
		Say.that({ var z:InList4 = [1, 2]; z.tell(); });
		Say.that({ var z:InList4 = []; z.tell(); });
		Say.that({ var z:InList4 = Till.ints; z.tell(); });
		Say.that({ var z:InList5 = [1, 2]; z.tell(); });
		Say.that({ var z:InList5 = []; z.tell(); });
		Say.that({ var z:InList5 = Till.ints; z.tell(); });
	}

	public static function fromFloats():Void {
		Say.that({ var z:InList6 = [1, 2]; z.tell(); });
		Say.that({ var z:InList6 = [1.5]; z.tell(); });
		Say.that({ var z:InList6 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList6 = []; z.tell(); });
		Say.that({ var z:InList6 = Till.ints; z.tell(); });
		Say.that({ var z:InList6 = Till.floats; z.tell(); });
		Say.that({ var z:InList7 = [1, 2]; z.tell(); });
		Say.that({ var z:InList7 = [1.5]; z.tell(); });
		Say.that({ var z:InList7 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList7 = []; z.tell(); });
		Say.that({ var z:InList7 = [new B()]; z.tell(); });
		Say.that({ var z:InList7 = [new A()]; z.tell(); });
		Say.that({ var z:InList7 = Till.ints; z.tell(); });
		Say.that({ var z:InList7 = Till.floats; z.tell(); });
		Say.that({ var z:InList7 = Till.bs; z.tell(); });
		Say.that({ var z:InList8 = [1.5]; z.tell(); });
		Say.that({ var z:InList8 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList8 = []; z.tell(); });
		Say.that({ var z:InList8 = [new A()]; z.tell(); });
		Say.that({ var z:InList8 = Till.floats; z.tell(); });
		Say.that({ var z:InList9 = [1.5]; z.tell(); });
		Say.that({ var z:InList9 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList9 = []; z.tell(); });
		Say.that({ var z:InList9 = [new B()]; z.tell(); });
		Say.that({ var z:InList9 = Till.floats; z.tell(); });
		Say.that({ var z:InList9 = Till.bs; z.tell(); });
		Say.that({ var z:InList10 = [1, 2]; z.tell(); });
		Say.that({ var z:InList10 = [1.5]; z.tell(); });
		Say.that({ var z:InList10 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList10 = []; z.tell(); });
		Say.that({ var z:InList10 = Till.ints; z.tell(); });
		Say.that({ var z:InList10 = Till.floats; z.tell(); });
		Say.that({ var z:InList11 = [1, 2]; z.tell(); });
		Say.that({ var z:InList11 = [1.5]; z.tell(); });
		Say.that({ var z:InList11 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList11 = []; z.tell(); });
		Say.that({ var z:InList11 = Till.floats; z.tell(); });
	}

	public static function fromAnything():Void {
		Say.that({ var z:InList12 = [1, 2]; z.tell(); });
		Say.that({ var z:InList12 = [1.5]; z.tell(); });
		Say.that({ var z:InList12 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList12 = []; z.tell(); });
		Say.that({ var z:InList12 = [new B()]; z.tell(); });
		Say.that({ var z:InList12 = [new A()]; z.tell(); });
		Say.that({ var z:InList12 = Till.ints; z.tell(); });
		Say.that({ var z:InList12 = Till.floats; z.tell(); });
		Say.that({ var z:InList12 = Till.bs; z.tell(); });
		Say.that({ var z:InList13 = [1, 2]; z.tell(); });
		Say.that({ var z:InList13 = [1.5]; z.tell(); });
		Say.that({ var z:InList13 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList13 = []; z.tell(); });
		Say.that({ var z:InList13 = [new B()]; z.tell(); });
		Say.that({ var z:InList13 = [new A()]; z.tell(); });
		Say.that({ var z:InList13 = Till.ints; z.tell(); });
		Say.that({ var z:InList13 = Till.floats; z.tell(); });
		Say.that({ var z:InList13 = Till.bs; z.tell(); });
		Say.that({ var z:InList14 = [1, 2]; z.tell(); });
		Say.that({ var z:InList14 = [1.5]; z.tell(); });
		Say.that({ var z:InList14 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList14 = []; z.tell(); });
		Say.that({ var z:InList14 = [new B()]; z.tell(); });
		Say.that({ var z:InList14 = [new A()]; z.tell(); });
		Say.that({ var z:InList14 = Till.ints; z.tell(); });
		Say.that({ var z:InList14 = Till.floats; z.tell(); });
		Say.that({ var z:InList14 = Till.bs; z.tell(); });
		Say.that({ var z:InList15 = [1, 2]; z.tell(); });
		Say.that({ var z:InList15 = [1.5]; z.tell(); });
		Say.that({ var z:InList15 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList15 = []; z.tell(); });
		Say.that({ var z:InList15 = [new B()]; z.tell(); });
		Say.that({ var z:InList15 = [new A()]; z.tell(); });
		Say.that({ var z:InList15 = Till.ints; z.tell(); });
		Say.that({ var z:InList15 = Till.floats; z.tell(); });
		Say.that({ var z:InList15 = Till.bs; z.tell(); });
		Say.that({ var z:InList16 = [1, 2]; z.tell(); });
		Say.that({ var z:InList16 = [1.5]; z.tell(); });
		Say.that({ var z:InList16 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList16 = []; z.tell(); });
	}

	public static function fromAnythingMore():Void {
		Say.that({ var z:InList16 = [new B()]; z.tell(); });
		Say.that({ var z:InList16 = [new A()]; z.tell(); });
		Say.that({ var z:InList16 = Till.ints; z.tell(); });
		Say.that({ var z:InList16 = Till.floats; z.tell(); });
		Say.that({ var z:InList16 = Till.bs; z.tell(); });
		Say.that({ var z:InList17 = [1, 2]; z.tell(); });
		Say.that({ var z:InList17 = [1.5]; z.tell(); });
		Say.that({ var z:InList17 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList17 = []; z.tell(); });
		Say.that({ var z:InList17 = [new B()]; z.tell(); });
		Say.that({ var z:InList17 = [new A()]; z.tell(); });
		Say.that({ var z:InList17 = Till.ints; z.tell(); });
		Say.that({ var z:InList17 = Till.floats; z.tell(); });
		Say.that({ var z:InList17 = Till.bs; z.tell(); });
	}

	public static function fromBases():Void {
		Say.that({ var z:InList18 = [1, 2]; z.tell(); });
		Say.that({ var z:InList18 = []; z.tell(); });
		Say.that({ var z:InList18 = [new A()]; z.tell(); });
		Say.that({ var z:InList18 = Till.ints; z.tell(); });
		Say.that({ var z:InList19 = [1.5]; z.tell(); });
		Say.that({ var z:InList19 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList19 = []; z.tell(); });
		Say.that({ var z:InList19 = [new A()]; z.tell(); });
		Say.that({ var z:InList19 = Till.floats; z.tell(); });
		Say.that({ var z:InList20 = [1, 2]; z.tell(); });
		Say.that({ var z:InList20 = [1.5]; z.tell(); });
		Say.that({ var z:InList20 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList20 = []; z.tell(); });
		Say.that({ var z:InList20 = [new B()]; z.tell(); });
		Say.that({ var z:InList20 = [new A()]; z.tell(); });
		Say.that({ var z:InList20 = Till.ints; z.tell(); });
		Say.that({ var z:InList20 = Till.floats; z.tell(); });
		Say.that({ var z:InList20 = Till.bs; z.tell(); });
		Say.that({ var z:InList21 = []; z.tell(); });
		Say.that({ var z:InList21 = [new B()]; z.tell(); });
		Say.that({ var z:InList21 = [new A()]; z.tell(); });
		Say.that({ var z:InList21 = Till.bs; z.tell(); });
		Say.that({ var z:InList22 = [1, 2]; z.tell(); });
		Say.that({ var z:InList22 = []; z.tell(); });
		Say.that({ var z:InList22 = [new A()]; z.tell(); });
		Say.that({ var z:InList22 = Till.ints; z.tell(); });
		Say.that({ var z:InList23 = []; z.tell(); });
		Say.that({ var z:InList23 = [new B()]; z.tell(); });
		Say.that({ var z:InList23 = [new A()]; z.tell(); });
	}

	public static function fromDeriveds():Void {
		Say.that({ var z:InList24 = [1, 2]; z.tell(); });
		Say.that({ var z:InList24 = []; z.tell(); });
		Say.that({ var z:InList24 = [new B()]; z.tell(); });
		Say.that({ var z:InList24 = Till.ints; z.tell(); });
		Say.that({ var z:InList24 = Till.bs; z.tell(); });
		Say.that({ var z:InList25 = [1.5]; z.tell(); });
		Say.that({ var z:InList25 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList25 = []; z.tell(); });
		Say.that({ var z:InList25 = [new B()]; z.tell(); });
		Say.that({ var z:InList25 = Till.floats; z.tell(); });
		Say.that({ var z:InList25 = Till.bs; z.tell(); });
		Say.that({ var z:InList26 = [1, 2]; z.tell(); });
		Say.that({ var z:InList26 = [1.5]; z.tell(); });
		Say.that({ var z:InList26 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList26 = []; z.tell(); });
		Say.that({ var z:InList26 = [new B()]; z.tell(); });
		Say.that({ var z:InList26 = [new A()]; z.tell(); });
		Say.that({ var z:InList26 = Till.ints; z.tell(); });
		Say.that({ var z:InList26 = Till.floats; z.tell(); });
		Say.that({ var z:InList26 = Till.bs; z.tell(); });
		Say.that({ var z:InList27 = []; z.tell(); });
		Say.that({ var z:InList27 = [new B()]; z.tell(); });
		Say.that({ var z:InList27 = [new A()]; z.tell(); });
		Say.that({ var z:InList27 = Till.bs; z.tell(); });
		Say.that({ var z:InList28 = [1, 2]; z.tell(); });
		Say.that({ var z:InList28 = []; z.tell(); });
		Say.that({ var z:InList28 = [new B()]; z.tell(); });
		Say.that({ var z:InList28 = Till.ints; z.tell(); });
		Say.that({ var z:InList28 = Till.bs; z.tell(); });
		Say.that({ var z:InList29 = []; z.tell(); });
		Say.that({ var z:InList29 = [new B()]; z.tell(); });
		Say.that({ var z:InList29 = Till.bs; z.tell(); });
	}

	public static function fromIterable():Void {
		Say.that({ var z:InList30 = [1, 2]; z.tell(); });
		Say.that({ var z:InList30 = []; z.tell(); });
		Say.that({ var z:InList30 = Till.ints; z.tell(); });
		Say.that({ var z:InList31 = [1, 2]; z.tell(); });
		Say.that({ var z:InList31 = [1.5]; z.tell(); });
		Say.that({ var z:InList31 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList31 = []; z.tell(); });
		Say.that({ var z:InList31 = Till.ints; z.tell(); });
		Say.that({ var z:InList31 = Till.floats; z.tell(); });
		Say.that({ var z:InList32 = [1, 2]; z.tell(); });
		Say.that({ var z:InList32 = [1.5]; z.tell(); });
		Say.that({ var z:InList32 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList32 = []; z.tell(); });
		Say.that({ var z:InList32 = [new B()]; z.tell(); });
		Say.that({ var z:InList32 = [new A()]; z.tell(); });
		Say.that({ var z:InList32 = Till.ints; z.tell(); });
		Say.that({ var z:InList32 = Till.floats; z.tell(); });
		Say.that({ var z:InList32 = Till.bs; z.tell(); });
		Say.that({ var z:InList33 = [1, 2]; z.tell(); });
		Say.that({ var z:InList33 = []; z.tell(); });
		Say.that({ var z:InList33 = [new A()]; z.tell(); });
		Say.that({ var z:InList33 = Till.ints; z.tell(); });
		Say.that({ var z:InList34 = [1, 2]; z.tell(); });
		Say.that({ var z:InList34 = []; z.tell(); });
		Say.that({ var z:InList34 = [new B()]; z.tell(); });
		Say.that({ var z:InList34 = Till.ints; z.tell(); });
		Say.that({ var z:InList34 = Till.bs; z.tell(); });
		Say.that({ var z:InList35 = [1, 2]; z.tell(); });
		Say.that({ var z:InList35 = []; z.tell(); });
		Say.that({ var z:InList35 = Till.ints; z.tell(); });
	}

	public static function byInts():Void {
		Say.that({ var z:InList36 = [1, 2]; z.tell(); });
		Say.that({ var z:InList36 = [1.5]; z.tell(); });
		Say.that({ var z:InList36 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList36 = []; z.tell(); });
		Say.that({ var z:InList36 = Till.ints; z.tell(); });
		Say.that({ var z:InList36 = Till.floats; z.tell(); });
		Say.that({ var z:InList37 = [1, 2]; z.tell(); });
		Say.that({ var z:InList37 = [1.5]; z.tell(); });
		Say.that({ var z:InList37 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList37 = []; z.tell(); });
		Say.that({ var z:InList37 = [new B()]; z.tell(); });
		Say.that({ var z:InList37 = [new A()]; z.tell(); });
		Say.that({ var z:InList37 = Till.ints; z.tell(); });
		Say.that({ var z:InList37 = Till.floats; z.tell(); });
		Say.that({ var z:InList37 = Till.bs; z.tell(); });
		Say.that({ var z:InList38 = [1, 2]; z.tell(); });
		Say.that({ var z:InList38 = []; z.tell(); });
		Say.that({ var z:InList38 = [new A()]; z.tell(); });
		Say.that({ var z:InList38 = Till.ints; z.tell(); });
		Say.that({ var z:InList39 = [1, 2]; z.tell(); });
		Say.that({ var z:InList39 = []; z.tell(); });
		Say.that({ var z:InList39 = [new B()]; z.tell(); });
		Say.that({ var z:InList39 = Till.ints; z.tell(); });
		Say.that({ var z:InList39 = Till.bs; z.tell(); });
		Say.that({ var z:InList40 = [1, 2]; z.tell(); });
		Say.that({ var z:InList40 = []; z.tell(); });
		Say.that({ var z:InList40 = Till.ints; z.tell(); });
	}

	public static function byFloats():Void {
		Say.that({ var z:InList41 = [1, 2]; z.tell(); });
		Say.that({ var z:InList41 = [1.5]; z.tell(); });
		Say.that({ var z:InList41 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList41 = []; z.tell(); });
		Say.that({ var z:InList41 = [new B()]; z.tell(); });
		Say.that({ var z:InList41 = [new A()]; z.tell(); });
		Say.that({ var z:InList41 = Till.ints; z.tell(); });
		Say.that({ var z:InList41 = Till.floats; z.tell(); });
		Say.that({ var z:InList41 = Till.bs; z.tell(); });
		Say.that({ var z:InList42 = [1.5]; z.tell(); });
		Say.that({ var z:InList42 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList42 = []; z.tell(); });
		Say.that({ var z:InList42 = [new A()]; z.tell(); });
		Say.that({ var z:InList42 = Till.floats; z.tell(); });
		Say.that({ var z:InList43 = [1.5]; z.tell(); });
		Say.that({ var z:InList43 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList43 = []; z.tell(); });
		Say.that({ var z:InList43 = [new B()]; z.tell(); });
		Say.that({ var z:InList43 = Till.floats; z.tell(); });
		Say.that({ var z:InList43 = Till.bs; z.tell(); });
		Say.that({ var z:InList44 = [1, 2]; z.tell(); });
		Say.that({ var z:InList44 = [1.5]; z.tell(); });
		Say.that({ var z:InList44 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList44 = []; z.tell(); });
		Say.that({ var z:InList44 = Till.ints; z.tell(); });
		Say.that({ var z:InList44 = Till.floats; z.tell(); });
	}

	public static function byAnything():Void {
		Say.that({ var z:InList45 = [1, 2]; z.tell(); });
		Say.that({ var z:InList45 = [1.5]; z.tell(); });
		Say.that({ var z:InList45 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList45 = []; z.tell(); });
		Say.that({ var z:InList45 = [new B()]; z.tell(); });
		Say.that({ var z:InList45 = [new A()]; z.tell(); });
		Say.that({ var z:InList45 = Till.ints; z.tell(); });
		Say.that({ var z:InList45 = Till.floats; z.tell(); });
		Say.that({ var z:InList45 = Till.bs; z.tell(); });
		Say.that({ var z:InList46 = [1, 2]; z.tell(); });
		Say.that({ var z:InList46 = [1.5]; z.tell(); });
		Say.that({ var z:InList46 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList46 = []; z.tell(); });
		Say.that({ var z:InList46 = [new B()]; z.tell(); });
		Say.that({ var z:InList46 = [new A()]; z.tell(); });
		Say.that({ var z:InList46 = Till.ints; z.tell(); });
		Say.that({ var z:InList46 = Till.floats; z.tell(); });
		Say.that({ var z:InList46 = Till.bs; z.tell(); });
		Say.that({ var z:InList47 = [1, 2]; z.tell(); });
		Say.that({ var z:InList47 = [1.5]; z.tell(); });
		Say.that({ var z:InList47 = [1, 2.5]; z.tell(); });
		Say.that({ var z:InList47 = []; z.tell(); });
		Say.that({ var z:InList47 = [new B()]; z.tell(); });
		Say.that({ var z:InList47 = [new A()]; z.tell(); });
		Say.that({ var z:InList47 = Till.ints; z.tell(); });
		Say.that({ var z:InList47 = Till.floats; z.tell(); });
		Say.that({ var z:InList47 = Till.bs; z.tell(); });
	}

	public static function byBases():Void {
		Say.that({ var z:InList48 = []; z.tell(); });
		Say.that({ var z:InList48 = [new B()]; z.tell(); });
		Say.that({ var z:InList48 = [new A()]; z.tell(); });
		Say.that({ var z:InList48 = Till.bs; z.tell(); });
		Say.that({ var z:InList49 = [1, 2]; z.tell(); });
		Say.that({ var z:InList49 = []; z.tell(); });
		Say.that({ var z:InList49 = [new A()]; z.tell(); });
		Say.that({ var z:InList49 = Till.ints; z.tell(); });
	}

	public static function byDeriveds():Void {
		Say.that({ var z:InList50 = [1, 2]; z.tell(); });
		Say.that({ var z:InList50 = []; z.tell(); });
		Say.that({ var z:InList50 = [new B()]; z.tell(); });
		Say.that({ var z:InList50 = Till.ints; z.tell(); });
		Say.that({ var z:InList50 = Till.bs; z.tell(); });
	}
}

abstract InList0(Dynamic) from Array<Int> { @:from static function via(v:Array<Float>):InList0 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList1(Dynamic) from Array<Int> { @:from static function via(v:Array<Dynamic>):InList1 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList2(Dynamic) from Array<Int> { @:from static function via(v:Array<A>):InList2 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList3(Dynamic) from Array<Int> { @:from static function via(v:Array<B>):InList3 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList4(Dynamic) from Array<Int> { @:from static function via(v:Iterable<Int>):InList4 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList5(Dynamic) from Array<Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList6(Dynamic) from Array<Float> { @:from static function via(v:Array<Int>):InList6 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList7(Dynamic) from Array<Float> { @:from static function via(v:Array<Dynamic>):InList7 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList8(Dynamic) from Array<Float> { @:from static function via(v:Array<A>):InList8 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList9(Dynamic) from Array<Float> { @:from static function via(v:Array<B>):InList9 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList10(Dynamic) from Array<Float> { @:from static function via(v:Iterable<Int>):InList10 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList11(Dynamic) from Array<Float> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList12(Dynamic) from Array<Dynamic> { @:from static function via(v:Array<Int>):InList12 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList13(Dynamic) from Array<Dynamic> { @:from static function via(v:Array<Float>):InList13 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList14(Dynamic) from Array<Dynamic> { @:from static function via(v:Array<A>):InList14 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList15(Dynamic) from Array<Dynamic> { @:from static function via(v:Array<B>):InList15 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList16(Dynamic) from Array<Dynamic> { @:from static function via(v:Iterable<Int>):InList16 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList17(Dynamic) from Array<Dynamic> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList18(Dynamic) from Array<A> { @:from static function via(v:Array<Int>):InList18 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList19(Dynamic) from Array<A> { @:from static function via(v:Array<Float>):InList19 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList20(Dynamic) from Array<A> { @:from static function via(v:Array<Dynamic>):InList20 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList21(Dynamic) from Array<A> { @:from static function via(v:Array<B>):InList21 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList22(Dynamic) from Array<A> { @:from static function via(v:Iterable<Int>):InList22 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList23(Dynamic) from Array<A> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList24(Dynamic) from Array<B> { @:from static function via(v:Array<Int>):InList24 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList25(Dynamic) from Array<B> { @:from static function via(v:Array<Float>):InList25 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList26(Dynamic) from Array<B> { @:from static function via(v:Array<Dynamic>):InList26 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList27(Dynamic) from Array<B> { @:from static function via(v:Array<A>):InList27 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList28(Dynamic) from Array<B> { @:from static function via(v:Iterable<Int>):InList28 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList29(Dynamic) from Array<B> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList30(Dynamic) from Iterable<Int> { @:from static function via(v:Array<Int>):InList30 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList31(Dynamic) from Iterable<Int> { @:from static function via(v:Array<Float>):InList31 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList32(Dynamic) from Iterable<Int> { @:from static function via(v:Array<Dynamic>):InList32 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList33(Dynamic) from Iterable<Int> { @:from static function via(v:Array<A>):InList33 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList34(Dynamic) from Iterable<Int> { @:from static function via(v:Array<B>):InList34 return cast "via"; public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList35(Dynamic) from Iterable<Int> { public function tell():String return (this : Dynamic) == "via" ? "via" : "as"; }
abstract InList36(Dynamic) { @:from static function one(v:Array<Int>):InList36 return cast "one"; @:from static function two(v:Array<Float>):InList36 return cast "two"; public function tell():String return this; }
abstract InList37(Dynamic) { @:from static function one(v:Array<Int>):InList37 return cast "one"; @:from static function two(v:Array<Dynamic>):InList37 return cast "two"; public function tell():String return this; }
abstract InList38(Dynamic) { @:from static function one(v:Array<Int>):InList38 return cast "one"; @:from static function two(v:Array<A>):InList38 return cast "two"; public function tell():String return this; }
abstract InList39(Dynamic) { @:from static function one(v:Array<Int>):InList39 return cast "one"; @:from static function two(v:Array<B>):InList39 return cast "two"; public function tell():String return this; }
abstract InList40(Dynamic) { @:from static function one(v:Array<Int>):InList40 return cast "one"; @:from static function two(v:Iterable<Int>):InList40 return cast "two"; public function tell():String return this; }
abstract InList41(Dynamic) { @:from static function one(v:Array<Float>):InList41 return cast "one"; @:from static function two(v:Array<Dynamic>):InList41 return cast "two"; public function tell():String return this; }
abstract InList42(Dynamic) { @:from static function one(v:Array<Float>):InList42 return cast "one"; @:from static function two(v:Array<A>):InList42 return cast "two"; public function tell():String return this; }
abstract InList43(Dynamic) { @:from static function one(v:Array<Float>):InList43 return cast "one"; @:from static function two(v:Array<B>):InList43 return cast "two"; public function tell():String return this; }
abstract InList44(Dynamic) { @:from static function one(v:Array<Float>):InList44 return cast "one"; @:from static function two(v:Iterable<Int>):InList44 return cast "two"; public function tell():String return this; }
abstract InList45(Dynamic) { @:from static function one(v:Array<Dynamic>):InList45 return cast "one"; @:from static function two(v:Array<A>):InList45 return cast "two"; public function tell():String return this; }
abstract InList46(Dynamic) { @:from static function one(v:Array<Dynamic>):InList46 return cast "one"; @:from static function two(v:Array<B>):InList46 return cast "two"; public function tell():String return this; }
abstract InList47(Dynamic) { @:from static function one(v:Array<Dynamic>):InList47 return cast "one"; @:from static function two(v:Iterable<Int>):InList47 return cast "two"; public function tell():String return this; }
abstract InList48(Dynamic) { @:from static function one(v:Array<A>):InList48 return cast "one"; @:from static function two(v:Array<B>):InList48 return cast "two"; public function tell():String return this; }
abstract InList49(Dynamic) { @:from static function one(v:Array<A>):InList49 return cast "one"; @:from static function two(v:Iterable<Int>):InList49 return cast "two"; public function tell():String return this; }
abstract InList50(Dynamic) { @:from static function one(v:Array<B>):InList50 return cast "one"; @:from static function two(v:Iterable<Int>):InList50 return cast "two"; public function tell():String return this; }
