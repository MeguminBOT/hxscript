package twins.gaps;

import haxe.ds.Vector;

/** What a `Vector` begins with. */
class Vectors {
	static var shared = new Vector(3);
	static var written:Vector<Float> = new Vector<Float>(2);

	@:judges(cpp, hl)
	public static function ofWrittenTypes():Void {
		var a = new Vector<Int>(2);
		var b = new Vector<Float>(2);
		var c = new Vector<Bool>(2);
		var d = new Vector<String>(2);
		var e = new Vector<Null<Int>>(2);
		var f:Vector<Int> = new Vector(2);
		Say.that(a.toArray());
		Say.that(b.toArray());
		Say.that([for (x in c) x ? 1 : 0]);
		Say.that(d.toArray());
		Say.that(e.toArray());
		Say.that(f.toArray());
		Say.that(written.toArray());
	}

	@:judges(cpp, hl)
	public static function byTheFirstUse():Void {
		var a = new Vector(2);
		Say.that(a[0] == 0);
		Say.that(a.toArray());
		var b = new Vector(3);
		b[1] = true;
		Say.that([for (x in b) x ? 1 : 0]);
		var c = new Vector(2);
		c[1] = "x";
		Say.that(c.toArray());
		var d = new Vector(2);
		d[1] = 0.5;
		Say.that(d.toArray());
		var e = new Vector(2);
		Say.that(e[0] + 1);
		Say.that(e.toArray());
		var f = new Vector(2);
		if (!f[0])
			f[1] = true;
		Say.that([for (x in f) x ? 1 : 0]);
		shared[0] = 2.5;
		Say.that(shared.toArray());
	}

	@:judges(cpp, hl)
	public static function byWhatItIsFilledFrom():Void {
		var a = Vector.fromArrayCopy([0, 1, 2]);
		var b = new Vector(3);
		Vector.blit(a, 0, b, 1, 1);
		Say.that(b.toArray());
		var c = new Vector(2);
		Vector.blit(c, 0, a, 0, 1);
		Say.that(c.toArray());
		Say.that(a.toArray());
		var d = new Vector(2);
		total(d);
		Say.that(d.toArray());
		var e = new Vector(2);
		var f:Vector<Float> = e;
		Say.that(e.toArray());
		Say.that(f.toArray());
	}

	static function total(v:Vector<Int>):Int {
		var s:Int = 0;
		for (x in v)
			s += x;
		return s;
	}

	@:judges(cpp, hl)
	public static function reckonedWith():Void {
		var a = new Vector(3);
		for (i in 0...3)
			a[i] += i;
		Say.that(a.toArray());
		var b = new Vector(3);
		b[1]++;
		Say.that(b.toArray());
		var c = new Vector(3);
		c[0] = 0.5;
		c[1] -= 1;
		Say.that(c.toArray());
	}
}
