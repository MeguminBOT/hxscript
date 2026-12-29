package cases;

import Conformance.World;

/** What one module of a script hands to another: every kind of value, either way. */
class Borders {
	static inline var TILL:String = 'package world.a;
		class Till {
			public var held:Cents = 1;
			public var maybe:Null<Cents> = null;
			public var list:Array<Cents> = [];
			public var named:Map<String, Cents> = new Map();
			public var pair:{first:Cents, second:Cents} = {first: 1, second: 2};
			public var doubled(get, set):Cents;
			public var kept(default, set):Cents = 4;
			public static var shared:Cents = 5;
			public var change:Cents->Cents = null;
			function get_doubled():Cents return held + held;
			function set_doubled(v:Cents):Cents { held = v; return held; }
			function set_kept(v:Cents):Cents return kept = v + 1;
			public function new(?start:Cents) if (start != null) held = start;
			public function put(v:Cents):String return v.show();
			public function putMaybe(?v:Cents):String return v == null ? "none" : v.show();
			public function take():Cents return held;
			public function several(...v:Cents):String return [for (one in v) one.show()].join(" ");
			public function each(f:Cents->Cents):String return f(held).show();
			public function changed():String return change == null ? "none" : change(held).show();
			public function multiply(by:Int):Cents->Cents return v -> v * by;
			public function all():String return [for (one in list) one.show()].join(" ");
			public function called():String return put(3) + " " + putMaybe() + " " + putMaybe(4);
			public static function give(v:Float):Cents return v;
			public static function show(v:Cents):String return v.show();
			public static function total(list:Array<Cents>):Cents { var sum:Cents = 0; for (one in list) sum = sum + one; return sum; }
			public static function pairOf(a:Cents, b:Cents):{first:Cents, second:Cents} return {first: a, second: b};
			public static function sumOf(p:{first:Cents, second:Cents}):Cents return p.first + p.second;
			public static function pay(p:Paid):String return switch (p) { case By(c): c.show(); case Twice(a, b): a.show() + "&" + b.show(); case Nothing: "nothing"; };
			public static function paid(n:Int):Paid return n == 0 ? Nothing : n == 1 ? By(n) : Twice(n, n + 0.5);
		}
		enum Paid { By(c:Cents); Twice(a:Cents, ?b:Cents); Nothing; }
		abstract Cents(Int) {
			public inline function new(v:Int) this = v;
			@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
			public function show():String return Std.int(this / 100) + "." + StringTools.lpad("" + this % 100, "0", 2);
			@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
			@:op(A < B) static function less(a:Cents, b:Cents):Bool return a.raw() < b.raw();
			@:op(A == B) static function same(a:Cents, b:Cents):Bool return a.raw() == b.raw();
			@:op(A * B) static function times(a:Cents, by:Int):Cents return new Cents(a.raw() * by);
			public inline function raw():Int return this;
			public var whole(get, never):Int;
			function get_whole():Int return Std.int(this / 100);
			@:to public function toText():String return "$" + show();
		}';

	static inline var SHAPES:String = 'package world.a;
		class Shapes {
			public static var level:Level = LOW;
			public static var mood:Mood = GOOD;
			public static var step:Step = Halt;
			public static var count:Int = 7;
			public static var share:Float = 2;
			public static var isOn:Bool = true;
			public static var maybe:Null<Int> = null;
			public static function tell(s:Step):String return switch (s) { case Go(by, name): "go " + by + " " + name; case Turn(to): "turn " + to; case Halt: "halt"; case Both(a, b): tell(a) + " and " + tell(b); };
			public static function next(n:Int):Step return n == 0 ? Halt : n == 1 ? Go(n) : n == 2 ? Go(n, "two") : Both(Turn(n), next(n - 1));
			public static function levelOf(n:Int):Level return n > 3 ? HIGH : LOW;
			public static function nameOf(v:Level):String return switch (v) { case LOW: "low"; case HIGH: "high"; };
			public static function moodOf(v:Mood):String return switch (v) { case GOOD: "g"; case BAD: "b"; case other: "?" + (other : String); };
			public static function rowOf(n:Int):Row return {name: "row" + n, count: n, share: n / 2};
			public static function read(r:Row):String return r.name + " " + r.count + " " + r.share;
			public static function fail(n:Int):Void throw n == 9 ? new WorseOops() : new Oops(n);
			public static function failWith(v:Dynamic):Void throw v;
			public static function guarded(f:Void->Void):String { try f() catch (e:WorseOops) return "worse" catch (e:Oops) return "oops " + e.n catch (e:String) return "text " + e; return "fine"; }
			public static function drive(r:Runner):String return r.run(Go(2)) + " " + nameOf(r.level);
			public static function half(v:Float):Float return v / 2;
			public static function halfOf(v:Int):Float return v / 2;
			public static function floats():Array<Float> return [1, 2.5, 3];
			public static function sum(list:Array<Float>):Float { var n = 0.0; for (v in list) n += v; return n; }
			public static function repeat(n:Int, f:Int->Void):Void for (i in 0...n) f(i);
			public static function compose(f:Int->Int, g:Int->Int):Int->Int return v -> g(f(v));
			public static function with(a:Int, b:Int = 2, ?c:String):String return a + "," + b + "," + c;
			public static function any<T>(v:T, f:T->String):String return f(v);
			public static inline function near(v:Int):Int return v + 1;
			public static inline var LIMIT:Int = 40;
			public static function isBig(v:Int):Bool return v > 10;
			public static function maybeOf(v:Int):Null<Int> return v > 0 ? v : null;
		}
		enum Step { Go(by:Int, ?name:String); Turn(to:Float); Halt; Both(a:Step, b:Step); }
		enum abstract Level(Int) { var LOW = 1; var HIGH = 5; public function isHigh():Bool return this > 3; }
		enum abstract Mood(String) to String from String { var GOOD = "good"; var BAD = "bad"; }
		typedef Row = {name:String, ?count:Int, share:Float};
		interface Runner { function run(s:Step):String; var level(default, null):Level; }
		class Oops { public var n:Int; public function new(n:Int) this.n = n; public function toString():String return "Oops " + n; }
		class WorseOops extends Oops { public function new() super(9); }
		class Counted { var i:Int = 0; var to:Int; public function new(to:Int) this.to = to; public function hasNext():Bool return i < to; public function next():Int return i++; }
		class Many { public var n:Int; public function new(n:Int) this.n = n; public function iterator():Counted return new Counted(n); }';

