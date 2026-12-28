package twins.given;

/** Null declared as an abstract, which its functions are asked with like any other value. */
class Nothings {
	static var name:Called = null;
	static var half:Null<Halves> = null;
	static var read:Read = null;
	static var some:Read = new Read("w");
	static var shown:Shown = null;

	static function make():Called return null;

	static function truth(v:Truth):String return v ? "yes" : "no";

	public static function asked():Void {
		var o:{name:Called} = {name: null};
		var l:Array<Called> = [null];
		var z:Called = null;
		Say.that(z.show());
		Say.that(name.show());
		Say.that(make().show());
		Say.that(o.name.show());
		Say.that(l[0].show());
		Say.that(z.size);
		Say.that(name.size);
		Say.that(make().size);
		Say.that(o.name.size);
		Say.that(l[0].size);
		Say.that(half.half);
		Say.that(z.over);
		var f = z.show;
		Say.that(f());
		Say.that([for (x in z) x].join(""));
	}

	public static function elements():Void {
		var o:{name:Called} = {name: null};
		var l:Array<Called> = [null];
		var z:Called = null;
		Say.that(z[1]);
		Say.that(name[1]);
		Say.that(make()[1]);
		Say.that(o.name[1]);
		Say.that(l[0][1]);
		Called.log = "";
		z[1] = "p";
		o.name[2] = "p";
		l[0][3] = "p";
		z.size = 5;
		o.name.size = 6;
		l[0].size = 7;
		Say.that(Called.log);
	}

	public static function operators():Void {
		var z:Called = null;
		Say.that(z + "x");
		Say.that("x" + z);
		Say.that(-z);
		Say.that(!z);
		Say.that(z > z);
		Say.that(z == null);
		Say.that(z == "x");
	}

	public static function conditions():Void {
		var y:Truth = "x";
		var n:Truth = null;
		var o:{n:Truth} = {n: null};
		Say.that(y ? 1 : 2);
		Say.that(n ? 1 : 2);
		Say.that(o.n ? 1 : 2);
		Say.that(truth(n));
		Say.that(truth(null));
		var c = 0;
		while (n) {
			c++;
			if (c > 2)
				break;
		}
		do {
			c++;
			if (c > 5)
				break;
		} while (n);
		Say.that(c);
		var b:Bool = n;
		Say.that(b);
		Say.that([for (q in 0...2) if (n) q].length);
	}

	public static function steps():Void {
		var z:Count = null;
		z++;
		Say.that(z.tell());
		z = null;
		++z;
		Say.that(z.tell());
		var o:{z:Count} = {z: null};
		o.z++;
		Say.that(o.z.tell());
		var l:Array<Count> = [null, 5];
		l[0]++;
		Say.that(l[0].tell());
		z = null;
		Say.that((-z : Count).tell());
		z *= 3;
		Say.that(z.tell());
		z = null;
		z.half += 3;
		Say.that(z.half);
	}

	public static function texts():Void {
		Say.that(read == "nothing");
		Say.that("nothing" == read);
		Say.that(some == "<w>");
		Say.that("" + read);
		Say.that(read + "!");
		Say.that('$read and $some');
		var s:String = read;
		Say.that(s);
		s = "a";
		s += read;
		Say.that(s);
		var l:Array<String> = [read, some];
		Say.that(l.join(","));
		Say.that(read == null);
		Say.that("" + shown);
		Say.that(shown + "!");
		s = "b";
		s += shown;
		Say.that(s);
		Say.that(shown == null);
	}
}

abstract Halves(Int) {
	public var half(get, never):Int;

	function get_half():Int return 7;
}

abstract Called(String) from String {
	public static var log:String = "";

	public var size(get, set):Int;

	public var over(get, never):String;

	function get_size():Int return this == null ? -1 : this.length;

	function set_size(v:Int):Int {
		log += "s" + v;
		return v;
	}

	inline function get_over():String return "over" + this;

	public function show():String return "word" + this;

	public function iterator():Iterator<String> return ["a", "b"].iterator();

	@:arrayAccess function at(i:Int):String return "at" + i;

	@:arrayAccess function put(i:Int, v:String):String {
		log += "p" + i;
		return v;
	}

	@:op(A + B) static function plus(a:Called, b:String):String return "plus" + b;

	@:op(-A) static function neg(a:Called):String return "neg";

	@:op(!A) static function not(a:Called):String return "not";

	@:op(A > B) static function more(a:Called, b:Called):Bool return true;
}

abstract Truth(String) from String {
	@:to function toBool():Bool return this == null;
}

abstract Count(Null<Int>) from Null<Int> {
	public var half(get, set):Int;

	function get_half():Int return this == null ? 7 : 8;

	function set_half(v:Int):Int return v;

	public function tell():String return this == null ? "none" : "n" + this;

	@:op(A++) static function next(a:Count):Count return 100;

	@:op(++A) static function pre(a:Count):Count return 101;

	@:op(-A) static function neg(a:Count):Count return 102;

	@:op(A * B) static function mul(a:Count, b:Int):Count return 103;
}

abstract Read(String) {
	public function new(v:String) this = v;

	@:to function toText():String return this == null ? "nothing" : "<" + this + ">";
}

abstract Shown(String) {
	public function new(v:String) this = v;

	public function toString():String return this == null ? "nobody" : "(" + this + ")";
}
