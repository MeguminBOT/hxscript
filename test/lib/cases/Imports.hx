package cases;

import Conformance.World;

/** Names: imports of every kind, `using`, and types found without one. */
class Imports {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('module using of a scripted class, static method', [
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }',
			'package world.base;
				using world.ext.Shout;
				class User { public static function answer():Dynamic return "hub".shout(); }'
		], 'HUB!');
		world('module using of a scripted class, instance method', [
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }',
			'package world.base;
				using world.ext.Shout;
				class User { public function new() {} public function run():String return "hub".shout(); public static function answer():Dynamic return new User().run(); }'
		], 'HUB!');
		world('implied import of the used class', [
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }',
			'package world.base;
				using world.ext.Shout;
				class User { public static function answer():Dynamic return Shout.shout("hub"); }'
		], 'HUB!');
		world('using module first in the world', [
			'package world.base;
				using world.ext.Shout;
				class User { public static function answer():Dynamic return "hub".shout() + Shout.shout("x"); }',
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }'
		], 'HUB!X!');
		world('using a host class still works', [
			'package world;
				using hostnames.Util;
				using StringTools;
				using Lambda;
				class User { public static function answer():Dynamic return "hub".shout() + " a ".trim() + [1, 2, 3].fold((x, t) -> x + t, 0) + Util.hi(); }'
		], 'HUB!a6host-util');
		world('using with overloaded first argument types', [
			'package world.ext;
				class Ints { public static function tag(n:Int):String return "int" + n; }',
			'package world.ext;
				class Strs { public static function tag(s:String):String return "str" + s; }',
			'package world.base;
				using world.ext.Ints;
				using world.ext.Strs;
				class User { public static function answer():Dynamic return (5).tag() + "x".tag(); }'
		], 'int5strx');
		world('using an own method that a type member shadows', [
			'package world.ext;
				class Lens { public static function toUpperCase(s:String):String return "wrong"; public static function length2(s:String):Int return s.length * 2; }',
			'package world.base;
				using world.ext.Lens;
				class User { public static function answer():Dynamic return "ab".toUpperCase() + "abc".length2(); }'
		], 'AB6');
		world('using a module with several types', [
			'package world.ext;
				class Many { public static function one(s:String):String return s + "1"; }
				class Extra { public static function two(s:String):String return s + "2"; }',
			'package world.base;
				using world.ext.Many;
				class User { public static function answer():Dynamic return "a".one() + "b".two(); }'
		], 'a1b2');
		world('import.hx imports for its folder and those below', [
			'package world.base;
				class Tools { public static function name():String return "tools"; public static var count:Int = 4; }
				class Lens { public static function twice(s:String):String return s + s; }
				enum Kind { Small; Large(n:Int); }',
			'//! world.mods.import
				import world.base.Tools;
				import world.base.Tools.count as howMany;
				using world.base.Tools.Lens;',
			'package world.mods;
				class First { public static function run():String return Tools.name().twice() + howMany + (switch (Large(3)) { case Large(n): n; case Small: 0; }); }',
			'package world.mods.deep.deeper;
				class Second { public static function run():String return "x".twice() + Tools.name() + (Small == Kind.Small); }',
			'package world.other;
				class User { public static function answer():Dynamic return world.mods.First.run() + "," + world.mods.deep.deeper.Second.run(); }'
		], 'toolstools43,xxtoolstrue');
		world('the inner import.hx is in front of the outer one, and own imports of both', [
			'package world;
				class Things {}
				class A { public static function who():String return "a"; }
				class B { public static function who():String return "b"; }
				class C { public static function who():String return "c"; }',
			'//! world.mods.import
				import world.Things.A as Thing;
				import world.Things.A as Outer;',
			'//! world.mods.deep.import
				import world.Things.B as Thing;',
			'package world.mods.deep;
				class Far { public static function run():String return Thing.who() + Outer.who(); }',
			'package world.mods.deep;
				import world.Things.C as Thing;
				class Own { public static function run():String return Thing.who() + Outer.who(); }',
			'package world.mods;
				class User { public static function answer():Dynamic return Thing.who() + Outer.who() + "," + world.mods.deep.Far.run() + "," + world.mods.deep.Own.run(); }'
		], 'aa,ba,ca');
		world('map import stays in its module', [
			'package world.before;
				class User { var seen:Map<String, Int> = new Map(); public function new() {} public function run():Int { seen.set("a", 1); return seen.get("a"); } public static function answer():Dynamic return new User().run(); }',
			'package world.host;
				import hostnames.Map;
				class Holder { public function new() {} public function run():Int { var h = new Map(); h.add("a"); return h.size(); } }',
			'package world.after;
				class User { var seen:Map<String, Int> = new Map(); public function new() {} public function run():Int { seen.set("a", 1); return seen.get("a") + new world.host.Holder().run() + new world.before.User().run(); } public static function answer():Dynamic return new User().run(); }'
		], '3');
		world('borrowed import, user first', [
			'package world.mods.a;
				class User { public function new() {} public function run():String return Util.hi(); public static function answer():Dynamic return new User().run(); }',
			'package world.mods.b;
				import hostnames.Util;
				class Lender { public function new() {} public function run():String return Util.hi(); }'
		], 'host-util');
		world('borrowed import, user last', [
			'package world.mods.b;
				import hostnames.Util;
				class Lender { public function new() {} public function run():String return Util.hi(); }',
			'package world.mods.a;
				class User { public function new() {} public function run():String return Util.hi(); public static function answer():Dynamic return new User().run(); }'
		], 'host-util');
		world('borrowed alias import', [
			'package world.mods.b;
				import hostnames.Util as U;
				class Lender { public function new() {} public function run():String return U.hi(); }',
			'package world.mods.a;
				class User { public function new() {} public function run():String return U.hi(); public static function answer():Dynamic return new User().run(); }'
		], 'host-util');
		world('borrowed static field import', [
			'package world.mods.b;
				import hostnames.Util.hi;
				class Lender { public function new() {} public function run():String return hi(); }',
			'package world.mods.a;
				class User { public function new() {} public function run():String return hi(); public static function answer():Dynamic return new User().run(); }'
		], 'host-util');
		world('borrowed enum constructors', [
			'package world.mods.b;
				import haxe.ds.Option;
				class Lender { public function new() {} public function run():Dynamic return Some(1); }',
			'package world.mods.a;
				class User { public function new() {} public function run():String return Std.string(Some(3)); public static function answer():Dynamic return new User().run(); }'
		], 'Some(3)');
		world('borrowed typedef import used as a type and in new', [
			'package world.mods.b;
				import hostnames.Map as Bag;
				class Lender { public function new() {} public function run():Int { var b:Bag = new Bag(); b.add("x"); return b.size(); } }',
			'package world.mods.a;
				class User { public function new() {} public function run():Int { var b:Bag = new Bag(); b.add("x"); b.add("y"); return b.size(); } public static function answer():Dynamic return new User().run(); }'
		], '2');
		world('two modules import different classes under one name', [
			'package world.lib;
				class Hub { public static function name():String return "lib"; }',
			'package world.other;
				class Hub { public static function name():String return "other"; }',
			'package world.m;
				import world.lib.Hub;
				class One { public function new() {} public function run():String return Hub.name(); }',
			'package world.m;
				import world.other.Hub;
				class Two { public function new() {} public function run():String return Hub.name(); public static function answer():Dynamic return new One().run() + new Two().run(); }'
		], 'libother');
		world('a third module naming the ambiguous one bare', [
			'package world.lib;
				class Hub { public static function name():String return "lib"; }',
			'package world.other;
				class Hub { public static function name():String return "other"; }',
			'package world.m;
				import world.lib.Hub;
				class One { public function new() {} public function run():String return Hub.name(); }',
			'package world.n;
				import world.other.Hub;
				class Two { public function new() {} public function run():String return Hub.name(); }',
			'package world.z;
				class Three { public function new() {} public function run():String return Hub.name(); public static function answer():Dynamic return new Three().run(); }'
		], 'other');
		world('module importing its own Map builds it', [
			'package world;
				import hostnames.Map;
				class Holder { public static function answer():Dynamic { var h = new Map(); h.add("a"); h.add("b"); return "" + h.size(); } }'
		], '2');
		world('module importing haxe.ds.Map and StringMap', [
			'package world;
				import haxe.ds.StringMap;
				class Holder { public function new() {} public function run():String { var a:Map<String, Int> = new Map(); a.set("x", 1); var b = new StringMap<Int>(); b.set("y", 2); return "" + a.get("x") + b.get("y"); } public static function answer():Dynamic return new Holder().run(); }'
		], '12');
		world('borrowed declaration, user first', [
			'package world.mods.a;
				class User { public function new() {} public function run():String return new Helper().hi(); public static function answer():Dynamic return new User().run(); }',
			'package world.mods.b;
				class Helper { public function new() {} public function hi():String return "helper"; }'
		], 'helper');
		world('borrowed declaration, user last', [
			'package world.mods.b;
				class Helper { public function new() {} public function hi():String return "helper"; }',
			'package world.mods.a;
				class User { public function new() {} public function run():String return new Helper().hi(); public static function answer():Dynamic return new User().run(); }'
		], 'helper');
		world('borrowed declaration as a static owner, a type and a superclass', [
			'package world.mods.b;
				class Helper { public static var n:Int = 4; public function new() {} public function hi():String return "helper"; }',
			'package world.mods.a;
				class User extends Helper { public function new() super(); public function run():String { var h:Helper = this; return h.hi() + Helper.n + (h is Helper); } public static function answer():Dynamic return new User().run(); }'
		], 'helper4true');
		world('own Map class in a package, standard map elsewhere', [
			'package world.own;
				class Map { var keys:Array<String> = []; public function new() {} public function add(k:String):Void keys.push(k); public function size():Int return keys.length; }',
			'package world.last;
				class User { var seen:Map<String, Int> = new Map(); public function new() {} public function run():Int { seen.set("a", 1); return seen.get("a"); } public static function answer():Dynamic return new User().run(); }'
		], '1');
		world('own Map class used by its own package', [
			'package world;
				class Map { var keys:Array<String> = []; public function new() {} public function add(k:String):Void keys.push(k); public function size():Int return keys.length; }',
			'package world;
				class Holder { public function new() {} public function run():Int { var h = new Map(); h.add("a"); h.add("b"); return h.size(); } public static function answer():Dynamic return new Holder().run(); }'
		], '2');
		world('same bare name in two packages, a third package without import', [
			'package world.p;
				class Item { public static function name():String return "p"; }',
			'package world.q;
				class Item { public static function name():String return "q"; }',
			'package world.r;
				class User { public function new() {} public function run():String return Item.name(); public static function answer():Dynamic return new User().run(); }'
		], 'q');
		world('same bare name in two packages, one with its own', [
			'package world.p;
				class Item { public static function name():String return "p"; }',
			'package world.q;
				class Item { public static function name():String return "q"; }',
			'package world.p;
				class User { public function new() {} public function run():String return Item.name(); public static function answer():Dynamic return new User().run(); }'
		], 'p');
		world('parent package type named bare', [
			'package world.own;
				class Tool { public static function name():String return "tool"; }',
			'package world.own.deep;
				class User { public function new() {} public function run():String return Tool.name(); public static function answer():Dynamic return new User().run(); }'
		], 'tool');
		world('root package type named bare from a package', [
			'class World_Rooted { public static function name():String return "rooted"; }',
			'package world.own;
				class User { public function new() {} public function run():String return World_Rooted.name(); public static function answer():Dynamic return new User().run(); }'
		], 'rooted');
		world('secondary type of another module of the same package', [
			'package world;
				class Main { public function new() {} }
				class Second { public static function name():String return "second"; }',
			'package world;
				class User { public function new() {} public function run():String return Second.name(); public static function answer():Dynamic return new User().run(); }'
		], 'second');
		world('enum and abstract declared in another package, borrowed bare', [
			'package world.kinds;
				enum Kind { Red; Blue(n:Int); }',
			'package world.mods;
				class User { public function new() {} public function run():String { var k:Kind = Kind.Blue(3); return switch (k) { case Red: "red"; case Blue(n): "blue" + n; }; } public static function answer():Dynamic return new User().run(); }'
		], 'blue3');
		world('local variable named as another package\'s class', [
			'package world.kinds;
				class Item { public static function name():String return "class"; }',
			'package world.mods;
				class User { public function new() {} public function run():String { var Item = {name: function() return "local"}; return Item.name(); } public static function answer():Dynamic return new User().run(); }'
		], 'local');
		world('a name bound by the host is not taken by another package\'s class', [
			'//! world.kinds.hostBound
				package world.kinds;
				class HostBound { public static function name():String return "class"; }',
			'package world.mods;
				class User { public function new() {} public function run():String return hostBound; public static function answer():Dynamic return new User().run(); }'
		], 'bound');
		world('borrowed import as field, argument and return type', [
			'package world.mods.b;
				import hostnames.Map as Bag;
				class Lender { public function new() {} public static function make():Bag { var b = new Bag(); b.add("x"); return b; } }',
			'package world.mods.a;
				import world.mods.b.Lender;
				class Give { public static function give():Dynamic return Lender.make(); }',
			'package world.mods.a;
				class User { var held:Bag; public function new() { held = Give.give(); } static function size(b:Bag):Int return b.size(); function mine():Bag return held; public static function answer():Dynamic { var u = new User(); return "" + size(u.mine()) + u.held.size(); } }'
		], '11');
		world('borrowed declaration as field, argument and return type', [
			'package world.mods.a;
				class User { var held:Helper; public function new() { held = make(); } static function make():Helper return new Helper(5); static function ask(h:Helper):Int return h.n; public static function answer():Dynamic { var u = new User(); return "" + ask(u.held) + u.held.twice(); } }',
			'package world.mods.b;
				class Helper { public var n:Int; public function new(n:Int) { this.n = n; } public function twice():Int return n * 2; }'
		], '510');
		world('borrowed declaration as an array element and a map value', [
			'package world.mods.b;
				class Helper { public var n:Int; public function new(n:Int) { this.n = n; } }',
			'package world.mods.a;
				class User { static var all:Array<Helper> = []; static var by:Map<String, Helper> = new Map(); public static function answer():Dynamic { all.push(new Helper(3)); by.set("a", all[0]); return all[0].n + by.get("a").n; } }'
		], '6');
		world('borrowed enum declaration, constructors through it', [
			'package world.mods.b;
				enum Kind { One; Two(n:Int); }',
			'package world.mods.a;
				class User { static var k:Kind; public static function answer():Dynamic { k = Kind.Two(4); return Std.string(k) + (switch (k) { case Two(n): n; case One: 0; }); } }'
		], 'Two(4)4');
		world('same package class left interpreted, static call', [
			'package world;
				class Lib { public static function two():Int return 2; }',
			'package world;
				class User { public static function answer():Dynamic return Lib.two(); }'
		], '2');
		world('same package class left interpreted, new and a method', [
			'package world;
				class Lib { public var n:Int = 3; public function new() {} public function get():Int return n; }',
			'package world;
				class User { public static function answer():Dynamic { var l = new Lib(); l.n = 4; return l.get() + l.n; } }'
		], '8');
		world('same package class left interpreted, static field', [
			'package world;
				class Lib { public static var n:Int = 3; }',
			'package world;
				class User { public static function answer():Dynamic { Lib.n += 4; return Lib.n; } }'
		], '7');
		world('same package class left interpreted, as a type only', [
			'package world;
				class Lib { public var n:Int = 3; public function new() {} public static function make():Dynamic return new Lib(); }',
			'package world;
				class Maker { public static function make():Dynamic return new Lib(); }',
			'package world;
				class User { static function read(l:Lib):Int return l.n; public static function answer():Dynamic { var l:Lib = null; return l == null; } }'
		], 'true');
		world('same package class left interpreted, is and cast', [
			'package world;
				class Lib { public var n:Int = 3; public function new() {} }',
			'package world;
				class User { public static function answer():Dynamic { var d:Dynamic = new Lib(); return (d is Lib) + ":" + (cast d : Lib).n; } }'
		], 'true:3');
		world('same package superclass left interpreted', [
			'package world;
				class Lib { public var n:Int = 3; public function new() {} public function get():Int return n; }',
			'package world;
				class User extends Lib { public function new() { super(); n = 6; } public static function answer():Dynamic return new User().get(); }'
		], '6');
		world('same package enum left interpreted', [
			'package world;
				enum Kind { One; Two(n:Int); }',
			'package world;
				class User { public static function answer():Dynamic { var k = Kind.Two(4); return switch (k) { case Two(n): n; case One: 0; }; } }'
		], '4');
		world('parent package class left interpreted', [
			'package world.own;
				class Tool { public static function name():String return "tool"; }',
			'package world.own.deep;
				class User { public static function answer():Dynamic return Tool.name(); }'
		], 'tool');
		world('root package class left interpreted', [
			'class World_Rooted { public static function name():String return "rooted"; }',
			'package world.own;
				class User { public static function answer():Dynamic return World_Rooted.name(); }'
		], 'rooted');
		world('imported class left interpreted', [
			'package world.q;
				class Lib { public static function two():Int return 2; }',
			'package world.p;
				import world.q.Lib;
				class User { public static function answer():Dynamic return Lib.two(); }'
		], '2');
		world('own package class left interpreted, one of its name compiled elsewhere', [
			'package world.p;
				class Lib { public static function who():String return "p"; }',
			'package world.q;
				class Lib { public static function who():String return "q"; }',
			'package world.p;
				class User { public static function answer():Dynamic return Lib.who(); }'
		], 'p');
		world('own package Map left interpreted', [
			'package world;
				class Map { var keys:Array<String> = []; public function new() {} public function add(k:String):Void keys.push(k); public function size():Int return keys.length; }',
			'package world;
				class User { public static function answer():Dynamic { var m = new Map(); m.add("a"); m.add("b"); return m.size(); } }'
		], '2');
		world('import over an interpreted class of the package', [
			'package world.p;
				class Lib { public static function who():String return "p"; }',
			'package world.q;
				class Lib { public static function who():String return "q"; }',
			'package world.p;
				import world.q.Lib;
				class User { public static function answer():Dynamic return Lib.who(); }'
		], 'q');
		world('member named as an interpreted class of the package', [
			'//! world.lib
				package world;
				class Lib { public static function who():String return "class"; }',
			'package world;
				class User { static var Lib:Dynamic = {who: function() return "member"}; public static function answer():Dynamic return Lib.who(); }'
		], 'member');
		world('local named as an interpreted class of the package', [
			'package world;
				class Lib { public static function who():String return "class"; }',
			'package world;
				class User { public static function answer():Dynamic { var Lib = {who: function() return "local"}; return Lib.who(); } }'
		], 'local');
		world('two users, one leaning on an interpreted class', [
			'package world;
				class Lib { public static function two():Int return 2; }',
			'package world;
				class Fine { public static function one():Int return 1; }',
			'package world;
				class User { public static function answer():Dynamic return Lib.two() + Fine.one(); }'
		], '3');
		world('interpreted user of a compiled class of its package', [
			'package world;
				class Lib { public static var n:Int = 1; public static function two():Int return ++n; }',
			'package world;
				class User { public static function answer():Dynamic return Lib.two() + Lib.n; }'
		], '4');
		world('dotted extends in three packages', [
			'package world.a;
				class A { public function new() {} public function step():String return "a"; }',
			'package world.b;
				class B extends world.a.A { public function new() { super(); } override public function step():String return super.step() + "b"; }',
			'package world.c;
				class C extends world.b.B { public function new() { super(); } override public function step():String return super.step() + "c"; public static function answer():Dynamic return new C().step(); }'
		], 'abc');
		world('imported extends in three packages', [
			'package world.a;
				class A { public function new() {} public function step():String return "a"; }',
			'package world.b;
				import world.a.A;
				class B extends A { public function new() { super(); } override public function step():String return super.step() + "b"; }',
			'package world.c;
				import world.b.B;
				class C extends B { public function new() { super(); } override public function step():String return super.step() + "c"; public static function answer():Dynamic return new C().step(); }'
		], 'abc');
		world('dotted, other package names', [
			'package world.one;
				class Base { public function new() {} public function step():String return "a"; }',
			'package world.two;
				class Mid extends world.one.Base { public function new() { super(); } override public function step():String return super.step() + "b"; }',
			'package world.three;
				class Leaf extends world.two.Mid { public function new() { super(); } override public function step():String return super.step() + "c"; public static function answer():Dynamic return new Leaf().step(); }'
		], 'abc');
		world('dotted, child first in the world', [
			'package world.three;
				class Leaf extends world.two.Mid { public function new() { super(); } override public function step():String return super.step() + "c"; public static function answer():Dynamic return new Leaf().step(); }',
			'package world.two;
				class Mid extends world.one.Base { public function new() { super(); } override public function step():String return super.step() + "b"; }',
			'package world.one;
				class Base { public function new() {} public function step():String return "a"; }'
		], 'abc');
		world('same package', [
			'package world;
				class A { public function new() {} public function step():String return "a"; }',
			'package world;
				class B extends A { public function new() { super(); } override public function step():String return super.step() + "b"; }',
			'package world;
				class C extends B { public function new() { super(); } override public function step():String return super.step() + "c"; public static function answer():Dynamic return new C().step(); }'
		], 'abc');
		world('plain class, imported static of a script class', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T { public static function answer():Dynamic return count; }'
		], '77');
		world('plain class with a constructor, imported static of a script class', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T { public function new() {} public static function answer():Dynamic return count; }'
		], '77');
		world('extends host, no constructor', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T extends HostActor { public static function answer():Dynamic return count; }'
		], '77');
		world('extends host, imports the class too', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib;
				import world.q.Lib.count;
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return count; }'
		], '77');
		world('extends host, static of another name', [
			'package world.q;
				class Lib { public static var other:Int = 77; }',
			'package world.p;
				import world.q.Lib.other;
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return other; }'
		], '77');
		world('extends script class, imported static of a script class', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				class B { public var count:Int = 1; public function new() {} }',
			'package world.p;
				import world.q.Lib.count;
				class T extends B { public function new() { super(); } public static function answer():Dynamic return count; }'
		], '77');
		world('extends host, imported static of a host class', [
			'package world;
				import HostAccessors.plain;
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return plain; }'
		], '5');
		world('extends host, no import', [
			'package world;
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return 5; }'
		], '5');
		world('the importing module is only present', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T { public static function answer():Dynamic return count; }',
			'package world.r;
				class Start { public static function answer():Dynamic return "alive"; }'
		], 'alive');
		world('the importing module is called from another', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T { public static function answer():Dynamic return count; }',
			'package world.r;
				import world.p.T;
				class Start { public static function answer():Dynamic return try Std.string(T.answer()) catch (e:Dynamic) "threw " + e; }'
		], '77');
		world('the class is imported first by another module', [
			'package world.a;
				import world.q.Lib;
				class First { public static function answer():Dynamic return Lib.count; }',
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T { public static function answer():Dynamic return count; }'
		], '77');
		world('host class with inline constants, unused', [
			'package world;
				import HostConstants.*;
				class T { public static function answer():Dynamic return 1; }'
		], '1');
		world('host class with inline constants, plain static', [
			'package world;
				import HostConstants.*;
				class T { public static function answer():Dynamic return plain; }'
		], '7');
		world('host class with inline constants, module in the root package', [
			'import HostConstants.*;
				class World_T { public static function answer():Dynamic return plain; }'
		], '7');
		world('host class with properties', [
			'package world;
				import HostAccessors.*;
				class T { public static function answer():Dynamic return plain; }'
		], '5');
		world('host class with methods only', [
			'package world;
				import hostnames.Util.*;
				class T { public static function answer():Dynamic return 1; }'
		], '1');
		world('Math', [
			'package world;
				import Math.*;
				class T { public static function answer():Dynamic return floor(2.5); }'
		], '2');
		world('StringTools', [
			'package world;
				import StringTools.*;
				class T { public static function answer():Dynamic return trim(" a "); }'
		], 'a');
		world('package', [
			'package world;
				import hostnames.*;
				class T { public static function answer():Dynamic return Util != null; }'
		], 'true');
		world('one constant by name', [
			'package world;
				import HostConstants.U;
				class T { public static function answer():Dynamic return U; }'
		], '85');
		world('typedef of a host class, plain static', [
			'//! world.T
				package world;
				typedef Keys = HostConstants;
				class T { public static function answer():Dynamic return Keys.plain; }'
		], '7');
		world('typedef of a host class, static method', [
			'//! world.T
				package world;
				typedef Tools = StringTools;
				class T { public static function answer():Dynamic return Tools.trim(" a "); }'
		], 'a');
		world('typedef of a host class in another module', [
			'package world;
				typedef Keys = HostConstants;',
			'package world;
				class T { public static function answer():Dynamic return Keys.plain; }'
		], '7');
		world('own type called like one of the root package', [
			'package world;
				class Lambda { public static function count():Int return 7; }',
			'package world;
				class T { public static function answer():Dynamic return Lambda.count(); }'
		], '7');
		world('type of a package around it called like one of the root package', [
			'package world;
				class List { public var length:Int = 100; public function new() {} }',
			'package world.deep;
				class T { public static function answer():Dynamic return new List().length; }'
		], '100');
		world('variables of an imported module are written and read by their name', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { var out = [count]; count = 3; out.push(count); count += 4; out.push(count); count++; out.push(count); out.push(next()); Store.reset(); out.push(count); tag = "b"; return out.join(",") + tag; } }'
		], '1,3,7,8,9,1b');
		world('variables of an imported module that comes later', [
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { count = 3; count += 4; tag += "c"; return count + tag; } }',
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;'
		], '7ac');
		world('properties of an imported module', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { var out = [twice, level]; level = 107; out.push(count); out.push(twice); level += 1; out.push(count); return out.join(","); } }'
		], '2,101,7,14,8');
		world('one variable of a module by its name', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store.count;
				import world.store.Store.level;
				class User { public static function answer():Dynamic { count = 5; count += 1; level = level + 1; return count + "," + world.store.Store.count; } }'
		], '7,7');
		world('one variable of a module under another name', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store.count as held;
				class User { public static function answer():Dynamic { held = 5; held += 1; return held + "," + world.store.Store.count; } }'
		], '6,6');
		world('an own static wins over a variable of an imported module', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { static var count = 40; public static function answer():Dynamic { count = 45; count += 1; return count + "," + world.store.Store.count + tag; } }'
		], '46,1a');
		world('an own variable of the module wins over one of an imported module', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { count = 55; count += 1; return count + "," + world.store.Store.count + tag; } }
				var count = 50;'
		], '56,1a');
		world('a field wins over a variable of an imported module', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { var count = 60; function new() {} function run():Int { count = 65; count++; return count; } public static function answer():Dynamic { return new User().run() + "," + world.store.Store.count; } }'
		], '66,1');
		world('a local wins over a variable of an imported module', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { var count = 70; count += 1; return count + "," + world.store.Store.count + next(); } }'
		], '71,12');
		world('a variable of a module behind its full path', [
			'package world.store;
				class Store { public static function reset():Void { count = 1; } }
				var count = 1;
				var tag:String = "a";
				var twice(get, never):Int;
				var level(get, set):Int;
				function get_twice():Int return count * 2;
				function get_level():Int return count + 100;
				function set_level(v:Int):Int return count = v - 100;
				function next():Int return ++count;',
			'package world;
				import world.store.Store;
				class User { public static function answer():Dynamic { world.store.Store.count = 5; world.store.Store.count += 2; world.store.Store.level++; return count + "," + world.store.Store.twice + "," + world.store.Store.next(); } }'
		], '8,16,9');
		world('import beside an own type of that name', [
			'package world;
				class List { public var length:Int = 100; public function new() {} }',
			'package world;
				import haxe.ds.List;
				class T { public static function answer():Dynamic return new List().length; }'
		], '0');
	}
}