	static inline var TRIPS:String = 'package world.a;
		class Trips {
			public static var last:Trip = Rest;
			public static var kept:Map<Trip, Int> = [Rest => 0, Walk(1) => 1];
			public static function tell(t:Trip):String return switch (t) { case Walk(n): "walk" + n; case Ride(n, by): n + " by " + by; case Rest: "rest"; case Many(l): "many" + l.length; case Inside(q): "in " + tell(q); };
			public static function trip(n:Int):Trip return n == 0 ? Rest : n == 1 ? Walk(n) : n == 2 ? Ride(n, "bus") : n == 3 ? Many([Rest, Walk(3)]) : Inside(Walk(4));
			public static function isTrip(v:Dynamic):Bool return Std.isOfType(v, Trip);
			public static function isRest(v:Trip):Bool return v == Rest;
			public static function same(v:Trip, w:Trip):Bool return Type.enumEq(v, w);
			public static function look(m:Map<Trip, Int>, k:Trip):Null<Int> return m.get(k);
			public static function fail(n:Int):Void throw trip(n);
			public static function caught(f:Void->Void):String { try f() catch (e:Trip) return "trip " + tell(e) catch (e:Dynamic) return "other " + e; return "none"; }
			public static function sort(v:Dynamic):String return switch (Type.typeof(v)) { case TEnum(e): e == Trip ? "trip" : "enum"; case _: "other"; };
			public static function text(v:Trip):String return "" + v + "/" + Std.string(v);
		}
		enum Trip { Walk(n:Int); Ride(n:Int, by:String); Rest; Many(list:Array<Trip>); Inside(t:Trip); }';

	static inline var KINDS:String = 'package world.a;
		class Kinds {
			public static var last:Class<Kind> = Kind;
			public static var known:Map<String, Class<Kind>> = ["kind" => Kind];
			public static var list:Array<Class<Dynamic>> = [Kind, Kinds];
			public static var all:Array<Kind> = [new Kind(7)];
			public static function isKind(c:Class<Dynamic>):Bool return c == Kind;
			public static function kind():Class<Kind> return Kind;
			public static function make(c:Class<Kind>, n:Int):Kind return Type.createInstance(c, [n]);
			public static function nameOf(c:Class<Dynamic>):String return Type.getClassName(c).split(".").pop();
			public static function isOf(v:Dynamic, c:Dynamic):Bool return Std.isOfType(v, c);
			public static function place(c:Class<Dynamic>):Int return list.indexOf(c);
			public static function sort(v:Dynamic):String return switch (Type.typeof(v)) { case TClass(c): c == Kind ? "kind" : "class " + nameOf(c); case TObject: "object"; case _: "other"; };
			public static function classIn(v:Dynamic):String return switch (Type.getClass(v)) { case Kind: "Kind"; case Far: "Far"; case _: "other"; };
			public static function drive(r:Runner):String return r.run() + " " + Std.isOfType(r, Runner) + " " + Std.isOfType(r, Kind);
			public static function runner():Runner return new Kind(8);
			public static function field(c:Class<Dynamic>, f:String):Dynamic return Reflect.field(c, f);
			public static function has(k:Kind):Bool return all.indexOf(k) >= 0;
		}
		interface Runner { public function run():String; }
		class Kind implements Runner { public static var count:Int = 3; public static function twice(n:Int):Int return n * 2; public var n:Int; public function new(n:Int) this.n = n; public function run():String return "run" + n; }
		class Far extends Kind { public function new(n:Int) super(n + 100); }';

	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		inline function till(label:String, body:String, want:String, ?beside:String):Void
			world(label, [TILL, user('Till', body, beside)], want);
		inline function shapes(label:String, body:String, want:String, ?beside:String):Void
			world(label, [SHAPES, user('Shapes', body, beside)], want);
		inline function trips(label:String, body:String, want:String, ?beside:String):Void
			world(label, [TRIPS, user('Trips', body, beside)], want);
		inline function kinds(label:String, body:String, want:String, ?beside:String):Void
			world(label, [KINDS, user('Kinds', body, beside)], want);

