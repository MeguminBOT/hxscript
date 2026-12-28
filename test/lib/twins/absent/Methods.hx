package twins.absent;

import twins.absent.Till;

/** An abstract whose operators are methods. */
class Methods {
	public static function sameNothing():Void {
		Say.that({ Till.reset(); var n:Own = null; Std.string(null == n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(null == m) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(null == v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(null == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(null == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(null == u) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(null == o) + Till.log; });
	}

	public static function otherNothing():Void {
		Say.that({ Till.reset(); var n:Own = null; Std.string(null != n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(null != m) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(null != v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(null != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(null != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(null != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(null != u) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(null != o) + Till.log; });
	}

	public static function sameEmpty():Void {
		Say.that({ Till.reset(); var n:Own = null; Std.string(n == null) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; Std.string(n == n) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var m:Null<Own> = null; Std.string(n == m) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var v:Own = new Own(1); Std.string(n == v) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var w:Null<Own> = new Own(1); Std.string(n == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var l:Array<Own> = [null]; Std.string(n == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; var u = h.gives(); Std.string(n == u) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var o = new Own(2); Std.string(n == o) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m == null) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var n:Own = null; Std.string(m == n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m == m) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var v:Own = new Own(1); Std.string(m == v) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var w:Null<Own> = new Own(1); Std.string(m == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var l:Array<Own> = [null]; Std.string(m == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; var u = h.gives(); Std.string(m == u) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var o = new Own(2); Std.string(m == o) + Till.log; });
	}

	public static function otherEmpty():Void {
		Say.that({ Till.reset(); var n:Own = null; Std.string(n != null) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; Std.string(n != n) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var m:Null<Own> = null; Std.string(n != m) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var v:Own = new Own(1); Std.string(n != v) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var w:Null<Own> = new Own(1); Std.string(n != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var l:Array<Own> = [null]; Std.string(n != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; var u = h.gives(); Std.string(n != u) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var o = new Own(2); Std.string(n != o) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m != null) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var n:Own = null; Std.string(m != n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m != m) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var v:Own = new Own(1); Std.string(m != v) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var w:Null<Own> = new Own(1); Std.string(m != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var l:Array<Own> = [null]; Std.string(m != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; var u = h.gives(); Std.string(m != u) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var o = new Own(2); Std.string(m != o) + Till.log; });
	}

	public static function addedEmpty():Void {
		Say.that({ Till.reset(); var n:Own = null; Std.string(n + null) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; Std.string(n + n) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var m:Null<Own> = null; Std.string(n + m) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var v:Own = new Own(1); Std.string(n + v) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var w:Null<Own> = new Own(1); Std.string(n + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(n + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var l:Array<Own> = [null]; Std.string(n + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; var u = h.gives(); Std.string(n + u) + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var o = new Own(2); Std.string(n + o) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m + null) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var n:Own = null; Std.string(m + n) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; Std.string(m + m) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var v:Own = new Own(1); Std.string(m + v) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var w:Null<Own> = new Own(1); Std.string(m + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(m + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var l:Array<Own> = [null]; Std.string(m + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; var u = h.gives(); Std.string(m + u) + Till.log; });
		Say.that({ Till.reset(); var m:Null<Own> = null; var o = new Own(2); Std.string(m + o) + Till.log; });
	}

	public static function sameFull():Void {
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v == null) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var n:Own = null; Std.string(v == n) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var m:Null<Own> = null; Std.string(v == m) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v == v) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var w:Null<Own> = new Own(1); Std.string(v == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var l:Array<Own> = [null]; Std.string(v == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); var u = h.gives(); Std.string(v == u) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var o = new Own(2); Std.string(v == o) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w == null) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var n:Own = null; Std.string(w == n) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var m:Null<Own> = null; Std.string(w == m) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var v:Own = new Own(1); Std.string(w == v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var l:Array<Own> = [null]; Std.string(w == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); var u = h.gives(); Std.string(w == u) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var o = new Own(2); Std.string(w == o) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o == null) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var n:Own = null; Std.string(o == n) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var m:Null<Own> = null; Std.string(o == m) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var v:Own = new Own(1); Std.string(o == v) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var w:Null<Own> = new Own(1); Std.string(o == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var l:Array<Own> = [null]; Std.string(o == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); var u = h.gives(); Std.string(o == u) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o == o) + Till.log; });
	}

	public static function otherFull():Void {
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v != null) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var n:Own = null; Std.string(v != n) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var m:Null<Own> = null; Std.string(v != m) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v != v) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var w:Null<Own> = new Own(1); Std.string(v != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var l:Array<Own> = [null]; Std.string(v != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); var u = h.gives(); Std.string(v != u) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var o = new Own(2); Std.string(v != o) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w != null) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var n:Own = null; Std.string(w != n) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var m:Null<Own> = null; Std.string(w != m) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var v:Own = new Own(1); Std.string(w != v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var l:Array<Own> = [null]; Std.string(w != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); var u = h.gives(); Std.string(w != u) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var o = new Own(2); Std.string(w != o) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o != null) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var n:Own = null; Std.string(o != n) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var m:Null<Own> = null; Std.string(o != m) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var v:Own = new Own(1); Std.string(o != v) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var w:Null<Own> = new Own(1); Std.string(o != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var l:Array<Own> = [null]; Std.string(o != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); var u = h.gives(); Std.string(o != u) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o != o) + Till.log; });
	}

	public static function addedFull():Void {
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v + null) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var n:Own = null; Std.string(v + n) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var m:Null<Own> = null; Std.string(v + m) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v + v) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var w:Null<Own> = new Own(1); Std.string(v + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(v + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var l:Array<Own> = [null]; Std.string(v + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); var u = h.gives(); Std.string(v + u) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); var o = new Own(2); Std.string(v + o) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w + null) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var n:Own = null; Std.string(w + n) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var m:Null<Own> = null; Std.string(w + m) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var v:Own = new Own(1); Std.string(w + v) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); Std.string(w + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(w + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var l:Array<Own> = [null]; Std.string(w + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); var u = h.gives(); Std.string(w + u) + Till.log; });
		Say.that({ Till.reset(); var w:Null<Own> = new Own(1); var o = new Own(2); Std.string(w + o) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o + null) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var n:Own = null; Std.string(o + n) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var m:Null<Own> = null; Std.string(o + m) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var v:Own = new Own(1); Std.string(o + v) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var w:Null<Own> = new Own(1); Std.string(o + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(o + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); var l:Array<Own> = [null]; Std.string(o + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); var u = h.gives(); Std.string(o + u) + Till.log; });
		Say.that({ Till.reset(); var o = new Own(2); Std.string(o + o) + Till.log; });
	}

	public static function sameGiven():Void {
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.none == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.none == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.none == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.none == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.none == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.none == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.none == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.some == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.some == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.some == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.some == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.some == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.some == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.some == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.maybe == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.maybe == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.maybe == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.maybe == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.maybe == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.maybe == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.maybe == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.gives() == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.gives() == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.gives() == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.gives() == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.gives() == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.gives() == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.gives() == o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var n:Own = null; Std.string(u == n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var m:Null<Own> = null; Std.string(u == m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var v:Own = new Own(1); Std.string(u == v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var w:Null<Own> = new Own(1); Std.string(u == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var l:Array<Own> = [null]; Std.string(u == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u == u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var o = new Own(2); Std.string(u == o) + Till.log; });
	}

	public static function otherGiven():Void {
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.none != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.none != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.none != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.none != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.none != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.none != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.none != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.some != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.some != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.some != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.some != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.some != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.some != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.some != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.maybe != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.maybe != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.maybe != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.maybe != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.maybe != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.maybe != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.maybe != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.gives() != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.gives() != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.gives() != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.gives() != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.gives() != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.gives() != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.gives() != o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var n:Own = null; Std.string(u != n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var m:Null<Own> = null; Std.string(u != m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var v:Own = new Own(1); Std.string(u != v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var w:Null<Own> = new Own(1); Std.string(u != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var l:Array<Own> = [null]; Std.string(u != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u != u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var o = new Own(2); Std.string(u != o) + Till.log; });
	}

	public static function addedGiven():Void {
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none + null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.none + n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.none + m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.none + v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.none + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.none + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.none + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.none + u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.none + o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some + null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.some + n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.some + m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.some + v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.some + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.some + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.some + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.some + u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.some + o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe + null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.maybe + n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.maybe + m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.maybe + v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.maybe + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.maybe + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.maybe + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.maybe + u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.maybe + o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() + null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var n:Own = null; Std.string(h.gives() + n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var m:Null<Own> = null; Std.string(h.gives() + m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var v:Own = new Own(1); Std.string(h.gives() + v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var w:Null<Own> = new Own(1); Std.string(h.gives() + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); Std.string(h.gives() + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(h.gives() + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(h.gives() + u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var o = new Own(2); Std.string(h.gives() + o) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + null) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var n:Own = null; Std.string(u + n) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var m:Null<Own> = null; Std.string(u + m) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var v:Own = new Own(1); Std.string(u + v) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var w:Null<Own> = new Own(1); Std.string(u + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var l:Array<Own> = [null]; Std.string(u + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); Std.string(u + u) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var u = h.gives(); var o = new Own(2); Std.string(u + o) + Till.log; });
	}

	public static function sameListed():Void {
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] == null) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var n:Own = null; Std.string(l[0] == n) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var m:Null<Own> = null; Std.string(l[0] == m) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var v:Own = new Own(1); Std.string(l[0] == v) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var w:Null<Own> = new Own(1); Std.string(l[0] == w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] == h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] == h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] == h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] == h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] == l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; var u = h.gives(); Std.string(l[0] == u) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var o = new Own(2); Std.string(l[0] == o) + Till.log; });
	}

	public static function otherListed():Void {
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] != null) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var n:Own = null; Std.string(l[0] != n) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var m:Null<Own> = null; Std.string(l[0] != m) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var v:Own = new Own(1); Std.string(l[0] != v) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var w:Null<Own> = new Own(1); Std.string(l[0] != w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] != h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] != h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] != h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] != h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] != l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; var u = h.gives(); Std.string(l[0] != u) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var o = new Own(2); Std.string(l[0] != o) + Till.log; });
	}

	public static function addedListed():Void {
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] + null) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var n:Own = null; Std.string(l[0] + n) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var m:Null<Own> = null; Std.string(l[0] + m) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var v:Own = new Own(1); Std.string(l[0] + v) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var w:Null<Own> = new Own(1); Std.string(l[0] + w) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] + h.none) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] + h.some) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] + h.maybe) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; Std.string(l[0] + h.gives()) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; Std.string(l[0] + l[0]) + Till.log; });
		Say.that({ Till.reset(); var h = new Hold<Own>(new Own(1)); var l:Array<Own> = [null]; var u = h.gives(); Std.string(l[0] + u) + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [null]; var o = new Own(2); Std.string(l[0] + o) + Till.log; });
	}

	public static function others():Void {
		Say.that({ Till.reset(); var n:Own = null; (n == null ? "yes" : "no") + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; (null != n ? "yes" : "no") + Till.log; });
		Say.that({ Till.reset(); var v = new Own(1); var r = 0; while (v != null && r < 3) { r++; if (r == 2) v = null; } r + Till.log; });
		Say.that({ Till.reset(); var l = [new Own(1), null, new Own(1)]; var r = 0; for (one in l) if (one != null) r++; r + Till.log; });
		Say.that({ Till.reset(); var l:Array<Own> = [new Own(1), null, new Own(2)]; l.filter(one -> one == null).length + Till.log; });
		Say.that({ Till.reset(); var v:Own = null; switch (v) { case null: "none"; case _: "some"; } });
		Say.that({ Till.reset(); var v:Own = new Own(1); var n:Own = null; (v ?? n == null ? "yes" : "no") + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; var s = "" + n; s + Till.log; });
		Say.that({ Till.reset(); var n:Own = null; "x" + n + Till.log; });
	}

	public static function sameDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Own = new Own(1); Std.string(d == v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Own = new Own(1); Std.string(v == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Own> = null; Std.string(d == n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Own> = null; Std.string(n == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var v:Own = new Own(1); Std.string(d == v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var v:Own = new Own(1); Std.string(v == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var n:Null<Own> = null; Std.string(d == n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var n:Null<Own> = null; Std.string(n == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); Std.string(d == null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); Std.string(d == d) + Till.log; });
	}

	public static function otherDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Own = new Own(1); Std.string(d != v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Own = new Own(1); Std.string(v != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Own> = null; Std.string(d != n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Own> = null; Std.string(n != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var v:Own = new Own(1); Std.string(d != v) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var v:Own = new Own(1); Std.string(v != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var n:Null<Own> = null; Std.string(d != n) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var n:Null<Own> = null; Std.string(n != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); Std.string(d != null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); Std.string(d != d) + Till.log; });
	}

	public static function addedDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; var v:Own = new Own(1); Std.string(v + d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; var n:Null<Own> = null; Std.string(n + d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var v:Own = new Own(1); Std.string(v + d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Own(1); var n:Null<Own> = null; Std.string(n + d) + Till.log; });
	}

	public static function addedRaw():Void {
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string("w1" + v) + Till.log; });
		Say.that({ Till.reset(); var v:Own = new Own(1); Std.string(v + "w1") + Till.log; });
	}
}
