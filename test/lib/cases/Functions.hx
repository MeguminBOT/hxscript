package cases;

import Corpus.Check;

/** Arguments, closures and functions as values. */
class Functions {
	/** A function with more arguments than HashLink hands on by itself. */
	static inline final TEN:String = 'static function ten(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int):String return \'$$a $$b $$c $$d $$e $$f $$g $$h $$i $$j\';';

	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('default argument', 'function f(a:Int, b:Int = 5):Int return a * b; return f(2) + f(2, 3);', '16');
		check('default text argument', 'function f(?a:String = "x"):String return a; return f() + f("y") + f(null);',
			'xyx');
		check('optional argument',
			'function f(a:Int, ?b:Int):String return a + "," + b; return f(1) + ";" + f(1, 2);', '1,null;1,2');
		check('optional argument skipped by type', 'return f("a", true) + f("a", 3, true);', 'anulltrue;a3true;',
			'static function f(s:String, ?n:Int, ?b:Bool):String return s + n + b + ";";');
		check('rest arguments',
			'function sum(...r:Int):Int { var s = 0; for (v in r) s += v; return s; } return sum() + sum(1) + sum(1, 2, 3);',
			'7');
		check('rest argument length and index',
			'function f(...r:String):String return r.length + r[1]; return f("a", "b", "c");', '3b');
		check('rest arguments spread',
			'function f(...r:Int):Int { var s = 0; for (v in r) s = s * 10 + v; return s; } var a = [1, 2, 3]; return f(...a);',
			'123');
		check('rest arguments of a method', 'return new R().join("-", 1, 2, 3);', '1-2-3', '',
			'class R { public function new() {} public function join(s:String, ...v:Int):String return v.toArray().join(s); }');
		check('bind',
			'function f(a:Int, b:Int, c:Int):Int return a * 100 + b * 10 + c; return f.bind(1, 2, 3)() + f.bind(1, _, 3)(5) + f.bind(_, _, 9)(1, 1);',
			'395');
		check('bind a method', 'var a = [1]; var p = a.push.bind(5); p(); p(); return a.join(",");', '1,5,5');
		check('closure keeps its variable',
			'function make():Void->Int { var n = 0; return function() return ++n; } var a = make(); var b = make(); a(); a(); return a() * 10 + b();',
			'31');
		check('two closures share a variable',
			'var n = 0; var inc = function() n++; var get = function() return n; inc(); inc(); return get();', '2');
		check('recursive local function',
			'function fib(n:Int):Int return n < 2 ? n : fib(n - 1) + fib(n - 2); return fib(12);', '144');
		check('functions that call each other', 'return even(10) + "," + odd(7);', 'true,true', '
			static function even(n:Int):Bool return n == 0 ? true : odd(n - 1);
			static function odd(n:Int):Bool return n == 0 ? false : even(n - 1);
		');
		check('function returning a function',
			'var add = function(a:Int) return function(b:Int) return a + b; return add(3)(4);', '7');
		check('arrow functions',
			'var a = x -> x + 1; var b = (x:Int, y:Int) -> x * y; var c = () -> 7; return a(1) + b(2, 3) + c();', '15');
		check('immediately called function', 'return (function(a:Int) return a * 2)(21);', '42');
		check('function stored in an object', 'var o = {f: function(a:Int):Int return a + 1}; return o.f(1);', '2');
		check('function stored in a map', 'var m = ["d" => function(a:Int):Int return a * 2]; return m["d"](4);', '8');
		check('function stored in an array',
			'var a = [function() return 1, function() return 2]; return a[0]() + a[1]() * 10;', '21');
		check('static function as a value', 'var f = twice; return f(4) + [1, 2].map(twice).join("");', '824',
			'static function twice(a:Int):Int return a * 2;');
		check('method as a value keeps its object',
			'var c = new C(5); var f = c.get; c = new C(6); return f() * 10 + c.get();', '56', '',
			'class C { var n:Int; public function new(n:Int) this.n = n; public function get():Int return n; }');
		check('dynamic method replaced',
			'var c = new C(); var a = c.f(); c.f = function() return "new"; return a + c.f();', 'oldnew', '',
			'class C { public function new() {} public dynamic function f():String return "old"; }');
		check('static dynamic function replaced', 'var a = f(); f = function() return "new"; return a + f();',
			'oldnew', 'static dynamic function f():String return "old";');
		check('function compared with itself', 'var f = twice; return Reflect.compareMethods(f, twice);', 'true',
			'static function twice(a:Int):Int return a * 2;');
		check('method compared with itself', 'var c = new C(); return Reflect.compareMethods(c.f, c.f);', 'true', '',
			'class C { public function new() {} public function f():Void {} }');
		check('function called with callMethod', 'return Reflect.callMethod(null, twice, [21]);', '42',
			'static function twice(a:Int):Int return a * 2;');
		check('var args',
			'var f = Reflect.makeVarArgs(function(a:Array<Dynamic>):Dynamic return a.length); return f(1, 2, 3);', '3');
		check('null function check', 'var f:Void->Void = null; return f == null;', 'true');
		check('local function with type parameters', 'function id<T>(v:T):T return v; return id(3) + id("x");', '3x');
		check('generic static function', 'return first([3, 4]) + first(["x"]);', '3x',
			'static function first<T>(a:Array<T>):T return a[0];');
		check('function typed argument',
			'function apply(f:Int->Int, n:Int):Int return f(f(n)); return apply(function(x) return x * 3, 2);', '18');
		check('named function type',
			'var f:(count:Int, name:String) -> String = function(c, n) return n + c; return f(2, "a");', 'a2');
		check('optional in a function type',
			'var f:(a:Int, ?b:Int) -> Int = function(a, ?b) return b == null ? a : a + b; return f(1) * 10 + f(1, 2);',
			'13');
		check('inline function', 'return sq(3) + sq(4);', '25', 'static inline function sq(a:Int):Int return a * a;');
		check('void function used as a value', 'var n = 0; var f:Void->Void = function() { n = 5; }; f(); return n;',
			'5');
		check('argument reassigned', 'function f(a:Int):Int { a += 5; return a; } var b = 1; return f(b) * 10 + b;',
			'61');
		check('default argument from a constant', 'function f(a:Int = LIMIT):Int return a; return f() + f(1);', '41',
			'static inline final LIMIT = 40;');
		check('position argument filled in', 'return where();', 'run:world.T:true',
			'static function where(?p:haxe.PosInfos):String return p == null ? "nowhere" : p.methodName + ":" + p.className + ":" + (p.lineNumber > 0);');
		check('a Dynamic value where another type is declared',
			'var d:Dynamic = 5; var o:Dynamic = {v: 7}; return s(d) + s(o.v) + pick(d) + pick(d, 3) + s(give()) + s(cast 4);',
			'(5)(7)5/null5/3(6)(4)',
			'static function s(v:String):String return "(" + v + ")";\n\tstatic function pick(?a:String, ?n:Int):String return a + "/" + n;\n\tstatic function give():String { var d:Dynamic = 6; return d; }');
		check('position argument after an optional one', 'return at() + "," + at(5);', '1:run,5:run',
			'static function at(n:Int = 1, ?p:haxe.PosInfos):String return n + ":" + (p == null ? "nowhere" : p.methodName);');
		check('position argument handed on', 'return outer();', 'run,outer',
			'static function where(?p:haxe.PosInfos):String return p == null ? "nowhere" : p.methodName;\n\tstatic function outer(?p:haxe.PosInfos):String return where(p) + "," + where();');
		check('position argument of a host function',
			'return at() + "," + HostActor.where({fileName: "f", lineNumber: 1, className: "c", methodName: "m"});',
			'at,m', 'static function at():String return HostActor.where();');
		check('deep recursion', 'function d(n:Int):Int return n == 0 ? 0 : 1 + d(n - 1); return d(500);', '500');
		check('local function before its use',
			'var f:Int->Int = null; f = function(n:Int):Int return n <= 1 ? 1 : n * f(n - 1); return f(5);', '120');
		check('static local variable', 'return count() * 100 + count() * 10 + count();', '123',
			'static function count():Int { static var n = 0; n++; return n; }');
		check('static locals of two functions', 'return a() + b() + a();', '44',
			'static function a():Int { static var n = 10; return ++n; }\n\tstatic function b():Int { static var n = 20; return ++n; }');
		check('static local shared by instances', 'return new C().next() + new C().next() * 10;', '21', '',
			'class C { public function new() {} public function next():Int { static var n:Int = 0; n += 1; return n; } }');
		check('static final local', 'return at(1) + at(2);', '5',
			'static function at(i:Int):Int { static final list = [1, 2, 3]; return list[i]; }');
		check('rest argument by its type',
			'function f(r:haxe.Rest<Int>):Int { var s = 0; for (v in r) s += v; return s * 10 + r.length; } return f(1, 2, 3) + f();',
			'63');
		check('argument of any iterable',
			'function sum(it:Iterable<Int>):Int { var s = 0; for (v in it) s += v; return s; } var l = new List<Int>(); l.add(4); return sum([1, 2]) + sum(l) + sum([5 => 6]);',
			'13');
		check('argument of any iterator',
			'function sum(it:Iterator<Int>):Int { var s = 0; for (v in it) s += v; return s; } return sum([1, 2].iterator()) + sum(0...4);',
			'9');
		check('local of the caller', 'return new L().a();', '6', '',
			'class L { var x:Int = 1; public function new() {} public function a():Int { var x = 5; return b() + x; } function b():Int return x; }');
		check('return inside the block of an arrow function',
			'var f = (x:Int) -> { if (x > 2) return "big"; var y = x + 1; return "small" + y; }; return f(5) + f(1);', 'bigsmall2');
		check('rest arguments of a method that is overridden', 'var a:A = new B(); return [a.f(1), a.f(1, 2, 3), new A().f(4, 5), a.f(6, ...[7, 8])].join(" ");', 'BA10 BA122/3 A41 BA627/8', '', '
			class A { public function new() {} public function f(a:Int, ...r:Int):String return "A" + a + r.length; }
			class B extends A { override public function f(a:Int, ...r:Int):String return "B" + super.f(a, ...r) + r.toArray().join("/"); }
		');
		check('ten arguments, a function nobody knows the type of', 'var f:Dynamic = ten; return f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);', '1 2 3 4 5 6 7 8 9 10', TEN);
		check('ten arguments, called through Reflect', 'return Reflect.callMethod(null, ten, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);', '1 2 3 4 5 6 7 8 9 10', TEN);
		check('ten arguments, an object made through Type',
			'var o:Wide = Type.createInstance(Wide, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]); return o.sum;', '55', '',
			'class Wide { public var sum:Int; public function new(a:Int, b:Int, c:Int, d:Int, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int) sum = a + b + c + d + e + f + g + h + i + j; }');
		check('ten arguments, called by the host', 'return HostWide.through(ten) + "|" + HostWide.through((a, b, c, d, e, f, g, h, i, j) -> \'$$j $$a\');',
			'1 2 3 4 5 6 7 8 9 10|10 1', TEN);
		check('twelve arguments for the host, through Reflect', 'return Reflect.callMethod(null, HostWide.sum, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);', '650');
	}
}