		till('abstract as an argument', 'var t = new Till(); return t.put(2.5) + " " + Till.show(3) + " " + t.putMaybe() + " " + t.putMaybe(4);', '2.50 3.00 none 4.00');
		till('abstract as an argument of a constructor', 'return new Till(4).held.show() + " " + new Till().held.show();', '4.00 1.00');
		till('abstract as a result', 'var t = new Till(3); var v = t.take(); return v.show() + " " + t.take().whole + " " + (t.take() + t.take()).show() + " " + Till.give(1.25).show();', '3.00 3 6.00 1.25');
		till('abstract as a variable of an object', 'var t = new Till(); t.held = 7; var v = t.held; t.held = v + 0.5; return v.show() + " " + t.held.show() + " " + t.take().show();', '7.00 7.50 7.50');
		till('abstract added to in place', 'var t = new Till(); t.held += 1.5; Till.shared += 2; return t.held.show() + " " + Till.shared.show();', '2.50 7.00');
		till('abstract that may be null as a variable', 'var t = new Till(); var a = t.maybe == null; t.maybe = 2; return a + " " + t.maybe.show() + " " + (t.maybe == null);', 'true 2.00 false');
		till('abstract as a static', 'var a = Till.shared.show(); Till.shared = 3; return a + " " + Till.shared.show() + " " + Till.show(Till.shared);', '5.00 3.00 3.00');
		till('abstract as a property', 'var t = new Till(); t.doubled = 2; var a = t.doubled.show(); t.kept = 6; return a + " " + t.held.show() + " " + t.kept.show();', '4.00 2.00 7.00');
		till('abstracts in a list', 'var t = new Till(); t.list = [1, 2.5]; t.list.push(3); t.list[0] = 9; var s = ""; for (v in t.list) s += v.show() + " "; return s + t.list[1].show() + " " + t.all() + " " + Till.total(t.list).show();',
			'9.00 2.50 3.00 2.50 9.00 2.50 3.00 14.50');
		till('list of abstracts as an argument', 'var list:Array<Cents> = [1, 2]; return Till.total(list).show() + " " + Till.total([3, 4.5]).show();', '3.00 7.50');
		till('abstracts in a map', 'var t = new Till(); t.named["a"] = 2; t.named.set("b", 3); var s = ""; for (k in ["a", "b"]) s += k + t.named[k].show() + " "; for (k => v in t.named) s += v.whole; return s.length + " " + t.named.get("b").show() + " " + t.named.exists("c");',
			'14 3.00 false');
		till('abstracts in a structure', 'var t = new Till(); var a = t.pair.first.show(); t.pair = {first: 3, second: 4}; t.pair.first = 5; return a + " " + t.pair.first.show() + " " + t.pair.second.show() + " " + Till.sumOf(t.pair).show() + " " + Till.sumOf({first: 1, second: 0.5}).show() + " " + Till.pairOf(6, 7).second.show();',
			'1.00 5.00 4.00 9.00 1.50 7.00');
		till('function that takes an abstract', 'var t = new Till(3); return t.each(v -> v + 1) + " " + t.each(v -> v * 2) + " " + t.each(function(v:Cents):Cents return v.whole);', '4.00 6.00 3.00');
		till('function that takes an abstract, kept', 'var t = new Till(3); var a = t.changed(); t.change = v -> v + v; return a + " " + t.changed() + " " + t.change(4).show();', 'none 6.00 8.00');
		till('function that takes an abstract, given back', 'var f = new Till().multiply(3); return f(2).show() + " " + f(new Cents(5)).show();', '6.00 0.15');
		till('method that takes an abstract as a value', 'var t = new Till(2); var f = t.put; var g = Till.give; return f(3) + " " + [1.5, 2].map(g).map(v -> v.show()).join(" ") + " " + t.each(v -> g(v.whole));', '3.00 1.50 2.00 2.00');
		till('any number of abstracts', 'var t = new Till(); return t.several(1, 2.5) + "|" + t.several() + "|" + t.several(...[Till.give(3)]);', '1.00 2.50||3.00');
		till('abstract as a text', 'var t = new Till(3); return t.held + " " + (t.take() : String) + " " + [t.held.show()];', '$3.00 $3.00 [3.00]');
		till('abstracts compared', 'var t = new Till(3); return (t.held < Till.give(4)) + " " + (t.held < 2) + " " + (t.held == 3) + " " + (t.take() == Till.give(5)) + " " + (Till.shared < t.held);', 'true false true false false');
		till('abstract into a value of any type and back', 'var t = new Till(3); var d:Dynamic = t.held; var v:Cents = cast d; t.held = cast 250; return d + " " + v.show() + " " + t.held.show();', '300 3.00 2.50');
		till('abstract picked by a condition', 'var t = new Till(3); var v = t.held.whole > 2 ? t.held : t.maybe; var w:Cents = t.maybe != null ? t.maybe : 8; return v.show() + " " + w.show() + " " + (t.maybe ?? t.held).show();', '3.00 8.00 3.00');
		till('enum value that carries an abstract', 'var s = Till.pay(By(2)) + " " + Till.pay(Twice(3, 4.5)) + " " + Till.pay(Nothing); var twice = switch (Till.paid(2)) { case Twice(a, b): (a + b).show(); case _: "other"; }; var one = switch (Till.paid(1)) { case By(c) if (c.whole == 1): c.show(); case _: "other"; }; return s + " " + twice + " " + one;', '2.00 3.00&4.50 nothing 4.50 1.00');
		till('enum value that carries an abstract, kept', 'var p:Paid = By(6); var list = [p, Twice(1, 2), Till.paid(1)]; return [for (one in list) Till.pay(one)].join(" ") + " " + (switch (p) { case By(c): c + 1; case _: Till.give(0); }).show() + " " + p.match(By(_)) + " " + Type.enumEq(Till.paid(1), By(1));', '6.00 1.00&2.00 1.00 7.00 true true');
		till('enum values that carry abstracts, compared', 'var p:Paid = By(6); return [Type.enumEq(p, By(6)), Type.enumEq(p, By(7)), Type.enumEq(Twice(1, 2.5), Twice(1, 2.5)), Till.paid(1).equals(By(1)), Type.enumEq(Till.paid(1), By(2))].join(" ");',
			'true false true true false');
		till('subclass overrides a method that takes an abstract', 'var t = new Own(); return t.called() + " " + t.put(5);', 'own 4.00 own? none own? 4.00 own 6.00',
			'class Own extends Till { override function put(v:Cents):String return "own " + super.put(v + 1); override function putMaybe(?v:Cents):String return "own? " + super.putMaybe(v); }');
		till('subclass with a constructor that takes an abstract', 'var t = new Own(2); return t.held.show() + " " + t.extra.show() + " " + t.sum().show();', '3.00 2.00 5.00',
			'class Own extends Till { public var extra:Cents; public function new(v:Cents) { super(v + 1); extra = v; } public function sum():Cents return held + extra; }');
		till('variables of an object of another module changed one after the other', 'var a = new Till(1); var b = a; b.held = 2; a.pair.second = 9; b.list.push(4); return a.held.show() + " " + b.pair.second.show() + " " + a.list.length + a.list[0].show();', '2.00 9.00 14.00');

