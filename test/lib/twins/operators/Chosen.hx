package twins.operators;

import twins.operators.Till;

/** Operators that may not read their right side. */
class Chosen {
	public static function allOthers():Void {
		Say.that({ var b:Bool = true; Std.string(b && b); });
	}

	public static function anyOthers():Void {
		Say.that({ var b:Bool = true; Std.string(b || b); });
	}

	public static function fillingWhole():Void {
		Say.that({ var i:Int = 7; Std.string(i ?? i); });
		Say.that({ var t = new Till(); Std.string(t.i ?? t.i); });
		Say.that({ var i:Int = 7; var j:Int = -3; Std.string(i ?? j); });
		Say.that({ var i:Int = 7; var z:Int = 0; Std.string(i ?? z); });
		Say.that({ var i:Int = 7; var g:Int = 2147483647; Std.string(i ?? g); });
		Say.that({ var t = new Till(); Std.string(t.i ?? t.g); });
		Say.that({ var i:Int = 7; var f:Float = 2.5; Std.string(i ?? f); });
		Say.that({ var i:Int = 7; var w:Float = 4.0; Std.string(i ?? w); });
		Say.that({ var i:Int = 7; var n:Null<Int> = 4; Std.string(i ?? n); });
		Say.that({ var t = new Till(); Std.string(t.i ?? t.n); });
		Say.that({ var i:Int = 7; var m:Null<Float> = 1.5; Std.string(i ?? m); });
		Say.that({ var i:Int = 7; var d:Dynamic = 3; Std.string(i ?? d); });
		Say.that({ var i:Int = 7; var e:Dynamic = 1.5; Std.string(i ?? e); });
		Say.that({ var t = new Till(); Std.string(t.i ?? t.e); });
		Say.that({ var i:Int = 7; var h:Dynamic = "c"; Std.string(i ?? h); });
		Say.that({ var j:Int = -3; var i:Int = 7; Std.string(j ?? i); });
		Say.that({ var j:Int = -3; Std.string(j ?? j); });
		Say.that({ var j:Int = -3; var z:Int = 0; Std.string(j ?? z); });
		Say.that({ var t = new Till(); Std.string(t.j ?? t.z); });
		Say.that({ var j:Int = -3; var g:Int = 2147483647; Std.string(j ?? g); });
		Say.that({ var j:Int = -3; var f:Float = 2.5; Std.string(j ?? f); });
		Say.that({ var j:Int = -3; var w:Float = 4.0; Std.string(j ?? w); });
		Say.that({ var t = new Till(); Std.string(t.j ?? t.w); });
		Say.that({ var j:Int = -3; var n:Null<Int> = 4; Std.string(j ?? n); });
		Say.that({ var j:Int = -3; var m:Null<Float> = 1.5; Std.string(j ?? m); });
		Say.that({ var j:Int = -3; var d:Dynamic = 3; Std.string(j ?? d); });
		Say.that({ var t = new Till(); Std.string(t.j ?? t.d); });
		Say.that({ var j:Int = -3; var e:Dynamic = 1.5; Std.string(j ?? e); });
		Say.that({ var j:Int = -3; var h:Dynamic = "c"; Std.string(j ?? h); });
		Say.that({ var z:Int = 0; var i:Int = 7; Std.string(z ?? i); });
		Say.that({ var z:Int = 0; var j:Int = -3; Std.string(z ?? j); });
		Say.that({ var t = new Till(); Std.string(t.z ?? t.j); });
		Say.that({ var z:Int = 0; Std.string(z ?? z); });
		Say.that({ var z:Int = 0; var g:Int = 2147483647; Std.string(z ?? g); });
		Say.that({ var z:Int = 0; var f:Float = 2.5; Std.string(z ?? f); });
		Say.that({ var t = new Till(); Std.string(t.z ?? t.f); });
		Say.that({ var z:Int = 0; var w:Float = 4.0; Std.string(z ?? w); });
		Say.that({ var z:Int = 0; var n:Null<Int> = 4; Std.string(z ?? n); });
		Say.that({ var z:Int = 0; var m:Null<Float> = 1.5; Std.string(z ?? m); });
		Say.that({ var t = new Till(); Std.string(t.z ?? t.m); });
		Say.that({ var z:Int = 0; var d:Dynamic = 3; Std.string(z ?? d); });
		Say.that({ var z:Int = 0; var e:Dynamic = 1.5; Std.string(z ?? e); });
		Say.that({ var z:Int = 0; var h:Dynamic = "c"; Std.string(z ?? h); });
		Say.that({ var t = new Till(); Std.string(t.z ?? t.h); });
		Say.that({ var g:Int = 2147483647; var i:Int = 7; Std.string(g ?? i); });
		Say.that({ var t = new Till(); Std.string(t.g ?? t.i); });
		Say.that({ var g:Int = 2147483647; var j:Int = -3; Std.string(g ?? j); });
		Say.that({ var g:Int = 2147483647; var z:Int = 0; Std.string(g ?? z); });
		Say.that({ var g:Int = 2147483647; Std.string(g ?? g); });
		Say.that({ var t = new Till(); Std.string(t.g ?? t.g); });
		Say.that({ var g:Int = 2147483647; var f:Float = 2.5; Std.string(g ?? f); });
		Say.that({ var g:Int = 2147483647; var w:Float = 4.0; Std.string(g ?? w); });
		Say.that({ var g:Int = 2147483647; var n:Null<Int> = 4; Std.string(g ?? n); });
		Say.that({ var t = new Till(); Std.string(t.g ?? t.n); });
		Say.that({ var g:Int = 2147483647; var m:Null<Float> = 1.5; Std.string(g ?? m); });
		Say.that({ var g:Int = 2147483647; var d:Dynamic = 3; Std.string(g ?? d); });
		Say.that({ var g:Int = 2147483647; var e:Dynamic = 1.5; Std.string(g ?? e); });
		Say.that({ var t = new Till(); Std.string(t.g ?? t.e); });
		Say.that({ var g:Int = 2147483647; var h:Dynamic = "c"; Std.string(g ?? h); });
	}

