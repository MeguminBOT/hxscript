package cases;

import Corpus.Check;

/** Loops, jumps, scopes and switches as statements. */
class Flow {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('break in a switch leaves the loop',
			'var s = 0; for (i in 0...10) { switch (i) { case 3: break; default: s += i; } } return s;', '3');
		check('continue in a switch',
			'var s = 0; for (i in 0...5) { switch (i) { case 2: continue; default: } s += i; } return s;', '8');
		check('do while runs once', 'var n = 0; do n++ while (n > 5); return n;', '1');
		check('continue in a do while',
			'var n = 0; var s = 0; do { n++; if (n == 2) continue; s += n; } while (n < 4); return s;', '8');
		check('continue in a do while whose condition does something',
			'var n = 0; var rounds = 0; do { rounds++; if (rounds > 50) return "never ends"; if (rounds > 1) continue; n += 10; } while ((n = n + 1) < 14); return n + ":" + rounds;',
			'14:4');
		check('continue in a do while inside another one',
			'var s = ""; var i = 0; do { i++; var j = 0; do { j++; if (j == 2) continue; if (j > 50) return "never ends"; s += i + "" + j + " "; } while (j < 3); if (i == 2) continue; s += "| "; } while (i < 3); return s + "end";',
			'11 13 | 21 23 31 33 | end');
		check('nested loops with break',
			'var n = 0; for (i in 0...3) for (j in 0...3) { if (j == 2) break; n += i * 3 + j; } return n;', '21');
		check('return out of nested loops',
			'for (i in 0...5) for (j in 0...5) if (i * j == 6) return i + ":" + j; return "none";', '2:3');
		check('range bounds evaluated once', 'var n = 3; var c = 0; for (i in 0...n) { n = 10; c++; } return c;', '3');
		check('range loop variable is a copy',
			'var s = ""; for (i in 0...3) { var j = i; j += 10; s += i; } return s;', '012');
		check('empty range', 'var c = 0; var top = 2; for (i in 5...5) c++; for (i in 5...top) c++; return c;', '0');
		check('range as a value', 'var r = 0...3; var s = 0; for (i in r) s += i; return s;', '3');
		check('own iterator', 'var s = 0; for (v in new Count(3)) s = s * 10 + v; return s;', '321', '',
			'class Count { var n:Int; public function new(n:Int) this.n = n; public function hasNext():Bool return n > 0; public function next():Int return n--; }');
		check('own iterator walked by the host',
			'var b = new Bag(3); return Lambda.array(b).join("") + Lambda.has(b, 2) + Lambda.fold(b, function(v:Int, r:Int):Int return r + v, 10);',
			'012true13', '', '
			class Steps { var at:Int = 0; var end:Int; public function new(end:Int) this.end = end; public function hasNext():Bool return at < end; public function next():Int return at++; }
			class Bag { var n:Int; public function new(n:Int) this.n = n; public function iterator():Steps return new Steps(n); }
		');
		check('own iterator that is its own iterable',
			'var s = 0; for (v in new Steps(4)) s += v; return s + Lambda.count(new Steps(5));', '11', '',
			'class Steps { var at:Int = 0; var end:Int; public function new(end:Int) this.end = end; public function iterator():Steps return this; public function hasNext():Bool return at < end; public function next():Int return at++; }');
		check('own iterable', 'var s = 0; for (v in new Bag()) s += v; return s + Lambda.count(new Bag());', '9', '',
			'class Bag { var l = [1, 2, 3]; public function new() {} public function iterator():Iterator<Int> return l.iterator(); }');
		check('own key value iterable', 'var s = ""; for (k => v in new Bag()) s += k + v; return s;', '0a1b', '', '
			class Bag { var l = ["a", "b"]; public function new() {} public function keyValueIterator():KeyValueIterator<Int, String> return l.keyValueIterator(); }
		');
		check('iterator from an object literal',
			'var i = 0; var it = {hasNext: function() return i < 3, next: function() return i++}; var s = 0; for (v in it) s += v; return s;',
			'3');
		check('loop variable captured by closures',
			'var fs = []; for (i in 0...3) fs.push(function() return i); return fs[0]() + "" + fs[1]() + fs[2]();',
			'012');
		check('local captured in a while loop',
			'var fs = []; var i = 0; while (i < 3) { var j = i; fs.push(function() return j); i++; } return fs[0]() + "" + fs[1]() + fs[2]();',
			'012');
		check('shadowing in blocks', 'var a = 1; { var a = 2; a++; } return a;', '1');
		check('shadowing in the same block', 'var a = 1; var b = a; var a = "x"; return a + b;', 'x1');
		check('if without braces and else if',
			'function f(n:Int):Int { if (n == 1) return 1 else if (n == 2) return 2 else return 3; } return f(1) * 100 + f(2) * 10 + f(3);',
			'123');
		check('early return in a void function',
			'var n = 0; function f(b:Bool):Void { if (b) return; n++; } f(true); f(false); return n;', '1');
		check('switch on text',
			'function f(s:String):Int return switch (s) { case "a" | "b": 1; case "c": 2; case _: 3; }; return f("a") + f("b") + f("c") * 10 + f("z") * 100;',
			'322');
		check('switch without a match', 'var r = 0; switch (5) { case 1: r = 1; default: } return r;', '0');
		check('unreachable code after return', 'function f():Int { return 1; return 2; } return f();', '1');
		check('throw through a loop',
			'var n = 0; try { while (true) { n++; if (n == 4) throw "x"; } } catch (e:String) {} return n;', '4');
		check('break inside try',
			'var n = 0; while (true) { try { n++; if (n > 2) break; } catch (e:Dynamic) {} } return n;', '3');
		check('continue inside try',
			'var s = 0; for (i in 0...4) { try { if (i == 2) continue; s += i; } catch (e:Dynamic) {} } return s;',
			'4');
		check('return inside try',
			'function f():Int { try { return 5; } catch (e:Dynamic) { return 6; } } return f();', '5');
	}
}
