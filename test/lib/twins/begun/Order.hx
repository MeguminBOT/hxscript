package twins.begun;

import twins.begun.Till;

/**
 * Places that begin with nothing: what is written first tells their type, whether or not that is ever run, and also through
 * another name of the same thing.
 */
class Order {
	var list = [];
	var map = new Map();
	var pair = {l: []};
	var one = null;

	static var shared = [];

	function new() {}

	function first() {
		list.push(0.25);
		map["a"] = 0.25;
		pair.l.push(0.25);
		one = 0.25;
		shared.push(0.25);
	}

	function second() {
		list.push(Till.both);
		map["b"] = Till.both;
		pair.l.push(Till.both);
		one = Till.both;
		shared.push(Till.both);
	}

	function all():String
		return "" + list + map["b"] + pair.l + one + shared;

	public static function neverRun():Void {
		Say.that({ var l = []; if (Till.no) l.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; if (Till.no) l.push(new Both(1)); l.push(0.25); l[0].show(); });
		Say.that({ var l = []; for (i in 0...0) l.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; if (Till.no) l[0] = 0.25; l[0] = Till.both; l; });
		Say.that({ var l = []; if (Till.no) l = [0.25]; l.push(Till.both); l; });
		Say.that({ var m = new Map(); if (Till.no) m["a"] = 0.25; m["b"] = Till.both; m["b"]; });
		Say.that({ var m = new Map(); if (Till.no) m.set("a", new Both(1)); m["b"] = 0.25; m["b"].show(); });
		Say.that({ var m = new Map(); if (Till.no) m = ["a" => 0.25]; m["b"] = Till.both; m["b"]; });
		Say.that({ var x = null; if (Till.no) x = 0.25; x = Till.both; x; });
		Say.that({ var x = null; if (Till.no) x = new Both(1); x = 0.25; x.show(); });
		Say.that({ var x; if (Till.no) x = 0.25; else x = Till.both; x; });
		Say.that({ var x; if (Till.no) x = new Both(1); else x = 0.25; x.show(); });
	}

	public static function runLater():Void {
		Say.that({ var l = []; var f = () -> l.push(0.25); l.push(Till.both); f(); l; });
		Say.that({ var l = []; var f = () -> l.push(new Both(1)); l.push(0.25); f(); l[0].show() + l[1].show(); });
		Say.that({ var o = new Order(); o.first(); o.second(); o.all(); });
		shared = [];
		Say.that({ var o = new Order(); o.second(); o.all(); });
		shared = [];
		Say.that({ var o = new Reversed(); o.first(); o.second(); o.all(); });
		Say.that({ var o = new Reversed(); o.second(); o.first(); o.all(); });
	}