	public static function fillingFractions():Void {
		Say.that({ var f:Float = 2.5; var i:Int = 7; Std.string(f ?? i); });
		Say.that({ var f:Float = 2.5; var j:Int = -3; Std.string(f ?? j); });
		Say.that({ var f:Float = 2.5; var z:Int = 0; Std.string(f ?? z); });
		Say.that({ var t = new Till(); Std.string(t.f ?? t.z); });
		Say.that({ var f:Float = 2.5; var g:Int = 2147483647; Std.string(f ?? g); });
		Say.that({ var f:Float = 2.5; Std.string(f ?? f); });
		Say.that({ var f:Float = 2.5; var w:Float = 4.0; Std.string(f ?? w); });
		Say.that({ var t = new Till(); Std.string(t.f ?? t.w); });
		Say.that({ var f:Float = 2.5; var n:Null<Int> = 4; Std.string(f ?? n); });
		Say.that({ var f:Float = 2.5; var m:Null<Float> = 1.5; Std.string(f ?? m); });
		Say.that({ var f:Float = 2.5; var d:Dynamic = 3; Std.string(f ?? d); });
		Say.that({ var t = new Till(); Std.string(t.f ?? t.d); });
		Say.that({ var f:Float = 2.5; var e:Dynamic = 1.5; Std.string(f ?? e); });
		Say.that({ var f:Float = 2.5; var h:Dynamic = "c"; Std.string(f ?? h); });
		Say.that({ var w:Float = 4.0; var i:Int = 7; Std.string(w ?? i); });
		Say.that({ var w:Float = 4.0; var j:Int = -3; Std.string(w ?? j); });
		Say.that({ var t = new Till(); Std.string(t.w ?? t.j); });
		Say.that({ var w:Float = 4.0; var z:Int = 0; Std.string(w ?? z); });
		Say.that({ var w:Float = 4.0; var g:Int = 2147483647; Std.string(w ?? g); });
		Say.that({ var w:Float = 4.0; var f:Float = 2.5; Std.string(w ?? f); });
		Say.that({ var t = new Till(); Std.string(t.w ?? t.f); });
		Say.that({ var w:Float = 4.0; Std.string(w ?? w); });
		Say.that({ var w:Float = 4.0; var n:Null<Int> = 4; Std.string(w ?? n); });
		Say.that({ var w:Float = 4.0; var m:Null<Float> = 1.5; Std.string(w ?? m); });
		Say.that({ var t = new Till(); Std.string(t.w ?? t.m); });
		Say.that({ var w:Float = 4.0; var d:Dynamic = 3; Std.string(w ?? d); });
		Say.that({ var w:Float = 4.0; var e:Dynamic = 1.5; Std.string(w ?? e); });
		Say.that({ var w:Float = 4.0; var h:Dynamic = "c"; Std.string(w ?? h); });
		Say.that({ var t = new Till(); Std.string(t.w ?? t.h); });
	}

