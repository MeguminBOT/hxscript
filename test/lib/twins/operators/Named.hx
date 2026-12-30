package twins.operators;

import twins.operators.Measures;

/** Operators that an abstract only names: they work on what lies underneath, once each operand is what the function takes. */
class Named {
	static var held:Mask<Side> = South;

	public static function flags():Void {
		var m = new Mask<Side>(1);
		Say.that((m | East).bits());
		Say.that((m & North).bits());
		Say.that((m & South).bits());
		Say.that((m ^ East).bits());
		Say.that((~m).bits());
		Say.that((held | East).bits());
		Say.that((held | m | East).bits());
		Say.that({ var n = m | South; n |= East; n.bits(); });
		Say.that({ var one:Side = East; var n = m; n |= one; n &= East; n.bits(); });
	}

	public static function flagsOfHaxe():Void {
		var f = new haxe.EnumFlags<Side>(1);
		Say.that((f | East).toInt());
		Say.that((f & North).toInt());
		Say.that((f & South).toInt());
		Say.that((f ^ East).toInt());
		Say.that({ var g:haxe.EnumFlags<Side> = South; [g.has(South), (f | g).has(South), g.has(North)]; });
	}

	public static function lengths():Void {
		var l:Meters = 10.0;
		var i = new Inches(2);
		Say.that((l + i : Float));
		Say.that((i + l : Float));
		Say.that((l + 1.5 : Float));
		Say.that((1.5 + l : Float));
		Say.that((l - i : Float));
		Say.that((i - l : Float));
		Say.that((-l : Float));
		Say.that((l * 3 : Float));
		Say.that((l * i : Float));
		Say.that(l / i);
		Say.that(i / l);
		Say.that({ var m = l; m += i; (m : Float); });
		Say.that({ var m = l; m *= i; (m : Float); });
	}

	public static function compared():Void {
		var l:Meters = 10.0;
		var i = new Inches(2);
		Say.that([l < i, i < l, l >= i, i >= l]);
		Say.that([l == i, i == l, l != i, i != l]);
		Say.that([l == 10.0, 10.0 == l, l != 10.0, l == 5.0]);
		Say.that({ var five:Meters = 5.0; [five == i, i == five, five != i]; });
	}

	public static function withBodies():Void {
		var y = new Yards(10);
		var i = new Inches(2);
		Say.that((y + i).get());
		Say.that((i + y).get());
		Say.that(y / i);
		Say.that(i / y);
		Say.that([y < i, i < y, y == i, i == y]);
		Say.that({ var one = new Yards(1); [one == i, i == one]; });
	}

	public static function askedOnce():Void {
		var y = new Yards(10);
		var l:Meters = 10.0;
		var i = new Inches(2);
		Say.that({ Inches.asked = 0; var made = i + y; Inches.asked; });
		Say.that({ Inches.asked = 0; var made = y + i; Inches.asked; });
		Say.that({ Inches.asked = 0; var made = i + l; Inches.asked; });
		Say.that({ Inches.asked = 0; var made = l + i; Inches.asked; });
		Say.that({ Inches.asked = 0; var made = l == i; Inches.asked; });
	}

	public static function words():Void {
		var t:Word = "ab";
		Say.that((t + "c").length);
		Say.that(("c" + t).length);
		Say.that((t + t).length);
		Say.that({ var one:String = t + "c"; one; });
		Say.that({ var two:String = "c" + t; two; });
		Say.that({ var u = t; u += "x"; u += u; [(u : String), "" + u.length]; });
		Say.that([t < "b", "b" < t, t == "ab", "ab" == t]);
		Say.that({ var nothing:Word = null; [nothing == t, nothing == null]; });
	}
}