		shapes('enum value as an argument', 'return Shapes.tell(Go(3, "x")) + "; " + Shapes.tell(Go(4)) + "; " + Shapes.tell(Both(Halt, Turn(1.5)));', 'go 3 x; go 4 null; halt and turn 1.5');
		shapes('enum value as a result', 'return (switch (Shapes.next(3)) { case Both(Turn(t), Go(by, name)): t + " " + by + " " + name; case _: "other"; }) + " " + Shapes.next(0) + " " + Shapes.next(1);', '3 2 two Halt Go(1,null)');
		shapes('enum value as a static', 'Shapes.step = Turn(2); var a = Shapes.tell(Shapes.step); Shapes.step = Halt; return a + " " + (Shapes.step == Halt) + " " + Shapes.step.match(Halt);', 'turn 2 true true');
		shapes('enum values compared and asked', 'var a = Shapes.next(2); return a.getName() + a.getIndex() + a.getParameters() + Type.enumEq(a, Go(2, "two")) + Type.enumEq(a, Go(2)) + a.equals(Shapes.next(2)) + " " + Type.getEnumName(Type.getEnum(a));', 'Go0[2,two]truefalsetrue world.a.Step');
		shapes('constant of an enum abstract as an argument', 'return Shapes.nameOf(HIGH) + Shapes.nameOf(LOW) + Shapes.nameOf(Level.HIGH) + Shapes.moodOf(BAD) + Shapes.moodOf("odd");', 'highlowhighb?odd');
		shapes('constant of an enum abstract as a result', 'var v = Shapes.levelOf(9); return (v == HIGH) + " " + (Shapes.levelOf(1) == HIGH) + " " + v.isHigh() + " " + switch (Shapes.levelOf(2)) { case LOW: "l"; case HIGH: "h"; };', 'true false true l');
		shapes('constant of an enum abstract as a static', 'var a = Shapes.level; Shapes.level = HIGH; Shapes.mood = BAD; return Shapes.nameOf(a) + Shapes.nameOf(Shapes.level) + Shapes.moodOf(Shapes.mood) + Shapes.mood + (Shapes.mood : String).length;', 'lowhighbbad3');
		shapes('structure as an argument', 'return Shapes.read({name: "a", share: 1.5}) + "; " + Shapes.read({name: "b", count: 2, share: 3});', 'a null 1.5; b 2 3');
		shapes('structure as a result', 'var r = Shapes.rowOf(5); r.count++; r.share *= 2; return r.name + " " + r.count + " " + r.share + " " + Shapes.read(r);', 'row5 6 5 row5 6 5');
		shapes('object of an own class behind an interface', 'return Shapes.drive(new Own());', 'own go 2 null high',
			'class Own implements Runner { public var level(default, null):Level = HIGH; public function new() {} public function run(s:Step):String return "own " + Shapes.tell(s); }');
		shapes('object of another module in a catch', 'try Shapes.fail(4) catch (e:Oops) return e.n + " " + e; return "no";', '4 Oops 4');
		shapes('object of a subclass in a catch', 'var s = ""; for (n in [9, 2]) try Shapes.fail(n) catch (e:WorseOops) s += "worse " catch (e:Oops) s += "oops "; return s + "end";', 'worse oops end');
		shapes('thrown here and caught there', 'return Shapes.guarded(() -> throw new Oops(3)) + "; " + Shapes.guarded(() -> throw new WorseOops()) + "; " + Shapes.guarded(() -> throw "t") + "; " + Shapes.guarded(() -> {}) + "; " + Shapes.guarded(() -> throw new Own());', 'oops 3; worse; text t; fine; oops 8',
			'class Own extends Oops { public function new() super(8); }');
		shapes('any value thrown there', 'var s = ""; for (v in ([1, "a", true, 2.5] : Array<Dynamic>)) try Shapes.failWith(v) catch (e:Int) s += "int" catch (e:String) s += " text" catch (e:Bool) s += " bool" catch (e:Dynamic) s += " " + e; return s;', 'int text bool 2.5');
		shapes('own iterator of another module', 'var s = ""; for (i in new Many(4)) s += i; for (i in new Counted(2)) s += i; return s + [for (i in new Many(3)) i * 2];', '012301[0,2,4]');
		shapes('whole number where a number is taken', 'return Shapes.half(3) + " " + Shapes.halfOf(5) + " " + Shapes.sum([1, 2]) + " " + Shapes.half(Shapes.count) + " " + (Shapes.count / 2) + " " + Shapes.share / 4;', '1.5 2.5 3 3.5 3.5 0.5');
		shapes('numbers changed in place', 'Shapes.count++; Shapes.count += 2; var a = Shapes.count--; Shapes.share += 0.5; Shapes.share *= 2; return a + " " + Shapes.count + " " + Shapes.share + " " + (Shapes.count = 3) + " " + (Shapes.share = 4) / 8;', '10 9 5 3 0.5');
		shapes('conditions', 'var a = Shapes.isOn; Shapes.isOn = !Shapes.isOn; return a + " " + Shapes.isOn + " " + Shapes.isBig(11) + " " + (Shapes.isBig(2) ? "big" : "small") + " " + [Shapes.isBig(20), Shapes.isOn] + " " + (Shapes.isBig(12) == true) + " " + (!Shapes.isBig(12) || Shapes.isOn);', 'true false true small [true,false] true false');
		shapes('number that may be null', 'var a = Shapes.maybe; Shapes.maybe = 4; return a + " " + Shapes.maybe + " " + (Shapes.maybeOf(0) == null) + " " + (Shapes.maybeOf(2) + 1) + " " + (Shapes.maybeOf(0) ?? 6);', 'null 4 true 3 6');
		shapes('list of numbers', 'var l = Shapes.floats(); l.push(4); l[0] = 9; return l + " " + l[1] / 2 + " " + Shapes.sum(l) + " " + l.indexOf(4) + " " + [for (v in l) v * 2];', '[9,2.5,3,4] 1.25 18.5 3 [18,5,6,8]');
		shapes('function called there', 'var s = ""; var n = 0; Shapes.repeat(3, i -> { s += i; n += i; }); return s + n + Shapes.compose(v -> v + 1, v -> v * 10)(4) + Shapes.any(5, v -> "v" + (v + 1)) + Shapes.any("t", v -> v + v.length);', '012350v6t1');
		shapes('arguments left out', 'return Shapes.with(1) + ";" + Shapes.with(1, 5) + ";" + Shapes.with(1, "x") + ";" + Shapes.with(1, 3, "y");', '1,2,null;1,5,null;1,2,x;1,3,y');
		shapes('function and constant put in place', 'return Shapes.near(4) + " " + Shapes.LIMIT + " " + (Shapes.LIMIT + Shapes.near(Shapes.LIMIT)) + " " + switch (40) { case Shapes.LIMIT: "limit"; case _: "other"; };', '5 40 81 limit');
		shapes('types asked for', 'var o:Dynamic = new WorseOops(); return Std.isOfType(o, Oops) + " " + (o is WorseOops) + " " + (o is Many) + " " + Type.getClassName(Type.getClass(o)) + " " + Type.getClassName(Type.getSuperClass(WorseOops)) + " " + cast(o, Oops).n + " " + (Type.resolveClass("world.a.Many") == Many);', 'true true false world.a.WorseOops world.a.Oops 9 true');
		shapes('fields asked for by name', 'var o = new Oops(4); Reflect.setField(o, "n", 6); var c:Dynamic = Type.createInstance(Many, [3]); return o.n + " " + Reflect.field(o, "n") + " " + c.n + " " + Reflect.hasField(o, "n") + " " + Reflect.callMethod(o, Reflect.field(o, "toString"), []) + " " + Reflect.field(Shapes, "count") + " " + Type.getInstanceFields(Many).contains("iterator");', '6 6 3 true Oops 6 7 true');
		shapes('objects and enum values as keys', 'var a = new Oops(1); var m = [a => "a", new Oops(1) => "b"]; var e = [Go(1, "k") => 1, Halt => 2]; return m[a] + " " + m.exists(new Oops(1)) + " " + e[Halt] + " " + e[Go(1, "k")] + " " + e.exists(Go(2));', 'a false 2 1 false');
		shapes('own static that starts from one of another module', 'return Own.start + " " + Own.name + " " + Own.list[1] + " " + Own.level.isHigh();', '8 row3 2.5 true',
			'class Own { public static var start:Int = Shapes.count + 1; public static var name:String = Shapes.rowOf(3).name; public static var list:Array<Float> = Shapes.floats(); public static var level:Level = HIGH; }');

