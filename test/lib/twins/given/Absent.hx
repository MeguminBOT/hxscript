package twins.given;

import twins.given.Coins;

/** Null in places that can hold it, in a program that has an abstract whose functions are asked for null. */
class Absent {
	static var whole:Null<Int> = null;
	static var part:Null<Float> = null;
	static var flag:Null<Bool> = null;
	static var text:String = null;
	static var sum:Null<Cents> = null;

	static function same<T>(a:T, b:T):Bool return a == b;

	static function first<T>(l:Array<T>):T return l[0];

	static function kept<T>(v:T):T return v;

	static function second<T>(a:T, b:T):T return b;

	static function at<T>(l:Array<T>, i:Int):T return l[i];

	static function of<T>(m:Map<String, T>, k:String):T return m.get(k);

	static function each<T>(...all:T):Array<T> return all.toArray();

	static function left(a:Int, ?b:Int, c:Int = 3, ?d:Float, ?e:Bool):String return '$a $b $c $d $e';

	static function tell(b:Bill):String return (b.sum == null ? "-" : b.sum.show()) + ' ${b.count} ${b.paid} ${b.part} ${b.name}';

	final own:Int;

	function new(own:Int) this.own = own;

	function two(a:Cents, ?b:Cents, ?n:Int, m:Int = 4):String return a.show() + (b == null ? "-" : b.show()) + ' $n $m $own';

	public static function lists():Void {
		var l:Array<Null<Int>> = [whole, null, 3];
		l.push(whole);
		l.push(null);
		l.unshift(null);
		l.insert(1, whole);
		l[9] = null;
		l[8] = whole;
		Say.that(l);
		Say.that(l.length);
		Say.that(l.indexOf(null));
		Say.that(l.contains(null));
		Say.that(l.remove(null));
		Say.that(l.length);
		var f:Array<Null<Float>> = [part, null, 1.5];
		f.push(null);
		f.push(part);
		Say.that(f);
		var b:Array<Null<Bool>> = [flag, null, true];
		b.push(null);
		b.push(flag);
		Say.that(b);
		var c:Array<Null<Cents>> = [sum, null, 2.5];
		c.push(null);
		c.push(sum);
		Say.that([for (one in c) one == null ? "-" : one.show()]);
	}

	public static function maps():Void {
		var m:Map<String, Null<Int>> = ["a" => whole, "b" => null, "c" => 3];
		m.set("d", null);
		m["e"] = whole;
		var keys = [for (k in m.keys()) k];
		keys.sort(Reflect.compare);
		Say.that([for (k in keys) k + m[k]]);
		var n:Map<Int, Null<Cents>> = [1 => null, 2 => 2.5];
		n.set(3, sum);
		n[4] = null;
		Say.that([for (k in 1...6) n.exists(k) ? (n[k] == null ? "-" : n[k].show()) : "none"]);
	}

	public static function structures():Void {
		Say.that(tell({name: "a"}));
		Say.that(tell({name: "b", sum: sum, count: whole, paid: flag, part: part}));
		Say.that(tell({name: "c", sum: null, count: null, paid: null, part: null}));
		var o:Bill = {name: "d", sum: 2.5, count: 3, paid: true, part: 1.5};
		Say.that(tell(o));
		o.sum = sum;
		o.count = whole;
		o.paid = flag;
		o.part = part;
		Say.that(tell(o));
		o.sum = 1.25;
		o.count = 4;
		Say.that(tell(o));
		o.sum = null;
		o.count = null;
		o.name = null;
		Say.that(tell(o));
		var p:{n:Null<Int>, ?m:Int} = {n: null, m: whole};
		Say.that(p.n);
		Say.that(p.m);
		p = {n: whole};
		Say.that(p.n);
		Say.that(p.m);
	}

	public static function handed():Void {
		Say.that(left(1));
		Say.that(left(1, null, 5, null, null));
		Say.that(left(1, whole, 5, part, flag));
		Say.that(left(1, 2, 5, 2.5, false));
		var o = new Absent(7);
		Say.that(o.two(2.5));
		Say.that(o.two(2.5, null, null));
		Say.that(o.two(2.5, sum, whole, 5));
		Say.that(o.two(2.5, 1.5, 0, 0));
	}

	public static function bound():Void {
		var o = new Absent(8);
		var f = o.two.bind(_, null);
		Say.that(f(1.5));
		var g = o.two.bind(_, sum, _, 6);
		Say.that(g(1.5, null));
		Say.that(g(1.5, whole));
		var h = left.bind(_, null, _, null);
		Say.that(h(1, 2));
		var k = left.bind(1, whole);
		Say.that(k());
	}

