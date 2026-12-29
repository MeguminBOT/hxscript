package twins.untold;

/** Things that are made without saying what they hold, which their first use tells. */
class Till {
	public static var yes:Bool = true;
	public static var no:Bool = false;
	public static function one(c:Cents):String return c.show();
	public static function seen(l:Array<Cents>):String return [for (c in l) c.show()].join("+");
	public static function take(l:Array<Cents>):Array<Cents> { l.push(new Cents(6)); return l; }
	public static function fillMap(m:Map<String, Cents>):Void m["a"] = new Cents(6);
	public static function same<T>(v:T):T return v;
	public static function firstOf<T>(l:Array<T>):T return l[0];
	public static function put<T>(l:Array<T>, v:T):Array<T> { l.push(v); return l; }
	public static function putIn<T>(b:Bin<T>, v:T):Bin<T> return b.put(v);
	public static function made():Array<Cents> return [new Cents(6)];
	public static function give():Cents return new Cents(6);
	public static function empty<T>():Array<T> return [];
	public static function emptyMap<T>():Map<String, T> return new Map();
	public static function run(f:Void->Void):Void f();
}
class Bin<T> {
	public var v:T;
	public var l:Array<T> = [];
	public function new() {}
	public function put(v:T):Bin<T> { this.v = v; l.push(v); return this; }
	public function get():T return v;
	public function all():Array<T> return l;
}
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	@:op(A == B) static function same(a:Cents, b:Cents):Bool return a.raw() == b.raw();
	public function raw():Int return this;
	public function show():String return "c" + this;
	public function toString():String return "t" + this;
}
class Bag {
	public var l = [];
	public var m = new Map();
	public var v = null;
	public var o = {l: []};
	public var g = [];
	public var li = new List();
	public function new() {}
	public function fill():Bag { l.push(new Cents(6)); m["a"] = new Cents(6); v = new Cents(6); o.l.push(new Cents(6)); g.push([new Cents(6)]); li.add(new Cents(6)); return this; }
	function plus(c:Cents):String return (c + new Cents(1)).show();
	public function r0():String return l[0].show();
	public function r1():String return plus(l[0]);
	public function r2():String return "" + l[0];
	public function r3():String return [for (q in l) q.show()].join("");
	public function r4():String return m["a"].show();
	public function r5():String return plus(m["a"]);
	public function r6():String return "" + m["a"];
	public function r7():String return [for (q in m) q.show()].join("");
	public function r8():String return v.show();
	public function r9():String return plus(v);
	public function r10():String return "" + v;
	public function r11():String return o.l[0].show();
	public function r12():String return plus(o.l[0]);
	public function r13():String return "" + o.l[0];
	public function r14():String return g[0][0].show();
	public function r15():String return plus(g[0][0]);
	public function r16():String return { l.push(2.5); l[1].show(); };
	public function r17():String return { m["b"] = 2.5; m["b"].show(); };
	public function r18():String return { v = 2.5; v.show(); };
	public function r19():String return { var c:Cents = 1.0; c += l[0]; c.show(); };
	public function r20():String return { var c:Cents = 1.0; c += m["a"]; c.show(); };
	public function r21():String return { var c:Cents = 1.0; c += v; c.show(); };
	public function r22():String return { var d = l[0]; d.show(); };
	public function r23():String return { var d = l; d[0].show(); };
	public function r24():String return { var f = () -> l[0]; f().show(); };
	public function r25():String return l.map(q -> q.show())[0];
	public function r26():String return { var c:Cents = 1.0; c += o.l[0]; c.show(); };
	public function r27():String return li.first().show();
	public function r28():String return { var c:Cents = 1.0; c += li.first(); c.show(); };
}
class Sub extends Bag {
	public function new() super();
}
class Early {
	public var l = [];
	public var m = new Map();
	public var v = null;
	public var o = {l: []};
	public var g = [];
	public var li = new List();
	public function new() { l.push(new Cents(6)); m["a"] = new Cents(6); v = new Cents(6); o.l.push(new Cents(6)); g.push([new Cents(6)]); li.add(new Cents(6)); }
	function plus(c:Cents):String return (c + new Cents(1)).show();
	public function r0():String return l[0].show();
	public function r1():String return plus(l[0]);
	public function r2():String return "" + l[0];
	public function r3():String return [for (q in l) q.show()].join("");
	public function r4():String return m["a"].show();
	public function r5():String return plus(m["a"]);
	public function r6():String return "" + m["a"];
	public function r7():String return [for (q in m) q.show()].join("");
	public function r8():String return v.show();
	public function r9():String return plus(v);
	public function r10():String return "" + v;
	public function r11():String return o.l[0].show();
	public function r12():String return plus(o.l[0]);
	public function r13():String return "" + o.l[0];
	public function r14():String return g[0][0].show();
	public function r15():String return plus(g[0][0]);
	public function r16():String return { l.push(2.5); l[1].show(); };
	public function r17():String return { m["b"] = 2.5; m["b"].show(); };
	public function r18():String return { v = 2.5; v.show(); };
	public function r19():String return { var c:Cents = 1.0; c += l[0]; c.show(); };
	public function r20():String return { var c:Cents = 1.0; c += m["a"]; c.show(); };
	public function r21():String return { var c:Cents = 1.0; c += v; c.show(); };
	public function r22():String return { var d = l[0]; d.show(); };
	public function r23():String return { var d = l; d[0].show(); };
	public function r24():String return { var f = () -> l[0]; f().show(); };
	public function r25():String return l.map(q -> q.show())[0];
	public function r26():String return { var c:Cents = 1.0; c += o.l[0]; c.show(); };
	public function r27():String return li.first().show();
	public function r28():String return { var c:Cents = 1.0; c += li.first(); c.show(); };
}
class Held {
	public static var l = [];
	public static var m = new Map();
	public static var v = null;
	public static var o = {l: []};
	public static var g = [];
	public static var li = new List();
	static public function fill():Void { l = []; m = new Map(); v = null; o = {l: []}; g = []; li = new List(); l.push(new Cents(6)); m["a"] = new Cents(6); v = new Cents(6); o.l.push(new Cents(6)); g.push([new Cents(6)]); li.add(new Cents(6)); }
	static function plus(c:Cents):String return (c + new Cents(1)).show();
	public static function r0():String return l[0].show();
	public static function r1():String return plus(l[0]);
	public static function r2():String return "" + l[0];
	public static function r3():String return [for (q in l) q.show()].join("");
	public static function r4():String return m["a"].show();
	public static function r5():String return plus(m["a"]);
	public static function r6():String return "" + m["a"];
	public static function r7():String return [for (q in m) q.show()].join("");
	public static function r8():String return v.show();
	public static function r9():String return plus(v);
	public static function r10():String return "" + v;
	public static function r11():String return o.l[0].show();
	public static function r12():String return plus(o.l[0]);
	public static function r13():String return "" + o.l[0];
	public static function r14():String return g[0][0].show();
	public static function r15():String return plus(g[0][0]);
	public static function r16():String return { l.push(2.5); l[1].show(); };
	public static function r17():String return { m["b"] = 2.5; m["b"].show(); };
	public static function r18():String return { v = 2.5; v.show(); };
	public static function r19():String return { var c:Cents = 1.0; c += l[0]; c.show(); };
	public static function r20():String return { var c:Cents = 1.0; c += m["a"]; c.show(); };
	public static function r21():String return { var c:Cents = 1.0; c += v; c.show(); };
	public static function r22():String return { var d = l[0]; d.show(); };
	public static function r23():String return { var d = l; d[0].show(); };
	public static function r24():String return { var f = () -> l[0]; f().show(); };
	public static function r25():String return l.map(q -> q.show())[0];
	public static function r26():String return { var c:Cents = 1.0; c += o.l[0]; c.show(); };
	public static function r27():String return li.first().show();
	public static function r28():String return { var c:Cents = 1.0; c += li.first(); c.show(); };
}
