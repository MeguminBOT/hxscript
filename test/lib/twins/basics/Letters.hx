package twins.basics;

import twins.basics.Till;

/** Changes of a `String`. */
class Letters {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s = "x"); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s += "x"); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s += 1); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s += 1.5); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s += true); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s += null); r + "," + t.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.s = null); r + "," + t.s + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss = "x"); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss += "x"); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss += 1); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss += 1.5); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss += true); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss += null); r + "," + Till.ss + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.ss = null); r + "," + Till.ss + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] = "x"); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] += "x"); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] += 1); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] += 1.5); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] += true); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] += null); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[1] = null); r + "," + t.ls[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] = "x"); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] += "x"); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] += 1); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] += 1.5); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] += true); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] += null); r + "," + t.ls[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ls[t.at()] = null); r + "," + t.ls[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] = "x"); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] += "x"); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] += 1); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] += 1.5); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] += true); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] += null); r + "," + t.ms["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ms["a"] = null); r + "," + t.ms["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs = "x"); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs += "x"); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs += 1); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs += 1.5); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs += true); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs += null); r + "," + t.gs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gs = null); r + "," + t.gs + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps = "x"); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps += "x"); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps += 1); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps += 1.5); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps += true); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps += null); r + "," + t.ps + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.ps = null); r + "," + t.ps + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs = "x"); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs += "x"); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs += 1); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs += 1.5); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs += true); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs += null); r + "," + Till.qs + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qs = null); r + "," + Till.qs + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v = "x"); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v += "x"); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v += 1); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v += 1.5); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v += true); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v += null); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hs.v = null); r + "," + t.hs.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s = "x"); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s += "x"); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s += 1); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s += 1.5); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s += true); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s += null); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.s = null); r + "," + t.o.s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] = "x"); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] += "x"); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] += 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] += 1.5); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] += true); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] += null); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<String> = ["s", "s"]; var r = (v[0] = null); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a = "x"); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a += "x"); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a += 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a += 1.5); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a += true); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a += null); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:String} = {a: "s"}; var r = (v.a = null); r + "," + v.a + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s = "x"); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s += "x"); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s += 1); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s += 1.5); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s += true); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s += null); r + "," + t.me().s + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().s = null); r + "," + t.me().s + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v = "x"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v += "x"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v += 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v += 1.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v += true); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v += null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var r = (v = null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v = "x"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v += "x"); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v += 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v += 1.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v += true); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v += null); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = "s"; var r = (v = null); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v = "x"); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v += "x"); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v += 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v += 1.5); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v += true); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v += null); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:String = "s"; var f = () -> v; var r = (v = null); r + "," + v + "," + f() + "," + t.count; });
	}
}
