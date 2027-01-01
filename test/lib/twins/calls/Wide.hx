package twins.calls;

/** Calls with more arguments than HashLink itself hands on to a function it has as a value, which are nine. */
class Wide {
	static var seen:String = "";

	static function ten(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int):String {
		return [a, b, c, d, e, f, g, h, i, j].join(" ");
	}

	static function mixed(a:Float, b:Int, c:String, d:Bool, e:Float, f:Array<Int>, g:Null<Float>, h:Float, i:Float, j:Int, k:Float, l:Float, m:Float):String {
		return '$a $b $c $d $e ${f.length} $g $h $i $j $k $l $m';
	}

	static function added(a:Float, b:Float, c:Float, d:Float, e:Float, f:Float, g:Float, h:Float, i:Float, j:Float, k:Float, l:Float):Float {
		return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10 + k * 11 + l * 12;
	}

	static function noted(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int, k:Bool):Void {
		seen += '${a + b + c + d + e + f + g + h + i + j} $k;';
	}

	static function short(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int = 10, ?k:String, l:Float = 1.5):String {
		return '${a + b + c + d + e + f + g + h + i} $j $k $l';
	}

	static function many(first:Int, rest:haxe.Rest<Int>):String {
		return first + ":" + rest.toArray().join(" ");
	}

	static function handed(f:(Int, Int, Int, Int, Int, Int, Int, Int, Int, Int)->String):String {
		return f(10, 9, 8, 7, 6, 5, 4, 3, 2, 1);
	}

	static function loose(v:Dynamic):Dynamic {
		return v;
	}