	public static function structures():Void {
		Say.that({ var o = {l: []}; o.l.push(0.25); o.l.push(Till.both); o.l; });
		Say.that({ var o = {l: []}; if (Till.no) o.l.push(0.25); o.l.push(Till.both); o.l; });
		Say.that({ var o = {l: []}; if (Till.no) o.l.push(new Both(1)); o.l.push(0.25); o.l[0].show(); });
		Say.that({ var l = []; var o = {l: l}; o.l.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Both(1)); l.push(0.25); l[1].show(); });
		Say.that({ var o = {m: new Map()}; o.m["a"] = 0.25; o.m["b"] = Till.both; o.m["b"]; });
		Say.that({ var o = {v: null}; o.v = 0.25; o.v = Till.both; o.v; });
		Say.that({ var o = {v: null}; o.v = new Both(1); o.v = 0.25; o.v.show(); });
	}

	public static function byAnotherName():Void {
		Say.that({ var l = []; var k = l.copy(); k.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; var k = l.copy(); k.push(new Both(1)); l.push(0.25); l[0].show(); });
		Say.that({ var l = []; var k = l.concat([]); k.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; var k = l.slice(0); k.push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; Till.same(l).push(0.25); l.push(Till.both); l; });
		Say.that({ var l = []; Till.put(l, 0.25); l.push(Till.both); l; });
		Say.that({ var l = []; l = [0.25]; l.push(Till.both); l; });
		Say.that({ var l = []; l = [0.25]; l = [Till.both]; l; });
		Say.that({ var l = []; var k = l; k.push(0.25); l[0] = Till.both; l; });
		Say.that({ var l = []; var k = Till.yes ? l : null; k.push(0.25); l[0] = Till.both; l; });
		Say.that({ var l = []; var k = []; k = l; k.push(0.25); l[0] = Till.both; l; });
		Say.that({ var l = Till.yes ? [] : null; l.push(0.25); l[0] = Till.both; l; });
	}

	public static function taken():Void {
		function pick(b:Box<Array<Float>>) {
			return switch (b) {
				case Full(v):
					v.push(Till.both);
					v;
				case Pair(v, n):
					v[0] = Till.both;
					v;
				case Empty: null;
			};
		}
		Say.that(pick(Full([0.25])));
		Say.that(pick(Pair([0.25], 1)));
		Say.that({ var b = Full([0.25]); switch (b) { case Full(v): v.push(Till.both); v; case _: null; }; });
		Say.that({ var b = {l: [0.25], n: 1}; switch (b) { case {l: v, n: 1}: v.push(Till.both); v; case _: null; }; });
		Say.that({ var b = [0.25, 0.5]; switch (b) { case [v, w]: v = Till.both; v; case _: 0.0; }; });
		Say.that({ var b = Full(0.25); switch (b) { case Full(v): v = Till.both; v; case Pair(v, n): v; case Empty: 0.0; }; });
		Say.that({ var e = try throw 0.25 catch (x:Float) { x = Till.both; x; }; e; });
	}

	public static function answered():Void {
		Say.that({ var f = function(a:Bool) { if (a) return 0.25; return Till.both; }; f(false); });
		Say.that({ var f = function(a:Bool) { if (a) return new Both(1); return 0.25; }; f(false).show(); });
		Say.that({ var f = function(a:Bool) { if (a) return null; return Till.both; }; f(false).show(); });
		Say.that({ var f = function(a:Bool) { if (a) return [new Both(1)]; return [0.25]; }; f(false)[0].show(); });
		Say.that({ var l = [1, 2].map(q -> new Both(q)); l.push(0.25); l[2].show(); });
		Say.that({ var l = [1, 2].map(q -> q * 0.5); l.push(Till.both); l; });
		Say.that({ var l = [new Both(1)]; l.map(q -> q.show()).join("") + l.filter(q -> true)[0].show(); });
	}

	public static function named():Void {
		Say.that({ Whole.held = []; Whole.a(); Whole.held; });
		Say.that({ Bare.held = []; Bare.a(); Bare.held; });
		Say.that({ Handed.held = []; Handed.a(); Handed.held; });
		Say.that({ Kept.held = []; Kept.a(); Kept.held; });
		Say.that({ var o = new Through(); o.a(); o.held; });
	}
}

private class Reversed {
	var list = [];
	var map = new Map();
	var pair = {l: []};
	var one = null;

	public function new() {}

	public function first() {
		list.push(new Both(1));
		map["a"] = new Both(1);
		pair.l.push(new Both(1));
		one = new Both(1);
	}

	public function second() {
		list.push(0.25);
		map["b"] = 0.25;
		pair.l.push(0.25);
		one = 0.25;
	}

	public function all():String
		return "" + [for (x in list) x.show()] + map["b"].show() + [for (x in pair.l) x.show()] + one.show();
}

private class Whole {
	public static var held = [];

	public static function a():Void {
		b();
		held.push(0.25);
	}

	public static function b():Void
		held.push(new Both(1));
}

private class Bare {
	public static var held = [];

	public static function a():Void {
		b();
		held.push(0.25);
	}

	public static function b() {
		held.push(new Both(1));
	}
}

private class Handed {
	public static var held = [];

	public static function a():Void {
		b(1);
		held.push(0.25);
	}

	public static function b(x):Void
		held.push(new Both(x));
}

private class Kept {
	public static var held = [];

	public static function a():Void {
		var f = b;
		f();
		held.push(0.25);
	}

	public static function b():Int {
		held.push(new Both(1));
		return 1;
	}
}

private class Through {
	public var held = [];

	public function new() {}

	public function a():Void {
		c();
		held.push(0.25);
	}

	public function b():Void
		held.push(new Both(1));

	public function c():Void {
		b();
		held.push(0.5);
	}
}
