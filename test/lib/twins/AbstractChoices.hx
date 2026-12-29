package twins;

/** Which conversion and which operator of an abstract is taken when more than one would do. */
@:hosted
class AbstractChoices {
	static function takesInt(v:Int):String
		return 'i$v';

	static function takesFloat(v:Float):String
		return 'f' + (v + 0.5);

	static function takesText(v:String):String
		return 't$v';

	static function byDefault(v:RawAndTaken = 5):Float
		return v.held();

	static function giveTaken():TakenFloatFirst
		return 5;

	public static function into():Void {
		var a:RawAndTaken = 5;
		Say.that(a.held());
		a = 5.5;
		Say.that(a.held());
		var b:TakenFloatFirst = 5;
		Say.that(b.held());
		b = 5.5;
		Say.that(b.held());
		Say.that(byDefault());
		Say.that(byDefault(6));
		Say.that(giveTaken().held());
		var d:Dynamic = 7.5;
		var c:TakenFloatFirst = d;
		Say.that(c.held());
		c = cast 8.5;
		Say.that(c.held());
		c = (9 : TakenFloatFirst);
		Say.that(c.held());
	}

	public static function outOf():Void {
		var a:GivesFloatFirst = new GivesFloatFirst(5);
		var i:Int = a;
		var f:Float = a;
		Say.that(i);
		Say.that(f);
		Say.that(takesInt(a));
		Say.that(takesFloat(a));
		var b:GivesIntFirst = new GivesIntFirst(5);
		i = b;
		f = b;
		Say.that(i);
		Say.that(f);
		var c:RawInt = 5;
		f = c;
		Say.that(f + 0.5);
		Say.that(takesText(c));
		Say.that(takesFloat(c));
		var d:Dynamic = a;
		Say.that(d);
		var list:Array<Float> = [a, b, c];
		Say.that(list);
	}

	public static function operands():Void {
		var a:StaticPlus = 1;
		var i:Int = 1;
		Say.that((a + a : Int));
		Say.that((a + 1 : Int));
		Say.that((1 + a : Int));
		Say.that((i + a : Int));
		Say.that((a : Int) + 1);
		var b:MemberPlus = 1;
		Say.that((b + b : Int));
		Say.that((b + 1 : Int));
		Say.that((1 + b : Int));
		var c:Overloaded = 2;
		Say.that(c * 2);
		Say.that(c * 2.5);
		Say.that(c * 'x');
		Say.that(c * c);
		Say.that(2 * c);
		Say.that(2.5 * c);
	}

	public static function comparing():Void {
		var a:AsText = new AsText(4);
		Say.that(a == '[4]');
		Say.that('[4]' == a);
		Say.that(a != '[4]');
		var b:RawInt = 4;
		Say.that(b == 4);
		Say.that(b != 4);
		var f:Flag = true;
		Say.that(!f);
		Say.that(f && true);
		Say.that(f ? 'yes' : 'no');
		if (f)
			Say.that('held');
		while (f) {
			f = false;
			Say.that('once');
		}
	}

	public static function missing():Void {
		var a:Null<RawInt> = null;
		Say.that(a ?? 5);
		var b:RawInt = a ?? 6;
		Say.that(b);
		var c:Null<AsText> = null;
		Say.that(c?.show());
		c = new AsText(3);
		Say.that(c?.show());
	}

	public static function walking():Void {
		var a:Indexed = new Indexed([3, 4, 5]);
		var sum:Int = 0;
		for (v in a)
			sum += v;
		Say.that(sum);
		var p:Pairs = new Pairs();
		for (k => v in p)
			Say.that('$k=$v');
	}

	public static function statics():Void {
		WithStatics.count = 1;
		Say.that(WithStatics.count);
		WithStatics.more();
		WithStatics.count += 5;
		Say.that(WithStatics.count);
		Say.that(WithStatics.LIMIT + WithStatics.twice(4));
		var a:WithStatics = WithStatics.ZERO;
		Say.that(a.limited());
	}