	public static function opened():Void {
		Say.that(same((1 : Null<Int>), null));
		Say.that(same(null, 1));
		Say.that(same(whole, null));
		Say.that(same(0, whole));
		Say.that(same(false, flag));
		Say.that(same(flag, false));
		Say.that(same(0.0, part));
		Say.that(same(part, 0.0));
		Say.that(same("", text));
		Say.that(first([null, 1]));
		Say.that(first([whole, 1]));
		Say.that(kept(whole));
		Say.that(kept((null : Null<Bool>)));
		Say.that(each((1 : Null<Int>), null, 3));
		Say.that(each(1, whole, 3));
		Say.that(each(whole, 2));
		Say.that(each(true, flag));
		var p = new Purse<Null<Int>>(null);
		Say.that(p.v);
		p.v = 5;
		p.l.push(null);
		p.l.push(whole);
		Say.that(p.all());
		p.v = whole;
		Say.that(p.all(x -> x == null ? -1 : x));
		var q = new Purse<Null<Cents>>(null);
		Say.that(q.v == null);
		q.v = 2.5;
		Say.that(q.v.show());
		q.v = sum;
		Say.that(q.v == null);
	}

	@:judges(eval)
	public static function results():Void {
		Say.that(second(1, whole));
		Say.that(second(1.5, part));
		Say.that(second(true, flag));
		Say.that(second(whole, 1));
		Say.that(second("", text));
		var n = second(1, whole);
		Say.that(n);
		var f = second(1.5, part);
		Say.that(f);
		var m:Null<Int> = second(1, whole);
		Say.that(m);
		var o = {n: second(1, whole)};
		Say.that(o.n);
		Say.that([second(1, whole), 4]);
		Say.that(second(3, whole) + 1);
		Say.that("" + second(1, whole) + second(true, flag));
	}

	@:judges(eval)
	public static function ofClasses():Void {
		var p = new Purse(1);
		p.v = whole;
		Say.that(p.v);
		Say.that(p.plain());
		Say.that(p.same());
		Say.that(p.v == whole);
		p.l = [whole, 2];
		Say.that(p.l);
		Say.that(p.l[0]);
		Say.that(p.all());
		p.l.push(whole);
		Say.that(p.l.length);
		Say.that(p.l[2]);
		Say.that(p.l.pop());
		Say.that(p.l[7]);
		var n = p.v;
		Say.that(n);
		var q:Purse<Float> = new Purse(part);
		Say.that(q.v);
		Say.that(q.plain());
		var r:Purse<Bool> = new Purse(flag);
		Say.that(r.v);
		Say.that(r.v ? 1 : 2);
		var k = p.with(x -> x + 1);
		Say.that(k.v);
		var m = p.with(x -> whole);
		Say.that(m.v);
		var s = p.with(x -> 1.5);
		Say.that(s.v);
	}

	@:judges(eval)
	public static function outOfReach():Void {
		var l = [1, 2];
		Say.that(at(l, 1));
		Say.that(at(l, 5));
		Say.that(at([1.5], 5));
		Say.that(at([true], 5));
		Say.that(at(["a"], 5));
		Say.that(at([whole], 0));
		var n = at(l, 5);
		Say.that(n);
		var m = ["a" => 1];
		Say.that(of(m, "a"));
		Say.that(of(m, "b"));
		var o = of(m, "b");
		Say.that(o);
		Say.that(m.get("b"));
		Say.that(m["b"]);
	}

	@:judges(cpp, hl)
	public static function empty():Void {
		var c:Null<Cents> = null;
		var d:Cents = c;
		Say.that(d.raw());
		Say.that(d.show());
		var l:Array<Cents> = [c, 2.5];
		Say.that(l[0].show());
		l.push(c);
		Say.that(l[2].show());
		var o:{c:Cents} = {c: c};
		Say.that(o.c.show());
		Say.that(new Cents(whole).show());
	}

	public static function chosen():Void {
		var on = whole == null;
		var a:Null<Int> = on ? null : 1;
		var b:Null<Int> = on ? whole : 1;
		var c:Null<Cents> = on ? null : 1.5;
		var d:Null<Bool> = switch (a) {
			case null: null;
			case _: true;
		}
		Say.that(a);
		Say.that(b);
		Say.that(c == null);
		Say.that(d);
		Say.that(a ?? 4);
		Say.that(d ?? true);
		a = 0;
		Say.that(a ?? 4);
		a = whole;
		Say.that(a);
		var f = () -> whole;
		Say.that(f());
		var g:Void->Null<Float> = () -> null;
		Say.that(g());
	}
}

/** A bill, of which everything but the name may be missing. */
private typedef Bill = {
	?sum:Cents,
	?count:Int,
	?paid:Bool,
	?part:Float,
	name:String
}