		trips('enum values taken there', 'return [Walk(2), Ride(3, "x"), Rest, Many([Walk(1)]), Inside(Walk(5))].map(Trips.tell).join(" ") + " " + Trips.tell(Trips.trip(4));', 'walk2 3 by x rest many1 in walk5 in walk4');
		trips('enum values from the start of the module', 'return Trips.tell(Own.early) + " " + Trips.tell(Own.none) + " " + (Own.none == Rest) + " " + Own.early.match(Walk(7)) + " " + Type.enumEq(Own.early, Walk(7)) + " " + Trips.isRest(Own.none) + " " + Trips.same(Own.early, Walk(7)) + " " + Trips.tell(Own.list[1]);', 'walk7 rest true true true true true in rest',
			'class Own { public static var early:Trip = Walk(7); public static var none:Trip = Rest; public static var list:Array<Trip> = [Rest, Inside(Rest)]; }');
		trips('value tested against an enum', 'return Std.isOfType(Trips.trip(1), Trip) + " " + Std.isOfType(Trips.trip(0), Trip) + " " + Trips.isTrip(Walk(1)) + " " + Trips.isTrip(Rest) + " " + Trips.isTrip(1) + " " + Std.isOfType((Trips.trip(3) : Dynamic), Trips);', 'true true true true false false');
		trips('constants of an enum compared', 'return (Trips.trip(0) == Rest) + " " + (Rest == Trips.trip(0)) + " " + (Trips.trip(0) != Rest) + " " + Trips.isRest(Rest) + " " + Trips.isRest(Walk(1)) + " " + (Trips.last == Rest) + " " + [Rest].indexOf(Trips.trip(0)) + " " + [Trips.last].contains(Rest);', 'true true false true false true 0 true');
		trips('enum values compared with what they hold', 'return [Type.enumEq(Trips.trip(1), Walk(1)), Type.enumEq(Walk(1), Trips.trip(1)), Type.enumEq(Trips.trip(1), Walk(2)), Trips.same(Trips.trip(1), Walk(1)), Trips.same(Walk(1), Walk(1)), Type.enumEq(Trips.trip(4), Inside(Walk(4))), Walk(1).equals(Trips.trip(1)), Trips.trip(2).equals(Ride(2, "car"))].join(" ");',
			'true true false true true true true false');
		trips('enum of a value', 'return (Type.getEnum(Trips.trip(1)) == Trip) + " " + (Type.getEnum(Walk(1)) == Trip) + " " + (Type.getEnum(Walk(1)) == Type.getEnum(Trips.trip(0))) + " " + Type.getEnumName(Type.getEnum(Trips.trip(1))) + " " + (Type.resolveEnum("world.a.Trip") == Trip);', 'true true true world.a.Trip true');
		trips('kind of an enum value', 'return (switch (Type.typeof(Trips.trip(1))) { case TEnum(e): "" + (e == Trip); case _: "other"; }) + " " + Trips.sort(Walk(1)) + " " + Trips.sort(Trips.trip(1)) + " " + Trips.sort(haxe.ds.Option.None) + " " + Trips.sort(1);', 'true trip trip enum other');
		trips('enum values as keys on both sides', 'var m:Map<Trip, Int> = [Rest => 5, Walk(1) => 6]; Trips.kept[Walk(9)] = 9; return [Trips.look(m, Trips.trip(0)), Trips.look(m, Walk(1)), m.get(Trips.trip(1)), Trips.kept.get(Walk(1)), Trips.kept.get(Rest), Trips.look(Trips.kept, Walk(9))].join(" ") + " " + Trips.kept.exists(Walk(2)) + " " + m.remove(Trips.trip(1)) + " " + m.exists(Walk(1));',
			'5 6 6 1 0 9 false true false');
		trips('text of an enum value on both sides', 'return Trips.text(Walk(1)) + " " + Trips.trip(2) + " " + Trips.trip(3) + " " + Trips.text(Inside(Walk(1)));', 'Walk(1)/Walk(1) Ride(2,bus) Many([Rest,Walk(3)]) Inside(Walk(1))/Inside(Walk(1))');
		trips('parts of an enum value', 'var t = Trips.trip(2); return Type.enumIndex(t) + Type.enumConstructor(t) + Type.enumParameters(t) + " " + t.getName() + t.getIndex() + t.getParameters() + " " + Type.enumParameters(Trips.trip(0)).length + " " + Reflect.isEnumValue(t) + " " + Reflect.isEnumValue(Trips.trip(0));', '1Ride[2,bus] Ride1[2,bus] 0 true true');
		trips('enum values made by name', 'return Trips.tell(Type.createEnum(Trip, "Walk", [9])) + " " + Trips.tell(Type.createEnumIndex(Trip, 2)) + " " + Type.allEnums(Trip) + " " + (Type.allEnums(Trip)[0] == Rest) + " " + Trips.isRest(Type.allEnums(Trip)[0]) + " " + Type.getEnumConstructs(Trip);', 'walk9 rest [Rest] true true [Walk,Ride,Rest,Many,Inside]');
		trips('enum asked by its own functions', 'return Trips.tell(Trip.createByName("Walk", [8])) + " " + Trips.tell(Trip.createByIndex(1, [1, "foot"])) + " " + Trip.createAll().length + " " + Trip.getConstructors().length + " " + Trip.getName() + " " + Type.enumEq(Trip.createByName("Rest"), Rest);', 'walk8 1 by foot 1 5 world.a.Trip true');
		trips('enum value thrown', 'var s = ""; for (n in 0...3) try Trips.fail(n) catch (e:Trip) s += Trips.tell(e) + " " catch (e:Dynamic) s += "other "; return s + Trips.caught(() -> throw Walk(1)) + " " + Trips.caught(() -> throw Rest) + " " + Trips.caught(() -> throw 5);', 'rest walk1 2 by bus trip walk1 trip rest other 5');
		trips('patterns of enum values from there', 'return [for (n in 0...5) switch (Trips.trip(n)) { case Rest: "n"; case Walk(1): "one"; case Walk(c): "c" + c; case Ride(a, b) if (a == 2): b; case Many([Rest, Walk(x)]): "x" + x; case Inside(Walk(q)): "q" + q; case _: "?"; }].join(" ");', 'n one bus x3 q4');
		trips('enum values in lists and statics', 'var p = Trips.trip(1); var l:Array<Trip> = [p, Walk(1), Rest, Trips.trip(0)]; Trips.last = Walk(3); var r = Trips.last; Trips.last = Rest; return l.indexOf(Rest) + " " + l.contains(p) + " " + r + " " + l + " " + Trips.tell(Many(l));', '2 true Walk(3) [Walk(1),Walk(1),Rest,Rest] many4');
		trips('enum values written out and read again', 'var u:Array<Trip> = haxe.Unserializer.run(haxe.Serializer.run([Walk(1), Trips.trip(1), Rest, Trips.trip(0)])); return u + " " + Type.enumEq(u[0], u[1]) + " " + (u[2] == u[3]) + " " + (u[2] == Rest) + " " + Trips.tell(u[0]) + " " + Trips.tell(u[2]);', '[Walk(1),Walk(1),Rest,Rest] true true true walk1 rest');

