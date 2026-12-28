package twins.basics;

import twins.basics.Till;

/** Changes of what is declared as `Dynamic`. */
class Anything {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.d = "x"); r + "," + t.d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.d = null); r + "," + t.d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.d += "y"); r + "," + t.d + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sd = "x"); r + "," + Till.sd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sd = null); r + "," + Till.sd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sd += "y"); r + "," + Till.sd + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[1] = "x"); r + "," + t.ld[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[1] = null); r + "," + t.ld[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[1] += "y"); r + "," + t.ld[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[t.at()] = "x"); r + "," + t.ld[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[t.at()] = null); r + "," + t.ld[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ld[t.at()] += "y"); r + "," + t.ld[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.md["a"] = "x"); r + "," + t.md["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.md["a"] = null); r + "," + t.md["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.md["a"] += "y"); r + "," + t.md["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gd = "x"); r + "," + t.gd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gd = null); r + "," + t.gd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gd += "y"); r + "," + t.gd + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pd = "x"); r + "," + t.pd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pd = null); r + "," + t.pd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pd += "y"); r + "," + t.pd + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qd = "x"); r + "," + Till.qd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qd = null); r + "," + Till.qd + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qd += "y"); r + "," + Till.qd + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hd.v = "x"); r + "," + t.hd.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hd.v = null); r + "," + t.hd.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hd.v += "y"); r + "," + t.hd.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.d = "x"); r + "," + t.o.d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.d = null); r + "," + t.o.d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.d += "y"); r + "," + t.o.d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Dynamic> = [5, 5]; var r = (v[0] = "x"); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Dynamic> = [5, 5]; var r = (v[0] = null); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Dynamic> = [5, 5]; var r = (v[0] += "y"); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Dynamic} = {a: 5}; var r = (v.a = "x"); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Dynamic} = {a: 5}; var r = (v.a = null); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Dynamic} = {a: 5}; var r = (v.a += "y"); r + "," + v.a + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().d = "x"); r + "," + t.me().d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().d = null); r + "," + t.me().d + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().d += "y"); r + "," + t.me().d + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var r = (v = "x"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var r = (v = null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var r = (v += "y"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v += 1); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var f = () -> v; var r = (v = "x"); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var f = () -> v; var r = (v = null); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Dynamic = 5; var f = () -> v; var r = (v += "y"); r + "," + v + "," + f() + "," + t.count; });
	}
}
