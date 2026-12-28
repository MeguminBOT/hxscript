package cases;

import Conformance.World;

/** Statics, properties and inline constants of host classes. */
class HostStatics {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('inline constants of a host class', [
			'package world;
				import HostConstants;
				class T { public static function answer():Dynamic return "" + HostConstants.U + HostConstants.NAME + HostConstants.MAX + HostConstants.ON + HostConstants.FIN + HostConstants.plain; }'
		], '85keys1.5true67');
		world('inline constant in arithmetic', [
			'package world;
				class T { public static function answer():Dynamic { var n:Int = HostConstants.U + 1; var f:Float = HostConstants.MAX * 2; return n + ":" + f; } }'
		], '86:3');
		world('inline constant passed and compared', [
			'package world;
				class T { static function same(k:Int):Bool return k == HostConstants.U; public static function answer():Dynamic return same(85) + ":" + same(HostConstants.U) + ":" + (HostConstants.ON ? "on" : "off"); }'
		], 'true:true:on');
		world('inline constant as a case', [
			'package world;
				class T { static function name(k:Int):String return switch (k) { case HostConstants.U: "u"; case HostConstants.FIN: "fin"; case _: "other"; }; public static function answer():Dynamic return name(85) + name(6) + name(1); }'
		], 'ufinother');
		world('inline constant imported by name', [
			'package world;
				import HostConstants.U;
				import HostConstants.NAME as Label;
				class T { public static function answer():Dynamic return U + Label; }'
		], '85keys');
		world('inline constant in a default argument and a static initialiser', [
			'package world;
				class T { static var held:Int = HostConstants.U; static function plus(?n:Int):Int { if (n == null) n = HostConstants.U; return n + 1; } public static function answer():Dynamic return held + ":" + plus(); }'
		], '85:86');
		world('a static that really is null stays null', [
			'package world;
				class T { public static function answer():Dynamic return HostConstants.empty == null; }'
		], 'true');
		world('unknown static of a host class', [
			'package world;
				class T { public static function answer():Dynamic { try return "" + HostConstants.nothing catch (e:Dynamic) return "threw"; } }'
		], 'null');
		world('inline constant through a class held in a variable', [
			'package world;
				class T { public static function answer():Dynamic { var k = HostConstants; return k.U; } }'
		], '85');
		world('static inline constants of a host class', [
			'package world;
				class Keys { public static function answer():Dynamic return "" + HostConstants.U + HostConstants.NAME + HostConstants.MAX + HostConstants.ON + HostConstants.FIN + HostConstants.plain; }'
		], '85keys1.5true67');
		world('static inline method of a host class', [
			'package world;
				class Keys { public static function answer():Dynamic return "" + HostConstants.twice(4); }'
		], '8');
		world('typedef of a host class, inline constant through it', [
			'//! world.T
				package world;
				typedef Keys = HostConstants;
				class T { public static function answer():Dynamic return Keys.U + Keys.NAME; }'
		], '85keys');
		world('host class imported under another name', [
			'package world;
				import HostConstants as Keys;
				class T { public static function answer():Dynamic return Keys.U + Keys.NAME; }'
		], '85keys');
		world('scripted subclass of nothing, constant used in a field initialiser', [
			'package world;
				class T { public var key:Int = HostConstants.U; public function new() {} public static function answer():Dynamic return new T().key + HostConstants.MAX; }'
		], '86.5');
		world('constant in an array literal, a map and an object', [
			'package world;
				class T { public static function answer():Dynamic { var a:Array<Int> = [HostConstants.U, 2]; var m = [HostConstants.U => "u", 2 => "two"]; var o = {k: HostConstants.NAME}; return a[0] + m.get(85) + o.k; } }'
		], '85ukeys');
		world('constant in string interpolation and a ternary', [
			'package world;
				class T { public static function answer():Dynamic { return \'$${HostConstants.U}|$${HostConstants.ON ? HostConstants.NAME : "off"}\'; } }'
		], '85|keys');
		world('assigning to an inline constant', [
			'package world;
				class T { public static function answer():Dynamic { try { HostConstants.U = 3; } catch (e:Dynamic) return "refused " + HostConstants.U; var now = HostConstants.U; HostConstants.U = 85; return "written " + now; } }'
		], 'written 3');
		world('constants through using and a static import in a sub package', [
			'package world.p.q;
				import HostConstants.*;
				class T { public static function answer():Dynamic return U + NAME + plain; }'
		], '85keys7');
		world('safe navigation on a constant', [
			'package world;
				class T { public static function answer():Dynamic return HostConstants?.U + ":" + (HostConstants.NAME?.length); }'
		], '85:4');
		world('read only getter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.answer;
	}
}'
		], '42');
		world('in arithmetic', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var a = HostAccessors.answer + 1; return a * 2;
	}
}'
		], '86');
		world('write then read', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.scaled = 21; return HostAccessors.scaled;
	}
}'
		], '42');
		world('compound assign', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.scaled = 5; HostAccessors.scaled += 1; return HostAccessors.scaled;
	}
}'
		], '22');
		world('postfix increment', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.scaled = 5; HostAccessors.scaled++; return HostAccessors.scaled;
	}
}'
		], '22');
		world('prefix increment', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.scaled = 5; ++HostAccessors.scaled; return HostAccessors.scaled;
	}
}'
		], '22');
		world('value of an increment', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.scaled = 5; var a = HostAccessors.scaled++; return a + ":" + HostAccessors.scaled;
	}
}'
		], '10:22');
		world('value of an assignment', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return (HostAccessors.scaled = 21);
	}
}'
		], '42');
		world('plain static read and write', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.plain = 9; HostAccessors.plain += 1; return HostAccessors.plain;
	}
}'
		], '10');
		world('Bool getter in a string', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return "" + HostAccessors.flag;
	}
}'
		], 'true');
		world('Bool getter in a condition', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.flag ? "y" : "n";
	}
}'
		], 'y');
		world('Bool getter into a Dynamic', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var d:Dynamic = HostAccessors.flag; return Std.string(d) + (d == true);
	}
}'
		], 'truetrue');
		world('Bool getter returned', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.flag;
	}
}'
		], 'true');
		world('Bool getter negated and joined', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return "" + !HostAccessors.flag + (HostAccessors.flag && true);
	}
}'
		], 'falsetrue');
		world('Bool getter as an argument', [
			'package world;
				class T {
static function tell(d:Dynamic):String return "got " + d;
	public static function answer():Dynamic {
		return tell(HostAccessors.flag);
	}
}'
		], 'got true');
		world('Bool getter in an array and an object', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var a:Array<Dynamic> = [HostAccessors.flag]; var o = {f: HostAccessors.flag}; return a.join(",") + o.f;
	}
}'
		], 'truetrue');
		world('Bool setter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.flag = false; var r = "" + HostAccessors.flag; HostAccessors.flag = true; return r;
	}
}'
		], 'false');
		world('Bool host static method', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return "" + HostAccessors.isOn();
	}
}'
		], 'true');
		world('Bool host static method into a Dynamic', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var d:Dynamic = HostAccessors.isOn(); return Std.string(d) + (d == true);
	}
}'
		], 'truetrue');
		world('Float getter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.ratio * 2;
	}
}'
		], '5');
		world('String getter and setter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.label = "x"; return HostAccessors.label + HostAccessors.label.length;
	}
}'
		], 'x!2');
		world('String compound', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.label = "x"; HostAccessors.label += "y"; return HostAccessors.label;
	}
}'
		], 'x!y!');
		world('Array getter indexed', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.list[1] + HostAccessors.list.length;
	}
}'
		], '5');
		world('Array getter pushed', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.list.push(9); var n = HostAccessors.list.length; HostAccessors.list.pop(); return n;
	}
}'
		], '4');
		world('Array getter element written', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.list[0] = 8; var n = HostAccessors.list[0]; HostAccessors.list[0] = 1; return n;
	}
}'
		], '8');
		world('Array getter into a typed local', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var a:Array<Int> = HostAccessors.list; var s = 0; for (x in a) s += x; return s;
	}
}'
		], '6');
		world('object array getter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.objs[1].n + HostAccessors.objs[0].twice();
	}
}'
		], '4');
		world('object getter, its field and method', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.obj.n + HostAccessors.obj.twice();
	}
}'
		], '21');
		world('object getter, field written', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.obj.n = 5; HostAccessors.obj.n += 1; var r = HostAccessors.obj.n; HostAccessors.obj.n = 7; return r;
	}
}'
		], '6');
		world('function getter called', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.fn(3);
	}
}'
		], '4');
		world('function variable called', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostCallbacks.now(3);
	}
}'
		], '4');
		world('function variable the host changes', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var a = HostCallbacks.now(3); HostCallbacks.change(5); var b = HostCallbacks.now(3); HostCallbacks.change(6); return a + "," + b + "," + HostCallbacks.now(3);
	}
}'
		], '4,15,18');
		world('function variable set after the script was made', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostCallbacks.change(5); return HostCallbacks.later(3) + "," + HostCallbacks.maybe("s");
	}
}'
		], '8,s5');
		world('function variable the script changes', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostCallbacks.now = n -> n + 100; var a = HostCallbacks.now(1); HostCallbacks.now = n -> n + 200; return a + "," + HostCallbacks.now(1);
	}
}'
		], '101,201');
		world('function variable declared Dynamic', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostCallbacks.change(5); var a = HostCallbacks.any(3); HostCallbacks.any = (s:String) -> s + "!"; return a + "," + HostCallbacks.any("b");
	}
}'
		], 'any8,b!');
		world('function property whose getter counts', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var a = HostCallbacks.watched(3); HostCallbacks.change(5); var b = HostCallbacks.watched(3); return a + "," + b + "," + HostCallbacks.reads;
	}
}'
		], '30,-2,2');
		world('function variable imported by name', [
			'package world;
				import HostCallbacks.now;
				class T {

	public static function answer():Dynamic {
		HostCallbacks.change(5); var a = now(3); HostCallbacks.change(6); return a + "," + now(3);
	}
}'
		], '15,18');
		world('function getter kept then called', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var f = HostAccessors.fn; return f(3);
	}
}'
		], '4');
		world('null getter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.nothing == null;
	}
}'
		], 'true');
		world('null getter coalesced', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.nothing ?? 4;
	}
}'
		], '4');
		world('property with storage read', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.stored;
	}
}'
		], '103');
		world('property with storage written', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.stored = 4; var r = HostAccessors.stored; HostAccessors.stored = 3; return r;
	}
}'
		], '140');
		world('default getter null setter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.ro;
	}
}'
		], '11');
		world('default getter with a setter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.setOnly = 2; return HostAccessors.setOnly;
	}
}'
		], '6');
		world('Dynamic property', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessors.dyn = {a: 1}; HostAccessors.dyn.a = 5; return HostAccessors.dyn.a;
	}
}'
		], '5');
		world('through a typedef', [
			'package world;
				class T {

	public static function answer():Dynamic {
		HostAccessorsAlias.scaled = 4; return HostAccessorsAlias.scaled + HostAccessorsAlias.answer;
	}
}'
		], '50');
		world('through an import alias', [
			'package world;
				import HostAccessors as H;
				class T {

	public static function answer():Dynamic {
		H.scaled = 4; return H.scaled + H.answer;
	}
}'
		], '50');
		world('with an import', [
			'package world;
				import HostAccessors;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.answer;
	}
}'
		], '42');
		world('field import of a property', [
			'package world;
				import HostAccessors.ratio;
				class T {

	public static function answer():Dynamic {
		return ratio;
	}
}'
		], '2.5');
		world('field import of a property named like the function reading it', [
			'package world;
				import HostAccessors.answer;
				class T {

	public static function answer():Dynamic {
		return Reflect.isFunction(answer);
	}
}'
		], 'true');
		world('a static function named like a getter', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.get_loose();
	}
}'
		], '77');
		world('inside a closure', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var f = function() return HostAccessors.answer; return f();
	}
}'
		], '42');
		world('as a switch subject', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return switch (HostAccessors.answer) { case 42: "yes"; default: "no"; };
	}
}'
		], 'yes');
		world('as a loop bound', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var n = 0; for (i in 0...HostAccessors.answer) n++; return n;
	}
}'
		], '42');
		world('as a static initialiser', [
			'package world;
				class T {
static var kept:Int = HostAccessors.answer;
	public static function answer():Dynamic {
		return kept;
	}
}'
		], '42');
		world('as a member initialiser', [
			'package world;
				class T {
public var kept:Int = HostAccessors.answer; public function new() {}
	public static function answer():Dynamic {
		return new T().kept;
	}
}'
		], '42');
		world('read by reflection', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return Reflect.getProperty(HostAccessors, "answer");
	}
}'
		], '42');
		world('null safe', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return HostAccessors.obj?.n;
	}
}'
		], '7');
		world('local shadowing the class name', [
			'package world;
				class T {

	public static function answer():Dynamic {
		var HostAccessors = {answer: 1}; return HostAccessors.answer;
	}
}'
		], '1');
		world('untyped missing static still reported', [
			'package world;
				class T {

	public static function answer():Dynamic {
		return Reflect.field(HostAccessors, "nope") == null;
	}
}'
		], 'true');
		world('Bool getter joined after a string and before one', [
			'package world;
				class T { public static function answer():Dynamic { return "on: " + HostAccessors.flag + ", " + HostAccessors.flag + "!"; } }'
		], 'on: true, true!');
		world('Bool getter interpolated', [
			'package world;
				class T { public static function answer():Dynamic { return \'on: $${HostAccessors.flag}\'; } }'
		], 'on: true');
		world('Bool getter traced through Std.string', [
			'package world;
				class T { public static function answer():Dynamic { return Std.string(HostAccessors.flag); } }'
		], 'true');
		world('Bool getter compared and toggled', [
			'package world;
				class T { public static function answer():Dynamic { HostAccessors.flag = !HostAccessors.flag; var a = HostAccessors.flag == false; HostAccessors.flag = true; return a && HostAccessors.flag == true; } }'
		], 'true');
		world('value of a Bool assignment in a string', [
			'package world;
				class T { public static function answer():Dynamic { var r = "" + (HostAccessors.flag = false); HostAccessors.flag = true; return r; } }'
		], 'false');
		world('Bool getter in a typed local then a string', [
			'package world;
				class T { public static function answer():Dynamic { var b:Bool = HostAccessors.flag; return "" + b; } }'
		], 'true');
		world('Bool getter in an untyped local then a string', [
			'package world;
				class T { public static function answer():Dynamic { var b = HostAccessors.flag; return "" + b; } }'
		], 'true');
		world('Int getter in a typed local, a loop and a division', [
			'package world;
				class T { public static function answer():Dynamic { var n:Int = HostAccessors.answer; var t = 0; for (i in 0...n) t += i; return t + ":" + n / 4 + ":" + (n % 5) + ":" + (n >> 1); } }'
		], '861:10.5:2:21');
		world('getter as an array index and an argument of a typed function', [
			'package world;
				class T { static function half(n:Int):Float return n / 2; public static function answer():Dynamic { HostAccessors.scaled = 1; var a = [5, 6, 7, 8]; return a[HostAccessors.scaled] + ":" + half(HostAccessors.answer); } }'
		], '7:21');
		world('set to null, a Float and a String', [
			'package world;
				class T { public static function answer():Dynamic { HostAccessors.label = null; var a = HostAccessors.label; HostAccessors.label = "k"; HostAccessors.dyn = 2.5; return a + ":" + HostAccessors.label + ":" + HostAccessors.dyn; } }'
		], 'null!:k!:2.5');
		world('??= on a property', [
			'package world;
				class T { public static function answer():Dynamic { HostAccessors.dyn = null; HostAccessors.dyn ??= 4; return HostAccessors.dyn; } }'
		], '4');
		world('written inside a closure and a loop', [
			'package world;
				class T { public static function answer():Dynamic { HostAccessors.scaled = 0; var f = function(n:Int) HostAccessors.scaled = n; for (i in 0...3) f(i); return HostAccessors.scaled; } }'
		], '4');
		world('getter that throws is caught', [
			'package world;
				class T { public static function answer():Dynamic { try { return HostAccessors.list[0]; } catch (e:Dynamic) { return "caught"; } } }'
		], '1');
		world('module of several classes using properties', [
			'package world;
				class T { public static function answer():Dynamic { return U.a() + new U().b(); } }
				class U { public function new() {} public static function a():Int return HostAccessors.answer; public function b():Int return HostAccessors.answer + 1; }'
		], '85');
		world('functions of the host that have no form at run time', [
			'package world;
				class T { public static function answer():Dynamic { var h = new HostShimmed(); h.bump(2); h.bump(HostShimmed.twice(3)); return h.total + HostShimmed.twice(h.total); } }'
		], '24');
	}
}
