package cases;

import Corpus.Check;

/**
 * The word null where a number or a truth value goes, which Haxe refuses. A script takes it: a place whose type is found
 * out keeps it, one whose type is written has 0 or false, and so has what a list or a map gets with `=`. What a function of a list or
 * of a map is given it keeps.
 */
class WordNull {
	/** @param check Runs one case. */
	public static function run(check:Check):Void {
		check('in variables', 'var n = 4; n = null; var f = 1.5; f = null; var b = true; b = null; return "" + n + f + b;', 'nullnullnull');
		check('in a variable from a call', 'var n = Std.int(1.5); n = null; var k = "abc".length; k = null; var z = 1 + 2; z = null; return "" + n + k + z;', 'nullnullnull');
		check('in statics', 'kept = null; share = null; isOn = null; return "" + kept + share + isOn;', 'nullnullnull', 'static var kept = 5; static var share = 1.5; static var isOn = true;');
		check('in fields', 'var o = new Has(); o.own = null; o.pair.n = null; o.pair.b = null; return "" + o.own + o.pair.n + o.pair.b;', 'nullnullnull', '',
			'class Has { public var own = 3; public var pair = {n: 1, b: true}; public function new() {} }');
		check('into a list', 'var l = [1, 2]; l.push(null); l[0] = null; l.unshift(null); l.insert(1, null); return Std.string(l);', '[null,null,null,2,null]');
		check('into a list of a class', 'list.push(null); list[0] = null; var o = new Has(); o.some.push(null); o.some[0] = null; return Std.string(list) + o.some;', '[null,2,null][null,null]',
			'static var list = [1, 2];', 'class Has { public var some = [1.5]; public function new() {} }');
		check('into lists of fractions and of truth values', 'var q = [1.5, 2]; q.push(null); var r = [true]; r.push(null); r[0] = null; return Std.string(q) + r;', '[1.5,2,null][null,null]');
		check('into a list of lists', 'var l = [[1]]; l[0].push(null); l.push([null, 1]); l[0][0] = null; return Std.string(l);', '[[null,null],[null,1]]');
		check('into a list that says nothing', 'var l = []; l.push(1); l.push(null); return Std.string(l);', '[1,null]');
		check('into what a function of a list makes', 'var l = [1, 2]; var c = l.copy(); c.push(null); var d = l.concat([null]); var g = l.map(x -> x + 1); g.push(null); var h = l.filter(x -> x > 1); h.push(null); var m = [for (i in 0...2) i]; m.push(null); return Std.string([c, d, g, h, m]);',
			'[[1,2,null],[1,2,null],[2,3,null],[2,null],[0,1,null]]');
		check('in what is joined to a list', 'var l = [1, 2]; var t:Array<Int> = [1]; return Std.string([l.concat([null]), t.concat([null, 3]), [1, 2].map(x -> x + 1).concat([null]), [4].concat([null])]);',
			'[[1,2,null],[1,null,3],[2,3,null],[4,null]]');
		check('into a list that is made in place of another', 'var l = [1, 2]; var g = l.map(x -> x + 1); g.push(null); var m = g; m.push(null); return Std.string(g) + (m == g) + g.length;', '[2,3,null,null]true4');
		check('into a map', 'var m = ["x" => 1]; m["y"] = null; m.set("z", null); return "" + m["y"] + m["z"] + m.exists("y") + m.exists("z");', 'nullnulltruetrue');
		check('for an argument with a value of its own', 'function sum(a:Int, b = 2) return a + b; return sum(1, null);', '3');
		check('for an argument with a type', 'function f(a:Int, b:Bool, ?c:Int = 3):String return a + " " + b + " " + c; return f(null, null, null);', '0 false 3');
		check('as an answer', 'return gives() + 1;', '1', 'static function gives():Int return null;');
		check('in variables with a type', 'var x:Int = null; var y:Int = 3; y = null; var z:Bool = null; return "" + x + y + z;', '00false');
		check('in statics and fields with a type', 'n = null; var o = new Has(); o.i = null; o.b = null; return "" + n + o.i + o.b;', '00false', 'static var n:Int = 5;',
			'class Has { public var i:Int = 4; public var b:Bool = true; public function new() {} }');
		check('into a list with a type', 'var l:Array<Int> = [1, 2]; l.push(null); l[0] = null; l.insert(0, null); l.unshift(null); return Std.string(l);', '[null,null,0,2,null]');
		check('in a literal of a list with a type', 'var l:Array<Int> = [null, 2]; var q:Array<Float> = [null]; var r:Array<Bool> = [null]; return Std.string(l) + q + r;', '[0,2][0][false]');
		check('into a list a function with a type makes', 'var l = made(4); l.push(null); l[0] = null; return Std.string(l);', '[0,2,null]', 'static function made(n:Int):Array<Int> return [n, 2];');
		check('into a map with a type', 'var m:Map<String, Int> = ["a" => null]; m["b"] = null; m.set("c", null); return "" + m["a"] + m["b"] + m["c"];', '00null');
		check('into a structure with a type', 'var o:{n:Int} = {n: null}; var s = "" + o.n; o.n = 4; o.n = null; return s + o.n;', '00');
		check('into a list of the library', 'var l = new List<Int>(); l.add(null); return l.first() == null;', 'true');
		check('compared with an argument of a function for a list',
			'var l:Array<Int> = [1, 2]; l.push(null); return Std.string([l.map(x -> x == null ? -1 : x), l.filter(x -> x != null)]) + Lambda.exists(l, x -> null == x);',
			'[[1,2,-1],[1,2]]true');
		check('compared with an argument of a function that sorts',
			'var l:Array<Int> = [2, 1]; l.push(null); l.sort((a, b) -> a == null ? 1 : b == null ? -1 : a - b); return Std.string(l);', '[1,2,null]');
		check('matched with an argument of a function for a list',
			'var l:Array<Float> = [0.5]; l.push(null); return l.map(x -> switch (x) { case null: "none"; case _: "some"; }).join(",");', 'some,none');
		check('compared with an argument of a function for what has a type parameter',
			'var s = ""; new Line<Int>(gone).each(x -> s += x == null ? "none" : "some"); new Line<Int>(gone).each(x -> s += x); return s;', 'none0',
			'static var gone:Null<Int> = null;',
			'class Line<T> { var all:Array<T>; public function new(v:T) all = [v]; public function each(f:T->Void):Void for (v in all) f(v); }');
	}
}