		world('values that go by their declared type', [
			'package world.a;
				class Till {
					public var own:Mark = new Mark("-");
					public var kept(default, set):Mark = new Mark("-");
					public var maybe:Null<Mark> = null;
					public var log:String = "";
					public static var shared:Mark = new Mark("-");
					public static var any:Dynamic = 8;
					public static var part:Float = 2.0;
					public static var whole:Int = 3;
					public function new() {}
					function set_kept(m:Mark):Mark { log += "[" + m.tell() + "]"; return kept = m; }
					public function take(m:Mark):String return m.tell();
					public static function takes(m:Mark, ?n:Mark):String return m.tell() + (n == null ? "" : "&" + n.tell());
				}
				abstract Mark(String) {
					public inline function new(s:String) this = s;
					@:from static function ofWhole(n:Int):Mark return new Mark("whole" + n);
					@:from static function ofPart(n:Float):Mark return new Mark("part" + n);
					@:from static function ofAny(n:Dynamic):Mark return new Mark("any" + n);
					public function tell():String return this;
				}',
			'package world.b;
				import world.a.Till;
				class T { public static function answer():Dynamic {
					var out:Array<String> = [];
					var o = new Till();
					o.own = Till.any; out.push(o.own.tell());
					o.own = Till.part; out.push(o.own.tell());
					o.own = Till.whole; out.push(o.own.tell());
					o.maybe = Till.any; out.push(o.maybe.tell());
					o.maybe = Till.part; out.push(o.maybe.tell());
					o.kept = Till.any; o.kept = Till.part; o.kept = Till.whole; out.push(o.log);
					Till.shared = Till.any; out.push(Till.shared.tell());
					Till.shared = Till.part; out.push(Till.shared.tell());
					out.push(o.take(Till.any)); out.push(o.take(Till.part));
					out.push(Till.takes(Till.any, Till.part)); out.push(Till.takes(Till.part, Till.any));
					return out.join(" ");
				} }'
		], 'any8 part2 whole3 any8 part2 [any8][part2][whole3] any8 part2 any8 part2 any8&part2 part2&any8');
		world('object of a class written as a structure', [
			'package world.a; class Spots { public static var last:Spot = {x: 1, y: 2}; public static function sum(s:Spot):Int return s.x + s.y; public static function make(n:Int):Spot return {y: n, x: n * 2}; } @:structInit class Spot { public var x:Int; public var y:Int = 5; public function text():String return x + "/" + y; } @:structInit class Named extends Spot { public var name:String; override public function text():String return name + super.text(); }',
			user('Spots', 'var s:Spot = {y: 3, x: 4}; Spots.last = {x: 7}; var n:Named = {name: "n", x: 1}; return s.text() + " " + Spots.sum({x: 1}) + " " + Spots.make(2).text() + " " + Spots.last.text() + " " + n.text() + " " + Std.isOfType(n, Spot) + " " + Own.kept.text() + " " + [for (o in Own.all) o.text()].join(",");',
				'class Own { public static var kept:Spot = {x: 8, y: 9}; public static var all:Array<Spot> = [{x: 1, y: 1}, {y: 2, x: 2}]; }')
		], '4/3 6 4/2 7/5 n1/5 true 8/9 1/1,2/2');
		kinds('class given as a value', 'return Kinds.isKind(Kind) + " " + Kinds.isKind(Far) + " " + Kinds.nameOf(Kind) + " " + Kinds.nameOf(User) + " " + Kinds.isKind(null);', 'true false Kind User false');
		kinds('class answered as a value', 'return (Kinds.kind() == Kind) + " " + (Kind == Kinds.kind()) + " " + (Kinds.last == Kind) + " " + (Kinds.known["kind"] == Kind) + " " + (Kinds.kind() == Far) + " " + (Kinds.kind() != Kind);', 'true true true true false false');
		kinds('object made of a class given', 'return Kinds.make(Kind, 4).n + " " + Kinds.make(Far, 4).n + " " + Kinds.make(Kinds.kind(), 5).run() + " " + Type.createInstance(Kinds.kind(), [6]).n + " " + Type.createInstance(Far, [6]).run();', '4 104 run5 6 run106');
		kinds('class of an object', 'return (Type.getClass(new Kind(1)) == Kind) + " " + (Type.getClass(Kinds.make(Far, 1)) == Far) + " " + (Type.getSuperClass(Far) == Kind) + " " + (Type.getClass(new Kind(1)) == Type.getClass(Kinds.make(Kind, 2))) + " " + ((Type.getClass(new Far(1)) : Class<Dynamic>) == Kind);', 'true true true true false');
		kinds('object tested against a class', 'return [Kinds.isOf(new Kind(1), Kind), Kinds.isOf(new Kind(1), Far), Kinds.isOf(new Far(1), Kind), Std.isOfType(Kinds.make(Kind, 1), Kind), Std.isOfType((Kinds.make(Far, 1) : Dynamic), Kind), Kinds.isOf(new Kind(1), Runner), Std.isOfType(Kinds.runner(), Runner), Kinds.isOf("t", Kind)].join(" ");', 'true false true true true true true false');
		kinds('classes in a list', 'var l:Array<Class<Dynamic>> = [Kind, Far]; return [l.indexOf(Type.getClass(new Kind(1))), l.indexOf(Type.getClass(new Far(1))), Kinds.place(Kind), Kinds.place(Kinds), Kinds.place(Far), Kinds.list.indexOf(Kind)].join(" ") + " " + Kinds.list.contains(Type.getClass(Kinds.make(Kind, 1))) + " " + [Kinds.kind()].contains(Kind);', '0 1 0 1 -1 0 true true');
		kinds('classes as names of a map', 'Kinds.known["far"] = Far; Kinds.last = Far; var a = Kinds.nameOf(Kinds.last) + " " + (Kinds.last == Far); Kinds.last = Kind; return a + " " + Kinds.make(Kinds.known["far"], 2).n + " " + Kinds.isKind(Kinds.last) + " " + (Kinds.known["far"] == Far);', 'Far true 102 true true');
		kinds('kind of an object', 'return Kinds.sort(new Kind(1)) + " " + Kinds.sort(new Far(1)) + " " + Kinds.sort(Kinds.make(Kind, 1)) + " " + Kinds.sort({}) + " " + (switch (Type.typeof(Kinds.make(Kind, 1))) { case TClass(Kind): "k"; case _: "?"; }) + (switch (Type.typeof(Kinds.make(Far, 1))) { case TClass(c) if (c == Far): "f"; case _: "?"; });', 'kind class Far kind object kf');
		kinds('choice by class', 'return Kinds.classIn(new Kind(1)) + " " + Kinds.classIn(new Far(1)) + " " + Kinds.classIn("t") + " " + (switch (Type.getClass(Kinds.make(Far, 1))) { case Kind: "Kind"; case Far: "Far"; case _: "?"; });', 'Kind Far other Far');
		kinds('statics through a class as a value', 'var c = Kind; var d = Kinds.kind(); Kind.count++; var a = Kind.count; Kind.count = 3; return a + " " + Kinds.field(Kind, "count") + " " + Reflect.field(d, "count") + " " + Reflect.field(c, "count") + " " + Reflect.callMethod(d, Reflect.field(d, "twice"), [4]) + " " + Reflect.hasField(c, "count") + " " + Reflect.hasField(d, "other");', '4 3 3 3 8 true false');
		kinds('objects behind an interface', 'return Kinds.drive(new Kind(1)) + " " + Kinds.drive(new Own()) + " " + Kinds.runner().run() + " " + Std.isOfType(Kinds.runner(), Kind) + " " + (Type.getClass(Kinds.runner()) == Kind);', 'run1 true true own true false run8 true true',
			'class Own implements Runner { public function new() {} public function run():String return "own"; }');
		kinds('classes found by name', 'return (Type.resolveClass("world.a.Kind") == Kind) + " " + (Type.resolveClass(Type.getClassName(Kinds.kind())) == Kind) + " " + Kinds.isKind(Type.resolveClass("world.a.Kind")) + " " + (Type.resolveClass("world.a.Nobody") == null) + " " + (cast Type.createInstance(Type.resolveClass("world.a.Far"), [1]) : Kind).n;', 'true true true true 101');
		kinds('objects cast to a class', 'return cast(Kinds.make(Far, 1), Kind).n + " " + (try cast(Kinds.make(Kind, 1), Far).n + "" catch (e:Dynamic) "no") + " " + Std.downcast(Kinds.make(Far, 2), Far).n + " " + Std.downcast(Kinds.make(Kind, 2), Far);', '101 no 102 null');
		kinds('members of a class given', 'var l = Type.getInstanceFields(Kind); l.sort(Reflect.compare); var k = Type.getClassFields(Kinds.kind()); k.sort(Reflect.compare); return l + " " + k;', '[n,run] [count,twice]');
		kinds('objects from the start of the module', 'return Own.first.run() + " " + Kinds.isOf(Own.first, Kind) + " " + Kinds.classIn(Own.first) + " " + Kinds.drive(Own.first) + " " + (Type.getClass(Own.first) == Kind) + " " + Kinds.has(Own.shared[0]) + " " + (Own.shared == Kinds.all) + " " + Own.held.kind.run() + " " + (Own.type == Kind) + " " + Own.count;', 'run1 true Kind run1 true true true true true run5 true 1',
			'class Own { public static var first:Kind = new Kind(1); public static var shared:Array<Kind> = Kinds.all; public static var held = {kind: new Kind(5)}; public static var type:Class<Kind> = Kind; public static var count:Int = Kinds.all.length; }');
		kinds('objects added there and found here', 'var k = new Kind(3); Kinds.all.push(k); return Kinds.has(k) + " " + Kinds.has(new Kind(3)) + " " + Kinds.all.length + " " + Kinds.all[1].n + " " + Own.all.length + " " + Lambda.exists(Own.all, one -> one.n == 3);', 'true false 2 3 2 true',
			'class Own { public static var all:Array<Kind> = Kinds.all; }');
	}

	/**
	 * @param type What the other module is called.
	 * @param body What the function does that is asked.
	 * @param beside Further types of the module.
	 * @return The module that uses the other one.
	 */
	static function user(type:String, body:String, beside:Null<String>):String {
		return 'package world.b;
			import world.a.$type;
			class User { public static function answer():Dynamic { $body } }
			${beside ?? ''}';
	}
}
