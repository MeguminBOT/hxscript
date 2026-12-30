package twins.gaps;

import twins.gaps.Lent;

/** Lists nothing is written down about, as they come out of a text, a structure or a loose variable. */
class Loose {
	@:judges(cpp, hl)
	public static function outOfATextWithATypeWritten():Void {
		var a:Array<Int> = haxe.Json.parse("[1,2]");
		var b:Array<String> = haxe.Json.parse('["a"]');
		var c:Row = haxe.Json.parse('{"cells":[1],"names":["a"],"parts":[0.5],"truths":[true]}');
		Say.that(b[5]);
		Say.that(c.names[5]);
		Say.that(a.length);
		Say.that(c.cells.length);
	}

	@:judges(cpp, hl)
	public static function asLooseLists():Void {
		var a:Array<Dynamic> = [1, 2];
		var b:Array<Dynamic> = [];
		b.push(1);
		Say.that(a[5]);
		Say.that(b[5]);
		a[4] = 5;
		Say.that(a);
		a.resize(6);
		Say.that(a);
		Say.that(a[3] == null);
		var c:Array<Dynamic> = [true];
		c[2] = 1.5;
		Say.that(c);
		var d:Array<Dynamic> = ["a", 1];
		Say.that(d[4]);
	}

	@:judges(cpp, hl)
	public static function outOfAText():Void {
		var a = haxe.Json.parse("[1,2,3]");
		Say.that(a[5]);
		Say.that(a[5] == null);
		var o = haxe.Json.parse('{"l":[1,2,3],"o":{"l":[1.5]}}');
		Say.that(o.l[5]);
		Say.that(o.l[5] == null);
		Say.that(o.o.l[7]);
		var p = Lent.parsed("[1,2]");
		Say.that(p[5]);
		Say.that(p[5] == null);
	}
}