	public static function fillingPerhaps():Void {
		Say.that({ var n:Null<Int> = 4; var i:Int = 7; Std.string(n ?? i); });
		Say.that({ var t = new Till(); Std.string(t.n ?? t.i); });
		Say.that({ var n:Null<Int> = 4; var j:Int = -3; Std.string(n ?? j); });
		Say.that({ var n:Null<Int> = 4; var z:Int = 0; Std.string(n ?? z); });
		Say.that({ var n:Null<Int> = 4; var g:Int = 2147483647; Std.string(n ?? g); });
		Say.that({ var t = new Till(); Std.string(t.n ?? t.g); });
		Say.that({ var n:Null<Int> = 4; var f:Float = 2.5; Std.string(n ?? f); });
		Say.that({ var n:Null<Int> = 4; var w:Float = 4.0; Std.string(n ?? w); });
		Say.that({ var n:Null<Int> = 4; Std.string(n ?? n); });
		Say.that({ var t = new Till(); Std.string(t.n ?? t.n); });
		Say.that({ var n:Null<Int> = 4; var m:Null<Float> = 1.5; Std.string(n ?? m); });
		Say.that({ var n:Null<Int> = 4; var d:Dynamic = 3; Std.string(n ?? d); });
		Say.that({ var n:Null<Int> = 4; var e:Dynamic = 1.5; Std.string(n ?? e); });
		Say.that({ var t = new Till(); Std.string(t.n ?? t.e); });
		Say.that({ var n:Null<Int> = 4; var h:Dynamic = "c"; Std.string(n ?? h); });
		Say.that({ var m:Null<Float> = 1.5; var i:Int = 7; Std.string(m ?? i); });
		Say.that({ var m:Null<Float> = 1.5; var j:Int = -3; Std.string(m ?? j); });
		Say.that({ var m:Null<Float> = 1.5; var z:Int = 0; Std.string(m ?? z); });
		Say.that({ var t = new Till(); Std.string(t.m ?? t.z); });
		Say.that({ var m:Null<Float> = 1.5; var g:Int = 2147483647; Std.string(m ?? g); });
		Say.that({ var m:Null<Float> = 1.5; var f:Float = 2.5; Std.string(m ?? f); });
		Say.that({ var m:Null<Float> = 1.5; var w:Float = 4.0; Std.string(m ?? w); });
		Say.that({ var t = new Till(); Std.string(t.m ?? t.w); });
		Say.that({ var m:Null<Float> = 1.5; var n:Null<Int> = 4; Std.string(m ?? n); });
		Say.that({ var m:Null<Float> = 1.5; Std.string(m ?? m); });
		Say.that({ var m:Null<Float> = 1.5; var d:Dynamic = 3; Std.string(m ?? d); });
		Say.that({ var t = new Till(); Std.string(t.m ?? t.d); });
		Say.that({ var m:Null<Float> = 1.5; var e:Dynamic = 1.5; Std.string(m ?? e); });
		Say.that({ var m:Null<Float> = 1.5; var h:Dynamic = "c"; Std.string(m ?? h); });
	}

