package cases;

import Conformance.World;

/** Optional and default arguments of methods. */
class Arguments {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('?why given on this', [
			'package world;
				class T {
public function new() {} public function g():String return f("given"); function f(?why:String):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(given)');
		world('?why left out on this', [
			'package world;
				class T {
public function new() {} public function g():String return f(); function f(?why:String):String return "(" + why + ")" + (why == null);
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(null)true');
		world('?why explicit null on this', [
			'package world;
				class T {
public function new() {} public function g():String return f(null); function f(?why:String):String return "(" + why + ")" + (why == null);
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(null)true');
		world('default given on this', [
			'package world;
				class T {
public function new() {} public function g():String return f("given"); function f(why:String = "pressed"):String return "(" + why + ")" + why.length;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(given)5');
		world('default left out', [
			'package world;
				class T {
public function new() {} public function g():String return f(); function f(why:String = "pressed"):String return "(" + why + ")" + why.length;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(pressed)7');
		world('default explicit null', [
			'package world;
				class T {
public function new() {} public function g():String return f(null); function f(why:String = "pressed"):String return "(" + why + ")" + why.length;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(pressed)7');
		world('two optionals, first left out by type', [
			'package world;
				class T {
public function new() {} public function g():String return f(1, "x") + f(2); function f(n:Int, ?why:String, ?m:Int):String return n + "(" + why + ")" + m;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '1(x)null2(null)null');
		world('optional String before optional Int', [
			'package world;
				class T {
public function new() {} public function g():String return f("a", 3) + f("b") + f(); function f(?why:String, ?m:Int):String return why + m;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'a3bnullnullnull');
		world('captured by a closure', [
			'package world;
				class T {
public function new() {} public function g():String return f("c")(); function f(?why:String):Void->String return function() return "in " + why;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'in c');
		world('captured and written by a closure', [
			'package world;
				class T {
public function new() {} public function g():String return f("c"); function f(?why:String):String { var h = function() why = why + "!"; h(); return why; }
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'c!');
		world('reassigned in the body', [
			'package world;
				class T {
public function new() {} public function g():String return f("c") + f(); function f(?why:String):String { if (why == null) why = "none"; why += "."; return why; }
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'c.none.');
		world('switched on', [
			'package world;
				class T {
public function new() {} public function g():String return f("b") + f(); function f(?why:String):String return switch (why) { case "b": "B"; case null: "N"; default: "D"; };
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'BN');
		world('static method', [
			'package world;
				class T {
static function f(why:String = "d"):String return "<" + why + ">";
	public static function answer():Dynamic {
		return f("s") + f() + f(null);
	}
}'
		], '<s><d><d>');
		world('constructor', [
			'package world;
				class T {
public var why:String; public function new(?why:String) this.why = why == null ? "none" : why;
	public static function answer():Dynamic {
		return new T("k").why + new T().why;
	}
}'
		], 'knone');
		world('super call with an optional', [
			'//! world.T
				package world;
				class U extends T { public function new() super(); override public function say(?w:String):String return "c" + super.say(w); }
				class T {
public function new() {} public function say(?w:String):String return "b" + w;
	public static function answer():Dynamic {
		return new U().say("x") + new U().say();
	}
}'
		], 'cbxcbnull');
		world('called on another instance', [
			'package world;
				class T {
public function new() {} public function f(?why:String):String return "[" + why + "]";
	public static function answer():Dynamic {
		var t = new T(); return t.f("o") + t.f();
	}
}'
		], '[o][null]');
		world('called through Dynamic', [
			'package world;
				class T {
public function new() {} public function f(?why:String):String return "[" + why + "]";
	public static function answer():Dynamic {
		var t:Dynamic = new T(); return t.f("o") + t.f(null);
	}
}'
		], '[o][null]');
		world('called through reflection', [
			'package world;
				class T {
public function new() {} public function f(?why:String):String return "[" + why + "]";
	public static function answer():Dynamic {
		var t = new T(); return Reflect.callMethod(t, Reflect.field(t, "f"), ["r"]);
	}
}'
		], '[r]');
		world('method value kept', [
			'package world;
				class T {
public function new() {} public function f(?why:String):String return "[" + why + "]";
	public static function answer():Dynamic {
		var t = new T(); var m = t.f; return m("v");
	}
}'
		], '[v]');
		world('local function optional', [
			'package world;
				class T {

	public static function answer():Dynamic {
		function h(?s:String):String return "h" + s; return h("1") + h();
	}
}'
		], 'h1hnull');
		world('passed on to a host call', [
			'package world;
				class T {
public function new() {} public function g():String return f("up"); function f(?why:String):String return hostnames.Util.shout(why) + why.toUpperCase() + StringTools.trim(why);
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'UP!UPup');
		world('stored in a Dynamic, a field, a map', [
			'package world;
				class T {
public function new() {} var kept:String; public function g():String return f("up"); function f(?why:String):String { kept = why; var d:Dynamic = why; var m = new Map<String, String>(); m.set("k", why); return kept + d + m.get("k"); }
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], 'upupup');
		world('number passed as Dynamic', [
			'package world;
				class T {
public function new() {} public function g():String { var d:Dynamic = 5; return f(d); } function f(?why:String):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(5)');
		world('Null<String> optional', [
			'package world;
				class T {
public function new() {} public function g():String return f("n") + f(); function f(?why:Null<String>):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(n)(null)');
		world('required String', [
			'package world;
				class T {
public function new() {} public function g():String return f("n"); function f(why:String):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(n)');
		world('optional Int on this', [
			'package world;
				class T {
public function new() {} public function g():String return f(3) + f(); function f(?n:Int):String return "(" + n + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(3)(null)');
		world('optional Bool on this', [
			'package world;
				class T {
public function new() {} public function g():String return f(true) + f(); function f(?n:Bool):String return "(" + n + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(true)(null)');
		world('optional Float on this', [
			'package world;
				class T {
public function new() {} public function g():String return f(1.5) + f(); function f(?n:Float):String return "(" + n + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(1.5)(null)');
		world('optional array and object on this', [
			'package world;
				class T {
public function new() {} public function g():String return f([1], {a: 2}) + f(); function f(?a:Array<Int>, ?o:Dynamic):String return "" + (a == null ? -1 : a[0]) + (o == null ? -1 : o.a);
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '12-1-1');
		world('optional typedef of String', [
			'//! world.T
				package world;
				typedef Name = String;
				class T {
public function new() {} public function g():String return f("n") + f(); function f(?why:Name):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(n)(null)');
		world('optional string enum abstract', [
			'//! world.T
				package world;
				enum abstract Kd(String) from String to String { var X = "x"; }
				class T {
public function new() {} public function g():String return f(Kd.X) + f(); function f(?why:Kd):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(x)(null)');
		world('optional host string enum abstract', [
			'package world;
				class T {
public function new() {} public function g():String return f("x") + f(); function f(?why:HostLists.HostName):String return "(" + why + ")";
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '(x)(null)');
		world('many calls in a loop', [
			'package world;
				class T {
public function new() {} public function g():Int { var n = 0; for (i in 0...2000) n += f("abc") + f(); return n; } function f(?why:String):Int return why == null ? 1 : why.length;
	public static function answer():Dynamic {
		return new T().g();
	}
}'
		], '8000');
	}
}
