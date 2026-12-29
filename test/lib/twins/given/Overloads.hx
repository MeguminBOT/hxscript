package twins.given;

/** Which of several functions of one name a call means. */
class Overloads {
	public static function statics():Void {
		Say.that(Many.on(1));
		Say.that(Many.on(1.5));
		Say.that(Many.on("a"));
		Say.that(Many.on(true));
		Say.that(Many.on([1]));
		Say.that(Many.on(new Sub()));
		Say.that(Many.on(new Base()));
		Say.that(Many.on(new Other()));
		Say.that(Many.on(1, 2));
		Say.that(Many.on(1, "b"));
		Say.that(Many.on(1, "b", "c", "d"));
	}

	public static function leftOut():Void {
		Say.that(Many.opt("x"));
		Say.that(Many.opt("x", 5));
		Say.that(Many.opt(3));
		Say.that(Many.opt(3, "y"));
	}

	public static function methods():Void {
		var m = new Many(7);
		Say.that(m.own(1));
		Say.that(m.own("s"));
		Say.that(m.both(1));
	}

	public static function ofModule():Void {
		Say.that(free(1));
		Say.that(free("s"));
	}
}

class Base { public function new() {} }
class Sub extends Base {}
class Other extends Base {}

class Many {
	var n:Int;

	public function new(n:Int) this.n = n;

	overload extern static public inline function on(v:Float):String return "F" + v;
	overload extern static public inline function on(v:Int):String return "I" + v;
	overload extern static public inline function on(v:String):String return "S" + v;
	overload extern static public inline function on(v:Bool):String return "B" + v;
	overload extern static public inline function on(v:Array<Int>):String return "A" + v.length;
	overload extern static public inline function on(v:Base):String return "base";
	overload extern static public inline function on(v:Sub):String return "sub";
	overload extern static public inline function on(a:Int, b:Int):String return "II" + (a + b);
	overload extern static public inline function on(a:Int, b:String):String return "IS" + a + b;
	overload extern static public inline function on(a:Int, ...r:String):String return "R" + a + r.toArray().join("");
	overload extern static public inline function opt(a:String, b:Int = 9):String return "O" + a + b;
	overload extern static public inline function opt(a:Int, ?b:String):String return "P" + a + b;
	overload extern public inline function own(v:Int):String return "own" + (v + n);
	overload extern public inline function own(v:String):String return "own" + v + n;

	public function both(v:Int):String return own(v) + own("z");
}

overload extern inline function free(v:Int):String return "free" + v;
overload extern inline function free(v:String):String return "freeS" + v;
