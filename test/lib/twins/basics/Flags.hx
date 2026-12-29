package twins.basics;

import twins.basics.Till;

/** Changes of a `Bool`. */
class Flags {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.b = false); r + "," + t.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.b = !t.b); r + "," + t.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.b = t.b && false); r + "," + t.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.b = t.b || false); r + "," + t.b + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sb = false); r + "," + Till.sb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sb = !Till.sb); r + "," + Till.sb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sb = Till.sb && false); r + "," + Till.sb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sb = Till.sb || false); r + "," + Till.sb + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[1] = false); r + "," + t.lb[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[1] = !t.lb[1]); r + "," + t.lb[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[1] = t.lb[1] && false); r + "," + t.lb[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[1] = t.lb[1] || false); r + "," + t.lb[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[t.at()] = false); r + "," + t.lb[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[t.at()] = !t.lb[t.at()]); r + "," + t.lb[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[t.at()] = t.lb[t.at()] && false); r + "," + t.lb[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lb[t.at()] = t.lb[t.at()] || false); r + "," + t.lb[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mb["a"] = false); r + "," + t.mb["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mb["a"] = !t.mb["a"]); r + "," + t.mb["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mb["a"] = t.mb["a"] && false); r + "," + t.mb["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mb["a"] = t.mb["a"] || false); r + "," + t.mb["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gb = false); r + "," + t.gb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gb = !t.gb); r + "," + t.gb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gb = t.gb && false); r + "," + t.gb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gb = t.gb || false); r + "," + t.gb + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pb = false); r + "," + t.pb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pb = !t.pb); r + "," + t.pb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pb = t.pb && false); r + "," + t.pb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pb = t.pb || false); r + "," + t.pb + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qb = false); r + "," + Till.qb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qb = !Till.qb); r + "," + Till.qb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qb = Till.qb && false); r + "," + Till.qb + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qb = Till.qb || false); r + "," + Till.qb + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hb.v = false); r + "," + t.hb.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hb.v = !t.hb.v); r + "," + t.hb.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hb.v = t.hb.v && false); r + "," + t.hb.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hb.v = t.hb.v || false); r + "," + t.hb.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.b = false); r + "," + t.o.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.b = !t.o.b); r + "," + t.o.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.b = t.o.b && false); r + "," + t.o.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.b = t.o.b || false); r + "," + t.o.b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Bool> = [true, true]; var r = (v[0] = false); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Bool> = [true, true]; var r = (v[0] = !v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Bool> = [true, true]; var r = (v[0] = v[0] && false); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Bool> = [true, true]; var r = (v[0] = v[0] || false); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Bool} = {a: true}; var r = (v.a = false); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Bool} = {a: true}; var r = (v.a = !v.a); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Bool} = {a: true}; var r = (v.a = v.a && false); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Bool} = {a: true}; var r = (v.a = v.a || false); r + "," + v.a + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().b = false); r + "," + t.me().b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().b = !t.me().b); r + "," + t.me().b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().b = t.me().b && false); r + "," + t.me().b + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().b = t.me().b || false); r + "," + t.me().b + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var r = (v = false); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var r = (v = !v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var r = (v = v && false); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var r = (v = v || false); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = true; var r = (v = false); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = true; var r = (v = !v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = true; var r = (v = v && false); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = true; var r = (v = v || false); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var f = () -> v; var r = (v = false); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var f = () -> v; var r = (v = !v); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var f = () -> v; var r = (v = v && false); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Bool = true; var f = () -> v; var r = (v = v || false); r + "," + v + "," + f() + "," + t.count; });
	}
}
