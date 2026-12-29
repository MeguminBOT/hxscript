package twins.aliases;

import twins.aliases.Till;

/** Types written after `new`, and what a variable without a type holds. */
class Constructed {
	public static function maps():Void {
		Say.that({ var m = new Map<String, Cents>(); m["a"] = 2.5; m["a"].show(); });
		Say.that({ var m = new Map<String, Cents>(); m.set("a", 2.5); m.get("a").show(); });
		Say.that({ var m = new haxe.ds.StringMap<Cents>(); m.set("a", 2.5); m.get("a").show(); });
		Say.that({ var m = new haxe.ds.IntMap<Cents>(); m.set(1, 2.5); m.get(1).show(); });
		Say.that({ var m:Map<String, Cents> = new Map(); m["a"] = 2.5; m["a"].show(); });
		Say.that({ var m = ["a" => new Cents(1)]; m["b"] = 2.5; m["b"].show(); });
	}

	public static function lists():Void {
		Say.that({ var l = new Array<Cents>(); l.push(2.5); l[0].show(); });
		Say.that({ var l = new Array<Cents>(); l[0] = 2.5; l[0].show(); });
		Say.that({ var l = new List<Cents>(); l.add(2.5); l.first().show(); });
		Say.that({ var l = new Array<Spot>(); l.push({x: 1}); l[0].text(); });
		Say.that({ var l = new Array<Array<Cents>>(); l.push([2.5]); l[0][0].show(); });
		Say.that({ var v = new haxe.ds.Vector<Cents>(2); v[0] = 2.5; v[0].show(); });
		Say.that({ var l = new Array<Cents->Cents>(); l.push(v -> v + 1); l[0](2.5).show(); });
		Say.that({ var o = {l: new Array<Cents>()}; o.l.push(2.5); o.l[0].show(); });
		Say.that({ var l:Array<Cents> = new Array(); l.push(2.5); l[0].show(); });
		Say.that({ var l = new Array<Float>(); l.push(1); l[0] / 2; });
		Say.that({ var l = ([] : Array<Cents>); l.push(2.5); l[0].show(); });
		Say.that({ var l = [for (i in 0...2) new Cents(i)]; l.push(3.5); l[2].show(); });
	}

	public static function checked():Void {
		Say.that({ var o = {c: (2.5 : Cents)}; o.c = 3.5; o.c.show(); });
		Say.that({ var o:{c:Cents} = {c: 1}; o.c = 3.5; o.c.show(); });
		Say.that({ var c = (2.5 : Cents); c = 3.5; c.show(); });
		Say.that({ var l = [(2.5 : Cents)]; l.push(3.5); l[1].show(); });
		Say.that({ var l = [new Cents(1)]; l.push(3.5); l[1].show(); });
	}

	public static function taken():Void {
		Say.that({ var t = new Till(); var l = t.row; l.push(2.5); l[0].show(); });
		Say.that({ var t = new Till(); var l = t.row.copy(); l.push(2.5); l[0].show(); });
		Say.that({ var t = new Till(); var b = t.two; b.first = 2.5; b.first.show(); });
		Say.that({ var t = new Till(); t.row = [1, 2]; var s = 0; for (c in t.row) s += c.raw(); s; });
		Say.that({ var t = new Till(); t.row = [1, 2]; var x = t.row[1]; x = 7; x.show(); });
		Say.that({ var t = new Till(); t.row = [1, 2]; var x = t.row.pop(); x = 7; x.show(); });
		Say.that({ var t = new Till(); t.bag = ["a" => 1]; var x = t.bag["a"]; x = 7; x.show(); });
	}

	public static function functions():Void {
		Say.that({ function f():Cents return 1; var x = f(); x = 2.5; x.show(); });
		Say.that({ function f():Array<Cents> return [1]; var x = f(); x.push(2.5); x[1].show(); });
		Say.that({ var t = new Till(); var f = t.puts; f([1, 2.5]); });
		Say.that({ var f = new Till().puts; f([for (i in 0...2) i]); });
		Say.that({ var f = Till.read; f({first: 2.5}); });
	}
}
