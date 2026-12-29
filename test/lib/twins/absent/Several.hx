package twins.absent;

import twins.absent.Till;

/** An abstract with several operators of one kind, some of which take null. */
class Several {
	public static function sameNothing():Void {
		Say.that({ Till.reset(); var n:Loose = null; Std.string(null == n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(null == m) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(null == v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(null == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(null == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(null == u) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(null == o) + Till.log; });
	}

	public static function otherNothing():Void {
		Say.that({ Till.reset(); var n:Loose = null; Std.string(null != n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(null != m) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(null != v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(null != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(null != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(null != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(null != u) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(null != o) + Till.log; });
	}

	public static function sameEmpty():Void {
		Say.that({ Till.reset(); var n:Loose = null; Std.string(n == null) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; Std.string(n == n) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var m:Null<Loose> = null; Std.string(n == m) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var v:Loose = new Loose(1); Std.string(n == v) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var w:Null<Loose> = new Loose(1); Std.string(n == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var l:Array<Loose> = [null]; Std.string(n == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; var u = h.gives(); Std.string(n == u) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var o = new Loose(2); Std.string(n == o) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(m == null) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var n:Loose = null; Std.string(m == n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(m == m) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var v:Loose = new Loose(1); Std.string(m == v) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var w:Null<Loose> = new Loose(1); Std.string(m == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var l:Array<Loose> = [null]; Std.string(m == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; var u = h.gives(); Std.string(m == u) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var o = new Loose(2); Std.string(m == o) + Till.log; });
		Say.that({ Till.reset(); var z:Null<Point> = null; var v:Loose = new Loose(1); Std.string(z == v) + Till.log; });
		Say.that({ Till.reset(); var z:Null<Point> = null; var n:Null<Loose> = null; Std.string(z == n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; var z:Null<Point> = null; Std.string(n == z) + Till.log; });
	}

	public static function otherEmpty():Void {
		Say.that({ Till.reset(); var n:Loose = null; Std.string(n != null) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; Std.string(n != n) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var m:Null<Loose> = null; Std.string(n != m) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var v:Loose = new Loose(1); Std.string(n != v) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var w:Null<Loose> = new Loose(1); Std.string(n != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(n != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var l:Array<Loose> = [null]; Std.string(n != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; var u = h.gives(); Std.string(n != u) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var o = new Loose(2); Std.string(n != o) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(m != null) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var n:Loose = null; Std.string(m != n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; Std.string(m != m) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var v:Loose = new Loose(1); Std.string(m != v) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var w:Null<Loose> = new Loose(1); Std.string(m != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(m != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var l:Array<Loose> = [null]; Std.string(m != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; var u = h.gives(); Std.string(m != u) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Loose> = null; var o = new Loose(2); Std.string(m != o) + Till.log; });
		Say.that({ Till.reset(); var z:Null<Point> = null; var v:Loose = new Loose(1); Std.string(z != v) + Till.log; });
		Say.that({ Till.reset(); var z:Null<Point> = null; var n:Null<Loose> = null; Std.string(z != n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; var z:Null<Point> = null; Std.string(n != z) + Till.log; });
	}

	public static function sameFull():Void {
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v == null) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var n:Loose = null; Std.string(v == n) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var m:Null<Loose> = null; Std.string(v == m) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v == v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var w:Null<Loose> = new Loose(1); Std.string(v == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var l:Array<Loose> = [null]; Std.string(v == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); var u = h.gives(); Std.string(v == u) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var o = new Loose(2); Std.string(v == o) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(w == null) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var n:Loose = null; Std.string(w == n) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var m:Null<Loose> = null; Std.string(w == m) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var v:Loose = new Loose(1); Std.string(w == v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(w == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var l:Array<Loose> = [null]; Std.string(w == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); var u = h.gives(); Std.string(w == u) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var o = new Loose(2); Std.string(w == o) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(o == null) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var n:Loose = null; Std.string(o == n) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var m:Null<Loose> = null; Std.string(o == m) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var v:Loose = new Loose(1); Std.string(o == v) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var w:Null<Loose> = new Loose(1); Std.string(o == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var l:Array<Loose> = [null]; Std.string(o == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); var u = h.gives(); Std.string(o == u) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(o == o) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var z:Null<Point> = null; Std.string(v == z) + Till.log; });
	}

	public static function otherFull():Void {
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v != null) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var n:Loose = null; Std.string(v != n) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var m:Null<Loose> = null; Std.string(v != m) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v != v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var w:Null<Loose> = new Loose(1); Std.string(v != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(v != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var l:Array<Loose> = [null]; Std.string(v != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); var u = h.gives(); Std.string(v != u) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var o = new Loose(2); Std.string(v != o) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(w != null) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var n:Loose = null; Std.string(w != n) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var m:Null<Loose> = null; Std.string(w != m) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var v:Loose = new Loose(1); Std.string(w != v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); Std.string(w != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(w != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var l:Array<Loose> = [null]; Std.string(w != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); var u = h.gives(); Std.string(w != u) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Loose> = new Loose(1); var o = new Loose(2); Std.string(w != o) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(o != null) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var n:Loose = null; Std.string(o != n) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var m:Null<Loose> = null; Std.string(o != m) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var v:Loose = new Loose(1); Std.string(o != v) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var w:Null<Loose> = new Loose(1); Std.string(o != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(o != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); var l:Array<Loose> = [null]; Std.string(o != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); var u = h.gives(); Std.string(o != u) + Till.log; });
		Say.that({ Till.reset(); var o = new Loose(2); Std.string(o != o) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var z:Null<Point> = null; Std.string(v != z) + Till.log; });
	}

	public static function sameGiven():Void {
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.none == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.none == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.none == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.none == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.none == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.none == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.none == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.some == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.some == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.some == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.some == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.some == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.some == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.some == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.maybe == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.maybe == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.maybe == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.maybe == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.maybe == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.maybe == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.maybe == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.gives() == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.gives() == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.gives() == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.gives() == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.gives() == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.gives() == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.gives() == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var n:Loose = null; Std.string(u == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var m:Null<Loose> = null; Std.string(u == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var v:Loose = new Loose(1); Std.string(u == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var w:Null<Loose> = new Loose(1); Std.string(u == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var l:Array<Loose> = [null]; Std.string(u == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var o = new Loose(2); Std.string(u == o) + Till.log; });
	}

	public static function otherGiven():Void {
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.none != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.none != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.none != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.none != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.none != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.none != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.none != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.none != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.some != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.some != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.some != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.some != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.some != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.some != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.some != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.some != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.maybe != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.maybe != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.maybe != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.maybe != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.maybe != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.maybe != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.maybe != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.maybe != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var n:Loose = null; Std.string(h.gives() != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var m:Null<Loose> = null; Std.string(h.gives() != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var v:Loose = new Loose(1); Std.string(h.gives() != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var w:Null<Loose> = new Loose(1); Std.string(h.gives() != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); Std.string(h.gives() != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(h.gives() != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(h.gives() != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var o = new Loose(2); Std.string(h.gives() != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var n:Loose = null; Std.string(u != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var m:Null<Loose> = null; Std.string(u != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var v:Loose = new Loose(1); Std.string(u != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var w:Null<Loose> = new Loose(1); Std.string(u != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var l:Array<Loose> = [null]; Std.string(u != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); Std.string(u != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var u = h.gives(); var o = new Loose(2); Std.string(u != o) + Till.log; });
	}

	public static function sameListed():Void {
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(l[0] == null) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var n:Loose = null; Std.string(l[0] == n) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var m:Null<Loose> = null; Std.string(l[0] == m) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var v:Loose = new Loose(1); Std.string(l[0] == v) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var w:Null<Loose> = new Loose(1); Std.string(l[0] == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(l[0] == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; var u = h.gives(); Std.string(l[0] == u) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var o = new Loose(2); Std.string(l[0] == o) + Till.log; });
	}

	public static function otherListed():Void {
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(l[0] != null) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var n:Loose = null; Std.string(l[0] != n) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var m:Null<Loose> = null; Std.string(l[0] != m) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var v:Loose = new Loose(1); Std.string(l[0] != v) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var w:Null<Loose> = new Loose(1); Std.string(l[0] != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; Std.string(l[0] != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; Std.string(l[0] != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Loose>(new Loose(1)); var l:Array<Loose> = [null]; var u = h.gives(); Std.string(l[0] != u) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Loose> = [null]; var o = new Loose(2); Std.string(l[0] != o) + Till.log; });
	}

	public static function others():Void {
		Say.that({ Till.reset(); var n:Loose = null; (null != n ? "yes" : "no") + Till.log; });
		Say.that({ Till.reset(); var v:Loose = null; switch (v) { case null: "none"; case _: "some"; } });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(new Point(1) == v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(new Point(1) != v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(new Point(1) + v) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; Std.string(new Point(1) == n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; Std.string(new Point(1) != n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; Std.string(new Point(1) + n) + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; var s = "" + n; s + Till.log; });
		Say.that({ Till.reset(); var n:Loose = null; "x" + n + Till.log; });
	}

	public static function sameDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Loose = new Loose(1); Std.string(d == v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Loose = new Loose(1); Std.string(v == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Loose> = null; Std.string(d == n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Loose> = null; Std.string(n == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var v:Loose = new Loose(1); Std.string(d == v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var v:Loose = new Loose(1); Std.string(v == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var n:Null<Loose> = null; Std.string(d == n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var n:Null<Loose> = null; Std.string(n == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); Std.string(d == null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); Std.string(d == d) + Till.log; });
	}

	public static function otherDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Loose = new Loose(1); Std.string(d != v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Loose = new Loose(1); Std.string(v != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Loose> = null; Std.string(d != n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Loose> = null; Std.string(n != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var v:Loose = new Loose(1); Std.string(d != v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var v:Loose = new Loose(1); Std.string(v != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var n:Null<Loose> = null; Std.string(d != n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); var n:Null<Loose> = null; Std.string(n != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); Std.string(d != null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Loose(1); Std.string(d != d) + Till.log; });
	}

	public static function sameRaw():Void {
		Say.that({ Till.reset(); var p:Point = new Point(1); var v:Loose = new Loose(1); Std.string(p == v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var p:Point = new Point(1); Std.string(v == p) + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); var n:Null<Loose> = null; Std.string(p == n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; var p:Point = new Point(1); Std.string(n == p) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v == new Point(1)) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; Std.string(n == new Point(1)) + Till.log; });
	}

	public static function otherRaw():Void {
		Say.that({ Till.reset(); var p:Point = new Point(1); var v:Loose = new Loose(1); Std.string(p != v) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); var p:Point = new Point(1); Std.string(v != p) + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); var n:Null<Loose> = null; Std.string(p != n) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; var p:Point = new Point(1); Std.string(n != p) + Till.log; });
		Say.that({ Till.reset(); var v:Loose = new Loose(1); Std.string(v != new Point(1)) + Till.log; });
		Say.that({ Till.reset(); var n:Null<Loose> = null; Std.string(n != new Point(1)) + Till.log; });
	}
}
