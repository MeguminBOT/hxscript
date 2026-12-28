package twins.raw;

import twins.raw.Till;

/** An abstract beside numbers its operators do not take. */
class Beside {
	public static function arithmetic():Void {
		Say.that((new Pt(3) + new Pt(4) : Int));
		Say.that((new Pt(3) * 4 : Int));
		Say.that(new Pt(3) * 2.5);
		Say.that(2.5 * new Pt(3));
		Say.that(new Pt(3) + 2.5);
		Say.that(2.5 + new Pt(3));
		Say.that(new Pt(3) - 1);
		Say.that(new Pt(3) - new Pt(1));
		Say.that(new Pt(3) / 2);
		Say.that(new Pt(3) - 0.5);
		Say.that(1 + new Pt(3));
		Say.that((1 + new Pt(3) : Int));
		Say.that(1 * new Pt(3));
		Say.that(new Pt(5) % 3);
		Say.that(new Pt(5) & 3);
		Say.that(-new Pt(5));
		Say.that(~new Pt(5));
		Say.that(new Pt(5) << 1);
	}

	public static function comparing():Void {
		Say.that(new Pt(5) == 5);
		Say.that(new Pt(5) == new Pt(5));
		Say.that(5 == new Pt(5));
		Say.that(new Pt(5) != new Pt(6));
	}

	public static function changing():Void {
		Say.that({ var a = new Pt(5); a += 2; (a : Int); });
		Say.that({ var a = new Pt(5); a *= 2; (a : Int); });
		Say.that({ var a = new Pt(5); a -= 2; (a : Int); });
		Say.that({ var a = new Pt(5); a++; (a : Int); });
		Say.that({ var a = 5; a += new Pt(5); a; });
		Say.that({ var a = 5; a -= new Pt(5); a; });
		Say.that({ var a = 5.5; a += new Pt(5); a; });
		Say.that({ var a = 5.5; a *= new Pt(5); a; });
	}

	public static function texts():Void {
		Say.that("" + new Pt(5));
		Say.that(new Pt(5) + "x");
		Say.that(Std.string(new Pt(3)) + Std.int(new Pt(4)));
	}

	public static function places():Void {
		Say.that([new Pt(5), 6].length);
		Say.that([1, 2, 3][new Pt(1)]);
		Say.that({ var f:Float = new Pt(5); f; });
		Say.that({ var f = function(p:Pt) return p.twice(); f(4); });
		Say.that({ var m = [1 => "a"]; m[new Pt(1)]; });
		Say.that(switch (new Pt(3)) { case 3: "three"; case _: "other"; });
		Say.that((new Pt(3) : Float) * 1.5);
		Say.that(Math.max(new Pt(3), 2));
		Say.that(new Pt(new Pt(6)).twice());
		Say.that({ var a:Array<Int> = [new Pt(5), 6]; a.join(","); });
		Say.that({ var a:Pt = 5; var b:Int = a; b + a.twice(); });
	}
}
