package twins.basics;

import twins.basics.Till;

/** Changes of a `Null<Int>`. */
class Perhaps {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n = 5); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n = null); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n += 1); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n *= 2); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n++); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.n); r + "," + t.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.n ??= 9); r + "," + t.n + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn = 5); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn = null); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn += 1); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn *= 2); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn++); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.sn); r + "," + Till.sn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sn ??= 9); r + "," + Till.sn + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1] = 5); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1] = null); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1] += 1); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1] *= 2); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1]++); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.ln[1]); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[1] ??= 9); r + "," + t.ln[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[t.at()] = 5); r + "," + t.ln[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[t.at()] = null); r + "," + t.ln[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[t.at()] += 1); r + "," + t.ln[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[t.at()] *= 2); r + "," + t.ln[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ln[t.at()]++); r + "," + t.ln[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.ln[t.at()]); r + "," + t.ln[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"] = 5); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"] = null); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"] += 1); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"] *= 2); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"]++); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.mn["a"]); r + "," + t.mn["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mn["a"] ??= 9); r + "," + t.mn["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gn = 5); r + "," + t.gn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gn = null); r + "," + t.gn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gn += 1); r + "," + t.gn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gn *= 2); r + "," + t.gn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gn++); r + "," + t.gn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.gn); r + "," + t.gn + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pn = 5); r + "," + t.pn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pn = null); r + "," + t.pn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pn += 1); r + "," + t.pn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pn *= 2); r + "," + t.pn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pn++); r + "," + t.pn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.pn); r + "," + t.pn + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qn = 5); r + "," + Till.qn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qn = null); r + "," + Till.qn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qn += 1); r + "," + Till.qn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qn *= 2); r + "," + Till.qn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qn++); r + "," + Till.qn + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.qn); r + "," + Till.qn + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v = 5); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v = null); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v += 1); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v *= 2); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v++); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.hn.v); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hn.v ??= 9); r + "," + t.hn.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n = 5); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n = null); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n += 1); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n *= 2); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n++); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.o.n); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.n ??= 9); r + "," + t.o.n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0] = 5); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0] = null); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0] += 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0] *= 2); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0]++); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (++v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Null<Int>> = [4, 4]; var r = (v[0] ??= 9); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a = 5); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a = null); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a += 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a *= 2); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a++); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (++v.a); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Null<Int>} = {a: 4}; var r = (v.a ??= 9); r + "," + v.a + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().n = 5); r + "," + t.me().n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().n = null); r + "," + t.me().n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().n += 1); r + "," + t.me().n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().n *= 2); r + "," + t.me().n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().n++); r + "," + t.me().n + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.me().n); r + "," + t.me().n + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v = 5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v = null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v += 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v *= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v ??= 9); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v = 5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v = null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v += 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v *= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var r = (v ??= 9); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v = 5); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v = null); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v += 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v *= 2); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v++); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (++v); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Null<Int> = 4; var f = () -> v; var r = (v ??= 9); r + "," + v + "," + f() + "," + t.count; });
	}
}
