package twins.given;

/** Null where a number or a condition is declared, which is 0 and false on a static platform. */
class Zeros {
	static var whole:Null<Int> = null;
	static var part:Null<Float> = null;
	static var flag:Null<Bool> = null;
	static var kept:Int = 5;
	static var share:Float = 5.5;
	static var isOn:Bool = true;

	final own:Int;
	var some:Array<Int> = [];
	var other:Float = 1.5;

	function new(own:Int) this.own = own;

	static function int(v:Int):Int return v;

	static function float(v:Float):Float return v;

	static function bool(v:Bool):Bool return v;

	static function asInt(v:Null<Int>):Int return v;

	static function asFloat(v:Null<Float>):Float return v;

	static function asBool(v:Null<Bool>):Bool return v;

	static function left(?v:Int = 3, ?f:Float = 1.5, ?b:Bool = true):String return v + " " + f + " " + b;

	static function list(l:Array<Int>):Array<Int> return l;

	static function held(o:{n:Int, f:Float, b:Bool}):String return o.n + " " + o.f + " " + o.b;

	@:judges(cpp, hl)
	public static function variables():Void {
		var n:Int = whole;
		var f:Float = part;
		var b:Bool = flag;
		Say.that(n);
		Say.that(f);
		Say.that(b);
		n = 4;
		n = whole;
		f = 4.5;
		f = part;
		b = true;
		b = flag;
		Say.that(n);
		Say.that(f);
		Say.that(b);
		f = whole;
		Say.that(f);
		kept = whole;
		share = part;
		isOn = flag;
		Say.that(kept);
		Say.that(share);
		Say.that(isOn);
		var o = new Zeros(whole);
		o.other = part;
		Say.that(o.own);
		Say.that(o.other);
		o.other = 2.5;
		o.other = whole;
		Say.that(o.other);
	}

	@:judges(cpp, hl)
	public static function functions():Void {
		Say.that(int(whole));
		Say.that(float(part));
		Say.that(float(whole));
		Say.that(bool(flag));
		Say.that(asInt(whole));
		Say.that(asFloat(part));
		Say.that(asBool(flag));
		Say.that(asInt(null));
		Say.that(left(whole, part, flag));
		Say.that(left(whole));
		var f = function(v:Int):Int return v;
		Say.that(f(whole));
		var g:Null<Int>->Int = v -> v;
		Say.that(g(whole));
		var h:Int->Int = int;
		Say.that(h(whole));
		var k:Void->Int = () -> whole;
		Say.that(k());
		var m = int.bind(whole);
		Say.that(m());
	}

	@:judges(cpp, hl)
	public static function values():Void {
		Say.that((whole : Int));
		Say.that((part : Float));
		Say.that((flag : Bool));
		var c = kept < 100;
		var n:Int = c ? whole : 1;
		Say.that(n);
		n = if (c) whole else 2;
		Say.that(n);
		n = switch (c) {
			case true: whole;
			case false: 3;
		}
		Say.that(n);
		n = {
			kept;
			whole;
		}
		Say.that(n);
		n = try whole catch (e:Dynamic) 4;
		Say.that(n);
		var f:Float = c ? whole : 1.5;
		Say.that(f);
		Say.that(int(c ? whole : 1));
		var d:Dynamic = null;
		var i:Int = d;
		var p:Float = d;
		var b:Bool = d;
		Say.that(i);
		Say.that(p);
		Say.that(b);
		Say.that(int(d));
		Say.that(bool(d));
	}

	@:judges(cpp, hl)
	public static function reckoned():Void {
		Say.that(whole + 1);
		Say.that(1 + whole);
		Say.that(whole * 2);
		Say.that(-whole);
		Say.that(1.5 + part);
		Say.that(whole + 1.5);
		Say.that(whole / 2);
		Say.that(whole | 3);
		Say.that(whole << 1);
		Say.that(whole < 1);
		Say.that(whole > -1);
		Say.that(whole <= 0);
		Say.that(part < 0.5);
		Say.that(!flag);
		Say.that(flag || true);
		Say.that(flag ? 1 : 2);
		if (flag)
			Say.that("on");
		else
			Say.that("off");
		var n = whole;
		n++;
		Say.that(n);
		n = whole;
		n += 3;
		Say.that(n);
		var f = part;
		f -= 1.5;
		Say.that(f);
		Say.that([10, 20][whole]);
		Say.that("abc".charAt(whole));
		Say.that("abc".substr(whole, 2));
		for (i in whole...2)
			Say.that(i);
	}

	@:judges(cpp, hl)
	public static function lists():Void {
		var l:Array<Int> = [whole, 2];
		Say.that(l);
		Say.that(l[0]);
		l.push(whole);
		l.unshift(whole);
		l.insert(1, whole);
		Say.that(l);
		l[1] = 7;
		l[1] = whole;
		Say.that(l[1]);
		Say.that(l.length);
		Say.that(l.indexOf(whole));
		var f:Array<Float> = [part, 1.5];
		f.push(part);
		f[1] = part;
		Say.that(f);
		Say.that(list([whole]));
		var o = new Zeros(1);
		o.some = [whole, whole];
		o.some.push(whole);
		Say.that(o.some);
		var many:Array<Array<Int>> = [[whole], [1]];
		many[1][0] = whole;
		many.push([whole, 3]);
		Say.that(many);
		var made:Array<Int> = [for (i in 0...3) i == 1 ? whole : i];
		Say.that(made);
		Say.that([1, 2].map(function(x):Int return whole));
	}

	@:judges(cpp)
	public static function conditions():Void {
		var b:Array<Bool> = [flag, true];
		b.push(flag);
		b[1] = flag;
		Say.that(b);
	}

	@:judges(cpp, hl)
	public static function keys():Void {
		var m:Map<String, Int> = ["a" => whole, "b" => 2];
		Say.that(m["a"]);
		Say.that(m.exists("a"));
		m["b"] = whole;
		m.set("c", whole);
		Say.that(m["b"]);
		Say.that(m.get("c"));
		var n:Int = m["a"];
		Say.that(n);
		Say.that([for (v in m) v]);
		var k:Map<Int, String> = [whole => "none", 1 => "one"];
		Say.that(k[0]);
		Say.that(k[whole]);
		k[whole] = "zero";
		Say.that(k[0]);
		Say.that([for (i in k.keys()) i].length);
	}

	@:judges(hl)
	public static function fields():Void {
		var o:{n:Int, f:Float, b:Bool} = {n: whole, f: part, b: flag};
		Say.that(o.n);
		Say.that(o.f);
		Say.that(o.b);
		o.n = 4;
		o.n = whole;
		Say.that(o.n);
		o.f = whole;
		Say.that(o.f);
		Say.that(held({n: whole, f: part, b: flag}));
		var s:Spot = {x: whole, y: 2};
		Say.that(s.x + s.y);
		s.y = whole;
		Say.that(s.y);
		var l:Array<Spot> = [{x: whole, y: whole}];
		Say.that(l[0].x);
	}

	@:judges(cpp, hl)
	public static function constructors():Void {
		var v = Whole(whole);
		switch (v) {
			case Whole(n): Say.that(n);
			case _:
		}
		switch (Both(whole, flag)) {
			case Both(n, b):
				Say.that(n);
				Say.that(b);
			case _:
		}
		Say.that(Type.enumParameters(v));
		Say.that(Std.string(Both(whole, flag)));
	}
}

private typedef Spot = {
	x:Int,
	y:Int
}

private enum Piece {
	Whole(n:Int);
	Both(n:Int, b:Bool);
}
