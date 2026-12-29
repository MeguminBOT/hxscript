package cases;

import Conformance.World;

/**
 * The first values of statics: each is worked out once, in the order Haxe has for them.
 *
 * `HostSeen` keeps what they say, and how often. A static is asked for what it holds after functions that were made by
 * first values have changed it, since those may be older than the class once it is compiled.
 */
class FirstValues {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('an object made by one, constants and __init__', [
			'package world;
				class Boss {
					public static var made:Int = 0;
					public var id:Int;
					public function new() {
						id = ++made;
						HostSeen.note("world.seen", "boss" + id);
					}
				}',
			'package world;
				class Game {
					static var boss:Boss = spawn();
					static var plain:Int = HostSeen.note("world.seen", "plain");
					static var list:Array<Int> = [HostSeen.note("world.seen", "list")];
					static function __init__() {
						HostSeen.note("world.seen", "init");
					}
					static function spawn():Boss
						return new Boss();
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | boss " + boss.id + " of " + Boss.made + " | " + plain + " " + list.join(",");
				}'
		], 'init boss1 plain list | boss 1 of 1 | 3 4');
		world('two classes that need each other', [
			'package world;
				class Late {
					public static var first:Int = HostSeen.note("world.seen", "late " + Early.count);
					public static function twice():Int return first * 2;
				}',
			'package world;
				class Early {
					public static var count:Int = HostSeen.note("world.seen", "early");
					public static var next:Int = Late.twice() + 1;
				}',
			'package world;
				class Ask {
					static var own:Int = HostSeen.note("world.seen", "own " + Early.next);
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + Late.first + " " + Early.count + " " + Early.next + " " + own;
				}'
		], 'early late 1 own 5 | 2 1 5 3');
		world('all of __init__ before the first of them', [
			'package world;
				class A {
					public static var a:Int = HostSeen.note("world.seen", "A.a");
					static function __init__() { HostSeen.note("world.seen", "A.init"); }
					public static var b:Int = HostSeen.note("world.seen", "A.b");
				}',
			'package world;
				class B {
					public static var a:Int = HostSeen.note("world.seen", "B.a");
					static function __init__() { HostSeen.note("world.seen", "B.init"); }
					public static function go():Int return C.a;
				}',
			'package world;
				class C {
					public static var a:Int = HostSeen.note("world.seen", "C.a");
					static function __init__() { HostSeen.note("world.seen", "C.init"); }
				}',
			'package world;
				class D extends B {
					public static var a:Int = HostSeen.note("world.seen", "D.a") + B.go();
					static function __init__() { HostSeen.note("world.seen", "D.init"); }
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [A.a, A.b, B.a, C.a, D.a].join(",");
				}'
		], 'A.init B.init C.init D.init A.a A.b B.a C.a D.a | 5,6,7,8,17');
		world('what a method of a new object needs', [
			'package world;
				class Part {
					public static var kinds:Int = HostSeen.note("world.seen", "Part.kinds");
					public var held:Int = HostSeen.note("world.seen", "Part.held");
					public function new() { HostSeen.note("world.seen", "Part.new " + Store.size); }
					public function run():Int return Tail.x;
				}',
			'package world;
				class Store {
					public static var size:Int = HostSeen.note("world.seen", "Store.size");
				}',
			'package world;
				class Tail {
					public static var x:Int = HostSeen.note("world.seen", "Tail.x");
				}',
			'package world;
				class Whole {
					static var part:Part = new Part();
					static var ran:Int = part.run();
					static var late:Void->Int = () -> Tail.x + 1;
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [Part.kinds, part.held, ran, late()].join(",");
				}'
		], 'Part.kinds Store.size Tail.x Part.held Part.new 2 | 1,4,3,4');
		world('static locals of functions and methods', [
			'package world;
				class Zed {
					public static var z:Int = HostSeen.note("world.seen", "Zed.z");
				}',
			'package world;
				class Loc {
					static var before:Int = HostSeen.note("world.seen", "before");
					public function new() {}
					static function f():Int {
						static var n:Int = HostSeen.note("world.seen", "local");
						return n++;
					}
					public function g():Int {
						static var m:Int = HostSeen.note("world.seen", "member " + Zed.z);
						return m++;
					}
					static var after:Int = HostSeen.note("world.seen", "after");
					public static function answer():Dynamic {
						HostSeen.note("world.seen", "answer");
						var a:Loc = new Loc();
						var b:Loc = new Loc();
						var got:String = [f(), f(), a.g(), b.g(), a.g()].join(",");
						return HostSeen.told("world.seen") + " | " + got + " | " + before + "," + after;
					}
				}'
		], 'Zed.z local member 1 before after answer | 2,3,3,4,5 | 4,5');
		world('__init__ that needs another class', [
			'package world;
				class One {
					static function __init__() {
						HostSeen.note("world.seen", "One.init " + Two.x);
					}
					public static var y:Int = HostSeen.note("world.seen", "One.y");
				}',
			'package world;
				class Two {
					public static var x:Int = HostSeen.note("world.seen", "Two.x");
					static function __init__() {
						HostSeen.note("world.seen", "Two.init");
					}
				}',
			'package world;
				class Sub extends Base {
					public static var s:Int = HostSeen.note("world.seen", "Sub.s");
					static function __init__() {
						HostSeen.note("world.seen", "Sub.init");
					}
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [One.y, Two.x, s, Base.b].join(",");
				}',
			'package world;
				class Base {
					public static var b:Int = HostSeen.note("world.seen", "Base.b");
					static function __init__() {
						HostSeen.note("world.seen", "Base.init");
					}
				}'
		], 'Base.init Two.init Two.x One.init 3 Sub.init Base.b One.y Sub.s | 7,3,8,6');
		world('what a function needs that is called or handed on', [
			'package world;
				class Last {
					public static function make():Int {
						HostSeen.note("world.seen", "make");
						return Needed.value;
					}
				}',
			'package world;
				class Asks {
					public static var got:Int = HostSeen.note("world.seen", "Asks.got") + Last.make();
					public static var fn:Void->Int = Later.go;
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [got, fn(), Needed.value].join(",");
				}',
			'package world;
				class Needed {
					public static var value:Int = HostSeen.note("world.seen", "Needed.value");
				}',
			'package world;
				class Later {
					static var kept:Int = HostSeen.note("world.seen", "Later.kept");
					public static function go():Int return kept + Deep.x;
				}',
			'package world;
				class Deep {
					public static var x:Int = HostSeen.note("world.seen", "Deep.x");
				}'
		], 'Later.kept Deep.x Needed.value Asks.got make | 7,3,3');
		world('static locals of functions in statics', [
			'package world;
				class Loc {
					static var before:Int = HostSeen.note("world.seen", "before");
					static function __init__() { HostSeen.note("world.seen", "init"); }
					static function f():Int {
						static var n:Int = HostSeen.note("world.seen", "f.n");
						static var o:Int = HostSeen.note("world.seen", "f.o");
						return n++ + o;
					}
					static function g():Int {
						static var n:Int = HostSeen.note("world.seen", "g.n");
						return n++;
					}
					static var late:Void->Int = function():Int {
						static var k:Int = HostSeen.note("world.seen", "late.k");
						return k++;
					};
					static var after:Int = HostSeen.note("world.seen", "after");
					public static function answer():Dynamic {
						HostSeen.note("world.seen", "answer");
						return HostSeen.told("world.seen") + " | " + [f(), g(), late(), late(), before, after].join(",");
					}
				}'
		], 'init late.k g.n f.o f.n before after answer | 9,3,2,3,6,7');
		world('lists, maps, structures and texts', [
			'package world;
				class Gen {
					public static var list:Array<Int> = [for (i in 0...3) HostSeen.note("world.seen", "list" + i)];
					public static var map:Map<String, Int> = ["a" => HostSeen.note("world.seen", "map")];
					public static var made = {x: HostSeen.note("world.seen", "made")};
					public static var fn = function(n:Int):Int return n + Other.x;
					public static var text:String = "text " + HostSeen.note("world.seen", "text") + " " + Other.y;
					public static final fixed:Int = HostSeen.note("world.seen", "fixed");
					public static var prop(get, never):Int;
					static function get_prop():Int return HostSeen.note("world.seen", "prop");
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [list.join("-"), Std.string(map["a"]), Std.string(made.x), Std.string(fn(1)), text, Std.string(fixed), Std.string(prop)].join(",");
				}',
			'package world;
				class Other {
					public static var x:Int = HostSeen.note("world.seen", "Other.x");
					public static var y:Int = HostSeen.note("world.seen", "Other.y");
				}'
		], 'Other.x Other.y list0 list1 list2 map made text fixed | 3-4-5,6,7,2,text 8 2,9,10');
		world('an object that changes statics as it is made', [
			'package world;
				class Enemy {
					public static var all:Array<Enemy> = [];
					public var hp:Int = Level.start;
					public function new() { all.push(this); HostSeen.note("world.seen", "enemy" + all.length); }
					public function hit():Int return hp -= Level.damage;
				}',
			'package world;
				class Level {
					public static var start:Int = HostSeen.note("world.seen", "start") * 100;
					public static var boss:Enemy = new Enemy();
					public static var damage:Int = HostSeen.note("world.seen", "damage");
					public static var left:Int = boss.hit();
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [Enemy.all.length, boss.hp, left, start, damage].join(",");
				}'
		], 'start enemy1 damage | 1,97,97,100,3');
		world('what the arguments of a call need', [
			'package world;
				class Use {
					public static var a:Int = HostSeen.note("world.seen", "Use.a") + Tools.twice(Late.v);
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + a + " " + new Thing().tell();
				}',
			'package world;
				class Tools {
					static var by:Int = HostSeen.note("world.seen", "Tools.by");
					public static function twice(n:Int):Int return n * by;
				}',
			'package world;
				class Late {
					public static var v:Int = HostSeen.note("world.seen", "Late.v");
				}',
			'package world;
				class Thing {
					static var made:Int = HostSeen.note("world.seen", "Thing.made");
					public function new() {}
					public function tell():String return "thing" + made;
				}'
		], 'Late.v Thing.made Tools.by Use.a | 7 thing2');
		world('static locals in every place', [
			'package world;
				class Locs {
					static var before:Int = HostSeen.note("world.seen", "before");
					static function s1():Int { static var n:Int = HostSeen.note("world.seen", "s1"); return n; }
					public function m1():Int { static var n:Int = HostSeen.note("world.seen", "m1"); return n; }
					public function new() {}
					static function s2():Int { static var n:Int = HostSeen.note("world.seen", "s2"); return n; }
					public function m2():Int { static var n:Int = HostSeen.note("world.seen", "m2"); return n; }
					static function __init__() { static var n:Int = HostSeen.note("world.seen", "init.n"); HostSeen.note("world.seen", "init " + n); }
					var held:Void->Int = function():Int { static var n:Int = HostSeen.note("world.seen", "held"); return n; };
					public static function answer():Dynamic
						return HostSeen.told("world.seen");
				}'
		], 'init 0 init.n s2 s1 held m2 m1 before');
		world('module level variables and functions', [
			'//! world.Second
				package world;
				class First {
					public static var a:Int = HostSeen.note("world.seen", "First.a");
				}
				var top:Int = HostSeen.note("world.seen", "top");
				function fun():Int { static var n:Int = HostSeen.note("world.seen", "fun.n"); static var o:Int = HostSeen.note("world.seen", "fun.o"); return n; }
				var next:Int = HostSeen.note("world.seen", "next");
				function gun():Int { static var n:Int = HostSeen.note("world.seen", "gun.n"); return n; }
				class Second {
					public static var a:Int = HostSeen.note("world.seen", "Second.a");
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [top, next, First.a, a].join(",");
				}'
		], 'First.a Second.a gun.n fun.o fun.n top next | 6,7,1,2');
		world('a static local that needs another class', [
			'package world;
				class Outer {
					public static var a:Int = HostSeen.note("world.seen", "Outer.a " + deep());
					static function deep():Int { static var n:Int = Inner.b; return n; }
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [Outer.a, Inner.b].join(",");
				}
				class Inner {
					public static var b:Int = HostSeen.note("world.seen", "Inner.b");
				}'
		], 'Inner.b Outer.a 1 | 2,1');
		world('statics of an enum abstract', [
			'//! world.User
				package world;
				enum abstract Kind(Int) {
					var A = 1;
					var B = 2;
					public static var log:Int = HostSeen.note("world.seen", "Kind.log");
					public static function count():Int return log + 1;
				}
				class User {
					public static var k:Kind = Kind.B;
					public static var n:Int = HostSeen.note("world.seen", "User.n");
					public static function answer():Dynamic
						return HostSeen.told("world.seen") + " | " + [n, Kind.count()].join(",");
				}'
		], 'Kind.log User.n | 2,2');
		world('classes of one module', [
			'//! world.Order
				package world;
				class Third { static var x:Int = HostSeen.note("world.seen", "third"); static function __init__() HostSeen.note("world.seen", "init"); }
				class First { static var x:Int = HostSeen.note("world.seen", "first"); static var z:Int = Second.y; }
				class Second { static var x:Int = HostSeen.note("world.seen", "second"); public static var y:Int = 2; }
				class Order { public static function answer():Dynamic return HostSeen.told("world.seen"); }'
		], 'init third second first');
		world('functions that use statics', [
			'package world;
				class Clo {
					static var count:Int = 5;
					static var list:Array<Int> = [1, 2];
					static var names:Map<String, Int> = ["a" => 1];
					static var bump:Void->Int = () -> ++count;
					static var add:Int->Void = n -> { list.push(n); names["n" + n] = n; total += n; };
					static var total:Float = 0.5;
					static var text:String = "t";
					static var tell:Void->String = () -> text + count + list.length;
					static var prop(default, set):Int = 3;
					static function set_prop(v:Int):Int { count += v; return prop = v; }
					static var put:Int->Int = n -> prop = n;
					static var self:Void->Int = () -> Clo.count++ + Clo.next();
					static function next():Int return count * 2;
					public static function answer():Dynamic {
						count = 10; text = "u"; list = [7, 8, 9];
						bump(); add(4);
						var before:String = ([count, total, list.join("-"), names["n4"], tell()] : Array<Dynamic>).join(",");
						put(100);
						return before + " | " + [count, prop, self(), count].join(",");
					}
				}'
		], '11,4.5,7-8-9-4,4,u114 | 111,100,335,112');
		world('a function given in __init__', [
			'//! world.Later
				package world;
				@:structInit class Point { public var x:Int; public var y:Int = 2; }
				class Later {
					static var made:Array<String> = [];
					static function __init__() { hook = s -> made.push(s); }
					static var hook:String->Void;
					static var set:Bool = hook != null;
					static final list:haxe.ds.List<Int> = new haxe.ds.List<Int>();
					static var any:Dynamic = {a: 1, b: [1, 2]};
					static var fn:Dynamic = function(n:Int) return n + made.length;
					public static function answer():Dynamic {
						made = ["x"];
						hook("y");
						list.add(3);
						any.a++;
						return [made.join("-"), Std.string(set), Std.string(list.length), Std.string(any.a), Std.string(any.b.length), Std.string(fn(1))].join(",");
					}
				}'
		], 'x-y,true,1,2,2,3');
		world('values of an enum', [
			'package world;
				class Mix {
					static var mood:Mood = Wild(3);
					static var moods:Array<Mood> = [Calm, Wild(1)];
					static var by:Map<String, Mood> = ["x" => Wild(9)];
					static var at:{m:Mood} = {m: Calm};
					static var type:Class<Mix> = Mix;
					static var kinds:Array<Class<Dynamic>> = [Mix, Other];
					static var again:Void->Mood = () -> mood;
					static var set:Mood->Void = m -> { mood = m; moods.push(m); };
					public static function told(m:Mood):String return switch (m) { case Calm: "calm"; case Wild(n): "wild" + n; }
					public static function answer():Dynamic {
						set(Wild(4));
						return [told(mood), told(moods[0]), told(moods[1]), told(moods[2]), told(by["x"]), told(at.m), told(again()), Std.string(type == Mix), Std.string(kinds[1] == Other), Std.string(moods[0] == Calm)].join(",") + " " + Other.see(mood) + " " + Other.hand() + " " + told(Other.held);
					}
				}
				enum Mood { Calm; Wild(n:Int); }',
			'package world;
				import world.Mix;
				class Other {
					public static var held:Mood = Mood.Wild(5);
					static var kept:Array<Mood> = [Wild(6), Calm];
					static var told:Mood->String = Mix.told;
					public static function see(m:Mood):String return (switch (m) { case Calm: "c"; case Wild(n): "w" + n; }) + (switch (held) { case Calm: "c"; case Wild(n): "w" + n; });
					public static function hand():String return told(kept[0]) + told(kept[1]) + Mix.told(held);
				}'
		], 'wild4,calm,wild1,wild4,wild9,calm,wild4,true,true,true w4w5 wild6calmwild5 wild5');
		world('values of an abstract', [
			'//! world.Bank
				package world;
				abstract Cents(Int) from Int to Int {
					public function new(n:Int) this = n;
					public function twice():Int return this * 2;
					@:op(A + B) static function plus(a:Cents, b:Cents):Cents return new Cents((a : Int) + (b : Int) + 1);
					public static inline var STEP:Int = 5;
					public static var last:Cents = new Cents(8);
				}
				class Bank {
					static var one:Cents = 3;
					static var many:Array<Cents> = [1, 2];
					static var named:Map<String, Cents> = ["a" => 5];
					static var held:{c:Cents, all:Array<Cents>} = {c: 6, all: [7]};
					static var sum:Cents = one + many[1];
					static var get:Void->Int = () -> one.twice();
					static var getMany:Void->Int = () -> many[0].twice() + named["a"].twice() + held.c.twice() + held.all[0].twice() + (many[1] + many[0]).twice();
					static var guess = new Cents(4);
					static var add:Cents->Void = c -> { many.push(c + one); one = c; };
					public static function answer():Dynamic {
						one = 10;
						many.push(6);
						add(20);
						return [one.twice(), many[0].twice(), many[2].twice(), many[3].twice(), sum.twice(), get(), getMany(), guess.twice(), Cents.last.twice(), Cents.STEP].join(",");
					}
				}'
		], '40,2,12,62,12,40,46,8,16,5');
		world('a dynamic function that is replaced', [
			'package world;
				class Dyn {
					public static dynamic function call(n:Int):String return "first" + n;
					static var run:Int->String = n -> call(n);
					static var own:Int->String = call;
					static function __init__() call = n -> "second" + n;
					public static function answer():Dynamic {
						var a:String = call(1) + " " + run(2) + " " + own(3);
						call = n -> "third" + n + base;
						return a + " " + call(4) + " " + run(5) + " " + own(6);
					}
					static var base:Int = 7;
				}'
		], 'second1 second2 second3 third47 third57 second6');
		world('functions that use properties', [
			'package world;
				class Acc {
					static var x(get, set):Int;
					static var kept:Int = 4;
					static function get_x():Int return kept + 1;
					static function set_x(v:Int):Int return kept = v * 2;
					@:isVar static var y(get, set):Int = 5;
					static function get_y():Int return y + 100;
					static function set_y(v:Int):Int return y = v + 1;
					static var z(default, null):Int = 6;
					static var reads:Void->String = () -> [x, y, z, kept].join("/");
					static var writes:Int->Void = n -> { x = n; y = n; z = n; };
					static var steps:Void->String = () -> [x++, ++y, z--, y += 5].join("/");
					static var getter:Void->Int = get_y;
					static var setter:Int->Int = set_y;
					public static function answer():Dynamic {
						var a:String = reads();
						writes(10);
						var b:String = reads() + " " + [x, y, z, kept].join("/");
						x = 3; y = 3; z = 3;
						return a + " " + b + " " + reads() + " " + steps() + " " + reads() + " " + getter() + " " + setter(50) + " " + y;
					}
				}'
		], '5/105/6/4 21/111/10/20 21/111/10/20 7/104/3/6 7/106/3/212 17/312/2/16 312 51 151');
		world('functions that use module level variables', [
			'package world;
				var level:Int = 3;
				var names:Array<String> = ["a"];
				var bump:Void->Int = () -> { names.push("n" + level); return ++level; };
				function tell():String return level + names.join("");
				var teller:Void->String = tell;
				class Use {
					static var from:Void->String = () -> level + "|" + teller();
					public static function answer():Dynamic {
						level = 10;
						bump();
						names.push("z");
						return tell() + " " + teller() + " " + from() + " " + level;
					}
				}'
		], '11an10z 11an10z 11|11an10z 11');
	}

	/**
	 * The ones that count on a number that has no value yet, which is 0 where a number is never null.
	 *
	 * @param world What to do with one.
	 */
	public static function early(world:World):Void {
		world('constants that are declared later', [
			'package world;
				class Con {
					static inline var FIRST:Int = LAST + 1;
					static var a:Int = NEXT + 1;
					static var b:Int = plain + 1;
					static var c:Int = Con.plain + 1;
					static inline var NEXT:Int = 5;
					static var plain:Int = 5;
					static inline var LAST:Int = 9;
					public static function answer():Dynamic
						return [FIRST, a, b, c, NEXT, plain].join(",");
				}'
		], '10,6,1,1,5,5');
		world('one that a function changes before its own turn', [
			'package world;
				class Own {
					static var count:Int = next();
					static var id:Int = 0;
					static function next():Int return ++id;
					public static function answer():Dynamic return count + " " + id;
				}'
		], '1 0');
		world('one that a function changes by the name of the class before its own turn', [
			'package world;
				class Own {
					static var count:Int = next();
					static var twice:Int = Own.next() * 2;
					static var id:Int = 5;
					static function next():Int return ++Own.id;
					public static function answer():Dynamic return count + " " + twice + " " + Own.id;
				}'
		], '1 4 5');
	}
}
