package cases;

import Conformance.World;

/** Statics of script classes: variables holding functions, setters, and classes reached by name. */
class Statics {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('static written through Type.resolveClass, both compiled', [
			'package world.a;
				class Holder { public static var hidden:Bool = false; public static function read():Bool return hidden; }',
			'package world.b;
				class Setter { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); Reflect.setField(c, "hidden", true); return "" + world.a.Holder.read() + Reflect.field(c, "hidden"); } }'
		], 'truetrue');
		world('static written through Type.resolveClass, owner interpreted', [
			'package world.a;
				class Holder { public static var hidden:Bool = false; public static function read():Bool return hidden; }',
			'package world.b;
				class Setter { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); Reflect.setField(c, "hidden", true); return "" + Reflect.callMethod(c, Reflect.field(c, "read"), []) + Reflect.field(c, "hidden"); } }'
		], 'truetrue');
		world('getClassName of a resolved class', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic return Type.getClassName(Type.resolveClass("world.a.Holder")); }'
		], 'world.a.Holder');
		world('createInstance of a resolved class', [
			'package world.a;
				class Holder { public var n:Int; public function new(n:Int, ?m:Int) { this.n = n + (m == null ? 0 : m); } public function twice():Int return n * 2; }',
			'package world.b;
				class User { public static function answer():Dynamic { var o:Dynamic = Type.createInstance(Type.resolveClass("world.a.Holder"), [4]); var p:Dynamic = Type.createInstance(Type.resolveClass("world.a.Holder"), [4, 5]); return "" + o.twice() + "," + p.n; } }'
		], '8,9');
		world('createInstance with too few arguments', [
			'package world.a;
				class Holder { public var n:Int; public var s:String; public function new(n:Int, ?s:String = "dflt") { this.n = n; this.s = s; } }',
			'package world.b;
				class User { public static function answer():Dynamic { var o:Dynamic = Type.createInstance(Type.resolveClass("world.a.Holder"), [4]); return o.n + o.s; } }'
		], '4dflt');
		world('createEmptyInstance of a resolved class', [
			'package world.a;
				class Holder { public var n:Int = 3; public function new() { n = 9; } public function read():Int return n; }',
			'package world.b;
				class User { public static function answer():Dynamic { var o:Dynamic = Type.createEmptyInstance(Type.resolveClass("world.a.Holder")); return "" + o.read(); } }'
		], '0');
		world('getSuperClass of a resolved class', [
			'package world.a;
				class Base { public function new() {} }',
			'package world.a;
				class Holder extends Base { public function new() super(); }',
			'package world.b;
				class User { public static function answer():Dynamic { var s:Dynamic = Type.getSuperClass(Type.resolveClass("world.a.Holder")); return s == null ? "null" : Type.getClassName(s) + "," + (Type.getSuperClass(s) == null); } }'
		], 'world.a.Base,true');
		world('getSuperClass of a resolved class with a host base', [
			'package world.a;
				class Holder extends HostActor { public function new() super(); }',
			'package world.b;
				class User { public static function answer():Dynamic { var s:Dynamic = Type.getSuperClass(Type.resolveClass("world.a.Holder")); return s == null ? "null" : Type.getClassName(s); } }'
		], 'HostActor');
		world('getClassFields of a resolved class', [
			'package world.a;
				class Holder { public static var one:Int = 1; public static var two:String = "2"; public static function three():Int return 3; public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var f:Array<String> = Type.getClassFields(Type.resolveClass("world.a.Holder")); f.sort(Reflect.compare); return f.join(","); } }'
		], 'one,three,two');
		world('getInstanceFields of a resolved class', [
			'package world.a;
				class Holder { public var one:Int = 1; public function two():Int return 2; public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var f:Array<String> = Type.getInstanceFields(Type.resolveClass("world.a.Holder")); f.sort(Reflect.compare); return f.join(","); } }'
		], 'one,two');
		world('getInstanceFields of a resolved class with an inherited member', [
			'package world.a;
				class Base { public var zero:Int = 0; public function new() {} }',
			'package world.a;
				class Holder extends Base { public var one:Int = 1; public function two():Int return 2; public function new() super(); }',
			'package world.b;
				class User { public static function answer():Dynamic { var f:Array<String> = Type.getInstanceFields(Type.resolveClass("world.a.Holder")); f.sort(Reflect.compare); return f.join(","); } }'
		], 'one,two,zero');
		world('hasField and field on a resolved class', [
			'package world.a;
				class Holder { public static var one:Int = 1; public static function three():Int return 3; public function new() {} public function inst():Int return 4; }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); return "" + Reflect.hasField(c, "one") + Reflect.hasField(c, "three") + Reflect.hasField(c, "nope") + Reflect.field(c, "one") + Reflect.callMethod(c, Reflect.field(c, "three"), []) + (Reflect.field(c, "nope") == null); } }'
		], 'truetruefalse13true');
		world('static method called straight on the resolved class', [
			'package world.a;
				class Holder { public static var one:Int = 1; public static function add(n:Int):Int { one += n; return one; } }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); c.one = 10; return "" + c.add(5) + "," + c.one + "," + world.a.Holder.one; } }'
		], '15,15,15');
		world('is and isOfType against a resolved class', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); var o = new world.a.Holder(); return "" + Std.isOfType(o, c) + Std.isOfType("x", c) + (Type.getClass(o) == c) + (c == world.a.Holder); } }'
		], 'truefalsetruetrue');
		world('resolved class by its name and in a text', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); return Type.getClassName(c) + "|" + (("" + c).indexOf("Holder") >= 0); } }'
		], 'world.a.Holder|true');
		world('meta of a resolved class', [
			'package world.a;
				@tag("x") @num(3) class Holder { public function new() {} @fld public var a:Int = 1; }',
			'package world.b;
				class User { public static function answer():Dynamic { var m:Dynamic = haxe.rtti.Meta.getType(Type.resolveClass("world.a.Holder")); return Std.string(m == null ? null : m.tag) + Std.string(m == null ? null : m.num); } }'
		], '[x][3]');
		world('bool static read through a resolved class', [
			'package world.a;
				class Holder { public static var on:Bool = true; public static function isOn():Bool return on; }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); return "" + Reflect.field(c, "on") + (Reflect.field(c, "on") == true) + Reflect.callMethod(c, Reflect.field(c, "isOn"), []) + c.on + c.isOn(); } }'
		], 'truetruetruetruetrue');
		world('static property with accessors through a resolved class', [
			'package world.a;
				class Holder { public static var hp(get, set):Int; static var raw:Int = 1; static function get_hp():Int return raw; static function set_hp(v:Int):Int { raw = v * 2; return raw; } }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); Reflect.setProperty(c, "hp", 4); return "" + Reflect.getProperty(c, "hp") + "," + world.a.Holder.hp; } }'
		], '8,8');
		world('static of a class whose module threw at start is still found', [
			'package world.a;
				class Holder { public static var bad:Int = throwing(); static function throwing():Int { throw "world.a.Holder"; return 1; } public static function ok():String return "ok"; }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); return "" + Reflect.callMethod(c, Reflect.field(c, "ok"), []); } }'
		], 'ok', 'Holder.bad: world.a.Holder');
		world('resolved scripted class extending a host class, created and used by the host', [
			'package world.a;
				class Holder extends HostActor { public function new() super(); override public function describe():String return "scripted:" + count; }',
			'package world.b;
				class User { public static function answer():Dynamic { var o:Dynamic = Type.createInstance(Type.resolveClass("world.a.Holder"), []); o.tick(); return o.describe() + ":" + Std.isOfType(o, HostActor); } }'
		], 'scripted:1:true');
		world('interface resolved by name', [
			'package world.a;
				interface Shape { public function area():Int; }',
			'package world.a;
				class Square implements Shape { public function new() {} public function area():Int return 4; }',
			'package world.b;
				class User { public static function answer():Dynamic { var i:Dynamic = Type.resolveClass("world.a.Shape"); var s = new world.a.Square(); return "" + (i != null) + Std.isOfType(s, i); } }'
		], 'truetrue');
		world('static function variable set twice, never called', [
			'package world;
				class Faults { public static var logger:String->Void; public static function answer():Dynamic { logger = function(m) {}; logger = function(m) {}; return "set twice"; } }'
		], 'set twice');
		world('static function variable cleared', [
			'package world;
				class Faults { public static var logger:String->Void; public static function answer():Dynamic { logger = function(m) {}; logger = null; return "cleared"; } }'
		], 'cleared');
		world('instance function variable set twice, bare and through this', [
			'package world;
				class Faults { public var cb:Void->String; public function new() {} public function run():String { cb = function() return "a"; cb = function() return "b"; var x = cb(); this.cb = function() return "c"; return x + cb(); } public static function answer():Dynamic return new Faults().run(); }'
		], 'bc');
		world('function variable set from outside', [
			'package world.f;
				class Faults { public static var logger:Void->String; }',
			'package world.g;
				class User { public static function answer():Dynamic { world.f.Faults.logger = function() return "1"; world.f.Faults.logger = function() return "2"; var r = world.f.Faults.logger(); world.f.Faults.logger = null; return r + (world.f.Faults.logger == null); } }'
		], '2true');
		world('static method rebound and called at once', [
			'package world;
				class Faults { public static function hook():String return "m"; public static function answer():Dynamic { hook = function() return "x"; return hook(); } }'
		], 'x');
		world('class values compared', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.a;
				class Other { public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); var o:Dynamic = new world.a.Holder(); return "" + (c == world.a.Holder) + (world.a.Holder == c) + (c != world.a.Holder) + (c == world.a.Other) + (world.a.Other != c) + (Type.getClass(o) == world.a.Holder) + (Type.getClass(o) == world.a.Other) + (world.a.Holder == world.a.Holder) + ((world.a.Holder : Dynamic) == world.a.Other) + (c == null) + (world.a.Holder == null) + (null == world.a.Holder); } }'
		], 'truetruefalsefalsetruetruefalsetruefalsefalsefalsefalse');
		world('class values switched on', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.a;
				class Other { public function new() {} }',
			'package world.b;
				class User { static function which(c:Dynamic):String { return switch (c) { case world.a.Holder: "holder"; case world.a.Other: "other"; default: "none"; } } public static function answer():Dynamic { return which(Type.resolveClass("world.a.Holder")) + which(world.a.Holder) + which(Type.resolveClass("world.a.Other")) + which(Type.getClass(new world.a.Holder())) + which(null) + which(String); } }'
		], 'holderholderotherholdernonenone');
		world('class value compared with the class of an object', [
			'package world.a;
				class Holder { public function new() {} }',
			'package world.b;
				class User { public static function answer():Dynamic { var c:Dynamic = Type.resolveClass("world.a.Holder"); var o:Dynamic = new world.a.Holder(); return "" + (c == world.a.Holder) + (world.a.Holder == c) + (c != world.a.Holder) + (Type.getClass(o) == world.a.Holder) + (Type.getClass(o) == c); } }'
		], 'truetruefalsetruetrue');
		world('static function variable set twice', [
			'package world;
				class T { public static var cb:Int->Int; public static function answer():Dynamic { cb = function(n) return n + 1; cb = function(n) return n + 2; return cb(1); } }'
		], '3');
		world('static function variable set to null', [
			'package world;
				class T { public static var cb:Int->Int; public static function answer():Dynamic { cb = function(n) return n + 1; var a = cb(1); cb = null; return a + ":" + (cb == null); } }'
		], '2:true');
		world('static function variable with an initialiser', [
			'package world;
				class T { static var cb:Int->Int = function(n) return n; public static function answer():Dynamic { var a = cb(1); cb = function(n) return n + 2; return a + ":" + cb(1); } }'
		], '1:3');
		world('static function variable of another class', [
			'package world;
				class Hold { public static var cb:Int->Int; public static function run(n:Int):Dynamic return cb == null ? "none" : "" + cb(n); }',
			'package world;
				class T { public static function answer():Dynamic { Hold.cb = function(n) return n + 1; var a = Hold.run(1); Hold.cb = function(n) return n + 5; var b = Hold.run(1); Hold.cb = null; return a + b + Hold.run(1); } }'
		], '26none');
		world('instance function variable set twice from outside', [
			'package world;
				class Hold { public var cb:Int->Int; public function new() {} public function run(n:Int):Dynamic return cb == null ? "none" : "" + cb(n); }',
			'package world;
				class T { public static function answer():Dynamic { var h = new Hold(); h.cb = function(n) return n + 1; var a = h.run(1); h.cb = function(n) return n + 5; var b = h.run(1); h.cb = null; return a + b + h.run(1); } }'
		], '26none');
		world('instance function variable set twice from inside', [
			'package world;
				class T { var cb:Int->Int; public function new() { cb = function(n) return n + 1; } public function again():Void { cb = function(n) return n + 7; } public function off():Void { this.cb = null; } public static function answer():Dynamic { var t = new T(); var a = t.cb(1); t.again(); var b = t.cb(1); t.off(); return a + ":" + b + ":" + (t.cb == null); } }'
		], '2:8:true');
		world('inherited function variable, base in another module', [
			'package world.q;
				class Base { public var cb:Int->Int = null; public function new() {} public function put(f:Int->Int):Void { cb = f; } }',
			'package world.p;
				import world.q.Base;
				class T extends Base { public function new() { super(); cb = function(n) return n; } public static function answer():Dynamic { var t = new T(); var a = t.cb(1); t.put(function(n) return n + 1); var b = t.cb(1); t.cb = function(n) return n + 2; return a + ":" + b + ":" + t.cb(1); } }'
		], '1:2:3');
		world('property with a setter holding a function', [
			'package world;
				class T { public static var cb(default, set):Int->Int; static var sets:Int = 0; static function set_cb(f:Int->Int):Int->Int { sets++; return cb = f; } public static function answer():Dynamic { cb = function(n) return n + 1; cb = function(n) return n + 2; return cb(1) + ":" + sets; } }'
		], '3:2');
		world('module-level function variable', [
			'package world;
				var cb:Int->Int;
				class T { public static function answer():Dynamic { cb = function(n) return n + 1; cb = function(n) return n + 2; return cb(1); } }'
		], '3');
		world('written through reflection', [
			'package world;
				class T { public static var cb:Int->Int; public var own:Int->Int; public function new() {} public static function answer():Dynamic { Reflect.setField(T, "cb", function(n) return n + 1); Reflect.setField(T, "cb", function(n) return n + 2); var t = new T(); Reflect.setField(t, "own", function(n) return n + 3); Reflect.setField(t, "own", function(n) return n + 4); return cb(1) + ":" + t.own(1); } }'
		], '3:5');
		world('variable holding a class then a function then a number', [
			'package world;
				class T { static var any:Dynamic; public static function answer():Dynamic { any = T; any = function() return 4; var a = any(); any = 5; any += 1; return a + ":" + any; } }'
		], '4:6');
		world('a local function variable', [
			'package world;
				class T { public static function answer():Dynamic { var cb = function(n) return n + 1; cb = function(n) return n + 2; return cb(1); } }'
		], '3');
		world('dynamic method rebound', [
			'package world;
				class T { public function new() {} public dynamic function hook():Int return 1; public static dynamic function whole():Int return 1; public static function answer():Dynamic { var t = new T(); t.hook = function() return 2; t.hook = function() return 3; whole = function() return 4; whole = function() return 5; return t.hook() + ":" + whole(); } }'
		], '3:5');
		world('plain static method rebound', [
			'package world;
				class T { static function plain():Int return 1; public static function answer():Dynamic { try { plain = function() return 2; return "rebound " + plain(); } catch (e:Dynamic) return "refused"; } }'
		], 'rebound 2');
		world('plain instance method rebound', [
			'package world;
				class T { public function new() {} function plain():Int return 1; function put():Void { plain = function() return 2; } public static function answer():Dynamic { var t = new T(); try { t.put(); return "rebound " + t.plain(); } catch (e:Dynamic) return "refused"; } }'
		], 'rebound 2');
		world('method rebound from outside', [
			'package world;
				class Hold { public function new() {} public function plain():Int return 1; public static function whole():Int return 1; }',
			'package world;
				class T { public static function answer():Dynamic { var h = new Hold(); var a = ""; try { h.plain = function() return 2; a += "rebound"; } catch (e:Dynamic) a += "refused"; try { Hold.whole = function() return 2; a += "rebound"; } catch (e:Dynamic) a += "refused"; return a; } }'
		], 'reboundrebound');
		world('static method called, then rebound', [
			'package world;
				class T { static function plain():Int return 1; public static function answer():Dynamic { var a = plain(); try { plain = function() return 2; return a + "rebound " + plain(); } catch (e:Dynamic) return a + "refused"; } }'
		], '1rebound 2');
		world('static method read as a value, then rebound', [
			'package world;
				class T { static function plain():Int return 1; public static function answer():Dynamic { var f = plain; try { plain = function() return 2; return f() + "rebound " + plain(); } catch (e:Dynamic) return f() + "refused"; } }'
		], '1rebound 2');
		world('instance method called, then rebound', [
			'package world;
				class T { public function new() {} function plain():Int return 1; function put():Dynamic { var a = plain(); try { plain = function() return 2; return a + "rebound " + plain(); } catch (e:Dynamic) return a + "refused"; } public static function answer():Dynamic { return new T().put(); } }'
		], '1rebound 2');
		world('instance method read as a value, then rebound', [
			'package world;
				class T { public function new() {} function plain():Int return 1; function put():Dynamic { var f = plain; try { plain = function() return 2; return f() + "rebound " + plain(); } catch (e:Dynamic) return f() + "refused"; } public static function answer():Dynamic { return new T().put(); } }'
		], '1rebound 2');
		world('method rebound twice from outside after a call', [
			'package world;
				class Hold { public function new() {} public function plain():Int return 1; public static function whole():Int return 1; }',
			'package world;
				class T { public static function answer():Dynamic { var h = new Hold(); var a = "" + h.plain() + Hold.whole(); try { h.plain = function() return 2; h.plain = function() return 3; a += "rebound"; } catch (e:Dynamic) a += "refused"; try { Hold.whole = function() return 2; Hold.whole = function() return 3; a += "rebound"; } catch (e:Dynamic) a += "refused"; return a; } }'
		], '11reboundrebound');
		world('dynamic method called, then rebound', [
			'package world;
				class T { public function new() {} dynamic function plain():Int return 1; static dynamic function whole():Int return 1; function put():Dynamic { var a = plain() + whole(); try { plain = function() return 2; whole = function() return 3; return a + "rebound " + plain() + whole(); } catch (e:Dynamic) return a + "refused"; } public static function answer():Dynamic { return new T().put(); } }'
		], '2rebound 23');
		world('property with a setter holding an Int', [
			'package world;
				class T { public static var n(default, set):Int = 0; static var sets:Int = 0; static function set_n(f:Int):Int { sets++; return n = f; } public static function answer():Dynamic { n = 3; n = 4; return n + ":" + sets; } }'
		], '4:2');
		world('property with a setter holding a function, one write', [
			'package world;
				class T { public static var cb(default, set):Int->Int; static function set_cb(f:Int->Int):Int->Int { return cb = f; } public static function answer():Dynamic { cb = function(n) return n + 1; return cb(1); } }'
		], '2');
		world('instance property with a setter holding a function', [
			'package world;
				class T { public var cb(default, set):Int->Int; public function new() {} function set_cb(f:Int->Int):Int->Int { return cb = f; } public static function answer():Dynamic { var t = new T(); t.cb = function(n) return n + 1; t.cb = function(n) return n + 2; return t.cb(1); } }'
		], '3');
		world('instance property with a setter holding a function, written inside', [
			'package world;
				class T { public var cb(default, set):Int->Int; public function new() { cb = function(n) return n + 1; cb = function(n) return n + 2; } function set_cb(f:Int->Int):Int->Int { cb = f; return f; } public static function answer():Dynamic { var t = new T(); return t.cb(1); } }'
		], '3');
		world('final variable holding a function, written again', [
			'package world;
				class T { static final cb:Int->Int = function(n) return n + 1; public static function answer():Dynamic { try { cb = function(n) return n + 2; return "rebound " + cb(1); } catch (e:Dynamic) return "refused " + cb(1); } }'
		], 'refused 2');
		world('read only property holding a function, written from outside', [
			'package world;
				class Hold { public static var cb(default, null):Int->Int = function(n) return n + 1; }',
			'package world;
				class T { public static function answer():Dynamic { try { Hold.cb = function(n) return n + 2; return "rebound " + Hold.cb(1); } catch (e:Dynamic) return "refused " + Hold.cb(1); } }'
		], 'refused 2');
		world('abstract static function variable', [
			'//! world.T
				package world;
				abstract A(Int) { public static var cb:Int->Int; public static function put(n:Int):Int { cb = function(x) return x + 1; cb = function(x) return x + 2; return cb(n); } }
				class T { public static function answer():Dynamic { return A.put(1); } }'
		], '3');
		world('static setter, return n = v', [
			'package world;
				class T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { return n = v; } public static function answer():Dynamic { n = 3; return n; } }'
		], '3');
		world('static setter, n = v then return v', [
			'package world;
				class T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { n = v; return v; } public static function answer():Dynamic { n = 3; return n; } }'
		], '3');
		world('static setter, short body', [
			'package world;
				class T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int return n = v; public static function answer():Dynamic { n = 3; return n; } }'
		], '3');
		world('static setter, T.n = v inside', [
			'package world;
				class T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { T.n = v; return v; } public static function answer():Dynamic { n = 3; return n; } }'
		], '3');
		world('static setter, two statics and a counter', [
			'package world;
				class T { static var sets:Int = 0; public static var n(default, set):Int = 0; static function set_n(v:Int):Int { sets++; return n = v; } public static function answer():Dynamic { n = 3; return n + ":" + sets; } }'
		], '3:1');
		world('static getter, default storage', [
			'package world;
				class T { public static var n(get, default):Int = 4; static function get_n():Int { return n + 1; } public static function answer():Dynamic { return n; } }'
		], '5');
		world('static getter and setter over another static', [
			'package world;
				class T { static var held:Int = 1; public static var n(get, set):Int; static function get_n():Int return held; static function set_n(v:Int):Int return held = v; public static function answer():Dynamic { n = 3; n += 2; return n; } }'
		], '5');
		world('static setter written from another class', [
			'package world;
				class Hold { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { return n = v; } }',
			'package world;
				class T { public static function answer():Dynamic { Hold.n = 3; return Hold.n; } }'
		], '3');
		world('static setter written as T.n', [
			'package world;
				class T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { return n = v; } public static function answer():Dynamic { T.n = 3; return T.n; } }'
		], '3');
		world('static setter, String', [
			'package world;
				class T { public static var n(default, set):String = ""; static function set_n(v:String):String { return n = v + "!"; } public static function answer():Dynamic { n = "a"; return n; } }'
		], 'a!');
		world('static setter, never written', [
			'package world;
				class T { public static var n(default, set):Int = 2; static function set_n(v:Int):Int { return n = v; } public static function answer():Dynamic { return n; } }'
		], '2');
		world('instance setter, return n = v', [
			'package world;
				class T { public var n(default, set):Int = 0; public function new() {} function set_n(v:Int):Int { return n = v; } public static function answer():Dynamic { var t = new T(); t.n = 3; return t.n; } }'
		], '3');
		world('static setter in the root package', [
			'class World_T { public static var n(default, set):Int = 0; static function set_n(v:Int):Int { return n = v; } public static function answer():Dynamic { n = 3; return n; } }'
		], '3');
		world('script static Bool property in a string', [
			'package world;
				class T { static var on:Bool = true; public static var flag(get, set):Bool; static function get_flag():Bool return on; static function set_flag(v:Bool):Bool return on = v; public static function answer():Dynamic { return "" + T.flag + flag; } }'
		], 'truetrue');
		world('script static property, value of ++ through a doubling setter', [
			'package world;
				class T { static var real:Int = 0; public static var scaled(get, set):Int; static function get_scaled():Int return real; static function set_scaled(v:Int):Int { real = v * 2; return real; } public static function answer():Dynamic { T.scaled = 5; var a = T.scaled++; return a + ":" + T.scaled; } }'
		], '10:22');
		world('script instance property, value of ++ through a doubling setter', [
			'package world;
				class T { var real:Int = 0; public var scaled(get, set):Int; public function new() {} function get_scaled():Int return real; function set_scaled(v:Int):Int { real = v * 2; return real; } public static function answer():Dynamic { var t = new T(); t.scaled = 5; var a = t.scaled++; return a + ":" + t.scaled; } }'
		], '10:22');
		world('first values that need types declared after', [
			'package world.a;
				class First {
					static var one:Shade = Dark;
					static var two:Shade = Light(2);
					static var low:Step = Low;
					static var high:Int = Step.High;
					static var same:Tone = Light(3);
					static var held:Held = Held.Zero;
					static var top:Int = Held.Top.plus(1);
					static var twice:Int = Counted.twice(Counted.count);
					static var seen:Shade = Later.made;
					public static function answer():Dynamic
						return [Std.string(one), Std.string(two), "" + (low : Int), "" + high, Std.string(same), "" + held.plus(1), "" + top, "" + twice, Std.string(seen), Later.sum + "", Later.both.join("+")].join(",");
				}
				class Later {
					public static var made:Shade = Light(Counted.count);
					public static var sum:Int = Held.Zero.plus(Counted.twice(3));
					public static var both:Array<Int> = Counted.list.concat([7]);
				}
				class Counted {
					public static var count:Int = 4;
					public static var list:Array<Int> = [1, 2];
					public static function twice(n:Int):Int return n * 2;
				}
				abstract Held(Int) from Int {
					public static var Zero:Held = 5;
					public static inline var Top:Held = 8;
					public function plus(n:Int):Int return this + n;
				}
				typedef Tone = Shade;
				enum abstract Step(Int) to Int { var Low = 3; var High = 9; }
				enum Shade { Dark; Light(n:Int); }'
		], 'Dark,Light(2),3,9,Light(3),6,9,8,Light(4),11,1+2+7');
		world('first values that need modules added after', [
			'package world.a;
				import world.b.Names;
				class First {
					public static var all:Array<String> = Names.list.concat([Names.last]);
					public static var count:Int = Names.size() + world.b.Names.more;
				}',
			'package world.b;
				import world.c.Words;
				class Names {
					public static var list:Array<String> = [Words.one, Words.two];
					public static var last:String = Words.join(list);
					public static var more:Int = list.length;
					public static function size():Int return list.length + last.length;
				}',
			'package world.c;
				class Words {
					public static var one:String = "a";
					public static var two:String = one + "b";
					public static function join(of:Array<String>):String return of.join("/");
				}',
			'package world.d;
				import world.a.First;
				class User { public static function answer():Dynamic return First.all.join(",") + ":" + First.count; }'
		], 'a,ab,a/ab:8');
		world('a first value made of its own class', [
			'package world.a;
				class Own {
					static var start:Int = 7;
					static var next:Int = Own.start + 1;
					static var after:Int = next + 1;
					static var made:Own = new Own(4);
					static var last:Int = made.n + 1;
					public var n:Int = start;
					public function new(add:Int) n += add;
					public static function answer():Dynamic return [start, next, after, made.n, last].join(",");
				}'
		], '7,8,9,11,12');
		world('first values of two classes that need each other in turn', [
			'package world.a;
				import world.b.B;
				class A { public static var x:Int = 1; public static var y:Int = B.z + 1; public static function answer():Dynamic return [x, y, B.z, B.w].join(","); }',
			'package world.b;
				import world.a.A;
				class B { public static var z:Int = A.x + 1; public static var w:Int = A.y + 1; }'
		], '1,3,2,4');
		world('a function that runs when its class starts', [
			'package world;
				class T {
					static var list:Array<String> = ["first"];
					static var plain:Int;
					static function __init__() { plain = 4; Other.seen.push("ran"); }
					public static function answer():Dynamic return plain + list.join(",") + Other.seen.join(",");
				}
				class Other { public static var seen(get, null):Array<String>; static function get_seen() return seen == null ? seen = [] : seen; }'
		], '4firstran');
		world('a variable of a module that needs a class of it runs once', [
			'package world.a;
				class Till {
					public static var a:Int = Log.say("a");
					public static function same<T>(v:T):T return v;
				}
				class Log {
					public static var all:Array<String> = ["start"];
					public static function say(s:String):Int { all.push(s); return all.length; }
				}
				var same:Int = Till.same(4);',
			'package world.b;
				import world.a.Till;
				class User { public static function answer():Dynamic return Log.all.join(",") + ":" + same + Till.a; }'
		], 'start,a:42');
		world('a first value that calls a class which has not started', [
			'package world;
				class Main { public static function answer():Dynamic return Log.all.join(",") + ":" + made; }
				class Log {
					public static var all:Array<String> = [];
					public static function say(s:String):String { all.push(s); return s; }
				}
				class Late {
					public static var first:String = Log.say("late");
					public static function make(v:String):String return v + first;
				}
				var made:String = Late.make(Log.say("argument"));'
		], 'late,argument:argumentlate');
		world('first values of an abstract that is declared further down', [
			'package world.a;
				class Main {
					static var list:Few = [1, 2];
					static var other:Other = [3];
					static final both:Array<Few> = [[4], [5, 6]];
					static var named:Alias = [7];
					var own:Few = [8, 9];
					function new() {}
					public static function answer():Dynamic return [list.size(), other.size(), both[1].size(), named.size(), new Main().own.size()].join(",");
				}
				typedef Alias = Few;
				@:forward abstract Few(Array<Int>) from Array<Int> { public function size():Int return this.length * 10; }
				abstract Other(Array<Int>) { @:from static function of(l:Array<Int>):Other return new Other(l); inline function new(l:Array<Int>) this = l; public function size():Int return this.length + 100; }'
		], '20,101,20,10,20');
	}
}
