package twins;

/** What a value of an abstract does in every place it may stand. */
@:hosted
class Abstracts {
	static function takesFloat(v:Float):String
		return 'f' + (v * 2);

	static function takesInt(v:Int):String
		return 'i' + (v * 2);

	static function takesText(v:String):String
		return 't' + v;

	static function takesMeters(v:Meters):String
		return v.describe();

	static function takesOptional(?v:Meters, n:Int = 3):String
		return (v == null ? 'none' : v.describe()) + n;

	static function takesParsed(v:Parsed):String
		return v.describe();

	static function takesAny(v:Dynamic):String
		return Std.string(v);

	public static function texts():Void {
		var m:Meters = new Meters(2.5);
		var t:Tagged = new Tagged(7);
		var o:Opened = 'open';
		var b:Bare = new Bare(4);
		Say.that('' + m);
		Say.that(m + 'x');
		Say.that('$m and $t and $o and $b');
		Say.that('' + t);
		Say.that('' + o);
		Say.that('' + b);
		Say.that(Std.string(m));
		Say.that(Std.string(t));
		Say.that(Std.string(b));
		Say.that(takesAny(m));
		Say.that([m].toString());
		Say.that('' + [t]);
		Say.that(takesText(t));
		Say.that(takesText(o));
		var kept:String = t;
		Say.that(kept);
	}

	public static function conversions():Void {
		var m:Meters = 3.5;
		Say.that(m.describe());
		m = 4;
		Say.that(m.describe());
		var parsed:Parsed = '12';
		Say.that(parsed.describe());
		parsed = 8;
		Say.that(parsed.describe());
		var f:Float = m;
		Say.that(f);
		Say.that(takesFloat(m));
		Say.that(takesMeters(5));
		Say.that(takesMeters(5.5));
		Say.that(takesParsed('6'));
		Say.that(takesParsed(6));
		Say.that(takesOptional());
		Say.that(takesOptional(7));
		Say.that(takesOptional(7.5, 1));
		Say.that(takesOptional(null, 2));
		var n:Null<Meters> = null;
		Say.that(n == null);
		n = 9;
		Say.that(n.describe());
		var w:Wrapped = 5;
		Say.that(takesInt(w));
		Say.that(takesFloat(w));
		var list:Array<Parsed> = [1, '2.5', '3'];
		Say.that([for (one in list) one.describe()].join(','));
		var map:Map<String, Parsed> = ['a' => 1, 'b' => '2'];
		Say.that(map['a'].describe() + map['b'].describe());
		var held:{m:Parsed, ?n:Meters} = {m: '4'};
		Say.that(held.m.describe());
		Say.that(held.n == null);
		held.n = 5;
		Say.that(held.n.describe());
		var made:Void->Parsed = function():Parsed return '10';
		Say.that(made().describe());
		var chosen:Parsed = f > 1 ? '11' : 12;
		Say.that(chosen.describe());
	}

	public static function order():Void {
		var both:Both = 5;
		Say.that(both.show());
		var s:String = both;
		Say.that(s);
		var i:Int = both;
		Say.that(i);
		var f:Float = both;
		Say.that(f + 0.5);
	}

	public static function operators():Void {
		var a:Meters = new Meters(2);
		var b:Meters = new Meters(3);
		Say.that((a + b).describe());
		Say.that((a + 1).describe());
		Say.that((a + 1.5).describe());
		Say.that((a - b).describe());
		Say.that((a * 3).describe());
		Say.that((3 * a).describe());
		Say.that((-a).describe());
		Say.that(a < b);
		Say.that(a > b);
		Say.that(a == b);
		Say.that(a == new Meters(2));
		Say.that(a != b);
		Say.that(a != new Meters(2));
		a += b;
		Say.that(a.describe());
		a += 1;
		Say.that(a.describe());
		a *= 2;
		Say.that(a.describe());
		a -= new Meters(1);
		Say.that(a.describe());
	}

	public static function numbersUnderneath():Void {
		var a:Wrapped = 5;
		var b:Wrapped = 7;
		Say.that(a + 1);
		Say.that(a - 2);
		Say.that(2 - a);
		Say.that(a * 3);
		Say.that(a / 4);
		Say.that(a % 3);
		Say.that(a | 8);
		Say.that(a << 2);
		Say.that(a == b);
		Say.that(a != b);
		Say.that(-a);
		Say.that(~a);
		Say.that(a + 0.5);
		a += 3;
		Say.that(a);
		a++;
		Say.that(a);
		Say.that(a++ + ++a);
		a <<= 1;
		Say.that(a);
		Say.that(takesInt(a + 1));
	}

