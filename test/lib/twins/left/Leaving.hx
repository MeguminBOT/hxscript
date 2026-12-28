package twins.left;

import twins.left.Till;

/** Values of abstracts where another type is wanted that they become in several ways. */
class Leaving {
	public static function byFunction():Void {
		Say.that({ var w:Int = new Out0(1); Std.string(w); });
		Say.that({ var w:Float = new Out0(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out0(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out0(1); Std.string(w); });
		Say.that({ var w:Any = new Out0(1); Std.string(w); });
		Say.that({ var w:Float = new Out1(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out1(1); Std.string(w); });
		Say.that({ var w:Any = new Out1(1); Std.string(w); });
		Say.that({ var w:Int = new Out2(1); Std.string(w); });
		Say.that({ var w:Float = new Out2(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out2(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out2(1); Std.string(w); });
		Say.that({ var w:Any = new Out2(1); Std.string(w); });
		Say.that({ var w:String = new Out3("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out3("as"); Std.string(w); });
		Say.that({ var w:Any = new Out3("as"); Std.string(w); });
		Say.that({ var w:String = new Out4("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out4(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out5(1); Std.string(w); });
		Say.that({ var w:Any = new Out5(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out6(1); Std.string(w); });
		Say.that({ var w:Cents = new Out6(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out6(1); Std.string(w); });
	}

	public static function asAny():Void {
		Say.that({ var w:Any = new Out4(1); Std.string(w); });
		Say.that({ var w:Any = new Out11(1); Std.string(w); });
		Say.that({ var w:Any = new Out18(1); Std.string(w); });
		Say.that({ var w:Any = new Out25(1); Std.string(w); });
		Say.that({ var w:Any = new Out32("as"); Std.string(w); });
		Say.that({ var w:Any = new Out47(1); Std.string(w); });
		Say.that({ var w:Any = new Out54(1); Std.string(w); });
	}

	public static function intoInt():Void {
		Say.that({ var w:Int = new Out7(1); Std.string(w); });
		Say.that({ var w:Float = new Out7(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out7(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out7(1); Std.string(w); });
		Say.that({ var w:Any = new Out7(1); Std.string(w); });
		Say.that({ var w:Int = new Out8(1); Std.string(w); });
		Say.that({ var w:Float = new Out8(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out8(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out8(1); Std.string(w); });
		Say.that({ var w:Any = new Out8(1); Std.string(w); });
		Say.that({ var w:Int = new Out9(1); Std.string(w); });
		Say.that({ var w:Float = new Out9(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out9(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out9(1); Std.string(w); });
		Say.that({ var w:Any = new Out9(1); Std.string(w); });
		Say.that({ var w:Int = new Out10(1); Std.string(w); });
		Say.that({ var w:Float = new Out10(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out10(1); Std.string(w); });
		Say.that({ var w:String = new Out10("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out10("as"); Std.string(w); });
		Say.that({ var w:Any = new Out10("as"); Std.string(w); });
		Say.that({ var w:Int = new Out11(1); Std.string(w); });
		Say.that({ var w:Float = new Out11(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out11(1); Std.string(w); });
		Say.that({ var w:String = new Out11("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out11(1); Std.string(w); });
		Say.that({ var w:Int = new Out12(1); Std.string(w); });
		Say.that({ var w:Float = new Out12(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out12(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out12(1); Std.string(w); });
		Say.that({ var w:Any = new Out12(1); Std.string(w); });
		Say.that({ var w:Int = new Out13(1); Std.string(w); });
		Say.that({ var w:Float = new Out13(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out13(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out13(1); Std.string(w); });
		Say.that({ var w:Cents = new Out13(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out13(1); Std.string(w); });
	}

	public static function intoFloat():Void {
		Say.that({ var w:Float = new Out14(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out14(1); Std.string(w); });
		Say.that({ var w:Any = new Out14(1); Std.string(w); });
		Say.that({ var w:Int = new Out15(1); Std.string(w); });
		Say.that({ var w:Float = new Out15(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out15(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out15(1); Std.string(w); });
		Say.that({ var w:Any = new Out15(1); Std.string(w); });
		Say.that({ var w:Int = new Out16(1); Std.string(w); });
		Say.that({ var w:Float = new Out16(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out16(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out16(1); Std.string(w); });
		Say.that({ var w:Any = new Out16(1); Std.string(w); });
		Say.that({ var w:Float = new Out17(1); Std.string(w); });
		Say.that({ var w:String = new Out17("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out17("as"); Std.string(w); });
		Say.that({ var w:Any = new Out17("as"); Std.string(w); });
		Say.that({ var w:Float = new Out18(1); Std.string(w); });
		Say.that({ var w:String = new Out18("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out18(1); Std.string(w); });
		Say.that({ var w:Float = new Out19(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out19(1); Std.string(w); });
		Say.that({ var w:Any = new Out19(1); Std.string(w); });
		Say.that({ var w:Float = new Out20(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out20(1); Std.string(w); });
		Say.that({ var w:Cents = new Out20(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out20(1); Std.string(w); });
	}

	public static function intoNullInt():Void {
		Say.that({ var w:Int = new Out21(1); Std.string(w); });
		Say.that({ var w:Float = new Out21(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out21(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out21(1); Std.string(w); });
		Say.that({ var w:Any = new Out21(1); Std.string(w); });
		Say.that({ var w:Int = new Out22(1); Std.string(w); });
		Say.that({ var w:Float = new Out22(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out22(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out22(1); Std.string(w); });
		Say.that({ var w:Any = new Out22(1); Std.string(w); });
		Say.that({ var w:Int = new Out23(1); Std.string(w); });
		Say.that({ var w:Float = new Out23(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out23(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out23(1); Std.string(w); });
		Say.that({ var w:Any = new Out23(1); Std.string(w); });
		Say.that({ var w:Int = new Out24(1); Std.string(w); });
		Say.that({ var w:Float = new Out24(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out24(1); Std.string(w); });
		Say.that({ var w:String = new Out24("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out24("as"); Std.string(w); });
		Say.that({ var w:Any = new Out24("as"); Std.string(w); });
		Say.that({ var w:Int = new Out25(1); Std.string(w); });
		Say.that({ var w:Float = new Out25(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out25(1); Std.string(w); });
		Say.that({ var w:String = new Out25("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out25(1); Std.string(w); });
		Say.that({ var w:Int = new Out26(1); Std.string(w); });
		Say.that({ var w:Float = new Out26(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out26(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out26(1); Std.string(w); });
		Say.that({ var w:Any = new Out26(1); Std.string(w); });
		Say.that({ var w:Int = new Out27(1); Std.string(w); });
		Say.that({ var w:Float = new Out27(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out27(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out27(1); Std.string(w); });
		Say.that({ var w:Cents = new Out27(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out27(1); Std.string(w); });
	}

	public static function intoString():Void {
		Say.that({ var w:String = new Out28("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out28("as"); Std.string(w); });
		Say.that({ var w:Any = new Out28("as"); Std.string(w); });
		Say.that({ var w:Int = new Out29(1); Std.string(w); });
		Say.that({ var w:Float = new Out29(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out29(1); Std.string(w); });
		Say.that({ var w:String = new Out29("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out29("as"); Std.string(w); });
		Say.that({ var w:Any = new Out29("as"); Std.string(w); });
		Say.that({ var w:Float = new Out30(1); Std.string(w); });
		Say.that({ var w:String = new Out30("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out30("as"); Std.string(w); });
		Say.that({ var w:Any = new Out30("as"); Std.string(w); });
		Say.that({ var w:Int = new Out31(1); Std.string(w); });
		Say.that({ var w:Float = new Out31(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out31(1); Std.string(w); });
		Say.that({ var w:String = new Out31("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out31("as"); Std.string(w); });
		Say.that({ var w:Any = new Out31("as"); Std.string(w); });
		Say.that({ var w:String = new Out32("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out32("as"); Std.string(w); });
		Say.that({ var w:String = new Out33("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out33("as"); Std.string(w); });
		Say.that({ var w:Any = new Out33("as"); Std.string(w); });
		Say.that({ var w:String = new Out34("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out34("as"); Std.string(w); });
		Say.that({ var w:Cents = new Out34(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out34("as"); Std.string(w); });
	}

	public static function intoDynamic():Void {
		Say.that({ var w:Int = new Out35(1); Std.string(w); });
		Say.that({ var w:Float = new Out35(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out35(1); Std.string(w); });
		Say.that({ var w:String = new Out35("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out35(1); Std.string(w); });
		Say.that({ var w:Cents = new Out35(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out35(1); Std.string(w); });
		Say.that({ var w:Int = new Out36(1); Std.string(w); });
		Say.that({ var w:Float = new Out36(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out36(1); Std.string(w); });
		Say.that({ var w:String = new Out36("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out36(1); Std.string(w); });
		Say.that({ var w:Cents = new Out36(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out36(1); Std.string(w); });
		Say.that({ var w:Int = new Out37(1); Std.string(w); });
		Say.that({ var w:Float = new Out37(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out37(1); Std.string(w); });
		Say.that({ var w:String = new Out37("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out37(1); Std.string(w); });
		Say.that({ var w:Cents = new Out37(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out37(1); Std.string(w); });
		Say.that({ var w:Int = new Out38(1); Std.string(w); });
		Say.that({ var w:Float = new Out38(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out38(1); Std.string(w); });
		Say.that({ var w:String = new Out38("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out38(1); Std.string(w); });
		Say.that({ var w:Cents = new Out38(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out38(1); Std.string(w); });
		Say.that({ var w:Int = new Out39(1); Std.string(w); });
		Say.that({ var w:Float = new Out39(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out39(1); Std.string(w); });
		Say.that({ var w:String = new Out39("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out39("as"); Std.string(w); });
		Say.that({ var w:Cents = new Out39(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out39("as"); Std.string(w); });
		Say.that({ var w:Int = new Out40(1); Std.string(w); });
		Say.that({ var w:Float = new Out40(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out40(1); Std.string(w); });
		Say.that({ var w:String = new Out40("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out40(1); Std.string(w); });
	}

	public static function intoDynamicMore():Void {
		Say.that({ var w:Cents = new Out40(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out40(1); Std.string(w); });
		Say.that({ var w:Int = new Out41(1); Std.string(w); });
		Say.that({ var w:Float = new Out41(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out41(1); Std.string(w); });
		Say.that({ var w:String = new Out41("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out41(1); Std.string(w); });
		Say.that({ var w:Cents = new Out41(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out41(1); Std.string(w); });
	}

	public static function intoEnumAbstract():Void {
		Say.that({ var w:Dynamic = new Out42(1); Std.string(w); });
		Say.that({ var w:Any = new Out42(1); Std.string(w); });
		Say.that({ var w:Int = new Out43(1); Std.string(w); });
		Say.that({ var w:Float = new Out43(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out43(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out43(1); Std.string(w); });
		Say.that({ var w:Any = new Out43(1); Std.string(w); });
		Say.that({ var w:Float = new Out44(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out44(1); Std.string(w); });
		Say.that({ var w:Any = new Out44(1); Std.string(w); });
		Say.that({ var w:Int = new Out45(1); Std.string(w); });
		Say.that({ var w:Float = new Out45(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out45(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out45(1); Std.string(w); });
		Say.that({ var w:Any = new Out45(1); Std.string(w); });
		Say.that({ var w:String = new Out46("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out46("as"); Std.string(w); });
		Say.that({ var w:Any = new Out46("as"); Std.string(w); });
		Say.that({ var w:String = new Out47("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out47(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out48(1); Std.string(w); });
		Say.that({ var w:Cents = new Out48(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out48(1); Std.string(w); });
	}

	public static function intoAbstract():Void {
		Say.that({ var w:Dynamic = new Out49(1); Std.string(w); });
		Say.that({ var w:Cents = new Out49(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out49(1); Std.string(w); });
		Say.that({ var w:Int = new Out50(1); Std.string(w); });
		Say.that({ var w:Float = new Out50(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out50(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out50(1); Std.string(w); });
		Say.that({ var w:Cents = new Out50(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out50(1); Std.string(w); });
		Say.that({ var w:Float = new Out51(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out51(1); Std.string(w); });
		Say.that({ var w:Cents = new Out51(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out51(1); Std.string(w); });
		Say.that({ var w:Int = new Out52(1); Std.string(w); });
		Say.that({ var w:Float = new Out52(1); Std.string(w); });
		Say.that({ var w:Null<Int> = new Out52(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out52(1); Std.string(w); });
		Say.that({ var w:Cents = new Out52(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out52(1); Std.string(w); });
		Say.that({ var w:String = new Out53("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out53("as"); Std.string(w); });
		Say.that({ var w:Cents = new Out53(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out53("as"); Std.string(w); });
		Say.that({ var w:String = new Out54("as"); Std.string(w); });
		Say.that({ var w:Dynamic = new Out54(1); Std.string(w); });
		Say.that({ var w:Cents = new Out54(1); Std.string(w.raw()); });
		Say.that({ var w:Dynamic = new Out55(1); Std.string(w); });
		Say.that({ var w:Cents = new Out55(1); Std.string(w.raw()); });
		Say.that({ var w:Any = new Out55(1); Std.string(w); });
	}
}

abstract Out0(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out1(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out2(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out3(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out4(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out5(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out6(Dynamic) { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out11(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out18(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out25(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out32(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out47(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out54(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():Dynamic return "dynamic"; }
abstract Out7(Dynamic) to Int { public function new(v:Dynamic) this = v; }
abstract Out8(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out9(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out10(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out12(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out13(Dynamic) to Int { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out14(Dynamic) to Float { public function new(v:Dynamic) this = v; }
abstract Out15(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out16(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out17(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out19(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out20(Dynamic) to Float { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out21(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; }
abstract Out22(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out23(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out24(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out26(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out27(Dynamic) to Null<Int> { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out28(Dynamic) to String { public function new(v:Dynamic) this = v; }
abstract Out29(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out30(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out31(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out33(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out34(Dynamic) to String { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out35(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; }
abstract Out36(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out37(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out38(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out39(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out40(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
abstract Out41(Dynamic) to Dynamic { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out42(Dynamic) to Level { public function new(v:Dynamic) this = v; }
abstract Out43(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out44(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out45(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out46(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out48(Dynamic) to Level { public function new(v:Dynamic) this = v; @:to function via():Cents return new Cents(4); }
abstract Out49(Dynamic) to Cents { public function new(v:Dynamic) this = v; }
abstract Out50(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():Int return 2; }
abstract Out51(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():Float return 2.5; }
abstract Out52(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():Null<Int> return 3; }
abstract Out53(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():String return "via"; }
abstract Out55(Dynamic) to Cents { public function new(v:Dynamic) this = v; @:to function via():Level return High; }
