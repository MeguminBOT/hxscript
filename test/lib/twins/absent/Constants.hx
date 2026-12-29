package twins.absent;

import twins.absent.Till;

/** Enum abstracts with operators. */
class Constants {
	public static function sameRaw():Void {
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k == Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k == Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k == A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k == B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k == Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k == Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k == A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k == B) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k == Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k == High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k == "low") + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k == Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k == High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k == "low") + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k == Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k == High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k == "low") + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); Std.string(p == p) + Till.log; });
		Say.that({ Till.reset(); var p:Int = 1; Std.string(p == p) + Till.log; });
		Say.that({ Till.reset(); var p:String = "w1"; Std.string(p == p) + Till.log; });
	}

	public static function otherRaw():Void {
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k != Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k != Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k != A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k != B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k != Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k != Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k != A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k != B) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k != Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k != High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k != "low") + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k != Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k != High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k != "low") + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k != Tone.Low) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k != High) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k != "low") + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); Std.string(p != p) + Till.log; });
		Say.that({ Till.reset(); var p:Int = 1; Std.string(p != p) + Till.log; });
		Say.that({ Till.reset(); var p:String = "w1"; Std.string(p != p) + Till.log; });
	}

	public static function lessRaw():Void {
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k < Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k < Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k < A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; Std.string(k < B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k < Sort.A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k < Sort.B) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k < A) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; Std.string(k < B) + Till.log; });
	}

	public static function others():Void {
		Say.that({ Till.reset(); var k:Sort = Sort.A; (switch (k) { case A: "a"; case B: "b"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; (switch (k) { case Sort.B: "b"; case _: "other"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.A; var r = k == B ? "b" : "other"; r + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; (switch (k) { case A: "a"; case B: "b"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; (switch (k) { case Sort.B: "b"; case _: "other"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Sort = Sort.B; var r = k == B ? "b" : "other"; r + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; (switch (k) { case Low: "low"; case High: "high"; case null: "null"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; (switch (k) { case Low: "low"; case High: "high"; case null: "null"; }) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; (switch (k) { case Low: "low"; case High: "high"; case null: "null"; }) + Till.log; });
	}

	public static function sameFull():Void {
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k == null) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k == null) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k == null) + Till.log; });
	}

	public static function otherFull():Void {
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.Low; Std.string(k != null) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = Tone.High; Std.string(k != null) + Till.log; });
		Say.that({ Till.reset(); var k:Null<Tone> = null; Std.string(k != null) + Till.log; });
	}

	public static function sameDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d == null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d == d) + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); var d:Dynamic = new Point(1); Std.string(p == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Point(1); var p:Point = new Point(1); Std.string(d == p) + Till.log; });
		Say.that({ Till.reset(); var p:Int = 1; var d:Dynamic = 1; Std.string(p == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = 1; var p:Int = 1; Std.string(d == p) + Till.log; });
		Say.that({ Till.reset(); var p:String = "w1"; var d:Dynamic = "w1"; Std.string(p == d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = "w1"; var p:String = "w1"; Std.string(d == p) + Till.log; });
	}

	public static function otherDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d != null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d != d) + Till.log; });
		Say.that({ Till.reset(); var p:Point = new Point(1); var d:Dynamic = new Point(1); Std.string(p != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = new Point(1); var p:Point = new Point(1); Std.string(d != p) + Till.log; });
		Say.that({ Till.reset(); var p:Int = 1; var d:Dynamic = 1; Std.string(p != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = 1; var p:Int = 1; Std.string(d != p) + Till.log; });
		Say.that({ Till.reset(); var p:String = "w1"; var d:Dynamic = "w1"; Std.string(p != d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = "w1"; var p:String = "w1"; Std.string(d != p) + Till.log; });
	}

	public static function lessDynamic():Void {
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d < null) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = null; Std.string(d < d) + Till.log; });
	}

	public static function addedRaw():Void {
		Say.that({ Till.reset(); var p:String = "w1"; Std.string(p + p) + Till.log; });
	}

	public static function addedDynamic():Void {
		Say.that({ Till.reset(); var p:String = "w1"; var d:Dynamic = "w1"; Std.string(p + d) + Till.log; });
		Say.that({ Till.reset(); var d:Dynamic = "w1"; var p:String = "w1"; Std.string(d + p) + Till.log; });
	}
}
