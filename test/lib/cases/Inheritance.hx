package cases;

import Conformance.World;

/** Script classes whose base is a script class of another module. */
class Inheritance {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('base method keeps its module\'s import', [
			'package world.lib;
				class Hub { public static function name():String return "world.lib.Hub"; }',
			'package world.other;
				class Hub { public static function name():String return "world.other.Hub"; }',
			'package world.base;
				import world.lib.Hub;
				class Base { public function new() {} public function hub():String return Hub.name(); }',
			'package world.game;
				import world.other.Hub;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().hub(); }'
		], 'world.lib.Hub');
		world('base method uses a name only the subclass\'s module imports', [
			'package world.lib;
				class Hub { public static function name():String return "world.lib.Hub"; }',
			'package world.base;
				class Base { public function new() {} public function hub():String return Hub.name(); }',
			'package world.game;
				import world.lib.Hub;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().hub(); }'
		], 'world.lib.Hub');
		world('base method uses a host type only the subclass\'s module imports', [
			'package world.base;
				class Base { public function new() {} public function hub():String return Util.hi(); }',
			'package world.game;
				import hostnames.Util;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().hub(); }'
		], 'host-util');
		world('base method names a type of the subclass\'s package', [
			'package world.base;
				class Base { public function new() {} public function hub():String return Side.name(); }',
			'package world.game;
				class Side { public static function name():String return "world.game.Side"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().hub(); }'
		], 'world.game.Side');
		world('field initialiser reads a sibling field, base in another module', [
			'package world.base;
				class Base { public var a:Int = 5; public var b:Int = a + 1; public function new() {} public function sum():Int return a + b; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().sum(); }'
		], '11');
		world('field initialiser calls a method, base in another module', [
			'package world.base;
				class Base { public var b:Int = make(); public function new() {} function make():Int return 8; public function read():Int return b; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().read(); }'
		], '8');
		world('field initialiser reads an own static, base in another module', [
			'package world.base;
				class Base { static var DEF:Int = 12; public var b:Int = DEF; public function new() {} public function read():Int return b; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().read(); }'
		], '12');
		world('base static read and written from a base method', [
			'package world.base;
				class Base { static var made:Int = 0; public function new() { made++; } public function read():Int return made; public static function total():Int return made; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic { new Child(); var c = new Child(); return c.read() + "," + world.base.Base.total(); } }'
		], '2,2');
		world('base throws, subclass catches, parameter named as a field', [
			'package world.base;
				class Base {
	public var name:String = "field";
	public function new() {}
	public function setName(name:String):Void { if (name == "bad") throw "refused"; this.name = name; }
	public function getName():String return name;
}',
			'package world.game;
				class Child extends world.base.Base {
	public function new() super();
	public function tryBad():Void { try { setName("bad"); } catch (e:Dynamic) {} }
	public static function answer():Dynamic { var c = new Child(); c.setName("good"); c.tryBad(); return c.getName(); }
}'
		], 'good');
		world('base throws, subclass catches through super, parameter named as a field', [
			'package world.base;
				class Base {
	public var name:String = "field";
	public function new() {}
	public function setName(name:String):Void { if (name == "bad") throw "refused"; this.name = name; }
	public function getName():String return name;
}',
			'package world.game;
				class Child extends world.base.Base {
	public function new() super();
	override public function setName(name:String):Void { try { super.setName(name); } catch (e:Dynamic) {} }
	public static function answer():Dynamic { var c = new Child(); c.setName("good"); c.setName("bad"); return c.getName(); }
}'
		], 'good');
		world('base throws 300 times, subclass catches each', [
			'package world.base;
				class Base { public function new() {} public function fail(n:Int):Int { if (n >= 0) throw "no" + n; return n; } public function fine():String return "fine"; }',
			'package world.game;
				class Child extends world.base.Base {
	public function new() super();
	public function many():String { var last = ""; for (i in 0...300) { try { fail(i); } catch (e:Dynamic) { last = Std.string(e); } } return last + "," + fine(); }
	public static function answer():Dynamic return new Child().many();
}'
		], 'no299,fine');
		world('same three, base in the same module', [
			'//! world.Child
				package world;
				class Base {
	public var name:String = "field";
	public function new() {}
	public function setName(name:String):Void { if (name == "bad") throw "refused"; this.name = name; }
	public function getName():String return name;
}
				class Child extends Base {
	public function new() super();
	public function tryBad():Void { try { setName("bad"); } catch (e:Dynamic) {} }
	public static function answer():Dynamic { var c = new Child(); c.setName("good"); for (i in 0...300) c.tryBad(); return c.getName(); }
}'
		], 'good');
		world('another instance throws, caller catches, parameter named as a field', [
			'package world.base;
				class Thing {
	public var name:String = "field";
	public function new() {}
	public function setName(name:String):Void { if (name == "bad") throw "refused"; this.name = name; }
	public function getName():String return name;
}',
			'package world.game;
				class Main {
	public static function answer():Dynamic { var c = new world.base.Thing(); c.setName("good"); try { c.setName("bad"); } catch (e:Dynamic) {} return c.getName(); }
}'
		], 'good');
		world('another instance throws 300 times, caller catches each', [
			'package world.base;
				class Thing { public function new() {} public function fail(n:Int):Int { if (n >= 0) throw "no" + n; return n; } public function fine():String return "fine"; }',
			'package world.game;
				class Main {
	public static function answer():Dynamic { var c = new world.base.Thing(); var last = ""; for (i in 0...300) { try { c.fail(i); } catch (e:Dynamic) { last = Std.string(e); } } return last + "," + c.fine(); }
}'
		], 'no299,fine');
		world('variable set through interp in the base, read in the subclass', [
			'package world.base;
				class Base { public function new() { interp.variables.set("shared", 5); } }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function read():Dynamic return shared; public static function answer():Dynamic return new Child().read(); }'
		], '5');
		world('variable set through interp in the subclass, read in the base', [
			'package world.base;
				class Base { public function new() {} public function read():Dynamic return shared; }',
			'package world.game;
				class Child extends world.base.Base { public function new() { super(); interp.variables.set("shared", 6); } public static function answer():Dynamic return new Child().read(); }'
		], '6');
		world('a bound name written in the base, read in the subclass', [
			'package world.base;
				class Base { public function new() {} public function put():Void hostBound = "written"; public function get():String return hostBound; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function own():String return hostBound; public static function answer():Dynamic { var c = new Child(); c.put(); return c.own() + "," + c.get(); } }'
		], 'written,written');
		world('a bound name written in the subclass, read in the base', [
			'package world.base;
				class Base { public function new() {} public function get():String return hostBound; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function put():Void hostBound = "written"; public static function answer():Dynamic { var c = new Child(); c.put(); return c.get(); } }'
		], 'written');
		world('a bound name written in one module, read in another', [
			'package world.one;
				class Writer { public static var seen:String = hostBound; public static function put(v:String):Void hostBound = v; public static function get():String return hostBound; }',
			'package world.two;
				import world.one.Writer;
				class Reader { public function new() {} public function put(v:String):Void hostBound = v; public function get():String return hostBound; public static function answer():Dynamic { var a = new Reader(); var b = new Reader(); Writer.put("one"); var first = a.get() + Writer.get(); a.put("two"); return Writer.seen + ":" + first + ":" + b.get() + ":" + Writer.get(); } }'
		], 'bound:boundone:bound:one');
		world('rebinding a base method from the subclass', [
			'package world.base;
				class Base { public function new() {} public function hook():String return "base"; public function run():String return this.hook(); }',
			'package world.game;
				class Child extends world.base.Base { public function new() { super(); hook = function():String return "swapped"; } public static function answer():Dynamic return new Child().run(); }'
		], 'swapped');
		world('rebinding a base method, same module', [
			'//! world.Child
				package world;
				class Base { public function new() {} public function hook():String return "base"; public function run():String return this.hook(); }
				class Child extends Base { public function new() { super(); hook = function():String return "swapped"; } public static function answer():Dynamic return new Child().run(); }'
		], 'swapped');
		world('rebinding a dynamic base method from the subclass', [
			'package world.base;
				class Base { public function new() {} public dynamic function hook():String return "base"; public function run():String return hook() + this.hook(); }',
			'package world.game;
				class Child extends world.base.Base { public function new() { super(); hook = function():String return "swapped"; } public static function answer():Dynamic return new Child().run(); }'
		], 'swappedswapped');
		world('property with accessors declared in the base, used from the subclass', [
			'package world.base;
				class Base { public var hp(get, set):Int; var raw:Int = 1; public function new() {} function get_hp():Int return raw; function set_hp(v:Int):Int { raw = v * 2; return raw; } public function poke():Void hp = 4; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function own():Int { hp = 5; return hp; } public static function answer():Dynamic { var c = new Child(); var a = c.own(); c.poke(); return a + "," + c.hp; } }'
		], '10,8');
		world('property with a null setter declared in the base', [
			'package world.base;
				class Base { public var hp(default, null):Int = 3; public function new() {} public function poke():Void hp = 4; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function own():Int { hp = 5; return hp; } public static function answer():Dynamic { var c = new Child(); c.poke(); var a = c.hp; return a + "," + c.own(); } }'
		], '4,5');
		world('private member of the base reached from the subclass and back', [
			'package world.base;
				class Base { private var secret:Int = 3; public function new() {} private function hid():Int return secret; public function viaBase(o:Base):Int return o.secret + o.hid(); }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function mine():Int return secret + hid(); public static function answer():Dynamic { var c = new Child(); return c.mine() + "," + c.viaBase(new Child()); } }'
		], '6,6');
		world('super chain over three modules with fields', [
			'package world.a;
				class A { public var log:Array<String> = []; public function new() { log.push("A"); } public function step():String { log.push("a"); return "a"; } }',
			'package world.b;
				class B extends world.a.A { public function new() { super(); log.push("B"); } override public function step():String { log.push("b"); return super.step() + "b"; } }',
			'package world.c;
				class C extends world.b.B { public function new() { super(); log.push("C"); } override public function step():String { log.push("c"); return super.step() + "c"; } public static function answer():Dynamic { var c = new C(); return c.step() + ":" + c.log.join(""); } }'
		], 'abc:ABCcba');
		world('closure kept by the base, called after the subclass changed a field', [
			'package world.base;
				class Base { public var n:Int = 1; public var cb:Void->Int; public function new() { cb = function():Int return n; } }',
			'package world.game;
				class Child extends world.base.Base { public function new() { super(); n = 9; } public static function answer():Dynamic return new Child().cb(); }'
		], '9');
		world('trace position and stack of an error raised in a base method', [
			'package world.base;
				class Base { public function new() {}
	public function boom():Int {
		var x:Dynamic = null;
		return missingThing;
	}
}',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function call():Int return boom(); public static function answer():Dynamic return new Child().call(); }'
		], 'threw Unknown identifier: missingThing');
		world('return flag: base returns inside a loop called from a subclass loop', [
			'package world.base;
				class Base { public function new() {} public function first(a:Array<Int>):Int { for (x in a) if (x > 1) return x; return -1; } }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function all():String { var o = []; for (i in 0...3) { var r = first([0, i, 5]); if (r == 5 && i == 1) continue; o.push(r); } return o.join(","); } public static function answer():Dynamic return new Child().all(); }'
		], '5,2');
		world('module-level function and variable of the base\'s module', [
			'package world.base;
				var tally:Int = 40;
				function bump():Int return ++tally;
				class Base { public function new() {} public function hub():Int return bump() + tally; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public static function answer():Dynamic return new Child().hub(); }'
		], '82');
		world('module-level names, base used directly', [
			'package world.base;
				var tally:Int = 40;
				function bump():Int return ++tally;
				class Base { public function new() {} public function hub():Int return bump() + tally; }',
			'package world.game;
				class Main { public static function answer():Dynamic return new world.base.Base().hub(); }'
		], '82');
		world('bare call reaches the override (scripted base, other module)', [
			'package world.base;
				class Base { public function new() {} public function run():String return init(); public function init():String return "base"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function init():String return "child>" + super.init(); public static function answer():Dynamic return new Child().run(); }'
		], 'child>base');
		world('bare call from the base constructor', [
			'package world.base;
				class Base { public var got:String = "none"; public function new() { init(); } public function init():Void got = "base"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function init():Void got = "child"; public static function answer():Dynamic return new Child().got; }'
		], 'child');
		world('constructor calls an override that uses a field the subclass sets after super', [
			'package world.base;
				class Base { public var got:String = "none"; public function new() { init(); } public function init():Void got = "base"; }',
			'package world.game;
				class Child extends world.base.Base { var extra:Array<Int>; public function new() { super(); extra = [1]; } override public function init():Void got = "child" + (extra == null ? "-early" : "-late"); public static function answer():Dynamic return new Child().got; }'
		], 'child-early');
		world('same name without override in the subclass', [
			'package world.base;
				class Base { public function new() {} public function run():String return helper(); function helper():String return "base-helper"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); function helper():String return "child-helper"; public static function answer():Dynamic return new Child().run(); }'
		], 'child-helper', 'Field helper should be declared with \'override\' since it is inherited from superclass world.base.Base');
		world('private base helper, subclass helper with other arguments', [
			'package world.base;
				class Base { public function new() {} public function run():String return helper(1); private function helper(n:Int):String return "base-helper" + n; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); private function helper():String return "child-helper"; public static function answer():Dynamic return new Child().run() + "," + new Child().helper(); }'
		], 'child-helper,child-helper', 'Field helper should be declared with \'override\' since it is inherited from superclass world.base.Base');
		world('field redeclared in the subclass, read bare in the base', [
			'package world.base;
				class Base { public var speed:Int = 1; public function new() {} public function read():Int return speed; public function bump():Void speed = speed + 100; }',
			'package world.game;
				class Child extends world.base.Base { public var speed:Int = 7; public function new() super(); public static function answer():Dynamic { var c = new Child(); var a = c.read(); c.bump(); return a + "," + c.speed + "," + c.read(); } }'
		],
			'threw Redefinition of variable speed in subclass is not allowed. Previously declared at world.base.Base');
		world('base function shadowed by a subclass variable holding a function', [
			'package world.base;
				class Base { public function new() {} public function run():String return hook(); public function hook():String return "base"; }',
			'package world.game;
				class Child extends world.base.Base { public var hook:Void->String = function() return "var"; public function new() super(); public static function answer():Dynamic return new Child().run(); }'
		],
			'threw Redefinition of variable hook in subclass is not allowed. Previously declared at world.base.Base');
		world('base method recursion with an override', [
			'package world.base;
				class Base { public function new() {} public function count(n:Int):String return n <= 0 ? "." : "b" + count(n - 1); }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function count(n:Int):String return "c" + super.count(n); public static function answer():Dynamic return new Child().count(3); }'
		], 'cbcbcbc.');
		world('super call inside a closure', [
			'package world.base;
				class Base { public function new() {} public function name():String return "base"; public function run():String return name(); }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function name():String { var f = function():String return super.name(); return "c>" + f(); } public static function answer():Dynamic return new Child().run(); }'
		], 'c>base');
		world('base passes its method as a value', [
			'package world.base;
				class Base { public function new() {} public function name():String return "base"; public function run():String { var f = name; return f(); } }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function name():String return "child"; public static function answer():Dynamic return new Child().run(); }'
		], 'child');
		world('four levels, overrides at two of them, bare call and super', [
			'package world;
				class A { public function new() {} public function run():String return step() + this.step(); public function step():String return "a"; }',
			'package world;
				class B extends A { public function new() super(); override public function step():String return "b" + super.step(); }',
			'package world;
				class C extends B { public function new() super(); public function mid():String return step(); }',
			'package world;
				class D extends C { public function new() super(); override public function step():String return "d" + super.step(); public static function answer():Dynamic { var d = new D(); return d.run() + "," + d.mid() + "," + new C().run() + "," + new B().run(); } }'
		], 'dbadba,dba,baba,baba');
		world('two instances of different subclasses do not share', [
			'package world.base;
				class Base { public function new() {} public function run():String return name(); public function name():String return "base"; }',
			'package world.game;
				class One extends world.base.Base { public function new() super(); override public function name():String return "one"; }',
			'package world.game;
				class Two extends world.base.Base { public function new() super(); override public function name():String return "two"; public static function answer():Dynamic { var a = new One(); var b = new Two(); var c = new world.base.Base(); return a.run() + b.run() + c.run() + a.run(); } }'
		], 'onetwobaseone');
		world('bare call in the base with the base method taking optional arguments', [
			'package world.base;
				class Base { public function new() {} public function run():String return say() + say("x"); public function say(?w:String):String return "b" + w; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function say(?w:String):String return "c" + w; public static function answer():Dynamic return new Child().run(); }'
		], 'cnullcx');
		world('base static method with the name of a subclass method', [
			'package world.base;
				class Base { public function new() {} public function run():String return tool(); static function tool():String return "static-tool"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); public function tool():String return "child-tool"; public static function answer():Dynamic return new Child().run(); }'
		], 'static-tool');
		world('base left interpreted, child compiled', [
			'package world.base;
				class Base { public function new() {} public function run():String return init(); public function init():String return "base"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function init():String return "child"; public static function answer():Dynamic return new Child().run(); }'
		], 'child');
		world('base compiled, child left interpreted', [
			'package world.lib;
				class Hub { public static function name():String return "hub"; }',
			'package world.base;
				import world.lib.Hub;
				class Base { public function new() {} public function run():String return init() + Hub.name(); public function init():String return "base"; }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function init():String return "child>" + super.init(); public static function answer():Dynamic return new Child().run(); }'
		], 'child>basehub');
		world('base compiled, child left interpreted, field and super', [
			'package world.base;
				class Base { public var hp:Int = 5; public function new() { hp = 6; } public function hurt(n:Int):Int { hp -= n; onHurt(); return hp; } public function onHurt():Void {} }',
			'package world.game;
				class Child extends world.base.Base { public function new() super(); override public function onHurt():Void hp += 100; public static function answer():Dynamic { var c = new Child(); return c.hurt(2) + "," + c.hp; } }'
		], '104,104');
		world('property getter overridden, read bare and through this in the base', [
			'package world.base;
				class Base { public var size(get, never):Int; public function new() {} function get_size():Int return 1; public function read():String return size + ":" + this.size; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function get_size():Int return 2; public static function answer():Dynamic { var c = new Child(); return c.read() + ":" + c.size; } }'
		], '2:2:2');
		world('property setter overridden, written bare in the base', [
			'package world.base;
				class Base { public var size(default, set):Int = 0; public function new() {} function set_size(v:Int):Int { return size = v; } public function grow():Int { size = 5; return size; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function set_size(v:Int):Int { return super.set_size(v * 2); } public static function answer():Dynamic { var c = new Child(); return c.grow() + ":" + c.size; } }'
		], '10:10');
		world('dynamic function overridden, called bare in the base', [
			'package world.base;
				class Base { public function new() {} public dynamic function hook():String return "base"; public function run():String return hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public dynamic function hook():String return "child"; public static function answer():Dynamic { var c = new Child(); var a = c.run(); c.hook = function() return "set"; return a + ":" + c.run() + ":" + c.hook(); } }'
		], 'child:set:set');
		world('dynamic function assigned in the subclass constructor, called bare in the base', [
			'package world.base;
				class Base { public function new() {} public dynamic function hook():String return "base"; public function run():String return hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); hook = function():String return "assigned"; } public static function answer():Dynamic { var c = new Child(); return c.run() + ":" + c.hook(); } }'
		], 'assigned:assigned');
		world('toString overridden, asked bare and joined in the base', [
			'package world.base;
				class Base { public function new() {} public function toString():String return "B"; public function tell():String return toString() + ":" + this + ":" + Std.string(this); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function toString():String return "C"; public static function answer():Dynamic return new Child().tell(); }'
		], 'C:C:C');
		world('three modules each importing its own Hub', [
			'package world.lib1;
				class Hub { public static function who():String return "one"; }',
			'package world.lib2;
				class Hub { public static function who():String return "two"; }',
			'package world.lib3;
				class Hub { public static function who():String return "three"; }',
			'package world.a;
				import world.lib1.Hub;
				class A { public function new() {} public function step():String return Hub.who(); }',
			'package world.b;
				import world.lib2.Hub;
				import world.a.A;
				class B extends A { public function new() { super(); } override public function step():String return super.step() + "," + Hub.who(); }',
			'package world.c;
				import world.lib3.Hub;
				import world.b.B;
				class C extends B { public function new() { super(); } override public function step():String return super.step() + "," + Hub.who(); public static function answer():Dynamic return new C().step(); }'
		], 'one,two,three');
		world('static of the same name in base and subclass, called bare in the base', [
			'package world.base;
				class Base { public function new() {} static function tag():String return "base"; public function read():String return tag(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } static function tag():String return "child"; public function own():String return tag(); public static function answer():Dynamic { var c = new Child(); return c.read() + ":" + c.own(); } }'
		], 'base:child');
		world('static variable of the same name in base and subclass', [
			'package world.base;
				class Base { static var n:Int = 1; public function new() {} public function read():Int return n; public function bump():Void { n += 10; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { static var n:Int = 2; public function new() { super(); } public function own():Int return n; public static function answer():Dynamic { var c = new Child(); c.bump(); return c.read() + ":" + c.own(); } }'
		], '11:2');
		world('base static variable with the name of a subclass field', [
			'package world.base;
				class Base { static var label:String = "static"; public function new() {} public function read():String return label; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public var label:String = "field"; public function new() { super(); } public function own():String return label; public static function answer():Dynamic { var c = new Child(); return c.read() + ":" + c.own(); } }'
		], 'static:field');
		world('base static function with the name of a subclass method, same module', [
			'package world;
				class Child extends Base { public function new() { super(); } public function tool():String return "child"; public static function answer():Dynamic { var c = new Child(); return c.read() + ":" + c.tool(); } }
				class Base { public function new() {} static function tool():String return "static"; public function read():String return tool(); }'
		], 'static:child');
		world('base static function passed on, name reused by a subclass method', [
			'package world.base;
				class Base { public function new() {} static function pick(n:Int):Int return n + 1; public function all():String return [1, 2].map(pick).join(","); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public function pick(n:Int):Int return n * 100; public static function answer():Dynamic return new Child().all(); }'
		], '2,3');
		world('inherited static used bare in the subclass', [
			'package world.base;
				class Base { public static var DEF:Int = 12; public static function twice(n:Int):Int return n * 2; public function new() {} }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public function read():Int return twice(DEF); public static function answer():Dynamic return new Child().read(); }'
		], 'threw Unknown identifier: twice');
		world('module using in the base\'s module, used in a base method', [
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }',
			'package world.base;
				using world.ext.Shout;
				class Base { public function new() {} public function yell():String return "hey".shout(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().yell(); }'
		], 'HEY!');
		world('module using only in the subclass\'s module, used in a base method', [
			'package world.ext;
				class Shout { public static function shout(s:String):String return s.toUpperCase() + "!"; }',
			'package world.base;
				class Base { public function new() {} public function yell():String return "hey".shout(); }',
			'package world.game;
				import world.base.Base;
				using world.ext.Shout;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().yell(); }'
		], 'HEY!');
		world('enum constructors of the base\'s module used in a base method', [
			'//! world.base.Base
				package world.base;
				enum Mood { Calm; Loud(n:Int); }
				class Base { public var mood:Mood = Calm; public function new() {} public function wake():String { mood = Loud(3); return switch (mood) { case Calm: "calm"; case Loud(n): "loud" + n; }; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { var c = new Child(); return c.mood + ":" + c.wake(); } }'
		], 'Calm:loud3');
		world('types of this inside a base method', [
			'package world.base;
				class Base { public function new() {} public function kind():String return Std.isOfType(this, Base) + ":" + Type.getClassName(Type.getClass(this)); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().kind(); }'
		], 'true:world.game.Child');
		world('base catches what the subclass\'s override throws, parameter named as a field', [
			'package world.base;
				class Base { public var name:String = "good"; public function new() {} public function hook(name:String):Void {} public function run():String { try { this.hook("bad"); } catch (e:Dynamic) { return name + ":" + e; } return "none"; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function hook(name:String):Void { throw "x" + name; } public static function answer():Dynamic { var c = new Child(); var r = ""; for (i in 0...300) r = c.run(); return r + ":" + c.name; } }'
		], 'good:xbad:good');
		world('base throws out of a nested call, the subclass catches and goes on', [
			'package world.base;
				class Base { public var n:Int = 1; public function new() {} function deep(n:Int):Int { if (n > 3) throw "deep"; return deep(n + 1); } public function run():Int return deep(0); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public function safe():String { var out = ""; for (i in 0...3) { try { run(); } catch (e:Dynamic) { out += e + n; } } return out + n; } public static function answer():Dynamic return new Child().safe(); }'
		], 'deep1deep1deep11');
		world('constructor of the base throws, the caller catches', [
			'package world.base;
				class Base { public function new(ok:Bool) { if (!ok) throw "no"; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new(ok:Bool) { super(ok); } public static function answer():Dynamic { var out = ""; for (i in 0...200) { try { new Child(i % 2 == 0); out = "y"; } catch (e:Dynamic) { out = "" + e; } } return out; } }'
		], 'no');
		world('safe class: base method throws, called by the host', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public var name:String = "good"; public function new() { super(); } override public function update(elapsed:Float):Void { boom("bad"); } public function boom(name:String):Void { throw name; } }',
			'package world.game;
				import world.base.Mid;
				@:safe class Leaf extends Mid { public function new() { super(); } public static function answer():Dynamic { var l = new Leaf(); try { l.tick(); } catch (e:Dynamic) {} return l.name; } }'
		], 'good', 'Leaf.update: bad');
		world('default argument naming a constant of the base\'s module', [
			'package world.lib;
				class Hub { public static var K:Int = 7; }',
			'package world.base;
				import world.lib.Hub;
				class Base { static var DEF:Int = 3; public function new() {} public function add(a:Int, ?b:Int):Int { if (b == null) b = Hub.K + DEF; return a + b; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().add(1); }'
		], '11');
		world('iterating this from the base', [
			'package world.base;
				class Base { public var items:Array<Int> = [1, 2, 3]; public function new() {} public function iterator():Iterator<Int> return items.iterator(); public function sum():Int { var t = 0; for (x in this) t += x; return t; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().sum(); }'
		], '6');
		world('deep recursion through base and subclass', [
			'package world.base;
				class Base { public function new() {} public function down(n:Int):Int return n <= 0 ? 0 : 1 + this.down(n - 1); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function down(n:Int):Int return super.down(n); public static function answer():Dynamic return new Child().down(60); }'
		], '60');
		world('local function and closure inside a base method, kept and called later', [
			'package world.lib;
				class Hub { public static function who():String return "hub"; }',
			'package world.base;
				import world.lib.Hub;
				class Base { public var later:Void->String; public var n:Int = 0; public function new() { function inner(k:Int):String return k <= 0 ? Hub.who() + n : inner(k - 1); later = function():String return inner(3); } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); n = 4; } public static function answer():Dynamic return new Child().later(); }'
		], 'hub4');
		world('variable declared by the host read and written in a base method only', [
			'package world.base;
				class Base { public function new() {} public function swap():String { var before = hostBound; hostBound = "again"; return before + ":" + hostBound; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { var c = new Child(); return c.swap() + ":" + c.swap() + ":" + new Child().swap(); } }'
		], 'bound:again:again:again:bound:again');
		world('field initialiser naming an import of the base\'s module', [
			'package world.lib;
				class Hub { public static function who():String return "hub"; }',
			'package world.base;
				import world.lib.Hub;
				class Base { public var w:String = Hub.who(); public var list:Array<String> = [Hub.who()]; public function new() {} }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { var c = new Child(); return c.w + c.list.length; } }'
		], 'hub1');
		world('base imported class used only as a type, a cast and a catch', [
			'package world.lib;
				class Item { public var n:Int; public function new(n:Int) { this.n = n; } }',
			'package world.base;
				import world.lib.Item;
				class Base { public var held:Item; public function new() { held = new Item(3); } public function get():Item return held; public function test(d:Dynamic):String { var i:Item = cast(d, Item); return i.n + ":" + Std.isOfType(d, Item); } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { var c = new Child(); return c.get().n + ":" + c.test(c.held); } }'
		], '3:3:true');
		world('instance fields read back by reflection', [
			'package world.base;
				class Base { public var a:Int = 1; public function new() {} public function f():Int return a; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public var b:Int = 2; public function new() { super(); } public static function answer():Dynamic { var c = new Child(); var n = Type.getInstanceFields(Child); n.sort(function(x, y) return x < y ? -1 : 1); Reflect.setField(c, "a", 5); return n.join(",") + ":" + Reflect.field(c, "a") + c.f() + Reflect.callMethod(c, Reflect.field(c, "f"), []); } }'
		], 'a,b,f:555');
		world('a base method kept as a value by the subclass keeps calling the override', [
			'package world.base;
				class Base { public function new() {} public function hook():String return "base"; public function run():String return hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { var kept:Void->String; public function new() { super(); kept = run; } override public function hook():String return "child"; public static function answer():Dynamic return new Child().kept(); }'
		], 'child');
		world('super of a method the parent inherits', [
			'package world.base;
				class Base { public function new() {} public function hook():String return "base"; }',
			'package world.base;
				class Mid extends Base { public function new() { super(); } public function run():String return hook(); }',
			'package world.game;
				import world.base.Mid;
				class Child extends Mid { public function new() { super(); } override public function hook():String return "child>" + super.hook(); public static function answer():Dynamic return new Child().run(); }'
		], 'child>base');
		world('super call from another method than the overridden one', [
			'package world.base;
				class Base { public function new() {} public function hook():String return "base"; public function run():String return hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function hook():String return "child"; public function old():String return super.hook() + ":" + super.run(); public static function answer():Dynamic return new Child().old(); }'
		], 'base:child');
		world('mutual recursion between a base method and an override through super', [
			'package world.base;
				class Base { public function new() {} public function f(n:Int):String return n <= 0 ? "." : "f" + g(n - 1); public function g(n:Int):String return n <= 0 ? "." : "g" + f(n - 1); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function f(n:Int):String return "F" + super.f(n); public static function answer():Dynamic return new Child().g(5); }'
		], 'gFfgFfgF.');
		world('abstract like base: hook throws unless overridden', [
			'package world.base;
				class Base { public function new() {} public function make():String { throw "abstract"; } public function build():String return "<" + make() + ">"; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function make():String return "made"; public static function answer():Dynamic return new Child().build(); }'
		], '<made>');
		world('override declared in the middle of three, called bare by the first', [
			'package world;
				class A { public function new() {} public function hook():String return "a"; public function run():String return hook(); }',
			'package world;
				class B extends A { public function new() { super(); } override public function hook():String return "b" + super.hook(); }',
			'package world;
				class C extends B { public function new() { super(); } public static function answer():Dynamic { var c = new C(); var b = new B(); var a = new A(); return c.run() + b.run() + a.run(); } }'
		], 'babaa');
		world('overload by optional argument in the override', [
			'package world.base;
				class Base { public function new() {} public function hit(n:Int):String return "b" + n; public function run():String return hit(4); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override public function hit(n:Int, ?hard:Bool):String return "c" + n + (hard == null); public static function answer():Dynamic return new Child().run(); }'
		], 'c4true');
		world('private override called through this in the base', [
			'package world.base;
				class Base { public function new() {} function hook():String return "base"; public function run():String return this.hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function hook():String return "child"; public static function answer():Dynamic return new Child().run(); }'
		], 'child');
		world('private override called bare in the base', [
			'package world.base;
				class Base { public function new() {} function hook():String return "base"; public function run():String return hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function hook():String return "child"; public static function answer():Dynamic return new Child().run(); }'
		], 'child');
		world('private override called on another instance in the base', [
			'package world.base;
				class Base { public function new() {} function hook():String return "base"; public function ask(o:Base):String return o.hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function hook():String return "child"; public static function answer():Dynamic return new Child().ask(new Child()); }'
		], 'child');
		world('private override called on an instance the base class itself makes', [
			'package world.base;
				class Base { public function new() {} function hook():String return "base"; public function ask(o:Base):String return o.hook(); }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function hook():String return "child"; public static function answer():Dynamic return new Base().ask(new Child()); }'
		], 'child');
		world('private member of the subclass reached through a Dynamic in the base', [
			'package world.base;
				class Base { public function new() {} public function peek():Int { var me:Dynamic = this; return me.secret; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { var secret:Int = 4; public function new() { super(); } public static function answer():Dynamic return new Child().peek(); }'
		], '4');
		world('private member of the subclass reached through a Dynamic in the base, base used directly', [
			'package world.base;
				class Base { public function new() {} public function peek(me:Dynamic):Int { return me.secret; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { var secret:Int = 4; public function new() { super(); } public static function answer():Dynamic return new Base().peek(new Child()); }'
		], '4');
		world('private accessor overridden, property read through this in the base', [
			'package world.base;
				class Base { public var size(get, never):Int; public function new() {} function get_size():Int return 1; public function read():Int return this.size; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } override function get_size():Int return 2; public static function answer():Dynamic return new Child().read(); }'
		], '2');
		world('private member of a sibling subclass reached from the base', [
			'package world.base;
				class Base { public var others:Array<Base> = []; public function new() {} function hook():String return "base"; public function all():String return [for (o in others) o.hook()].join(","); }',
			'package world.game;
				import world.base.Base;
				class One extends Base { public function new() { super(); } override function hook():String return "one"; }',
			'package world.game;
				import world.base.Base;
				class Two extends Base { public function new() { super(); } override function hook():String return "two"; public static function answer():Dynamic { var t = new Two(); t.others.push(new One()); t.others.push(t); return t.all(); } }'
		], 'one,two');
		world('private member of a class the subclass is allowed into, used in the base', [
			'package world.lib;
				class Safe { @:allow(world.game.Child) var code:Int = 7; public function new() {} }',
			'package world.base;
				class Base { public function new() {} public function open(s:Dynamic):Int return s.code; }',
			'package world.game;
				import world.base.Base;
				import world.lib.Safe;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic return new Child().open(new Safe()); }'
		], '7');
		world('static private of the base\'s module used in the base', [
			'package world.base;
				class Base { static var made:Int = 0; public function new() { Base.made++; made++; } public function total():Int return Base.made; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { new Child(); return new Child().total(); } }'
		], '4');
		world('private static of the subclass read by the base through its name', [
			'package world.base;
				class Base { public function new() {} public function look():Int return world.game.Child.n; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { static var n:Int = 6; public function new() { super(); } public static function answer():Dynamic return new Child().look(); }'
		], '6');
		world('null setter property of the base written in the base for a subclass instance', [
			'package world.base;
				class Base { public var hp(default, null):Int = 3; public function new() {} public function hurt():Int { hp--; this.hp = this.hp - 1; return hp; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public function more():Int { hp += 10; this.hp += 5; return hp; } public static function answer():Dynamic { var c = new Child(); return c.hurt() + ":" + c.more() + ":" + c.hurt(); } }'
		], '1:16:14');
		world('null getter property of the base read in the base for a subclass instance', [
			'package world.base;
				class Base { public var hp(null, default):Int = 3; public function new() {} public function read():Int { return hp + this.hp; } }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public function own():Int { return hp + this.hp; } public static function answer():Dynamic { var c = new Child(); return c.read() + ":" + c.own(); } }'
		], '6:6');
		world('interp named in a base method', [
			'package world.base;
				class Base { public var n:Int = 1; public function new() {} public function put():Void { interp.variables.set("extra", 3); } public function take():Int return extra; }',
			'package world.game;
				import world.base.Base;
				class Child extends Base { public function new() { super(); } public static function answer():Dynamic { var c = new Child(); c.put(); return c.take(); } }'
		], '3');
	}
}
