package cases;

import Corpus.Check;

/** Properties with accessors, on instances and statics. */
class Properties {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('getter and setter', 'var c = new C(); c.v = 4; c.v += 3; return c.v + ":" + c.sets;', '7:2', '', '
			class C { public var sets = 0; var k = 0; public var v(get, set):Int; public function new() {} function get_v():Int return k; function set_v(n:Int):Int { sets++; return k = n; } }
		');
		check('stored property with a setter', 'var c = new C(); c.v = 4; return c.v;', '8', '',
			'class C { public var v(default, set):Int = 1; public function new() {} function set_v(n:Int):Int return v = n * 2; }');
		check('read only property', 'var c = new C(); c.bump(); return c.v;', '2', '',
			'class C { public var v(default, null):Int = 1; public function new() {} public function bump():Void v++; }');
		check('computed property', 'return new C().area;', '12', '',
			'class C { public var w = 3; public var h = 4; public var area(get, never):Int; public function new() {} function get_area():Int return w * h; }');
		check('static property', 'C.v = 5; return C.v + C.v;', '12', '', '
			class C { static var k = 0; public static var v(get, set):Int; static function get_v():Int return k; static function set_v(n:Int):Int return k = n + 1; }
		');
		check('static stored property with a setter', 'C.v = 5; return C.v;', '6', '',
			'class C { public static var v(default, set):Int = 1; static function set_v(n:Int):Int return v = n + 1; }');
		check('setter value of an assignment', 'var c = new C(); var r = c.v = 5; return r + "," + c.v;', '10,10', '',
			'class C { public var v(default, set):Int = 0; public function new() {} function set_v(n:Int):Int { v = n * 2; return v; } }');
		check('post increment on a property', 'var c = new C(); var r = c.v++; return r + "," + c.v;', '1,2', '',
			'class C { public var v(default, set):Int = 1; public function new() {} function set_v(n:Int):Int return v = n; }');
		check('property overridden in a subclass', 'var a:A = new B(); a.v = 3; return a.v;', '40', '', '
			class A { public var v(get, set):Int; var k = 0; public function new() {} function get_v():Int return k; function set_v(n:Int):Int return k = n; }
			class B extends A { override function get_v():Int return super.get_v() * 10; override function set_v(n:Int):Int return super.set_v(n + 1); }
		');
		check('property inside its class goes through the accessor', 'return new C().run();', '12', '',
			'class C { public var v(get, never):Int; public function new() {} function get_v():Int return 6; public function run():Int return v + this.v; }');
		check('isVar property', 'var c = new C(); c.v = 3; return c.v;', '6', '', '
			class C { @:isVar public var v(get, set):Int = 1; public function new() {} function get_v():Int return v * 2; function set_v(n:Int):Int return v = n; }
		');
		check('property holding an array', 'var c = new C(); c.l.push(3); c.l[0]++; return c.l.join(",");', '2,3', '',
			'class C { public var l(default, null):Array<Int> = [1]; public function new() {} }');
		check('property reached by Reflect',
			'var c = new C(); Reflect.setProperty(c, "v", 4); return Reflect.getProperty(c, "v");', '5', '', '
			class C { public var v(get, set):Int; var k = 0; public function new() {} function get_v():Int return k + 1; function set_v(n:Int):Int return k = n; }
		');
		check('bypassAccessor', 'var c = new C(); @:bypassAccessor c.v = 4; return c.v;', '4', '',
			'class C { public var v(default, set):Int = 0; public function new() {} function set_v(n:Int):Int return v = n * 100; }');
		check('a getter that failed once answers the next time',
			'var c = new C(); try { c.both(); } catch (e:String) {} return c.both() + c.v;', '10', '', '
			class C { public var v(get, never):Int; var failed:Bool = false; public function new() {} function get_v():Int { if (!failed) { failed = true; throw "once"; } return 5; } public function both():Int return v; }
		');
		check('a setter that failed once stores the next time',
			'var c = new C(); try { c.put(1); } catch (e:String) {} c.put(2); return c.v;', '20', '', '
			class C { public var v(default, set):Int = 0; var failed:Bool = false; public function new() {} function set_v(n:Int):Int { if (!failed) { failed = true; throw "once"; } return v = n * 10; } public function put(n:Int):Void v = n; }
		');
		check('??= on a property that holds null', 'var c = new C(null); var r = c.v ??= 7; return r + ":" + c.log.join(",") + ":" + c.v;', '7:get,set:7', '', '
			class C { public var log:Array<String> = []; public var v(get, set):Null<Int>; var held:Null<Int>; public function new(n:Null<Int>) held = n; function get_v():Null<Int> { log.push("get"); return held; } function set_v(n:Null<Int>):Null<Int> { log.push("set"); return held = n; } }
		');
		check('??= on a property that holds something', 'var c = new C(5); var r = c.v ??= 7; return r + ":" + c.log.join(",") + ":" + c.v;', '5:get:5', '', '
			class C { public var log:Array<String> = []; public var v(get, set):Null<Int>; var held:Null<Int>; public function new(n:Null<Int>) held = n; function get_v():Null<Int> { log.push("get"); return held; } function set_v(n:Null<Int>):Null<Int> { log.push("set"); return held = n; } }
		');
	}
}
