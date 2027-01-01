package cases;

import Corpus.Check;

/** Throwing and catching, by type and through calls. */
class Exceptions {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('throw text', 'try { throw "a"; } catch (e:String) return e + "!"; return "no";', 'a!');
		check('throw a number', 'try { throw 5; } catch (e:Int) return e + 1; return 0;', '6');
		check('throw an object', 'try { throw {code: 3}; } catch (e:Dynamic) return e.code; return 0;', '3');
		check('throw a class', 'try { throw new Err("bad"); } catch (e:Err) return e.m; return "no";', 'bad', '',
			'class Err { public var m:String; public function new(m:String) this.m = m; }');
		check('throw an enum',
			'try { throw NotFound("x"); } catch (e:Err) return switch (e) { case NotFound(s): s; case Other: "o"; }; return "no";',
			'x', '', 'enum Err { NotFound(s:String); Other; }');
		check('catch by type in order',
			'function f(v:Dynamic):String { try throw v catch (e:Int) return "i" catch (e:String) return "s" catch (e:Dynamic) return "d"; } return f(1) + f("a") + f([1]);',
			'isd');
		check('catch a subclass by its base', 'try { throw new B(); } catch (e:A) return e.id(); return "no";', 'b',
			'', '
			class A { public function new() {} public function id():String return "a"; }
			class B extends A { override public function id():String return "b"; }
		');
		check('catch by interface', 'try { throw new C(); } catch (e:I) return e.id(); return "no";', 'c', '', '
			interface I { function id():String; }
			class C implements I { public function new() {} public function id():String return "c"; }
		');
		check('unmatched catch passes on',
			'try { try { throw "x"; } catch (e:Int) { return "wrong"; } } catch (e:String) return "outer " + e; return "no";',
			'outer x');
		check('rethrow',
			'try { try { throw "x"; } catch (e:String) { throw e + "y"; } } catch (e:String) return e; return "no";',
			'xy');
		check('throw through functions',
			'function a() throw "deep"; function b() a(); try b() catch (e:String) return e; return "no";', 'deep');
		check('haxe.Exception',
			'try { throw new haxe.Exception("m"); } catch (e:haxe.Exception) return e.message; return "no";', 'm');
		check('haxe.Exception with a cause',
			'try { throw new haxe.Exception("m", new haxe.Exception("p")); } catch (e:haxe.Exception) return e.message + e.previous.message; return "no";',
			'mp');
		check('own exception class',
			'try { throw new MyErr("m", 4); } catch (e:MyErr) return e.message + e.code; return "no";', 'm4', '',
			'class MyErr extends haxe.Exception { public var code:Int; public function new(m:String, c:Int) { super(m); code = c; } }');
		check('own exception caught as haxe.Exception',
			'try { throw new MyErr("m"); } catch (e:haxe.Exception) return (e is MyErr) + e.message; return "no";',
			'truem', '', 'class MyErr extends haxe.Exception {}');
		check('own exception with a text and a cause',
			'try { try throw new Lost("a") catch (e:haxe.Exception) throw new Lost("b", e); } catch (e:Lost) return e.message + e.previous.message + "|" + e.toString() + "|" + Std.string(e) + "|" + e.details().indexOf("Lost: b") + (e.stack != null); return "no";',
			'ba|Lost: b|Lost: b|-1true', '',
			'class Lost extends haxe.Exception { public function new(m:String, ?p:haxe.Exception) super(m, p); override public function toString():String return "Lost: " + message; }');
		check('own exceptions caught in order',
			'function f(k:Int):String { try { if (k == 0) throw new Low("l"); if (k == 1) throw new High("h"); throw "t"; } catch (e:Low) return "low" catch (e:High) return "high" catch (e:String) return "text"; } return [for (k in 0...3) f(k)].join(",");',
			'low,high,text', '', '
			class High extends haxe.Exception {}
			class Low extends High {}
		');
		check('own exception caught without a type',
			'try { throw new MyErr("m"); } catch (e) return e.message + (e is MyErr); return "no";', 'mtrue', '',
			'class MyErr extends haxe.Exception {}');
		check('own exception through a call of the host',
			'try { [1].map(function(n:Int):Int { throw new MyErr("m" + n); }); } catch (e:MyErr) return e.message + e.code; return "no";',
			'm17', '', 'class MyErr extends haxe.Exception { public var code:Int = 7; }');
		check('own exception kept and thrown later',
			'var kept = new MyErr("k"); kept.note = "n"; try { throw kept; } catch (e:MyErr) return (e == kept) + e.note; return "no";',
			'truen', '', 'class MyErr extends haxe.Exception { public var note:String; }');
		check('text caught as haxe.Exception',
			'try { throw "t"; } catch (e:haxe.Exception) return e.message; return "no";', 't');
		check('untyped catch', 'try { throw "t"; } catch (e) return e.message; return "no";', 't');
		check('exception text',
			'try { throw new haxe.Exception("m"); } catch (e:Dynamic) return "" + e; return "no";', 'm');
		check('ValueException', 'try { throw 5; } catch (e:haxe.ValueException) return e.value; return "no";', '5');
		check('throw in a constructor', 'try { new C(); } catch (e:String) return e + C.made; return "no";', 'c1', '',
			'class C { public static var made = 0; public function new() { made++; throw "c"; } }');
		check('throw as an expression',
			'function f(n:Null<Int>):Int return n ?? throw "none"; return try f(null) catch (e:String) -1;', '-1');
		check('throw in a switch arm',
			'function f(n:Int):Int return switch (n) { case 1: 1; default: throw "bad" + n; }; return try "" + f(2) catch (e:String) e;',
			'bad2');
		check('state after a caught error',
			'var n = 0; try { n = 1; throw "x"; n = 2; } catch (e:Dynamic) { n += 10; } return n;', '11');
		check('nested try in a loop',
			'var s = ""; for (i in 0...3) try { if (i == 1) throw i; s += i; } catch (e:Int) s += "e"; return s;',
			'0e2');
		check('null field error is caught',
			'var o:C = null; try { o.n = 3; return "no"; } catch (e:Dynamic) return "caught";', 'caught', '',
			'class C { public var n = 1; public function new() {} }');
		check('null call error is caught',
			'var o:C = null; try { o.f(); return "no"; } catch (e:Dynamic) return "caught";', 'caught', '',
			'class C { public function new() {} public function f():Void {} }');
		check('exception from a sort callback',
			'try { [2, 1].sort(function(a, b) throw "s"); } catch (e:String) return e; return "no";', 's');
		check('exception from a map callback',
			'try { [1].map(function(a) { if (a == 1) throw "m"; return a; }); } catch (e:String) return e; return "no";',
			'm');
		check('NotImplementedException',
			'try { throw new haxe.exceptions.NotImplementedException(); } catch (e:haxe.Exception) return e.message; return "no";',
			'Not implemented');
		check('a method failing 300 times, each caught',
			'var o = new Other(); for (i in 0...300) try { o.f(); } catch (e:Dynamic) {} return o.n + o.fine();',
			'300fine', '', '
			class Other { public var n:Int = 0; public function new() {} public function f():Void { n++; throw "x"; } public function fine():String return "fine"; }
		');
		check('a static of another class failing 300 times, each caught',
			'for (i in 0...300) try { Other.f(); } catch (e:Dynamic) {} return Other.n + Other.fine();', '300fine',
			'', '
			class Other { public static var n:Int = 0; public static function f():Void { n++; throw "x"; } public static function fine():String return "fine"; }
		');
		check('a failed call back into the caller, caught in between', 'return new A().f();', 'mine', '', '
			class A { public function new() {} public function f():String { var own = "mine"; new B().run(this); return own; } public function g():Void { var own = "other"; throw own; } }
			class B { public function new() {} public function run(a:A):Void { try { a.g(); } catch (e:Dynamic) {} } }
		');
		check('a closure failing inside another class, which catches it',
			'var own = "mine"; var e = B.tries(function() { var own = "other"; throw own; }); return own + e;',
			'mineother', '', '
			class B { public static function tries(f:Void->Void):String { try { f(); } catch (e:String) { return e; } return "none"; } }
		');
		check('a closure failing inside the host, which catches it',
			'var own = "mine"; var e = HostActor.tries(function() { var own = "other"; throw own; }); return own + e;',
			'mineother');
		check('a closure failing 300 times inside the host',
			'var n = 0; for (i in 0...300) HostActor.tries(function() { n++; throw "x"; }); return n;', '300');
		check('a variable written before the throw', 'var r = ""; var a = 0; try { a = 1; throw "x"; } catch (e:String) { r = e + a; } a++; return r + a;', 'x12');
		check('thrown again as something else',
			'var r = ""; try { try { throw 1; } catch (e:Int) { r += "a"; throw "b"; } } catch (e:String) { r += e; } return r;', 'ab');
	}
}
