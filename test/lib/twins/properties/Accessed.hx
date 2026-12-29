package twins.properties;

import twins.properties.Till;

/** Properties read and written in every way. */
class Accessed {
	public static function reading():Void {
		Say.that({ var t = new Till(); t.name + Till.log; });
		Say.that({ var t = new Till(); t.name = "a"; t.name + Till.log; });
		Say.that({ var t = new Till(); var r = t.name = "a"; r + Till.log; });
		Say.that({ var t = new Till(); t.name += "b"; t.name + Till.log; });
		Say.that({ var t = new Till(); var r = t.name += "b"; r + Till.log; });
		Say.that({ var t:Named = new Till(); t.name = "i"; t.name + t.id + t.only + Till.log; });
		Say.that({ var t:Named = new Low(); t.name = "i"; t.name + t.id + t.only + Till.log; });
		Say.that({ var t = new Till(); t.id + t.only; });
	}

	public static function writing():Void {
		Say.that({ var t = new Till(); t.kept = -4; t.kept + Till.log; });
		Say.that({ var t = new Till(); var r = (t.kept = -4); r + "," + t.kept; });
		Say.that({ var t = new Till(); t.kept += 4; t.kept -= 9; t.kept + Till.log; });
		Say.that({ var t = new Till(); var a = t.kept++; var b = ++t.kept; a + "," + b + "," + t.kept + Till.log; });
		Say.that({ var t = new Till(); var a = t.kept--; var b = --t.kept; a + "," + b + "," + t.kept + Till.log; });
		Say.that({ var t = new Till(); t.both + ""; });
		Say.that({ var t = new Till(); t.both = 4; t.both + ""; });
		Say.that({ var t = new Till(); var r = (t.both = 4); r + "," + t.both; });
		Say.that({ var t = new Till(); t.both += 1; t.both + ""; });
		Say.that({ var t = new Till(); var r = t.both++; r + "," + t.both; });
		Say.that({ var t = new Till(); var r = ++t.both; r + "," + t.both; });
	}

	public static function others():Void {
		Say.that({ var t = new Till(); t.lazy.push(3); t.lazy.length + Till.log; });
		Say.that({ var t = new Till(); t.float = 2; t.float / 4; });
		Say.that({ var t = new Till(); t.float += 1; t.float *= 3; t.float; });
		Say.that({ var t = new Till(); t.float++; t.float; });
		Say.that({ var t = new Till(); t.self.self.name = "q"; Till.log; });
		Say.that({ var t = new Till(); t.self.kept += 2; t.kept + Till.log; });
		Say.that({ var t = new Till(); t.self.kept++; t.kept + Till.log; });
		Say.that({ var t = new Till(); t.maybe = 3; t.maybe = null; (t.maybe == null) + Till.log; });
		Say.that({ var t = new Till(); t.fn(4); });
		Say.that({ var t = new Till(); var f = t.fn; f(5); });
	}

	public static function ofClass():Void {
		Say.that({ var t = new Till(); Till.total = 5; Till.total += 2; Till.total + Till.log; });
		Say.that({ var t = new Till(); var r = Till.total++; r + "," + ++Till.total + Till.log; });
		Say.that({ var t = new Till(); var r = (Till.total = 9); r + Till.total; });
		Say.that(Till.sid);
		Say.that({ Till.skept = 5; Till.skept; });
		Say.that({ Till.skept = 5; Till.skept += 1; Till.skept; });
		Say.that({ Till.skept = 5; var r = Till.skept++; r + "," + Till.skept; });
	}

	public static function within():Void {
		Say.that(new Till().inside());
		Say.that(new Till().direct());
	}

	public static function overridden():Void {
		Say.that({ var t = new Low(); t.name; });
		Say.that({ var t = new Low(); t.name = "z"; t.name; });
		Say.that({ var t = new Low(); t.kept = 1; t.kept; });
		Say.that({ var t = new Low(); t.kept += 1; t.kept; });
		Say.that({ var t = new Low(); t.only; });
		Say.that(new Low().up());
		Say.that(new Low().sets());
		Say.that(new Low().inside());
		Say.that({ var t:Till = new Low(); t.name + t.only + t.kept; });
		Say.that({ var t:Till = new Low(); t.kept = 3; t.kept++; t.kept; });
	}

	public static function ofAbstract():Void {
		Say.that({ var w:Wrap = new Till(); w.n = 5; w.n += 2; w.n; });
		Say.that({ var w:Wrap = new Till(); w.n = -5; w.n + w.up; });
		Say.that({ var w:Wrap = new Low(); w.n = 5; w.n + w.up; });
		Say.that({ var t = new Till(); var w:Wrap = t; w.n++; t.kept; });
	}

	public static function reflected():Void {
		Say.that({ var t = new Till(); Reflect.getProperty(t, "name") + Till.log; });
		Say.that({ var t = new Till(); Reflect.setProperty(t, "name", "r"); Reflect.getProperty(t, "name") + Till.log; });
		Say.that({ var t = new Till(); Reflect.setProperty(t, "kept", -3); t.kept + Till.log; });
		Say.that({ var t = new Till(); Reflect.getProperty(t, "only") + Reflect.getProperty(t, "id"); });
		Say.that({ var t = new Low(); Reflect.setProperty(t, "kept", 1); Reflect.getProperty(t, "kept"); });
	}

	public static function inExpressions():Void {
		Say.that({ var t = new Till(); var s = '${t.name}-${t.only}'; s; });
		Say.that({ var t = new Till(); [t.name, t.name = "l", t.name].join(",") + Till.log; });
		Say.that({ var t = new Till(); var o = {a: t.kept = 4, b: t.kept}; o.a + o.b; });
		Say.that({ var t = new Till(); t.kept = t.kept + t.both * 2; t.kept; });
		Say.that({ var t = new Till(); t.kept = t.id > 2 ? 5 : 6; t.kept; });
		Say.that({ var t = new Till(); switch (t.kept) { case 1: "one"; case _: "other"; }; });
		Say.that({ var t = new Till(); if (t.kept == 1 && t.name == "u") Till.log; else "no"; });
		Say.that({ var t = new Till(); var n = 0; while (t.kept < 5) { t.kept++; n++; }; n + "," + t.kept; });
		Say.that({ var t = new Till(); for (i in 0...t.kept + 2) t.kept += i; t.kept; });
		Say.that({ var l = [new Till(), new Till()]; for (t in l) t.kept = 6; l[0].kept + l[1].kept; });
		Say.that({ var t = new Till(); var f = () -> t.kept++; f(); f(); t.kept; });
		Say.that({ var t = new Till(); (t.kept = 3) + (t.kept = 4) + t.kept; });
		Say.that({ var t = new Till(); t.kept = t.both = 6; t.kept + "," + t.both; });
		Say.that({ var t = new Till(); var u = new Till(); t.kept = u.kept = 8; t.kept + u.kept; });
		Say.that({ var t = new Till(); t.name.length + t.lazy[1] + t.lazy.length; });
		Say.that({ var t = new Till(); t.lazy[0] = 9; t.lazy[0]++; t.lazy.join(","); });
		Say.that({ var t = new Till(); t?.name + t?.self?.id; });
		Say.that({ var t:Till = null; t?.name; });
		Say.that({ var t = new Till(); (t.maybe ?? 7) + (t.maybe == null ? 1 : 2); });
	}
}
