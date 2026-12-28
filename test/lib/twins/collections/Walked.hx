package twins.collections;

import twins.collections.Till;

/** `Lambda` and loops over everything that can be walked. */
class Walked {
	public static function fieldsFirst():Void {
		Say.that({ var t = new Till();  Lambda.map(t.l, c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.map(t.l, c -> c + c)[0].show(); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.l, c -> c + 1)); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.l, Till.twice)); });
		Say.that({ var t = new Till();  Lambda.array(t.l)[0].show(); });
		Say.that({ var t = new Till();  [for (c in Lambda.list(t.l)) c.show()].join(","); });
		Say.that({ var t = new Till();  Lambda.fold(t.l, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till();  Lambda.fold(t.l, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.l, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till();  Lambda.fold(t.l, Till.plus, 0).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.l, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.exists(t.l, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.exists(t.l, Till.isBig); });
		Say.that({ var t = new Till();  Lambda.foreach(t.l, c -> c.raw() > 0); });
		Say.that({ var t = new Till();  Lambda.find(t.l, c -> c > 2).show(); });
		Say.that({ var t = new Till();  Lambda.find(t.l, c -> c > 9) == null; });
		Say.that({ var t = new Till();  Lambda.findIndex(t.l, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.filter(t.l, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Lambda.filter(t.l, c -> c > 2).length; });
	}

	public static function fieldsSecond():Void {
		Say.that({ var t = new Till();  Lambda.count(t.l, c -> c > 2); });
		Say.that({ var t = new Till();  { var s = ""; Lambda.iter(t.l, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till();  Lambda.mapi(t.l, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.mapi(t.l, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till();  Lambda.flatMap(t.l, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till();  Lambda.concat(t.l, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till();  Lambda.empty(t.l); });
		Say.that({ var t = new Till();  Lambda.has(t.l, (2.5 : Cents)); });
		Say.that({ var t = new Till();  Lambda.indexOf(t.l, (2.5 : Cents)); });
		Say.that({ var t = new Till();  [for (c in t.l) c.show()].join(","); });
		Say.that({ var t = new Till();  [for (c in t.l) c + 1][0].show(); });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (c in t.l) s = s + c; s.show(); }; });
		Say.that({ var t = new Till();  { var i = t.l.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till();  Till.each(t.l); });
		Say.that({ var t = new Till();  { var s = ""; var i = t.l.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till();  t.l.map(c -> c.show()).length; });
		Say.that({ var t = new Till();  Lambda.map(t.l, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till();  Lambda.map(t.l, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till();  Lambda.map(t.l, c -> c.raw())[0] + 1; });
	}

	public static function answersFirst():Void {
		Say.that({ var t = new Till();  Lambda.map(Till.list(), c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.map(Till.list(), c -> c + c)[0].show(); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(Till.list(), c -> c + 1)); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(Till.list(), Till.twice)); });
		Say.that({ var t = new Till();  Lambda.array(Till.list())[0].show(); });
		Say.that({ var t = new Till();  [for (c in Lambda.list(Till.list())) c.show()].join(","); });
		Say.that({ var t = new Till();  Lambda.fold(Till.list(), (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till();  Lambda.fold(Till.list(), (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.fold(Till.list(), (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till();  Lambda.fold(Till.list(), Till.plus, 0).show(); });
		Say.that({ var t = new Till();  Lambda.fold(Till.list(), Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.exists(Till.list(), c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.exists(Till.list(), Till.isBig); });
		Say.that({ var t = new Till();  Lambda.foreach(Till.list(), c -> c.raw() > 0); });
		Say.that({ var t = new Till();  Lambda.find(Till.list(), c -> c > 2).show(); });
		Say.that({ var t = new Till();  Lambda.find(Till.list(), c -> c > 9) == null; });
		Say.that({ var t = new Till();  Lambda.findIndex(Till.list(), c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.filter(Till.list(), c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Lambda.filter(Till.list(), c -> c > 2).length; });
	}

	public static function answersSecond():Void {
		Say.that({ var t = new Till();  Lambda.count(Till.list(), c -> c > 2); });
		Say.that({ var t = new Till();  { var s = ""; Lambda.iter(Till.list(), c -> s += c.show()); s; }; });
		Say.that({ var t = new Till();  Lambda.mapi(Till.list(), (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.mapi(Till.list(), (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till();  Lambda.flatMap(Till.list(), c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till();  Lambda.concat(Till.list(), [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till();  Lambda.empty(Till.list()); });
		Say.that({ var t = new Till();  Lambda.has(Till.list(), (2.5 : Cents)); });
		Say.that({ var t = new Till();  Lambda.indexOf(Till.list(), (2.5 : Cents)); });
		Say.that({ var t = new Till();  [for (c in Till.list()) c.show()].join(","); });
		Say.that({ var t = new Till();  [for (c in Till.list()) c + 1][0].show(); });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (c in Till.list()) s = s + c; s.show(); }; });
		Say.that({ var t = new Till();  { var i = Till.list().iterator(); i.next().show(); }; });
		Say.that({ var t = new Till();  Till.each(Till.list()); });
		Say.that({ var t = new Till();  { var s = ""; var i = Till.list().iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till();  Till.list().map(c -> c.show()).length; });
		Say.that({ var t = new Till();  Lambda.map(Till.list(), c -> [c])[0][0].show(); });
		Say.that({ var t = new Till();  Lambda.map(Till.list(), c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till();  Lambda.map(Till.list(), c -> c.raw())[0] + 1; });
	}

	public static function writtenFirst():Void {
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.map(l, c -> c.show()).join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.map(l, c -> c + c)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Till.shown(Lambda.map(l, c -> c + 1)); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Till.shown(Lambda.map(l, Till.twice)); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.array(l)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; [for (c in Lambda.list(l)) c.show()].join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.fold(l, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.fold(l, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.fold(l, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.fold(l, Till.plus, 0).show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.fold(l, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.exists(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.exists(l, Till.isBig); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.foreach(l, c -> c.raw() > 0); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.find(l, c -> c > 2).show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.find(l, c -> c > 9) == null; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.findIndex(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.filter(l, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.filter(l, c -> c > 2).length; });
	}

	public static function writtenSecond():Void {
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.count(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var s = ""; Lambda.iter(l, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.mapi(l, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.mapi(l, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.flatMap(l, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.concat(l, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.empty(l); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.has(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.indexOf(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; [for (c in l) c.show()].join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; [for (c in l) c + 1][0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var s:Cents = 0; for (c in l) s = s + c; s.show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var i = l.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Till.each(l); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var s = ""; var i = l.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> c.show()).length; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.map(l, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.map(l, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Lambda.map(l, c -> c.raw())[0] + 1; });
	}

	public static function withoutTypeFirst():Void {
		Say.that({ var t = new Till(); var l = t.l; Lambda.map(l, c -> c.show()).join(","); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.map(l, c -> c + c)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; Till.shown(Lambda.map(l, c -> c + 1)); });
		Say.that({ var t = new Till(); var l = t.l; Till.shown(Lambda.map(l, Till.twice)); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.array(l)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; [for (c in Lambda.list(l)) c.show()].join(","); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.fold(l, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.fold(l, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.fold(l, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.fold(l, Till.plus, 0).show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.fold(l, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.exists(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.exists(l, Till.isBig); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.foreach(l, c -> c.raw() > 0); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.find(l, c -> c > 2).show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.find(l, c -> c > 9) == null; });
		Say.that({ var t = new Till(); var l = t.l; Lambda.findIndex(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.filter(l, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.filter(l, c -> c > 2).length; });
	}

	public static function withoutTypeSecond():Void {
		Say.that({ var t = new Till(); var l = t.l; Lambda.count(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = t.l; { var s = ""; Lambda.iter(l, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till(); var l = t.l; Lambda.mapi(l, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.mapi(l, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.flatMap(l, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.concat(l, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.empty(l); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.has(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.indexOf(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l = t.l; [for (c in l) c.show()].join(","); });
		Say.that({ var t = new Till(); var l = t.l; [for (c in l) c + 1][0].show(); });
		Say.that({ var t = new Till(); var l = t.l; { var s:Cents = 0; for (c in l) s = s + c; s.show(); }; });
		Say.that({ var t = new Till(); var l = t.l; { var i = l.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till(); var l = t.l; Till.each(l); });
		Say.that({ var t = new Till(); var l = t.l; { var s = ""; var i = l.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> c.show()).length; });
		Say.that({ var t = new Till(); var l = t.l; Lambda.map(l, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.map(l, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till(); var l = t.l; Lambda.map(l, c -> c.raw())[0] + 1; });
	}

	public static function listsFirst():Void {
		Say.that({ var t = new Till();  Lambda.map(t.k, c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.map(t.k, c -> c + c)[0].show(); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.k, c -> c + 1)); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.k, Till.twice)); });
		Say.that({ var t = new Till();  Lambda.array(t.k)[0].show(); });
		Say.that({ var t = new Till();  [for (c in Lambda.list(t.k)) c.show()].join(","); });
		Say.that({ var t = new Till();  Lambda.fold(t.k, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till();  Lambda.fold(t.k, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.k, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till();  Lambda.fold(t.k, Till.plus, 0).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.k, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.exists(t.k, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.exists(t.k, Till.isBig); });
		Say.that({ var t = new Till();  Lambda.foreach(t.k, c -> c.raw() > 0); });
		Say.that({ var t = new Till();  Lambda.find(t.k, c -> c > 2).show(); });
		Say.that({ var t = new Till();  Lambda.find(t.k, c -> c > 9) == null; });
		Say.that({ var t = new Till();  Lambda.findIndex(t.k, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.filter(t.k, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Lambda.filter(t.k, c -> c > 2).length; });
	}

	public static function listsSecond():Void {
		Say.that({ var t = new Till();  Lambda.count(t.k, c -> c > 2); });
		Say.that({ var t = new Till();  { var s = ""; Lambda.iter(t.k, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till();  Lambda.mapi(t.k, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.mapi(t.k, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till();  Lambda.flatMap(t.k, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till();  Lambda.concat(t.k, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till();  Lambda.empty(t.k); });
		Say.that({ var t = new Till();  Lambda.has(t.k, (2.5 : Cents)); });
		Say.that({ var t = new Till();  Lambda.indexOf(t.k, (2.5 : Cents)); });
		Say.that({ var t = new Till();  [for (c in t.k) c.show()].join(","); });
		Say.that({ var t = new Till();  [for (c in t.k) c + 1][0].show(); });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (c in t.k) s = s + c; s.show(); }; });
		Say.that({ var t = new Till();  { var i = t.k.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till();  Till.each(t.k); });
		Say.that({ var t = new Till();  { var s = ""; var i = t.k.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till();  t.k.map(c -> c.show()).length; });
		Say.that({ var t = new Till();  Lambda.map(t.k, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till();  Lambda.map(t.k, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till();  Lambda.map(t.k, c -> c.raw())[0] + 1; });
	}

	public static function mapsFirst():Void {
		Say.that({ var t = new Till();  Lambda.map(t.m, c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.map(t.m, c -> c + c)[0].show(); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.m, c -> c + 1)); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.m, Till.twice)); });
		Say.that({ var t = new Till();  Lambda.array(t.m)[0].show(); });
		Say.that({ var t = new Till();  [for (c in Lambda.list(t.m)) c.show()].join(","); });
		Say.that({ var t = new Till();  Lambda.fold(t.m, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till();  Lambda.fold(t.m, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.m, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till();  Lambda.fold(t.m, Till.plus, 0).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.m, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.exists(t.m, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.exists(t.m, Till.isBig); });
		Say.that({ var t = new Till();  Lambda.foreach(t.m, c -> c.raw() > 0); });
		Say.that({ var t = new Till();  Lambda.find(t.m, c -> c > 2).show(); });
		Say.that({ var t = new Till();  Lambda.find(t.m, c -> c > 9) == null; });
		Say.that({ var t = new Till();  Lambda.findIndex(t.m, c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.filter(t.m, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Lambda.filter(t.m, c -> c > 2).length; });
	}

	public static function mapsSecond():Void {
		Say.that({ var t = new Till();  Lambda.count(t.m, c -> c > 2); });
		Say.that({ var t = new Till();  { var s = ""; Lambda.iter(t.m, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till();  Lambda.mapi(t.m, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.mapi(t.m, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till();  Lambda.flatMap(t.m, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till();  Lambda.concat(t.m, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till();  Lambda.empty(t.m); });
		Say.that({ var t = new Till();  Lambda.has(t.m, (2.5 : Cents)); });
		Say.that({ var t = new Till();  Lambda.indexOf(t.m, (2.5 : Cents)); });
		Say.that({ var t = new Till();  [for (c in t.m) c.show()].join(","); });
		Say.that({ var t = new Till();  [for (c in t.m) c + 1][0].show(); });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (c in t.m) s = s + c; s.show(); }; });
		Say.that({ var t = new Till();  { var i = t.m.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till();  Till.each(t.m); });
		Say.that({ var t = new Till();  { var s = ""; var i = t.m.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till();  Lambda.map(t.m, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till();  Lambda.map(t.m, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till();  Lambda.map(t.m, c -> c.raw())[0] + 1; });
	}

	public static function madeFirst():Void {
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.map(l, c -> c.show()).join(","); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.map(l, c -> c + c)[0].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Till.shown(Lambda.map(l, c -> c + 1)); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Till.shown(Lambda.map(l, Till.twice)); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.array(l)[0].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); [for (c in Lambda.list(l)) c.show()].join(","); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.fold(l, (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.fold(l, (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.fold(l, (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.fold(l, Till.plus, 0).show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.fold(l, Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.exists(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.exists(l, Till.isBig); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.foreach(l, c -> c.raw() > 0); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.find(l, c -> c > 2).show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.find(l, c -> c > 9) == null; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.findIndex(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.filter(l, c -> c > 2)[0].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.filter(l, c -> c > 2).length; });
	}

	public static function madeSecond():Void {
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.count(l, c -> c > 2); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); { var s = ""; Lambda.iter(l, c -> s += c.show()); s; }; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.mapi(l, (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.mapi(l, (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.flatMap(l, c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.concat(l, [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.empty(l); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.has(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.indexOf(l, (2.5 : Cents)); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); [for (c in l) c.show()].join(","); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); [for (c in l) c + 1][0].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); { var s:Cents = 0; for (c in l) s = s + c; s.show(); }; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); { var i = l.iterator(); i.next().show(); }; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Till.each(l); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); { var s = ""; var i = l.iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); l.map(c -> c.show()).length; });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.map(l, c -> [c])[0][0].show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.map(l, c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till(); var l = new List<Cents>(); l.add(1.5); l.push(2.5); Lambda.map(l, c -> c.raw())[0] + 1; });
	}

	public static function copiesFirst():Void {
		Say.that({ var t = new Till();  Lambda.map(t.l.copy(), c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.map(t.l.copy(), c -> c + c)[0].show(); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.l.copy(), c -> c + 1)); });
		Say.that({ var t = new Till();  Till.shown(Lambda.map(t.l.copy(), Till.twice)); });
		Say.that({ var t = new Till();  Lambda.array(t.l.copy())[0].show(); });
		Say.that({ var t = new Till();  [for (c in Lambda.list(t.l.copy())) c.show()].join(","); });
		Say.that({ var t = new Till();  Lambda.fold(t.l.copy(), (c, s) -> s + c.raw(), 0); });
		Say.that({ var t = new Till();  Lambda.fold(t.l.copy(), (c, s) -> s + c, (0 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.l.copy(), (c, s) -> s + c.show(), ""); });
		Say.that({ var t = new Till();  Lambda.fold(t.l.copy(), Till.plus, 0).show(); });
		Say.that({ var t = new Till();  Lambda.fold(t.l.copy(), Till.plus, (0.5 : Cents)).show(); });
		Say.that({ var t = new Till();  Lambda.exists(t.l.copy(), c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.exists(t.l.copy(), Till.isBig); });
		Say.that({ var t = new Till();  Lambda.foreach(t.l.copy(), c -> c.raw() > 0); });
		Say.that({ var t = new Till();  Lambda.find(t.l.copy(), c -> c > 2).show(); });
		Say.that({ var t = new Till();  Lambda.find(t.l.copy(), c -> c > 9) == null; });
		Say.that({ var t = new Till();  Lambda.findIndex(t.l.copy(), c -> c > 2); });
		Say.that({ var t = new Till();  Lambda.filter(t.l.copy(), c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Lambda.filter(t.l.copy(), c -> c > 2).length; });
	}

	public static function copiesSecond():Void {
		Say.that({ var t = new Till();  Lambda.count(t.l.copy(), c -> c > 2); });
		Say.that({ var t = new Till();  { var s = ""; Lambda.iter(t.l.copy(), c -> s += c.show()); s; }; });
		Say.that({ var t = new Till();  Lambda.mapi(t.l.copy(), (i, c) -> i + c.show()).join(","); });
		Say.that({ var t = new Till();  Lambda.mapi(t.l.copy(), (i, c) -> c + i)[1].show(); });
		Say.that({ var t = new Till();  Lambda.flatMap(t.l.copy(), c -> [c, c + 1])[1].show(); });
		Say.that({ var t = new Till();  Lambda.concat(t.l.copy(), [(1 : Cents)])[2].show(); });
		Say.that({ var t = new Till();  Lambda.empty(t.l.copy()); });
		Say.that({ var t = new Till();  Lambda.has(t.l.copy(), (2.5 : Cents)); });
		Say.that({ var t = new Till();  Lambda.indexOf(t.l.copy(), (2.5 : Cents)); });
		Say.that({ var t = new Till();  [for (c in t.l.copy()) c.show()].join(","); });
		Say.that({ var t = new Till();  [for (c in t.l.copy()) c + 1][0].show(); });
		Say.that({ var t = new Till();  { var s:Cents = 0; for (c in t.l.copy()) s = s + c; s.show(); }; });
		Say.that({ var t = new Till();  { var i = t.l.copy().iterator(); i.next().show(); }; });
		Say.that({ var t = new Till();  Till.each(t.l.copy()); });
		Say.that({ var t = new Till();  { var s = ""; var i = t.l.copy().iterator(); while (i.hasNext()) s += i.next().show(); s; }; });
		Say.that({ var t = new Till();  t.l.copy().map(c -> c.show()).length; });
		Say.that({ var t = new Till();  Lambda.map(t.l.copy(), c -> [c])[0][0].show(); });
		Say.that({ var t = new Till();  Lambda.map(t.l.copy(), c -> {v: c})[0].v.show(); });
		Say.that({ var t = new Till();  Lambda.map(t.l.copy(), c -> c.raw())[0] + 1; });
	}
}