	public static function statics():Void {
		Say.that(ten(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(mixed(1.5, 2, "c", true, 5.5, [6, 7], null, 8.5, 9.5, 10, 11.5, 12.5, 13.5));
		Say.that(added(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		noted(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, true);
		Say.that(seen);
		seen = "";
	}

	public static function held():Void {
		var f = ten;
		var g = mixed;
		var h = added;
		var n = noted;
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(g(1.5, 2, "c", true, 5.5, [6, 7], 7.5, 8.5, 9.5, 10, 11.5, 12.5, 13.5));
		Say.that(h(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		n(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, false);
		Say.that(seen);
		seen = "";
	}

	public static function locals():Void {
		var base:Int = 100;
		var f = (a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int) -> base + a + b + c + d + e + f + g + h + i + j;
		function deep(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int, left:Int):Int {
			return left == 0 ? a + b + c + d + e + f + g + h + i + j : deep(b, c, d, e, f, g, h, i, j, a + 1, left - 1);
		}
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		base = 200;
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(deep(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12));
	}

	public static function bound():Void {
		Say.that(ten.bind(1, 2, 3, 4, 5, 6, 7, 8, 9)(10));
		Say.that(ten.bind(_, 2, _, 4, 5, 6, 7, 8, 9, 10)(-1, -3));
		Say.that(ten.bind()(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
	}

	public static function leftOut():Void {
		var f = short;
		Say.that(short(1, 2, 3, 4, 5, 6, 7, 8, 9));
		Say.that(short(1, 2, 3, 4, 5, 6, 7, 8, 9, 11, "k"));
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9));
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 11, "k", 2.5));
	}

	public static function rest():Void {
		var f = many;
		Say.that(many(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		Say.that(many(1, ...[for (i in 0...20) i]));
	}

	public static function objects():Void {
		var o:WideBase = new WideBase(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
		var over:WideBase = new WideOver();
		var f = over.ten;
		var nine = over.nine;
		Say.that(o.sum);
		Say.that(o.ten(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(o.nine(1, 2, 3, 4, 5, 6, 7, 8, 9));
		Say.that(over.ten(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that(nine(1, 2, 3, 4, 5, 6, 7, 8, 9));
		Say.that(over.kept(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
	}

	public static function taken():Void {
		var o = {f: ten};
		var list = [ten, (a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int) -> 'other $j'];
		Say.that(handed(ten));
		Say.that(handed((a, b, c, d, e, f, g, h, i, j) -> '$j $a'));
		Say.that(o.f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
		Say.that([for (f in list) f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)].join("|"));
	}

	public static function host():Void {
		var o:HostWide = new HostWide("a");
		Say.that(o.made);
		Say.that(new HostWide("b", false, true, 1.5, 2.5, [1, 2], true, true, true, true, 11, 12.5, 13).made);
		Say.that(new HostWide("c", false, 2.5).made);
		Say.that(o.row(1, 2.5, "c", true, [4, 5], 6.5, 7, null, 9.5, 10.5, 11.5));
		Say.that(o.row(-1, 2.5, null, false, null, 6.5, -7, 8, 9.5, 10.5, 11.5));
		o.note(1.5, 2.5, 3.5, 4.5, 5, 6, 7, 8, 9, 10);
		Say.that(o.noted);
		Say.that(o.ask());
	}

	public static function hostStatics():Void {
		Say.that(HostWide.sum(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		Say.that(HostWide.sum(1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 10.5, 11.5, 12.5));
		Say.that(HostWide.turns(1, 2.5, 3, 4.5, 5, 6.5, 7, 8.5, 9, 10.5));
		Say.that(HostWide.halves(1.5, 2, 3.5, 4.5, 5, 6.5, 7.5, 8.5, 9.5, 10.5, 11.5, 12.5));
		Say.that(HostWide.flags(true, false, true, false, true, false, true, false, true, false));
		Say.that(HostWide.flags(true, false, true, false, true, false, true, false, true, true));
		Say.that(HostWide.last(1, "b", 2.5, true, null, 6, 7, 8, 9, "last"));
		Say.that(HostWide.last("first", 2, 3, 4, 5, 6, 7, 8, 9, null));
	}

	public static function hostHeld():Void {
		var o:HostWide = new HostWide("a");
		var row = o.row;
		var sum = HostWide.sum;
		var flags = HostWide.flags;
		var turns = HostWide.turns;
		Say.that(row(1, 2.5, "c", true, [4, 5], 6.5, 7, null, 9.5, 10.5, 11.5));
		Say.that(sum(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12));
		Say.that(flags(true, false, true, false, true, false, true, false, true, false));
		Say.that(turns(1, 2.5, 3, 4.5, 5, 6.5, 7, 8.5, 9, 10.5));
	}

	public static function hostCalls():Void {
		Say.that(new WideHosted("over").ask());
		Say.that(new WideHosted("over").made);
		Say.that(new WideHosted("over").row(1, 2.5, "c", true, [4, 5], 6.5, 7, null, 9.5, 10.5, 11.5));
	}

	public static function makers():Void {
		var nothing:Dynamic = loose(null);
		var made = WideBase.new;
		var packed = WidePacked.new;
		var filled = WideFilled.new;
		var one = WideKind.One;
		Say.that(made(1, 2, 3, 4, 5, 6, 7, 8, 9, 10).sum);
		Say.that(made(nothing, 2, 3, 4, 5, 6, 7, 8, 9, nothing).sum);
		Say.that(packed(1, 2, 3, 4, 5, 6, 7, 8, 9, 10).read());
		Say.that(packed(nothing, 2, 3, 4, 5, 6, 7, 8, 9, nothing).read());
		Say.that(filled(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11.5).read());
		Say.that(filled(nothing, 2, 3, 4, 5, 6, 7, 8, 9, nothing, nothing).read());
		Say.that(named(one(1, 2, 3, 4, 5, 6, 7, 8, 9, 10.5, "k")));
		Say.that(named(one(nothing, 2, 3, 4, 5, 6, 7, 8, 9, nothing, nothing)));
	}

	public static function makersBound():Void {
		Say.that(WideBase.new.bind(1, 2, 3, 4, 5, 6, 7, 8)(9, 10).sum);
		Say.that(WidePacked.new.bind(1, 2, 3, 4, 5, 6, 7, 8)(9, 10).read());
		Say.that(WideFilled.new.bind(1, 2, 3, 4, 5, 6, 7, 8)(9, 10, 11.5).read());
		Say.that(named(WideKind.One.bind(1, 2, 3, 4, 5, 6, 7, 8)(9, 10.5)));
	}

	static function named(v:WideKind):String {
		return switch (v) {
			case One(a, b, _, _, _, _, _, _, i, j, k): '$a $b $i $j $k';
		}
	}

	public static function handedToHost():Void {
		Say.that(HostWide.through(ten));
		Say.that(HostWide.through((a, b, c, d, e, f, g, h, i, j) -> '$j $a'));
	}
}

/** What holds 11. */
enum WideKind {
	One(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Float, ?k:String);
}

/** Made of 10 numbers. */
abstract WidePacked(Int) {
	public function new(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int) {
		this = a + b + c + d + e + f + g + h + i + j;
	}

	public function read():Int {
		return this;
	}
}

/** Made of 11, which has values for the last two. */
abstract WideFilled(Float) {
	public function new(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int = 100, k:Float = 1000.5) {
		this = a + b + c + d + e + f + g + h + i + j + k;
	}

	public function read():Float {
		return this;
	}
}

/** What is made with 10 numbers. */
class WideBase {
	public var sum:Int = 0;

	public var kept:(Int, Int, Int, Int, Int, Int, Int, Int, Int, Int)->String;

	public function new(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int) {
		sum = a + b + c + d + e + f + g + h + i + j;
		kept = (a, b, c, d, e, f, g, h, i, j) -> '$sum $a $j';
	}

	public function ten(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int):Int {
		return sum + a + b + c + d + e + f + g + h + i + j;
	}

	public function nine(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int):Int {
		return sum + a + b + c + d + e + f + g + h + i;
	}
}

/** The same, with more. */
class WideOver extends WideBase {
	public function new() {
		super(1, 2, 3, 4, 5, 6, 7, 8, 9, 11);
	}

	override public function ten(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int):Int {
		return super.ten(a, b, c, d, e, f, g, h, i, j) + 1000;
	}
}

/** One of the host's with a method of its own. */
class WideHosted extends HostWide {
	public function new(kind:String) {
		super(kind, false, true, 1.5, 2.5, [1, 2], true, true, true, true, 11, 12.5, 13);
	}

	override public function row(a:Int, b:Float, c:String, d:Bool, e:Array<Int>, f:Float, g:Int, h:Null<Int>, i:Float, j:Float, k:Float):String {
		return "over " + super.row(a + 1, b, c, !d, e, f, g, h, i, j, k + 1);
	}
}
