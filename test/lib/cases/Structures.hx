package cases;

import Corpus.Check;

/** Anonymous structures and typedefs. */
class Structures {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('object literal', 'var o = {a: 1, b: "x"}; o.a = 5; return o.b + o.a;', 'x5');
		check('object with a quoted name', 'var o = {"a-b": 3, "c": 4}; return Reflect.field(o, "a-b") + o.c;', '7');
		check('object keyword names', 'var o = {type: 1, name: "n"}; return o.type + o.name;', '1n');
		check('typedef of a structure', 'var p:Pt = {x: 1, y: 2}; return p.x + p.y;', '3', '',
			'typedef Pt = {x:Int, y:Int}');
		check('optional structure field',
			'var a:P = {x: 1}; var b:P = {x: 1, y: 5}; return (a.y == null) + "," + b.y;', 'true,5', '',
			'typedef P = {x:Int, ?y:Int}');
		check('structure with var notation', 'var a:P = {x: 1}; return a.x + "," + a.y;', '1,null', '',
			'typedef P = { var x:Int; @:optional var y:Int; }');
		check('structure with a method', 'var a:P = {f: function(n) return n * 2}; return a.f(4);', '8', '',
			'typedef P = { function f(n:Int):Int; }');
		check('extended structure', 'var a:Q = {x: 1, z: 3}; return a.x + a.z;', '4', '', '
			typedef P = {x:Int}
			typedef Q = { > P, z:Int }
		');
		check('intersection of structures', 'var a:P & {z:Int} = {x: 1, z: 3}; return a.x + a.z;', '4', '',
			'typedef P = {x:Int}');
		check('class passed where a structure is wanted', 'function f(o:{n:Int}):Int return o.n; return f(new C());',
			'8', '', 'class C { public var n = 8; public function new() {} }');
		check('nested structures', 'var o = {a: {b: {c: 3}}}; o.a.b.c++; return o.a.b.c;', '4');
		check('structure copy', 'var a = {n: 1}; var b = Reflect.copy(a); b.n = 2; return a.n + b.n * 10;', '21');
		check('array inside a structure', 'var o = {l: [1, 2]}; o.l.push(3); return o.l.length;', '3');
		check('structure with trailing comma', 'var o = {a: 1, b: 2,}; return o.a + o.b;', '3');
		check('structure in a Dynamic', 'var d:Dynamic = {a: 1}; d.b = 2; d.a++; return d.a + d.b;', '4');
		check('Dynamic with a type', 'var d:Dynamic<Int> = {a: 1, b: 2}; return d.a + d.b;', '3');
		check('DynamicAccess',
			'var d:haxe.DynamicAccess<Int> = {a: 1}; d["b"] = 5; var k = d.keys(); k.sort(Reflect.compare); return k.join("") + d["b"] + d.exists("c");',
			'ab5false');
		check('typedef of a generic', 'var l:IntList = [1, 2]; return l.length;', '2', '',
			'typedef IntList = Array<Int>;');
		check('typedef with a parameter', 'var p:Pair<Int, String> = {a: 1, b: "x"}; return p.b + p.a;', 'x1', '',
			'typedef Pair<A, B> = {a:A, b:B}');
		check('typedef of a class', 'var c = new Alias(4); return c.n + (c is C ? 1 : 0);', '5', '', '
			class C { public var n:Int; public function new(n:Int) this.n = n; }
			typedef Alias = C;
		');
		check('typedef of a function', 'var f:Op = function(a, b) return a - b; return f(5, 3);', '2', '',
			'typedef Op = Int->Int->Int;');
		check('list and text as a structure with a length',
			'return S.size([1, 2, 3]) + S.size("ab");', '5', '',
			'class S { public static function size(o:{var length(default, null):Int;}):Int return o.length; }');
		check('typedef of a number', 'var a:Count = 3; var b:Seconds = a; return b / 2 + a;', '4.5', '',
			'typedef Count = Int; typedef Seconds = Float;');
		check('null into a typedef of a number',
			'var n:Null<Int> = null; var c:Count = n; return [c, C.taken(n), C.given(n), C.read(new C())].join(",");', '0,0,0,0', '', '
			typedef Count = Int;
			class C {
				public var n:Count;
				public function new() {}
				public static function taken(c:Count):Int return c;
				public static function given(n:Null<Int>):Count return n;
				public static function read(c:C):Int return c.n;
			}
		');
	}
}
