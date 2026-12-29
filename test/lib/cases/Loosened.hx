package cases;

import Corpus.Check;

/**
 * A place whose type only its first use tells, given something else later. Haxe refuses such a program. A script goes
 * on: what the first use told may convert a value, but never refuses one.
 */
class Loosened {
	static final CENTS:String = '
			abstract Cents(Int) {
				public inline function new(v:Int) this = v;
				public function show():String return "c" + this;
			}
			abstract Name(String) {
				public inline function new(v:String) this = v;
			}
			class Plain { public function new() {} public function show():String return "p"; }
		';

	/** @param check Runs one case. */
	public static function run(check:Check):Void {
		check('a text after an abstract in a list', 'var l = []; l.push(new Cents(6)); l.push("x"); return l[0].show() + l[1];', 'c6x', '', CENTS);
		check('an object after an abstract in a list, walked', 'var l = []; l.push(new Cents(6)); l.push(new Plain()); var s = ""; for (x in l) s += x.show(); return s;', 'c6p', '', CENTS);
		check('a list after an abstract in a list', 'var l = []; l.push(new Cents(6)); l.push([1, 2]); return l[1].length;', '2', '', CENTS);
		check('a text after an abstract in a map', 'var m = new Map(); m["a"] = new Cents(1); m["b"] = "x"; return m["a"].show() + m["b"];', 'c1x', '', CENTS);
		check('a fraction after an abstract in a map', 'var m = new Map(); m["a"] = new Cents(1); m["b"] = 1.5; return m["b"] + 1;', '2.5', '', CENTS);
		check('a text after an abstract in a field', 'var o = {v: null}; o.v = new Cents(1); o.v = "x"; return o.v;', 'x', '', CENTS);
		check('an object after an abstract in a field', 'var o = {v: null}; o.v = new Cents(1); o.v = new Plain(); return o.v.show();', 'p', '', CENTS);
		check('a text after an abstract as an argument', 'function f(v) return v; f(new Cents(6)); return f("x");', 'x', '', CENTS);
	}
}
