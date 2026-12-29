package twins.untold;

import twins.untold.Till;

/** Empty maps. */
class Maps {
	public static function mapsCalled():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); m["a"].show(); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); m.get("a").show(); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); [for (k => v in m) k + v.show()].join(""); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); { m["a"] += new Cents(1); m["a"].show(); }; });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); m.copy()["a"].show(); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); [for (k in m.keys()) k + m[k].show()].join(""); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); Lambda.map(m, v -> v.show()).join(""); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); m.toString(); });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); (m["a"] + new Cents(1)).show(); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); m["a"].show(); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); m.get("a").show(); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); [for (k => v in m) k + v.show()].join(""); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); { m["a"] += new Cents(1); m["a"].show(); }; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); m.copy()["a"].show(); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); [for (k in m.keys()) k + m[k].show()].join(""); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); Lambda.map(m, v -> v.show()).join(""); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); m.toString(); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); (m["a"] + new Cents(1)).show(); });
		Say.that({ var m = new Map(); m = ["a" => new Cents(6)]; m["a"].show(); });
		Say.that({ var m = new Map(); for (k in ["a"]) m[k] = new Cents(6); m["a"].show(); });
		Say.that({ var m = new Map(); Till.fillMap(m); m["a"].show(); });
		Say.that({ var m = new Map(); var f = () -> { m["a"] = new Cents(6); }; f(); m["a"].show(); });
		Say.that({ var m = new Map(); m.set(3, new Cents(6)); m[3].show(); });
		Say.that({ var m = new Map(); m[3] = new Cents(6); m[3].show(); });
		Say.that({ var m = new Map(); m.set("a", [new Cents(6)]); m["a"][0].show(); });
		Say.that({ var m = new Map(); m["a"] = [new Cents(6)]; m["a"][0].show(); });
		Say.that({ var m = new Map(); m["a"] = []; m["a"].push(new Cents(6)); m["a"][0].show(); });
	}

	public static function mapsAdded():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); m = ["a" => new Cents(6)]; { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); for (k in ["a"]) m[k] = new Cents(6); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); Till.fillMap(m); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); var f = () -> { m["a"] = new Cents(6); }; f(); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = new Map(); m.set(3, new Cents(6)); { var c:Cents = 1.0; c += m[3]; c.show(); }; });
		Say.that({ var m = new Map(); m[3] = new Cents(6); { var c:Cents = 1.0; c += m[3]; c.show(); }; });
		Say.that({ var m = new Map(); m.set("a", [new Cents(6)]); { var c:Cents = 1.0; c += m["a"][0]; c.show(); }; });
		Say.that({ var m = new Map(); m["a"] = [new Cents(6)]; { var c:Cents = 1.0; c += m["a"][0]; c.show(); }; });
		Say.that({ var m = new Map(); m["a"] = []; m["a"].push(new Cents(6)); { var c:Cents = 1.0; c += m["a"][0]; c.show(); }; });
	}

	public static function mapsTold():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); "" + m["a"]; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); "" + m["a"]; });
		Say.that({ var m = new Map(); m = ["a" => new Cents(6)]; "" + m["a"]; });
		Say.that({ var m = new Map(); for (k in ["a"]) m[k] = new Cents(6); "" + m["a"]; });
		Say.that({ var m = new Map(); Till.fillMap(m); "" + m["a"]; });
		Say.that({ var m = new Map(); var f = () -> { m["a"] = new Cents(6); }; f(); "" + m["a"]; });
		Say.that({ var m = new Map(); m.set(3, new Cents(6)); "" + m[3]; });
		Say.that({ var m = new Map(); m[3] = new Cents(6); "" + m[3]; });
	}

	public static function mapsWalked():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); m = ["a" => new Cents(6)]; [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); for (k in ["a"]) m[k] = new Cents(6); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); Till.fillMap(m); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); var f = () -> { m["a"] = new Cents(6); }; f(); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); m.set(3, new Cents(6)); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); m[3] = new Cents(6); [for (v in m) v.show()].join(""); });
		Say.that({ var m = new Map(); m.set("a", [new Cents(6)]); [for (v in m) v[0].show()].join(""); });
		Say.that({ var m = new Map(); m["a"] = [new Cents(6)]; [for (v in m) v[0].show()].join(""); });
		Say.that({ var m = new Map(); m["a"] = []; m["a"].push(new Cents(6)); [for (v in m) v[0].show()].join(""); });
	}

	public static function mapsCopied():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); { var d = m.get("a"); d.show(); }; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); { var d = m.get("a"); d.show(); }; });
	}

	public static function mapsFilled():Void {
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); m.set("a", new Cents(6)); { m.set("b", 2.5); m.get("b").show(); }; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); m["a"] = new Cents(6); { m.set("b", 2.5); m.get("b").show(); }; });
		Say.that({ var m = new Map(); m = ["a" => new Cents(6)]; { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); for (k in ["a"]) m[k] = new Cents(6); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); Till.fillMap(m); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); var f = () -> { m["a"] = new Cents(6); }; f(); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = new Map(); m.set("a", [new Cents(6)]); { m["a"].push(2.5); m["a"][1].show(); }; });
		Say.that({ var m = new Map(); m["a"] = [new Cents(6)]; { m["a"].push(2.5); m["a"][1].show(); }; });
		Say.that({ var m = new Map(); m["a"] = []; m["a"].push(new Cents(6)); { m["a"].push(2.5); m["a"][1].show(); }; });
	}

	public static function namedWalked():Void {
		Say.that({ var m = new haxe.ds.StringMap(); m.set("a", new Cents(6)); [for (v in m) v.show()].join(""); });
	}

	public static function laterCalled():Void {
		Say.that({ var m = null; m = new Map(); m.set("a", new Cents(6)); m["a"].show(); });
		Say.that({ var m = null; m = new Map(); m["a"] = new Cents(6); m["a"].show(); });
	}

	public static function laterAdded():Void {
		Say.that({ var m = null; m = new Map(); m.set("a", new Cents(6)); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = null; m = new Map(); m["a"] = new Cents(6); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
	}

	public static function laterTold():Void {
		Say.that({ var m = null; m = new Map(); m.set("a", new Cents(6)); "" + m["a"]; });
		Say.that({ var m = null; m = new Map(); m["a"] = new Cents(6); "" + m["a"]; });
	}

	public static function laterWalked():Void {
		Say.that({ var m = null; m = new Map(); m.set("a", new Cents(6)); [for (v in m) v.show()].join(""); });
		Say.that({ var m = null; m = new Map(); m["a"] = new Cents(6); [for (v in m) v.show()].join(""); });
	}

	public static function laterFilled():Void {
		Say.that({ var m = null; m = new Map(); m.set("a", new Cents(6)); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = null; m = new Map(); m["a"] = new Cents(6); { m["b"] = 2.5; m["b"].show(); }; });
	}

	public static function answeredCalled():Void {
		Say.that({ var m = Till.yes ? new Map() : null; m.set("a", new Cents(6)); m["a"].show(); });
		Say.that({ var m = Till.yes ? new Map() : null; m["a"] = new Cents(6); m["a"].show(); });
		Say.that({ var m = Till.emptyMap(); m.set("a", new Cents(6)); m["a"].show(); });
		Say.that({ var m = Till.emptyMap(); m["a"] = new Cents(6); m["a"].show(); });
	}

	public static function answeredAdded():Void {
		Say.that({ var m = Till.yes ? new Map() : null; m.set("a", new Cents(6)); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = Till.yes ? new Map() : null; m["a"] = new Cents(6); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = Till.emptyMap(); m.set("a", new Cents(6)); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
		Say.that({ var m = Till.emptyMap(); m["a"] = new Cents(6); { var c:Cents = 1.0; c += m["a"]; c.show(); }; });
	}

	public static function answeredTold():Void {
		Say.that({ var m = Till.yes ? new Map() : null; m.set("a", new Cents(6)); "" + m["a"]; });
		Say.that({ var m = Till.yes ? new Map() : null; m["a"] = new Cents(6); "" + m["a"]; });
		Say.that({ var m = Till.emptyMap(); m.set("a", new Cents(6)); "" + m["a"]; });
		Say.that({ var m = Till.emptyMap(); m["a"] = new Cents(6); "" + m["a"]; });
	}

	public static function answeredWalked():Void {
		Say.that({ var m = Till.yes ? new Map() : null; m.set("a", new Cents(6)); [for (v in m) v.show()].join(""); });
		Say.that({ var m = Till.yes ? new Map() : null; m["a"] = new Cents(6); [for (v in m) v.show()].join(""); });
		Say.that({ var m = Till.emptyMap(); m.set("a", new Cents(6)); [for (v in m) v.show()].join(""); });
		Say.that({ var m = Till.emptyMap(); m["a"] = new Cents(6); [for (v in m) v.show()].join(""); });
	}

	public static function answeredFilled():Void {
		Say.that({ var m = Till.yes ? new Map() : null; m.set("a", new Cents(6)); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = Till.yes ? new Map() : null; m["a"] = new Cents(6); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = Till.emptyMap(); m.set("a", new Cents(6)); { m["b"] = 2.5; m["b"].show(); }; });
		Say.that({ var m = Till.emptyMap(); m["a"] = new Cents(6); { m["b"] = 2.5; m["b"].show(); }; });
	}
}
