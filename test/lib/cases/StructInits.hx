package cases;

import Corpus.Check;

/** Classes marked `@:structInit`, whose objects are written as structures. */
class StructInits {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('object of a class written as a structure', 'var p:P = {x: 1, y: 2}; return p.x + p.y + "," + Std.isOfType(p, P) + "," + p.sum();', '3,true,3', '',
			'@:structInit class P { public var x:Int; public var y:Int; public function sum():Int return x + y; }');
		check('structure in another order than the variables', 'var s = ""; function f(n:Int):Int { s += n; return n; } var p:P = {y: f(1), x: f(2), z: f(3)}; return s + "," + p.x + p.y + p.z;', '123,213', '',
			'@:structInit class P { public var x:Int; public var y:Int; public var z:Int; }');
		check('structure for a class with a constructor of its own', 'var p:P = {y: 3, x: 2}; return p.x + "," + p.y;', '20,3', '',
			'@:structInit class P { public var x:Int; public var y:Int; public function new(x:Int, y:Int) { this.x = x * 10; this.y = y; } }');
		check('defaults of a constructor a structure leaves out', 'var a:P = {}; var b:P = {y: "q"}; var c:P = {x: 5}; return a.x + a.y + b.x + b.y + c.x + c.y;', '7d7q5d', '',
			'@:structInit class P { public var x:Int; public var y:String; public function new(x:Int = 7, y:String = "d") { this.x = x; this.y = y; } }');
		check('first values a structure leaves out', 'var a:P = {y: 2}; var b:P = {x: 5, y: 3}; return a.x + "," + a.y + "," + b.x + "," + b.y + "," + a.l.length;', '100,2,5,3,2', '',
			'@:structInit class P { public var x:Int = 100; public var y:Int; public var l:Array<Int> = [1, 2]; }');
		check('variables marked optional', 'var a:P = {n: "a"}; var b:P = {n: "b", s: "t"}; return a.n + "," + (a.s == null) + "," + b.n + "," + b.s;', 'a,true,b,t', '',
			'@:structInit class P { public var n:String; @:optional public var s:String; }');
		check('final variables', 'var p:P = {name: "n"}; return p.name + p.fixed;', 'nset', '',
			'@:structInit class P { public final name:String; public final fixed = "set"; }');
		check('property without storage is none of them', 'var p:P = {full: "John Smith"}; return p.first + "," + p.full.length;', 'John,10', '',
			'@:structInit class P { public var full:String; public var first(get, never):String; function get_first():String return full.split(" ")[0]; }');
		check('class above with variables of its own', 'var b:B = {x: 1, y: 2.5}; return b.x + "," + b.y + "," + b.both();', '1,2.5,3.5', '', '
			@:structInit class A { public var x:Int; }
			@:structInit class B extends A { public var y:Float; public function both():Float return x + y; }
		');
		check('classes that add nothing', 'var c:C = {n: 4, s: "t"}; return c.s + c.n + Std.isOfType(c, A);', 't4true', '', '
			@:structInit class A { public final s:String; public final n:Int; }
			@:structInit class B extends A {}
			@:structInit class C extends B {}
		');
		check('structure as an argument', 'function f(p:P):Int return p.x; return f({x: 3}) + C.of({x: 4}) + new C({x: 5}).n;', '12', '', '
			@:structInit class P { public var x:Int; }
			class C { public var n:Int; public function new(p:P) n = p.x; public static function of(p:P):Int return p.x; }
		');
		check('structure as a result', 'return "" + C.make(3).x + C.other(true).x + C.other(false).x;', '312', '', '
			@:structInit class P { public var x:Int; }
			class C { public static function make(n:Int):P return {x: n}; public static function other(b:Bool):P { if (b) return {x: 1}; return {x: 2}; } }
		');
		check('structures in a list', 'var l:Array<P> = [{x: 1}, {x: 2}]; l.push({x: 3}); l[0] = {x: 9}; return [for (p in l) p.twice()].join(",");', '18,4,6', '',
			'@:structInit class P { public var x:Int; public function twice():Int return x * 2; }');
		check('structures in a map', 'var m:Map<String, P> = ["a" => {x: 1}]; m.set("b", {x: 2}); return m["a"].twice() + m["b"].twice();', '6', '',
			'@:structInit class P { public var x:Int; public function twice():Int return x * 2; }');
		check('structure within a structure', 'var o:O = {name: "o", at: {x: 1, y: 2}}; return o.name + o.at.sum();', 'o3', '', '
			@:structInit class P { public var x:Int; public var y:Int; public function sum():Int return x + y; }
			@:structInit class O { public var name:String; public var at:P; }
		');
		check('structure in a field of a structure', 'var o:{p:P, n:Int} = {p: {x: 1}, n: 2}; o.p = {x: 5}; return o.p.twice() + o.n;', '12', '',
			'@:structInit class P { public var x:Int; public function twice():Int return x * 2; }');
		check('structure by a condition', 'var f = true; var a:P = f ? {x: 1} : {x: 2}; var b:P = if (!f) {x: 1} else {x: 2}; var c:P = switch (a.x) { case 1: {x: 7}; case _: {x: 8}; }; return "" + a.twice() + b.twice() + c.twice();', '2414', '',
			'@:structInit class P { public var x:Int; public function twice():Int return x * 2; }');
		check('structure put into a variable and a static', 'var c = new C(); c.p = {x: 1}; C.all = {x: 2}; return c.p.twice() + C.all.twice() + C.first.twice() + c.own.twice();', '20', '', '
			@:structInit class P { public var x:Int; public function twice():Int return x * 2; }
			class C { public var p:P; public var own:P = {x: 4}; public static var all:P; public static var first:P = {x: 3}; public function new() {} }
		');
		check('structure with a written type', 'return ({x: 2} : P).twice() + ({x: 3} : P).x;', '7', '',
			'@:structInit class P { public var x:Int; public function twice():Int return x * 2; }');
		check('structure under another name of the class', 'var a:Q = {x: 2}; var b:Null<P> = {x: 3}; return a.twice() + b.twice();', '10', '', '
			@:structInit class P { public var x:Int; public function twice():Int return x * 2; }
			typedef Q = P;
		');
		check('values take the types of the variables', 'var p:P = {l: [1, 2], f: 3, e: B(1), g: n -> n + 1, m: ["a" => 1]}; p.l.push(2.5); return p.l.length + "," + p.f / 2 + "," + p.e.getIndex() + "," + p.g(1) + "," + p.m["a"];', '3,1.5,1,2,1', '', '
			enum E { A; B(n:Int); }
			@:structInit class P { public var l:Array<Float>; public var f:Float; public var e:E; public var g:Int->Int; public var m:Map<String, Int>; }
		');
		check('class with a type parameter', 'var a:P<Int> = {v: 1, name: "i"}; var b:P<String> = {name: "s", v: "t"}; return a.v + a.name + b.get() + b.name;', '1its', '',
			'@:structInit class P<T> { public var v:T; public var name:String; public function get():T return v; }');
		check('class that implements an interface', 'var p:P = {x: 4}; var i:I = p; return i.get();', '4', '', '
			interface I { public function get():Int; }
			@:structInit class P implements I { public var x:Int; public function get():Int return x; }
		');
		check('variables that are not public', 'var p:P = {a: 1, b: 2}; return p.sum();', '3', '',
			'@:structInit class P { var a:Int; private var b:Int; public function sum():Int return a + b; }');
		check('made with new as well', 'var p = new P(1, 2); var q:P = {x: 3, y: 4}; return p.x + p.y + q.x + q.y;', '10', '',
			'@:structInit class P { public var x:Int; public var y:Int; public function new(x:Int, y:Int) { this.x = x; this.y = y; } }');
		check('statics are none of its variables', 'var p:P = {x: 1}; return P.count + "," + p.x + "," + P.count;', '1,1,1', '',
			'@:structInit class P { public static var count:Int = 0; public var x:Int; public function new(x:Int) { this.x = x; count++; } }');
	}
}
