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
		check('in a text', 'var s:String = null; var n:Null<Int> = null; return "a" + s + n + null + \' $$s\';',
			'anullnullnull null');
		check('chosen in a switch',
			'var s:String = null; var n:Null<Int> = null; return (switch (s) { case null: 1; case _: 2; }) + (switch (n) { case 0: 10; case null: 20; case _: 30; });',
			'21');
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