	public static function fillingOthers():Void {
		Say.that({ var s:String = "ab"; Std.string(s ?? s); });
		Say.that({ var s:String = "ab"; var q:String = null; Std.string(s ?? q); });
		Say.that({ var s:String = "ab"; var d:Dynamic = 3; Std.string(s ?? d); });
		Say.that({ var s:String = "ab"; var e:Dynamic = 1.5; Std.string(s ?? e); });
		Say.that({ var s:String = "ab"; var h:Dynamic = "c"; Std.string(s ?? h); });
		Say.that({ var t = new Till(); Std.string(t.s ?? t.h); });
		Say.that({ var q:String = null; var s:String = "ab"; Std.string(q ?? s); });
		Say.that({ var q:String = null; var h:Dynamic = "c"; Std.string(q ?? h); });
		Say.that({ var b:Bool = true; Std.string(b ?? b); });
		Say.that({ var b:Bool = true; var d:Dynamic = 3; Std.string(b ?? d); });
		Say.that({ var t = new Till(); Std.string(t.b ?? t.d); });
		Say.that({ var b:Bool = true; var e:Dynamic = 1.5; Std.string(b ?? e); });
		Say.that({ var b:Bool = true; var h:Dynamic = "c"; Std.string(b ?? h); });
		Say.that({ var d:Dynamic = 3; var i:Int = 7; Std.string(d ?? i); });
		Say.that({ var d:Dynamic = 3; var j:Int = -3; Std.string(d ?? j); });
		Say.that({ var t = new Till(); Std.string(t.d ?? t.j); });
		Say.that({ var d:Dynamic = 3; var z:Int = 0; Std.string(d ?? z); });
		Say.that({ var d:Dynamic = 3; var g:Int = 2147483647; Std.string(d ?? g); });
		Say.that({ var d:Dynamic = 3; var f:Float = 2.5; Std.string(d ?? f); });
		Say.that({ var t = new Till(); Std.string(t.d ?? t.f); });
		Say.that({ var d:Dynamic = 3; var w:Float = 4.0; Std.string(d ?? w); });
		Say.that({ var d:Dynamic = 3; var n:Null<Int> = 4; Std.string(d ?? n); });
		Say.that({ var d:Dynamic = 3; var m:Null<Float> = 1.5; Std.string(d ?? m); });
		Say.that({ var t = new Till(); Std.string(t.d ?? t.m); });
		Say.that({ var d:Dynamic = 3; Std.string(d ?? d); });
		Say.that({ var d:Dynamic = 3; var e:Dynamic = 1.5; Std.string(d ?? e); });
		Say.that({ var d:Dynamic = 3; var h:Dynamic = "c"; Std.string(d ?? h); });
		Say.that({ var t = new Till(); Std.string(t.d ?? t.h); });
		Say.that({ var e:Dynamic = 1.5; var f:Float = 2.5; Std.string(e ?? f); });
		Say.that({ var e:Dynamic = 1.5; var w:Float = 4.0; Std.string(e ?? w); });
		Say.that({ var e:Dynamic = 1.5; var m:Null<Float> = 1.5; Std.string(e ?? m); });
		Say.that({ var e:Dynamic = 1.5; var d:Dynamic = 3; Std.string(e ?? d); });
		Say.that({ var e:Dynamic = 1.5; Std.string(e ?? e); });
		Say.that({ var t = new Till(); Std.string(t.e ?? t.e); });
		Say.that({ var e:Dynamic = 1.5; var h:Dynamic = "c"; Std.string(e ?? h); });
		Say.that({ var h:Dynamic = "c"; var s:String = "ab"; Std.string(h ?? s); });
		Say.that({ var t = new Till(); Std.string(t.h ?? t.s); });
		Say.that({ var h:Dynamic = "c"; var q:String = null; Std.string(h ?? q); });
		Say.that({ var h:Dynamic = "c"; var d:Dynamic = 3; Std.string(h ?? d); });
		Say.that({ var t = new Till(); Std.string(t.h ?? t.d); });
		Say.that({ var h:Dynamic = "c"; var e:Dynamic = 1.5; Std.string(h ?? e); });
		Say.that({ var h:Dynamic = "c"; Std.string(h ?? h); });
		Say.that({ var c:Kind = Two(1); var d:Dynamic = 3; Std.string(c ?? d); });
		Say.that({ var c:Kind = Two(1); var e:Dynamic = 1.5; Std.string(c ?? e); });
		Say.that({ var c:Kind = Two(1); var h:Dynamic = "c"; Std.string(c ?? h); });
		Say.that({ var t = new Till(); Std.string(t.c ?? t.h); });
		Say.that({ var c:Kind = Two(1); Std.string(c ?? c); });
		Say.that({ var l:Array<Int> = [1]; var d:Dynamic = 3; Std.string(l ?? d); });
		Say.that({ var l:Array<Int> = [1]; var e:Dynamic = 1.5; Std.string(l ?? e); });
		Say.that({ var t = new Till(); Std.string(t.l ?? t.e); });
		Say.that({ var l:Array<Int> = [1]; var h:Dynamic = "c"; Std.string(l ?? h); });
		Say.that({ var l:Array<Int> = [1]; Std.string(l ?? l); });
		Say.that({ var t = new Till(); Std.string(t.l ?? t.l); });
	}

	@:judges(eval, hl)
	public static function fillingOthersElsewhere():Void {
		Say.that({ var q:String = null; Std.string(q ?? q); });
		Say.that({ var t = new Till(); Std.string(t.q ?? t.q); });
	}
}
