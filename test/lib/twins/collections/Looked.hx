package twins.collections;

import twins.collections.Till;

/** Maps, nested lists and the other collections. */
class Looked {
	public static function fields():Void {
		Say.that({ var t = new Till();  [for (k => v in t.m) k + v.show()].length; });
		Say.that({ var t = new Till();  t.m.get("a").show(); });
		Say.that({ var t = new Till();  t.m["a"].show(); });
		Say.that({ var t = new Till();  t.m["zz"] == null; });
		Say.that({ var t = new Till();  t.m.exists("a"); });
		Say.that({ var t = new Till();  { var m = t.m.copy(); m["q"] = 9.5; m.set("r", 8.5); m["q"].show() + m.get("r").show(); }; });
		Say.that({ var t = new Till();  { var m = t.m.copy(); m["a"] += 1; m["a"].show(); }; });
		Say.that({ var t = new Till();  { var i = t.m.keyValueIterator(); i.next().value.raw() > 0; }; });
		Say.that({ var t = new Till();  { var m = [for (k => v in t.m) k => v + 1]; m["a"].show(); }; });
		Say.that({ var t = new Till();  { var m = [for (k => v in t.m) v.raw() => v]; m[150].show(); }; });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (v in t.m) s = s + v; s.raw() > 100; }; });
		Say.that({ var t = new Till();  (t.m["zz"] ?? (4.5 : Cents)).show(); });
		Say.that({ var t = new Till();  [for (k in t.m.keys()) t.m[k].show()].length; });
		Say.that({ var t = new Till();  { var m = t.m; var v = m["a"]; (v + 1).show(); }; });
		Say.that({ var t = new Till();  { var f = t.m.get; f("a").show(); }; });
	}

	public static function answers():Void {
		Say.that({ var t = new Till();  [for (k => v in Till.map()) k + v.show()].length; });
		Say.that({ var t = new Till();  Till.map().get("a").show(); });
		Say.that({ var t = new Till();  Till.map()["a"].show(); });
		Say.that({ var t = new Till();  Till.map()["zz"] == null; });
		Say.that({ var t = new Till();  Till.map().exists("a"); });
		Say.that({ var t = new Till();  { var m = Till.map().copy(); m["q"] = 9.5; m.set("r", 8.5); m["q"].show() + m.get("r").show(); }; });
		Say.that({ var t = new Till();  { var m = Till.map().copy(); m["a"] += 1; m["a"].show(); }; });
		Say.that({ var t = new Till();  { var i = Till.map().keyValueIterator(); i.next().value.raw() > 0; }; });
		Say.that({ var t = new Till();  { var m = [for (k => v in Till.map()) k => v + 1]; m["a"].show(); }; });
		Say.that({ var t = new Till();  { var m = [for (k => v in Till.map()) v.raw() => v]; m[150].show(); }; });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (v in Till.map()) s = s + v; s.raw() > 100; }; });
		Say.that({ var t = new Till();  (Till.map()["zz"] ?? (4.5 : Cents)).show(); });
		Say.that({ var t = new Till();  [for (k in Till.map().keys()) Till.map()[k].show()].length; });
		Say.that({ var t = new Till();  { var m = Till.map(); var v = m["a"]; (v + 1).show(); }; });
		Say.that({ var t = new Till();  { var f = Till.map().get; f("a").show(); }; });
	}

	public static function written():Void {
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; [for (k => v in m) k + v.show()].length; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; m.get("a").show(); });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; m["a"].show(); });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; m["zz"] == null; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; m.exists("a"); });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var m = m.copy(); m["q"] = 9.5; m.set("r", 8.5); m["q"].show() + m.get("r").show(); }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var m = m.copy(); m["a"] += 1; m["a"].show(); }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var i = m.keyValueIterator(); i.next().value.raw() > 0; }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var m = [for (k => v in m) k => v + 1]; m["a"].show(); }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var m = [for (k => v in m) v.raw() => v]; m[150].show(); }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var s:Cents = 0; for (v in m) s = s + v; s.raw() > 100; }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; (m["zz"] ?? (4.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; [for (k in m.keys()) m[k].show()].length; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var m = m; var v = m["a"]; (v + 1).show(); }; });
		Say.that({ var t = new Till(); var m:Map<String, Cents> = ["a" => 1.5]; { var f = m.get; f("a").show(); }; });
	}

	public static function withoutType():Void {
		Say.that({ var t = new Till(); var m = t.m; [for (k => v in m) k + v.show()].length; });
		Say.that({ var t = new Till(); var m = t.m; m.get("a").show(); });
		Say.that({ var t = new Till(); var m = t.m; m["a"].show(); });
		Say.that({ var t = new Till(); var m = t.m; m["zz"] == null; });
		Say.that({ var t = new Till(); var m = t.m; m.exists("a"); });
		Say.that({ var t = new Till(); var m = t.m; { var m = m.copy(); m["q"] = 9.5; m.set("r", 8.5); m["q"].show() + m.get("r").show(); }; });
		Say.that({ var t = new Till(); var m = t.m; { var m = m.copy(); m["a"] += 1; m["a"].show(); }; });
		Say.that({ var t = new Till(); var m = t.m; { var i = m.keyValueIterator(); i.next().value.raw() > 0; }; });
		Say.that({ var t = new Till(); var m = t.m; { var m = [for (k => v in m) k => v + 1]; m["a"].show(); }; });
		Say.that({ var t = new Till(); var m = t.m; { var m = [for (k => v in m) v.raw() => v]; m[150].show(); }; });
		Say.that({ var t = new Till(); var m = t.m; { var s:Cents = 0; for (v in m) s = s + v; s.raw() > 100; }; });
		Say.that({ var t = new Till(); var m = t.m; (m["zz"] ?? (4.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var m = t.m; [for (k in m.keys()) m[k].show()].length; });
		Say.that({ var t = new Till(); var m = t.m; { var m = m; var v = m["a"]; (v + 1).show(); }; });
		Say.that({ var t = new Till(); var m = t.m; { var f = m.get; f("a").show(); }; });
	}

	public static function inStructures():Void {
		Say.that({ var t = new Till(); var o = {m: t.m}; [for (k => v in o.m) k + v.show()].length; });
		Say.that({ var t = new Till(); var o = {m: t.m}; o.m.get("a").show(); });
		Say.that({ var t = new Till(); var o = {m: t.m}; o.m["a"].show(); });
		Say.that({ var t = new Till(); var o = {m: t.m}; o.m["zz"] == null; });
		Say.that({ var t = new Till(); var o = {m: t.m}; o.m.exists("a"); });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var m = o.m.copy(); m["q"] = 9.5; m.set("r", 8.5); m["q"].show() + m.get("r").show(); }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var m = o.m.copy(); m["a"] += 1; m["a"].show(); }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var i = o.m.keyValueIterator(); i.next().value.raw() > 0; }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var m = [for (k => v in o.m) k => v + 1]; m["a"].show(); }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var m = [for (k => v in o.m) v.raw() => v]; m[150].show(); }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var s:Cents = 0; for (v in o.m) s = s + v; s.raw() > 100; }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; (o.m["zz"] ?? (4.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var o = {m: t.m}; [for (k in o.m.keys()) o.m[k].show()].length; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var m = o.m; var v = m["a"]; (v + 1).show(); }; });
		Say.that({ var t = new Till(); var o = {m: t.m}; { var f = o.m.get; f("a").show(); }; });
	}

	public static function others():Void {
		Say.that({ var t = new Till(); t.ll.map(l -> l[0].show()).join(","); });
		Say.that({ var t = new Till(); t.ll.map(l -> l.map(c -> c + 1))[1][1].show(); });
		Say.that({ var t = new Till(); Lambda.flatten(t.ll)[2].show(); });
		Say.that({ var t = new Till(); [for (l in t.ll) for (c in l) c.show()].join(","); });
		Say.that({ var t = new Till(); t.ll[1].map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till(); t.s.map(o -> o.c.show()).join(","); });
		Say.that({ var t = new Till(); t.s.map(o -> o.c)[1].show(); });
		Say.that({ var t = new Till(); t.s.filter(o -> o.c > 2)[0].c.show(); });
		Say.that({ var t = new Till(); Lambda.find(t.s, o -> o.c > 2).c.show(); });
		Say.that({ var t = new Till(); t.s.sort((a, b) -> a.c > b.c ? -1 : 1); t.s[0].c.show(); });
		Say.that({ var t = new Till(); for (o in t.s) o.c = o.c + 1; t.s[0].c.show(); });
		Say.that({ var t = new Till(); Lambda.fold(t.s, (o, s) -> s + o.c, (0 : Cents)).show(); });
		Say.that({ var l = [1, 2].map(Till.made); l[1].show(); });
		Say.that({ var l = [1.5, 2.5].map(v -> (v : Cents)); l[1].show(); });
		Say.that({ var l = [1.5, 2.5].map(v -> { var c:Cents = v; c; }); (l[0] + l[1]).show(); });
		Say.that({ var l:Array<Cents> = [1.5, 2.5].map(v -> Till.made(v)); l[1].show(); });
		Say.that({ var l = [for (v in [1.5, 2.5]) (v : Cents)]; l[1].show(); });
		Say.that({ var l = [for (v in 0...3) Till.made(v)]; l[2].show() + l.length; });
		Say.that({ var l = Lambda.map([1, 2], v -> Till.made(v)); l[1].show(); });
		Say.that({ var i = 0...3; [for (v in i) Till.made(v)][1].show(); });
		Say.that({ var t = new Till(); t.n[3].show() + t.n.get(3).show(); });
		Say.that({ var t = new Till(); [for (k => v in t.n) (v + k).show()].join(","); });
		Say.that({ var l = new List<Cents>(); l.add(1.5); l.first().show() + l.last().show() + l.pop().show() + l.length; });
		Say.that({ var t = new Till(); t.k.filter(c -> c > 2).first().show(); });
		Say.that({ var t = new Till(); t.k.map(c -> c + 1).first().show(); });
		Say.that({ var v = new haxe.ds.Vector<Cents>(2); v[0] = 1.5; v[1] = v[0]; (v[0] + v[1]).show(); });
		Say.that({ var v = haxe.ds.Vector.fromArrayCopy(Till.list()); v[1].show() + v.length; });
		Say.that({ var v = new haxe.ds.Vector<Cents>(1); v[0] = 1.5; v.toArray()[0].show(); });
		Say.that({ var v = new haxe.ds.Vector<Cents>(1); v[0] = 1.5; v.map(c -> c + 1)[0].show(); });
		Say.that({ var s = new haxe.ds.GenericStack<Cents>(); s.add(1.5); s.first().show() + s.pop().show(); });
		Say.that({ var t = new Till(); var e = Lambda.empty(t.l); var c = Lambda.count(t.l); e + "," + c; });
	}
}
