package twins.converted;

import twins.converted.Till;

/** The value of an assignment. */
class Assigned {
	public static function field():Void {
		Say.that({ var t = new Till(); (t.c = 2.5).show() + t.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.c = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.c = new Cents(5)).show() + t.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.c = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.c += 2.5).show() + t.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.c += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.c -= new Cents(5)).show() + t.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.c -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.c = 2.5) + Till.takes(t.c += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.c = 2.5; e.show() + t.c.show(); });
		Say.that({ var t = new Till(); var a = [t.c = 2.5, t.c = 3.5]; a[0].show() + a[1].show() + t.c.show(); });
	}

	public static function element():Void {
		Say.that({ var t = new Till(); (t.l[0] = 2.5).show() + t.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.l[0] = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.l[0] = new Cents(5)).show() + t.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.l[0] = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.l[0] += 2.5).show() + t.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.l[0] += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.l[0] -= new Cents(5)).show() + t.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.l[0] -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.l[0] = 2.5) + Till.takes(t.l[0] += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.l[0] = 2.5; e.show() + t.l[0].show(); });
		Say.that({ var t = new Till(); var a = [t.l[0] = 2.5, t.l[0] = 3.5]; a[0].show() + a[1].show() + t.l[0].show(); });
	}

	public static function mapped():Void {
		Say.that({ var t = new Till(); (t.m["a"] = 2.5).show() + t.m["a"].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.m["a"] = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.m["a"] = new Cents(5)).show() + t.m["a"].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.m["a"] = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.m["a"] += 2.5).show() + t.m["a"].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.m["a"] += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.m["a"] -= new Cents(5)).show() + t.m["a"].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.m["a"] -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.m["a"] = 2.5) + Till.takes(t.m["a"] += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.m["a"] = 2.5; e.show() + t.m["a"].show(); });
		Say.that({ var t = new Till(); var a = [t.m["a"] = 2.5, t.m["a"] = 3.5]; a[0].show() + a[1].show() + t.m["a"].show(); });
	}

	public static function inStructure():Void {
		Say.that({ var t = new Till(); (t.s.c = 2.5).show() + t.s.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.c = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.s.c = new Cents(5)).show() + t.s.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.c = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.s.c += 2.5).show() + t.s.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.c += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.s.c -= new Cents(5)).show() + t.s.c.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.c -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.s.c = 2.5) + Till.takes(t.s.c += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.s.c = 2.5; e.show() + t.s.c.show(); });
		Say.that({ var t = new Till(); var a = [t.s.c = 2.5, t.s.c = 3.5]; a[0].show() + a[1].show() + t.s.c.show(); });
	}

	public static function inListOfStructure():Void {
		Say.that({ var t = new Till(); (t.s.l[1] = 2.5).show() + t.s.l[1].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.l[1] = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.s.l[1] = new Cents(5)).show() + t.s.l[1].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.l[1] = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.s.l[1] += 2.5).show() + t.s.l[1].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.l[1] += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.s.l[1] -= new Cents(5)).show() + t.s.l[1].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.s.l[1] -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.s.l[1] = 2.5) + Till.takes(t.s.l[1] += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.s.l[1] = 2.5; e.show() + t.s.l[1].show(); });
		Say.that({ var t = new Till(); var a = [t.s.l[1] = 2.5, t.s.l[1] = 3.5]; a[0].show() + a[1].show() + t.s.l[1].show(); });
	}

	public static function inObject():Void {
		Say.that({ var t = new Till(); (t.g.v = 2.5).show() + t.g.v.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.v = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.g.v = new Cents(5)).show() + t.g.v.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.v = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.g.v += 2.5).show() + t.g.v.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.v += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.g.v -= new Cents(5)).show() + t.g.v.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.v -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.g.v = 2.5) + Till.takes(t.g.v += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.g.v = 2.5; e.show() + t.g.v.show(); });
		Say.that({ var t = new Till(); var a = [t.g.v = 2.5, t.g.v = 3.5]; a[0].show() + a[1].show() + t.g.v.show(); });
	}

	public static function inListOfObject():Void {
		Say.that({ var t = new Till(); (t.g.l[0] = 2.5).show() + t.g.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.l[0] = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.g.l[0] = new Cents(5)).show() + t.g.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.l[0] = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.g.l[0] += 2.5).show() + t.g.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.l[0] += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.g.l[0] -= new Cents(5)).show() + t.g.l[0].show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.g.l[0] -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.g.l[0] = 2.5) + Till.takes(t.g.l[0] += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.g.l[0] = 2.5; e.show() + t.g.l[0].show(); });
		Say.that({ var t = new Till(); var a = [t.g.l[0] = 2.5, t.g.l[0] = 3.5]; a[0].show() + a[1].show() + t.g.l[0].show(); });
	}

	public static function watched():Void {
		Say.that({ var t = new Till(); (t.p = 2.5).show() + t.p.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.p = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.p = new Cents(5)).show() + t.p.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.p = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.p += 2.5).show() + t.p.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.p += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.p -= new Cents(5)).show() + t.p.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.p -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.p = 2.5) + Till.takes(t.p += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.p = 2.5; e.show() + t.p.show(); });
		Say.that({ var t = new Till(); var a = [t.p = 2.5, t.p = 3.5]; a[0].show() + a[1].show() + t.p.show(); });
	}

	public static function accessed():Void {
		Say.that({ var t = new Till(); (t.q = 2.5).show() + t.q.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.q = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.q = new Cents(5)).show() + t.q.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.q = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.q += 2.5).show() + t.q.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.q += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.q -= new Cents(5)).show() + t.q.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.q -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.q = 2.5) + Till.takes(t.q += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.q = 2.5; e.show() + t.q.show(); });
		Say.that({ var t = new Till(); var a = [t.q = 2.5, t.q = 3.5]; a[0].show() + a[1].show() + t.q.show(); });
	}

	public static function withoutType():Void {
		Say.that({ var t = new Till(); (t.u = 2.5).show() + t.u.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.u = 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.u = new Cents(5)).show() + t.u.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.u = new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); (t.u += 2.5).show() + t.u.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.u += 2.5); d.show(); });
		Say.that({ var t = new Till(); (t.u -= new Cents(5)).show() + t.u.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.u -= new Cents(5)); d.show(); });
		Say.that({ var t = new Till(); Till.takes(t.u = 2.5) + Till.takes(t.u += 1.5); });
		Say.that({ var t = new Till(); var e:Cents = 0; e = t.u = 2.5; e.show() + t.u.show(); });
		Say.that({ var t = new Till(); var a = [t.u = 2.5, t.u = 3.5]; a[0].show() + a[1].show() + t.u.show(); });
	}

	public static function ofClass():Void {
		Say.that({ Till.sc = 1; (Till.sc = 2.5).show() + Till.sc.show(); });
		Say.that({ Till.sc = 1; var d:Cents = (Till.sc = 2.5); d.show(); });
		Say.that({ Till.sc = 1; (Till.sc = new Cents(5)).show() + Till.sc.show(); });
		Say.that({ Till.sc = 1; var d:Cents = (Till.sc = new Cents(5)); d.show(); });
		Say.that({ Till.sc = 1; (Till.sc += 2.5).show() + Till.sc.show(); });
		Say.that({ Till.sc = 1; var d:Cents = (Till.sc += 2.5); d.show(); });
		Say.that({ Till.sc = 1; (Till.sc -= new Cents(5)).show() + Till.sc.show(); });
		Say.that({ Till.sc = 1; var d:Cents = (Till.sc -= new Cents(5)); d.show(); });
		Say.that({ Till.sc = 1; Till.takes(Till.sc = 2.5) + Till.takes(Till.sc += 1.5); });
		Say.that({ Till.sc = 1; var e:Cents = 0; e = Till.sc = 2.5; e.show() + Till.sc.show(); });
		Say.that({ Till.sc = 1; var a = [Till.sc = 2.5, Till.sc = 3.5]; a[0].show() + a[1].show() + Till.sc.show(); });
	}

	public static function inObjectOfClass():Void {
		Say.that({ Till.sg = new Gen<Cents>(1); (Till.sg.v = 2.5).show() + Till.sg.v.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); var d:Cents = (Till.sg.v = 2.5); d.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); (Till.sg.v = new Cents(5)).show() + Till.sg.v.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); var d:Cents = (Till.sg.v = new Cents(5)); d.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); (Till.sg.v += 2.5).show() + Till.sg.v.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); var d:Cents = (Till.sg.v += 2.5); d.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); (Till.sg.v -= new Cents(5)).show() + Till.sg.v.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); var d:Cents = (Till.sg.v -= new Cents(5)); d.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); Till.takes(Till.sg.v = 2.5) + Till.takes(Till.sg.v += 1.5); });
		Say.that({ Till.sg = new Gen<Cents>(1); var e:Cents = 0; e = Till.sg.v = 2.5; e.show() + Till.sg.v.show(); });
		Say.that({ Till.sg = new Gen<Cents>(1); var a = [Till.sg.v = 2.5, Till.sg.v = 3.5]; a[0].show() + a[1].show() + Till.sg.v.show(); });
	}

	public static function local():Void {
		Say.that({ var v:Cents = 1; (v = 2.5).show() + v.show(); });
		Say.that({ var v:Cents = 1; var d:Cents = (v = 2.5); d.show(); });
		Say.that({ var v:Cents = 1; (v = new Cents(5)).show() + v.show(); });
		Say.that({ var v:Cents = 1; var d:Cents = (v = new Cents(5)); d.show(); });
		Say.that({ var v:Cents = 1; (v += 2.5).show() + v.show(); });
		Say.that({ var v:Cents = 1; var d:Cents = (v += 2.5); d.show(); });
		Say.that({ var v:Cents = 1; (v -= new Cents(5)).show() + v.show(); });
		Say.that({ var v:Cents = 1; var d:Cents = (v -= new Cents(5)); d.show(); });
		Say.that({ var v:Cents = 1; Till.takes(v = 2.5) + Till.takes(v += 1.5); });
		Say.that({ var v:Cents = 1; var e:Cents = 0; e = v = 2.5; e.show() + v.show(); });
		Say.that({ var v:Cents = 1; var a = [v = 2.5, v = 3.5]; a[0].show() + a[1].show() + v.show(); });
	}

	public static function localList():Void {
		Say.that({ var w:Array<Cents> = [1, 2]; (w[1] = 2.5).show() + w[1].show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; var d:Cents = (w[1] = 2.5); d.show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; (w[1] = new Cents(5)).show() + w[1].show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; var d:Cents = (w[1] = new Cents(5)); d.show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; (w[1] += 2.5).show() + w[1].show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; var d:Cents = (w[1] += 2.5); d.show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; (w[1] -= new Cents(5)).show() + w[1].show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; var d:Cents = (w[1] -= new Cents(5)); d.show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; Till.takes(w[1] = 2.5) + Till.takes(w[1] += 1.5); });
		Say.that({ var w:Array<Cents> = [1, 2]; var e:Cents = 0; e = w[1] = 2.5; e.show() + w[1].show(); });
		Say.that({ var w:Array<Cents> = [1, 2]; var a = [w[1] = 2.5, w[1] = 3.5]; a[0].show() + a[1].show() + w[1].show(); });
	}

	public static function localStructure():Void {
		Say.that({ var z:Held = {c: 1}; (z.c = 2.5).show() + z.c.show(); });
		Say.that({ var z:Held = {c: 1}; var d:Cents = (z.c = 2.5); d.show(); });
		Say.that({ var z:Held = {c: 1}; (z.c = new Cents(5)).show() + z.c.show(); });
		Say.that({ var z:Held = {c: 1}; var d:Cents = (z.c = new Cents(5)); d.show(); });
		Say.that({ var z:Held = {c: 1}; (z.c += 2.5).show() + z.c.show(); });
		Say.that({ var z:Held = {c: 1}; var d:Cents = (z.c += 2.5); d.show(); });
		Say.that({ var z:Held = {c: 1}; (z.c -= new Cents(5)).show() + z.c.show(); });
		Say.that({ var z:Held = {c: 1}; var d:Cents = (z.c -= new Cents(5)); d.show(); });
		Say.that({ var z:Held = {c: 1}; Till.takes(z.c = 2.5) + Till.takes(z.c += 1.5); });
		Say.that({ var z:Held = {c: 1}; var e:Cents = 0; e = z.c = 2.5; e.show() + z.c.show(); });
		Say.that({ var z:Held = {c: 1}; var a = [z.c = 2.5, z.c = 3.5]; a[0].show() + a[1].show() + z.c.show(); });
	}

	public static function localObject():Void {
		Say.that({ var y = new Gen<Cents>(1); (y.v = 2.5).show() + y.v.show(); });
		Say.that({ var y = new Gen<Cents>(1); var d:Cents = (y.v = 2.5); d.show(); });
		Say.that({ var y = new Gen<Cents>(1); (y.v = new Cents(5)).show() + y.v.show(); });
		Say.that({ var y = new Gen<Cents>(1); var d:Cents = (y.v = new Cents(5)); d.show(); });
		Say.that({ var y = new Gen<Cents>(1); (y.v += 2.5).show() + y.v.show(); });
		Say.that({ var y = new Gen<Cents>(1); var d:Cents = (y.v += 2.5); d.show(); });
		Say.that({ var y = new Gen<Cents>(1); (y.v -= new Cents(5)).show() + y.v.show(); });
		Say.that({ var y = new Gen<Cents>(1); var d:Cents = (y.v -= new Cents(5)); d.show(); });
		Say.that({ var y = new Gen<Cents>(1); Till.takes(y.v = 2.5) + Till.takes(y.v += 1.5); });
		Say.that({ var y = new Gen<Cents>(1); var e:Cents = 0; e = y.v = 2.5; e.show() + y.v.show(); });
		Say.that({ var y = new Gen<Cents>(1); var a = [y.v = 2.5, y.v = 3.5]; a[0].show() + a[1].show() + y.v.show(); });
	}

	public static function localMap():Void {
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; (k["a"] = 2.5).show() + k["a"].show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var d:Cents = (k["a"] = 2.5); d.show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; (k["a"] = new Cents(5)).show() + k["a"].show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var d:Cents = (k["a"] = new Cents(5)); d.show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; (k["a"] += 2.5).show() + k["a"].show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var d:Cents = (k["a"] += 2.5); d.show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; (k["a"] -= new Cents(5)).show() + k["a"].show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var d:Cents = (k["a"] -= new Cents(5)); d.show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; Till.takes(k["a"] = 2.5) + Till.takes(k["a"] += 1.5); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var e:Cents = 0; e = k["a"] = 2.5; e.show() + k["a"].show(); });
		Say.that({ var k:Map<String, Cents> = ["a" => 1]; var a = [k["a"] = 2.5, k["a"] = 3.5]; a[0].show() + a[1].show() + k["a"].show(); });
	}

	public static function filling():Void {
		Say.that({ var t = new Till(); (t.n ??= 2.5).show() + t.n.show(); });
		Say.that({ var t = new Till(); var d:Cents = (t.n ??= 2.5); d.show() + (t.n ??= 7.5).show(); });
		Say.that({ var v:Null<Cents> = null; (v ??= 2.5).show() + v.show(); });
		Say.that({ var v:Null<Cents> = null; var d:Cents = (v ??= 2.5); d.show() + (v ??= 7.5).show(); });
	}
}
