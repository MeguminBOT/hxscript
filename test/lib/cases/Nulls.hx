package cases;

import Corpus.Check;

/**
 * What null does.
 *
 * Reading a field of null gives null, which Haxe leaves to the target and a script can rely on. Writing to
 * one or calling one is an error the script can catch, in every mode.
 */
class Nulls {
	/** Something for a null to be. */
	static inline final C:String = 'class C { public var n:Int = 1; public var next:C; public var p(get, set):Int; public function new() {} public function f():Int return n; '
		+ 'function get_p():Int return n; function set_p(v:Int):Int return n = v; }';

	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('compared with other values',
			'var n:Null<Int> = null; var b:Null<Bool> = null; var s:String = null; var d:Dynamic = null; return [n == 0, b == false, s == "", d == 0, n == null, b == null, s == null, d == null].join(",");',
			'false,false,false,false,true,true,true,true');
		check('the word null into a map that says nothing', 'var m = new Map(); m["a"] = 1; m["b"] = null; return "" + m["a"] + m["b"];', '10');
		check('the word null into a vector', 'var v = new haxe.ds.Vector<Int>(2); v[0] = null; v[1] = 5; return v[0] + v[1];', '5');
		check('in a text', 'var s:String = null; var n:Null<Int> = null; return "a" + s + n + null + \' $$s\';',
			'anullnullnull null');
		check('chosen in a switch',
			'var s:String = null; var n:Null<Int> = null; return (switch (s) { case null: 1; case _: 2; }) + (switch (n) { case 0: 10; case null: 20; case _: 30; });',
			'21');
		check('negated',
			'var none:Null<Int> = null; var broken:Null<Float> = null; var nothing:Dynamic = null; var m = new Map<String, Float>(); return [-none == 0, -broken == 0, -nothing == 0, -m.get("a") == 0, -(m.exists("a") ? 1 : none) == 0].join(",");',
			'true,true,true,true,true');
		check('in a list of truth values, put in and written',
			'var l = [true]; l.push(flag); var m = [true]; m[0] = flag; return Std.string(l) + m;', '[true,false][false]', 'static var flag:Null<Bool> = null;');
		check('of a class with inline methods, one that is not and one that writes',
			'var none:Said = null; Said.log = []; var a = try Std.string(none.plain()) catch (e:Dynamic) "failed"; var b = try Std.string(none.cleared()) catch (e:Dynamic) "failed"; return a + b + Said.log;',
			'failedfailed[cleared]', '',
			'class Said { public static var log:Array<String> = []; public var size:Int = 5; public function new() {} public inline function cleared():Int { log.push("cleared"); size = 0; return 1; } public function plain():Int return size; }');
		check('type of',
			'var d:Dynamic = null; return Std.string(Type.typeof(d)) + Std.isOfType(d, String) + (d is Array);',
			'TNullfalsefalse');
		check('cast',
			'var d:Dynamic = null; var a = cast(d, String); var b:C = cast d; return (a == null) + ":" + (b == null);',
			'true:true', '', C);

		read(check, 'field of a Dynamic', 'var o:Dynamic = null; return o.x == null;');
		read(check, 'field of an object', 'var o:C = null; return (o.next : Dynamic) == null;');
		read(check, 'field of a field', 'var o:C = new C(); return (o.next.next : Dynamic) == null;');
		read(check, 'property of an object', 'var o:C = null; return (o.p : Dynamic) == null;');
		read(check, 'field of a structure', 'var o:{x:String} = null; return o.x == null;');
		read(check, 'length of an array', 'var a:Array<Int> = null; return (a.length : Dynamic) == null;');

		caught(check, 'field of a Dynamic written', 'var o:Dynamic = null; o.x = 1;');
		caught(check, 'field of an object written', 'var o:C = null; o.n = 1;');
		caught(check, 'field of a field written', 'var o:C = new C(); o.next.n = 1;');
		caught(check, 'field of an object added to', 'var o:C = null; o.n += 1;');
		caught(check, 'field of an object counted up', 'var o:C = null; o.n++;');
		caught(check, 'property of an object written', 'var o:C = null; o.p = 1;');
		caught(check, 'method of a Dynamic called', 'var o:Dynamic = null; o.f();');
		caught(check, 'method of an object called', 'var o:C = null; o.f();');
		caught(check, 'method of a field called', 'var o:C = new C(); o.next.f();');
		caught(check, 'method of a text called', 'var s:String = null; s.toUpperCase();');
		caught(check, 'method of an array called', 'var a:Array<Int> = null; a.push(1);');
		caught(check, 'method of a map called', 'var m:Map<String, Int> = null; m.set("a", 1);');
		caught(check, 'function called', 'var f:Void->Int = null; f();');
		caught(check, 'array slot written', 'var a:Array<Int> = null; a[0] = 1;');
		caught(check, 'array slot read', 'var a:Array<Int> = null; var v = a[0];');
		caught(check, 'slot of an array of texts read', 'var a:Array<String> = null; var v = a[0];');
		caught(check, 'slot of an array in an array read', 'var a:Array<Array<Int>> = [null]; var v = a[0][1];');
		caught(check, 'slot of a Dynamic read', 'var o:Dynamic = null; var v = o[0];');
		caught(check, 'slot of a Dynamic written', 'var o:Dynamic = null; o[0] = 1;');
		caught(check, 'slot of a map read', 'var m:Map<String, Int> = null; var v = m["a"];');
		caught(check, 'slot of a map written', 'var m:Map<String, Int> = null; m["a"] = 1;');
		caught(check, 'slot of a field that is not there', 'var o:Dynamic = {}; var v = o.list[0];');
		caught(check, 'array slot counted up', 'var a:Array<Int> = null; a[0]++;');
		caught(check, 'array slot added to', 'var a:Array<Int> = null; a[0] += 2;');
		caught(check, 'method a structure lacks', 'var o:Dynamic = {a: 1}; o.missing();');
		caught(check, 'method an object lacks', 'var o:Dynamic = new C(); o.missing();');
		caught(check, 'value that is no function called', 'var o:Dynamic = {a: 1}; o.a();');
		caught(check, 'array walked', 'var a:Array<Int> = null; for (x in a) {}');
		caught(check, 'thrown on by the method that met it', 'g();',
			'static function g():Void { var o:C = null; o.f(); }');

		check('error met in a loop, which goes on',
			'var list:Array<C> = [new C(), null, new C()]; var s = ""; for (o in list) { try { o.n = 2; s += "a"; } catch (e:Dynamic) { s += "b"; } } return s;',
			'aba', '', C);
	}

	/** A read that gives null. */
	static function read(check:Check, what:String, body:String):Void {
		check('$what read', body, 'true', '', C);
	}

	/** A use that raises an error. */
	static function caught(check:Check, what:String, use:String, ?extra:String):Void {
		check(what, 'try { $use return "went on"; } catch (e:Dynamic) { return "caught"; }', 'caught', extra, C);
	}
}