	public static function chains():Void {
		var a:RawInt = 1;
		var b:RawInt = 2;
		a = b = 7;
		Say.that(a);
		Say.that(b);
		var t:TakenFloatFirst = a == 7 ? 5 : 6;
		Say.that(t.held());
		var list:Array<TakenFloatFirst> = [];
		list.push(5);
		list.push(5.5);
		Say.that(list[0].held() + list[1].held());
		list[1] = 9;
		Say.that(list[1].held());
		var map:Map<String, TakenFloatFirst> = [];
		map['a'] = 3;
		map.set('b', 4);
		Say.that(map['a'].held() + map.get('b').held());
	}

	static function takesFirst(v:FirstOf):Int
		return v;

	static function takesSecond(v:SecondOf):Int
		return v;

	static function givesSecond():SecondOf
		return Same;

	public static function sameNames():Void {
		var x:FirstOf = Same;
		var y:SecondOf = Same;
		Say.that((x : Int) + ':' + (y : Int));
		Say.that(takesFirst(Same) + ':' + takesSecond(Same));
		Say.that((givesSecond() : Int));
		Say.that(switch (y) {
			case Same: 'same';
			case Only: 'only';
		});
		Say.that(y == Same);
		Say.that(x != Same);
		var list:Array<SecondOf> = [Same, Only];
		Say.that(list.map(v -> (v : Int)).join(','));
		var held:{v:SecondOf} = {v: Same};
		Say.that((held.v : Int));
		y = x == Same ? Only : Same;
		Say.that((y : Int));
		y = Same;
		Say.that((y : Int));
	}
}

enum abstract FirstOf(Int) to Int {
	var Same = 1;
	var Other = 2;
}

enum abstract SecondOf(Int) to Int {
	var Same = 11;
	var Only = 12;
}

abstract RawAndTaken(Float) from Float {
	@:from static function ofInt(v:Int):RawAndTaken
		return cast(v + 100.0);

	public function held():Float
		return this;
}

abstract TakenFloatFirst(Float) {
	@:from static function ofFloat(v:Float):TakenFloatFirst
		return cast(v + 200.0);

	@:from static function ofInt(v:Int):TakenFloatFirst
		return cast(v + 100.0);

	public function held():Float
		return this;
}

abstract GivesFloatFirst(Int) {
	public function new(v:Int)
		this = v;

	@:to function toFloat():Float
		return this + 0.5;

	@:to function toInt():Int
		return this + 1;
}

abstract GivesIntFirst(Int) {
	public function new(v:Int)
		this = v;

	@:to function toInt():Int
		return this + 1;

	@:to function toFloat():Float
		return this + 0.5;
}

abstract RawInt(Int) from Int to Int {
	@:to function toText():String
		return '<$this>';
}

abstract StaticPlus(Int) from Int to Int {
	@:op(A + B) static function plus(a:StaticPlus, b:StaticPlus):StaticPlus
		return 100;
}

abstract MemberPlus(Int) from Int to Int {
	@:op(A + B) function plus(b:MemberPlus):MemberPlus
		return 100;
}

abstract Overloaded(Int) from Int {
	@:op(A * B) static function byInt(a:Overloaded, b:Int):String
		return 'int';

	@:op(A * B) static function byFloat(a:Overloaded, b:Float):String
		return 'float';

	@:commutative @:op(A * B) static function byText(a:Overloaded, b:String):String
		return 'text';

	@:op(A * B) static function byItself(a:Overloaded, b:Overloaded):String
		return 'itself';

	@:op(A * B) static function floatFirst(a:Float, b:Overloaded):String
		return 'float first';
}

abstract AsText(Int) {
	public function new(v:Int)
		this = v;

	@:to public function show():String
		return '[$this]';
}

abstract Flag(Bool) from Bool to Bool {}

abstract Indexed(Array<Int>) {
	public var length(get, never):Int;

	public function new(v:Array<Int>)
		this = v;

	function get_length():Int
		return this.length;

	@:arrayAccess function at(i:Int):Int
		return this[i] * 10;
}

abstract Pairs(Array<String>) {
	public function new()
		this = ['a', 'b'];

	public function keyValueIterator():KeyValueIterator<Int, String>
		return this.keyValueIterator();
}

abstract WithStatics(Int) from Int {
	public static var count:Int = 1;

	public static inline var LIMIT:Int = 50;

	public static final ZERO:WithStatics = 0;

	public static function more(by:Int = 1):Void
		count += by;

	public static function twice(n:Int):Int
		return n * 2;

	public function limited():Int
		return LIMIT - this + count;
}
