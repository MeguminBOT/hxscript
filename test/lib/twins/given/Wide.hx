package twins.given;

import haxe.Int64;

using haxe.Int64;

/** Whole numbers of 64 bits whose functions are called on the values. */
class Wide {
	static function of(?i:Int64):Int return i == null ? -1 : i.toInt();
	static function plain(i:Int64):Int return i.toInt() + 1;

	public static function called():Void {
		var a:Int64 = 32.ofInt();
		var b:Int64 = (-4).ofInt();
		Say.that(of());
		Say.that(of(Int64.make(0, 1)));
		Say.that(plain(a));
		Say.that(a.eq(b));
		Say.that(a.compare(b));
		Say.that(a.add(b).toInt());
		Say.that(a.mul(b).toInt());
		Say.that((a * 2 - b).toInt());
		Say.that(a.neg().toInt());
		Say.that(a.toStr() + b.toStr() + a.div(b).toStr());
		var n:Null<Int64> = null;
		n = a;
		Say.that(n.toInt());
		var list = [a, b];
		Say.that(list[1].toInt());
		for (one in list)
			Say.that(one.toInt());
		var d = {v: a};
		Say.that(d.v.toInt());
	}

	public static function large():Void {
		var min = Int64.parseString("-9223372036854775808");
		var z = Int64.sub(Int64.parseString("2147483647"), Int64.parseString("9223372036854775807"));
		var ten = Int64.make(0, 10);
		Say.that(min == -min);
		Say.that(z.toStr());
		Say.that(Int64.divMod(z, ten).modulus.low);
		Say.that((-z).low);
		Say.that((-z).high);
		Say.that(z.divMod(ten).quotient.toStr());
	}

	public static function captured():Void {
		var a = Int64.make(0xFF00FF00, 0xF0F0F0F0), b = Int64.make(0xFF00FF00, 0xF0F0F0F0);
		function set(v:Int64) b = v;
		Say.that(a.compare(b));
		set(Int64.make(0xFF00FF00, 0xFF0));
		Say.that(b.compare(Int64.make(0xFF00FF00, 0xFF0)));
		Say.that(b.high);
		var all:Array<Int64> = [];
		all.push(1);
		all.push(b);
		Say.that(all[0].low);
		Say.that(all[1].low);
		Say.that(all.map(v -> v.toStr()).join(";"));
	}
}