	public static function counting():Void {
		var c:Counter = new Counter(1);
		c.inc();
		Say.that(c.get());
		c.add(4);
		c.inc();
		Say.that(c.get());
		Say.that((c++).get());
		Say.that(c.get());
		Say.that((++c).get());
		Say.that(c.get());
		Say.that((c--).get());
		Say.that(c.get());
		c.value = 50;
		Say.that(c.value);
		c.value += 5;
		Say.that(c.value);
		c.value++;
		Say.that(c.get());
		c.twice();
		Say.that(c.get());
	}

	public static function countingInPlaces():Void {
		var list:Array<Counter> = [new Counter(1), new Counter(5)];
		list[0].inc();
		list[1].value = 9;
		list[1].inc();
		Say.that(list[0].get() + ' ' + list[1].get());
		list[0]++;
		Say.that(list[0].get());

		var holder:Holder = new Holder();
		holder.count.inc();
		holder.count.inc();
		Say.that(holder.count.get());
		holder.count.value = 20;
		holder.count++;
		Say.that(holder.count.get());
		Holder.shared = new Counter(7);
		Holder.shared.inc();
		Say.that(Holder.shared.get());
		holder.own();
		Say.that(holder.count.get());

		var held = {c: new Counter(3)};
		held.c.inc();
		held.c.value += 10;
		Say.that(held.c.get());

		var at:Int = 0;
		var more:Array<Counter> = [new Counter(1), new Counter(2)];
		more[at++].inc();
		Say.that(at + ' ' + more[0].get() + ' ' + more[1].get());
	}

	public static function countingInside():Void {
		var c:Counter = new Counter(1);
		var up:Void->Void = function():Void c.inc();
		up();
		up();
		Say.that(c.get());
		function more():Void {
			c.value = c.value * 2;
			c++;
		}
		more();
		Say.that(c.get());
		for (i in 0...3)
			c.inc();
		Say.that(c.get());
	}

	public static function elements():Void {
		var g:Grid = new Grid(3);
		g[0] = 5;
		g[1] = g[0] + 1;
		Say.that(g[0] + ' ' + g[1] + ' ' + g[2]);
		g[1] += 10;
		Say.that(g[1]);
		g[1]++;
		Say.that(g[1]);
		Say.that(g['two']);
		g['two'] = 44;
		Say.that(g[2]);
		Say.that(g.length);
		var total:Int = 0;
		for (v in g)
			total += v;
		Say.that(total);
		Say.that(g[2] = 3);
		Say.that([for (v in g) v * 2].join(','));
	}

	public static function forwarded():Void {
		var s:Stack = new Stack();
		s.push(1);
		s.push(2);
		s.push(3);
		Say.that(s.length);
		Say.that(s.top());
		Say.that(s.pop());
		Say.that(s.length);
		var taken:Int = 0;
		for (v in s)
			taken += v;
		Say.that(taken);
		Say.that(s.sum());
		var p:Point = new Point(1, 2);
		Say.that(p.x + p.y);
		p.x = 10;
		p.y += 5;
		Say.that(p.x + ' ' + p.y);
		Say.that(p.length());
		p.move(1, 1);
		Say.that(p.x + ' ' + p.y);
	}

	public static function fields():Void {
		var a:Any2 = new Any2();
		a.first = 'one';
		a.second = 'two';
		Say.that(a.first + a.second);
		Say.that(a.size());
	}

	public static function parameters():Void {
		var b:Box<Int> = new Box(3);
		Say.that(b.get() + 1);
		b.set(5);
		Say.that(b.get() * 2);
		var t:Box<String> = new Box('t');
		Say.that(t.get() + '!');
		Say.that(t.map(v -> v.length).get() + 4);
		var given:Box<Float> = 2.5;
		Say.that(given.get() * 2);
		Say.that(Box.of(7).get() + 1);
	}

	public static function constants():Void {
		var l:Level = Low;
		Say.that(l == Low);
		Say.that(l == High);
		Say.that(l != High);
		Say.that(l.next() == Mid);
		Say.that(l.label());
		Say.that(Level.High.label());
		l = Mid;
		Say.that(switch (l) {
			case Low: 'low';
			case Mid: 'mid';
			case High: 'high';
		});
		Say.that(l < High);
		Say.that((l : Int) + 1);
		var n:Name = First;
		Say.that(n);
		Say.that('' + n + Name.Second);
		Say.that(n == 'first');
		Say.that([Low, Mid, High].map(v -> v.label()).join(','));
		var map:Map<Level, String> = [Low => 'l', High => 'h'];
		Say.that(map[Low] + map[High] + map.exists(Mid));
	}

	public static function matching():Void {
		var w:Wrapped = 5;
		Say.that(switch (w) {
			case 5: 'five';
			case _: 'other';
		});
		var o:Option2 = Some2(4);
		Say.that(switch (o) {
			case Some2(v): 'some ' + v;
			case None2: 'none';
		});
		Say.that(o.isSome());
		o = None2;
		Say.that(o.isSome());
	}

