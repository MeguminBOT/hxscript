package twins.gaps;

import twins.gaps.Lent;

/** Lists of values of abstracts, whose gaps hold what stands under them. */
class Named {
	@:judges(cpp, hl)
	public static function overNumbers():Void {
		var a:Array<Meters> = [1.5];
		var b:Array<Steps> = [new Steps(4)];
		Say.that(a[5].show());
		Say.that(b[5].show());
		a[2] = 2.5;
		b[2] = 5;
		Say.that([for (x in a) x.show()]);
		Say.that([for (x in b) x.show()]);
		Say.that((b[7] + b[0]).show());
		Say.that((a[7] : Float));
		var c = [];
		c.push(new Steps(3));
		Say.that(c[5].show());
		var d = [];
		d[2] = new Steps(3);
		Say.that([for (x in d) x.show()]);
	}

	@:judges(cpp, hl)
	public static function overConstants():Void {
		var a:Array<Level> = [High];
		Say.that(a[5].show());
		Say.that(a[5] == Low);
		a[2] = High;
		Say.that([for (x in a) x.show()]);
		Say.that(switch (a[1]) { case Low: "low"; case High: "high"; });
		var b:Array<Word> = [One];
		Say.that(b[5] == null);
		b[2] = Two;
		Say.that(b[1] == null);
		Say.that(b);
	}

	@:judges(cpp, hl)
	public static function overWholes():Void {
		var a:Array<UInt> = [1];
		Say.that(a[5]);
		a[3] = 2;
		Say.that(a);
		a[5]++;
		Say.that(a);
		Say.that(a[9] - 1 > 0);
	}
}