	public static function functions():Void {
		var f:Twice = new Twice(v -> v + 1);
		Say.that(f(3));
		Say.that(f.run(3));
		var called:Called = new Called(4);
		Say.that(called(2));
		var m:Meters = new Meters(3);
		var described:Void->String = m.describe;
		Say.that(described());
		var ofFloat = Meters.ofFloat;
		Say.that(ofFloat(5.5).describe());
		Say.that([1.5, 2.5].map(v -> new Meters(v)).map(m -> m.describe()).join(' '));
	}

	public static function insideOut():Void {
		var c:Chain = new Chain(2);
		Say.that(c.plus(3).plus(4).get());
		Say.that(c.both());
		Say.that(c.asSelf().get());
		Say.that(c.compare(new Chain(2)));
		Say.that(Chain.origin().get());
		Say.that(c.early(1) + c.early(5));
	}

	public static function nulls():Void {
		var m:Maybe<String> = null;
		Say.that(m.exists());
		Say.that(m.or('else'));
		m = 'there';
		Say.that(m.exists());
		Say.that(m.or('else'));
		var o:Point = null;
		Say.that(o == null);
		var q:Null<Wrapped> = null;
		Say.that(q == null);
		q = 4;
		Say.that(q + 1);
	}

	public static function overObjects():Void {
		var v:Vec = new Vec(1, 2);
		var w:Vec = {x: 3, y: 4};
		Say.that((v + w).show());
		Say.that((v * 2).show());
		Say.that(v == new Vec(1, 2));
		Say.that(v != w);
		v += w;
		Say.that(v.show());
		var raw:{x:Int, y:Int} = v;
		Say.that(raw.x + raw.y);
	}
}

abstract Meters(Float) {
	public inline function new(v:Float)
		this = v;

	public function describe():String
		return this + 'm';

	public function toString():String
		return '<' + this + '>';

	@:from static public function ofInt(v:Int):Meters
		return new Meters(v + 100);

	@:from static public function ofFloat(v:Float):Meters
		return new Meters(v);

	@:to public function toFloat():Float
		return this;

	@:op(A + B) static function add(a:Meters, b:Meters):Meters
		return new Meters(a.toFloat() + b.toFloat());

	@:op(A - B) function sub(b:Meters):Meters
		return new Meters(this - b.toFloat());

	@:commutative @:op(A * B) static function times(a:Meters, b:Float):Meters
		return new Meters(a.toFloat() * b);

	@:op(-A) function neg():Meters
		return new Meters(-this);

	@:op(A < B) static function less(a:Meters, b:Meters):Bool
		return a.toFloat() < b.toFloat();

	@:op(A > B) static function more(a:Meters, b:Meters):Bool
		return a.toFloat() > b.toFloat();

	@:op(A == B) static function same(a:Meters, b:Meters):Bool
		return a.toFloat() == b.toFloat();

	@:op(A != B) static function other(a:Meters, b:Meters):Bool
		return a.toFloat() != b.toFloat();
}

abstract Parsed(Float) {
	inline function new(v:Float)
		this = v;

	public function describe():String
		return this + 'p';

	@:from static public function ofInt(v:Int):Parsed
		return new Parsed(v + 100);

	@:from static public function ofText(v:String):Parsed
		return new Parsed(Std.parseFloat(v));
}

abstract Tagged(Int) {
	public function new(v:Int)
		this = v;

	@:to public function text():String
		return '[' + this + ']';
}

abstract Opened(String) from String to String {}

abstract Bare(Int) {
	public function new(v:Int)
		this = v;
}

abstract Both(Int) from Int to Int {
	@:from static function ofInt(v:Int):Both
		return cast(v * 10);

	@:to function toText():String
		return 'b' + this;

	@:to function toFloat():Float
		return this + 0.25;

	public function show():String
		return 'both' + this;
}

abstract Wrapped(Int) from Int to Int {}

abstract Counter(Int) {
	public var value(get, set):Int;

	public function new(v:Int)
		this = v;

	public inline function inc():Void
		this++;

	public inline function add(n:Int):Counter {
		this += n;
		return new Counter(this);
	}

	public inline function twice():Void {
		inc();
		inc();
	}

	public function get():Int
		return this;

	function get_value():Int
		return this;

	inline function set_value(v:Int):Int
		return this = v;

	@:op(A++) inline function post():Counter {
		var before:Int = this;
		this += 10;
		return new Counter(before);
	}

	@:op(++A) inline function pre():Counter {
		this += 100;
		return new Counter(this);
	}

	@:op(A--) inline function down():Counter {
		return new Counter(this--);
	}
}

class Holder {
	public static var shared:Counter = new Counter(7);

	public var count:Counter = new Counter(0);

	public function new() {}

	public function own():Void {
		count.inc();
		this.count.value += 2;
	}
}

abstract Grid(Array<Int>) {
	public var length(get, never):Int;

	public function new(n:Int)
		this = [for (i in 0...n) i];

	function get_length():Int
		return this.length;

	@:arrayAccess function at(i:Int):Int
		return this[i];

	@:arrayAccess function named(name:String):Int
		return this[name == 'two' ? 2 : 0];

	@:arrayAccess function put(i:Int, v:Int):Int
		return this[i] = v;

	@:arrayAccess function putNamed(name:String, v:Int):Int
		return this[name == 'two' ? 2 : 0] = v;

	public function iterator():Iterator<Int>
		return this.iterator();
}

@:forward(push, pop, length, iterator)
abstract Stack(Array<Int>) {
	public function new()
		this = [];

	public function top():Int
		return this[this.length - 1];

	public function sum():Int {
		var n:Int = 0;
		for (v in this)
			n += v;
		return n;
	}
}

class PointBase {
	public var x:Int;

	public var y:Int;

	public function new(x:Int, y:Int) {
		this.x = x;
		this.y = y;
	}

	public function move(dx:Int, dy:Int):Void {
		x += dx;
		y += dy;
	}
}

@:forward
abstract Point(PointBase) from PointBase to PointBase {
	public function new(x:Int, y:Int)
		this = new PointBase(x, y);

	public function length():Int
		return this.x * this.x + this.y * this.y;
}

abstract Any2(Map<String, String>) {
	public function new()
		this = new Map();

	@:op(a.b) function read(name:String):String
		return this.exists(name) ? this.get(name) : '?' + name;

	@:op(a.b) function write(name:String, v:String):String {
		this.set(name, v);
		return v;
	}

	public function size():Int
		return Lambda.count(this);
}

abstract Box<T>(Array<T>) {
	public function new(v:T)
		this = [v];

	public function get():T
		return this[0];

	public function set(v:T):Void
		this[0] = v;

	public function map<R>(f:T->R):Box<R>
		return new Box(f(this[0]));

	@:from static function ofValue<T>(v:T):Box<T>
		return new Box(v);

	public static function of<T>(v:T):Box<T>
		return new Box(v);
}

enum abstract Level(Int) to Int {
	var Low;
	var Mid;
	var High = 10;

	public function next():Level
		return switch (cast(this, Level)) {
			case Low: Mid;
			case _: High;
		}

	public function label():String
		return 'l' + this;

	@:op(A < B) static function less(a:Level, b:Level):Bool;
}

enum abstract Name(String) to String {
	var First = 'first';
	var Second = 'second';
}

enum Opt2 {
	Some2(v:Int);
	None2;
}

abstract Option2(Opt2) from Opt2 to Opt2 {
	public function isSome():Bool
		return switch (this) {
			case Some2(_): true;
			case None2: false;
		}
}

@:callable
abstract Twice(Int->Int) {
	public function new(f:Int->Int)
		this = f;

	public function run(v:Int):Int
		return this(this(v));
}

abstract Called(Int) {
	public function new(v:Int)
		this = v;

	@:op(a()) function call(n:Int):Int
		return this * n;
}

abstract Chain(Int) {
	public function new(v:Int) {
		if (v < 0) {
			this = 0;
			return;
		}
		this = v;
	}

	public function get():Int
		return this;

	public function plus(n:Int):Chain
		return new Chain(this + n);

	public function both():String
		return get() + ':' + abstract.get() + ':' + plus(1).get();

	public function asSelf():Chain
		return abstract;

	public function compare(other:Chain):Bool
		return this == other.get();

	public function early(n:Int):Int {
		if (n > 3)
			return this;
		return -this;
	}

	public static function origin():Chain
		return new Chain(-5);
}

abstract Maybe<T>(Null<T>) from Null<T> {
	public function exists():Bool
		return this != null;

	public function or(other:T):T
		return this == null ? other : this;
}

abstract Vec({x:Int, y:Int}) from {x:Int, y:Int} to {x:Int, y:Int} {
	public function new(x:Int, y:Int)
		this = {x: x, y: y};

	public function show():String
		return this.x + '/' + this.y;

	@:op(A + B) static function add(a:Vec, b:Vec):Vec {
		var p:{x:Int, y:Int} = a;
		var q:{x:Int, y:Int} = b;
		return new Vec(p.x + q.x, p.y + q.y);
	}

	@:op(A * B) static function scale(a:Vec, k:Int):Vec {
		var p:{x:Int, y:Int} = a;
		return new Vec(p.x * k, p.y * k);
	}

	@:op(A == B) static function same(a:Vec, b:Vec):Bool
		return a.show() == b.show();

	@:op(A != B) static function other(a:Vec, b:Vec):Bool
		return a.show() != b.show();
}
