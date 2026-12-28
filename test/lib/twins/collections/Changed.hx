package twins.collections;

import twins.collections.Till;

/** The methods of a list. */
class Changed {
	public static function fields():Void {
		Say.that({ var t = new Till();  t.l.map(c -> c + c)[1].show(); });
		Say.that({ var t = new Till();  t.l.map(Till.twice)[1].show(); });
		Say.that({ var t = new Till();  t.l.map(Till.text).join(","); });
		Say.that({ var t = new Till();  t.l.filter(c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  t.l.filter(Till.isBig).length; });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.sort((a, b) -> b.raw() - a.raw()); l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.sort(Till.cmp); l[0].show(); }; });
		Say.that({ var t = new Till();  t.l.concat([3.5])[2].show(); });
		Say.that({ var t = new Till();  t.l.slice(1)[0].show(); });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.splice(0, 1)[0].show() + l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.push(3.5); l.unshift(0.5); l.insert(1, 7.5); Till.shown(l); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.pop().show() + l.shift().show() + l.length; }; });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.reverse(); l[0].show(); }; });
		Say.that({ var t = new Till();  t.l.indexOf(2.5) + "," + t.l.contains(2.5) + "," + t.l.lastIndexOf(1.5); });
		Say.that({ var t = new Till();  { var l = t.l.copy(); l.remove(1.5) + "," + l.length; }; });
		Say.that({ var t = new Till();  { var s = ""; for (i => c in t.l) s += i + c.show(); s; }; });
		Say.that({ var t = new Till();  { var i = t.l.keyValueIterator(); var p = i.next(); p.key + p.value.show(); }; });
		Say.that({ var t = new Till();  t.l.map(c -> c.raw()).join(","); });
		Say.that({ var t = new Till();  t.l.map(c -> [c, c])[1][0].show(); });
		Say.that({ var t = new Till();  t.l.map(c -> {c: c})[1].c.show(); });
		Say.that({ var t = new Till();  t.l.map(c -> c + 1).map(c -> c.show()).join(","); });
		Say.that({ var t = new Till();  t.l.filter(c -> c > 0).map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till();  { var f = t.l.map; f(c -> c)[0].show(); }; });
		Say.that({ var t = new Till();  t.l.map(function(c) return c.show())[0]; });
		Say.that({ var t = new Till();  t.l.map(function(c:Cents):String return c.show())[0]; });
		Say.that({ var t = new Till();  t.l.map(function(c:Cents):Cents return 9.5)[0].show(); });
		Say.that({ var t = new Till();  t.l.map(c -> (c.raw() : Float))[0] / 2; });
		Say.that({ var t = new Till();  [for (l in [t.l]) l[0].show()].join(","); });
		Say.that({ var t = new Till();  t.l.join(","); });
		Say.that({ var t = new Till();  Std.string(t.l); });
	}

	public static function answers():Void {
		Say.that({ var t = new Till();  Till.list().map(c -> c + c)[1].show(); });
		Say.that({ var t = new Till();  Till.list().map(Till.twice)[1].show(); });
		Say.that({ var t = new Till();  Till.list().map(Till.text).join(","); });
		Say.that({ var t = new Till();  Till.list().filter(c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  Till.list().filter(Till.isBig).length; });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.sort((a, b) -> b.raw() - a.raw()); l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.sort(Till.cmp); l[0].show(); }; });
		Say.that({ var t = new Till();  Till.list().concat([3.5])[2].show(); });
		Say.that({ var t = new Till();  Till.list().slice(1)[0].show(); });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.splice(0, 1)[0].show() + l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.push(3.5); l.unshift(0.5); l.insert(1, 7.5); Till.shown(l); }; });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.pop().show() + l.shift().show() + l.length; }; });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.reverse(); l[0].show(); }; });
		Say.that({ var t = new Till();  Till.list().indexOf(2.5) + "," + Till.list().contains(2.5) + "," + Till.list().lastIndexOf(1.5); });
		Say.that({ var t = new Till();  { var l = Till.list().copy(); l.remove(1.5) + "," + l.length; }; });
		Say.that({ var t = new Till();  { var s = ""; for (i => c in Till.list()) s += i + c.show(); s; }; });
		Say.that({ var t = new Till();  { var i = Till.list().keyValueIterator(); var p = i.next(); p.key + p.value.show(); }; });
		Say.that({ var t = new Till();  Till.list().map(c -> c.raw()).join(","); });
		Say.that({ var t = new Till();  Till.list().map(c -> [c, c])[1][0].show(); });
		Say.that({ var t = new Till();  Till.list().map(c -> {c: c})[1].c.show(); });
		Say.that({ var t = new Till();  Till.list().map(c -> c + 1).map(c -> c.show()).join(","); });
		Say.that({ var t = new Till();  Till.list().filter(c -> c > 0).map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till();  { var f = Till.list().map; f(c -> c)[0].show(); }; });
		Say.that({ var t = new Till();  Till.list().map(function(c) return c.show())[0]; });
		Say.that({ var t = new Till();  Till.list().map(function(c:Cents):String return c.show())[0]; });
		Say.that({ var t = new Till();  Till.list().map(function(c:Cents):Cents return 9.5)[0].show(); });
		Say.that({ var t = new Till();  Till.list().map(c -> (c.raw() : Float))[0] / 2; });
		Say.that({ var t = new Till();  [for (l in [Till.list()]) l[0].show()].join(","); });
		Say.that({ var t = new Till();  Till.list().join(","); });
		Say.that({ var t = new Till();  Std.string(Till.list()); });
	}

	public static function written():Void {
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> c + c)[1].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(Till.twice)[1].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(Till.text).join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.filter(c -> c > 2)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.filter(Till.isBig).length; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.sort((a, b) -> b.raw() - a.raw()); l[0].show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.sort(Till.cmp); l[0].show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.concat([3.5])[2].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.slice(1)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.splice(0, 1)[0].show() + l[0].show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.push(3.5); l.unshift(0.5); l.insert(1, 7.5); Till.shown(l); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.pop().show() + l.shift().show() + l.length; }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.reverse(); l[0].show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.indexOf(2.5) + "," + l.contains(2.5) + "," + l.lastIndexOf(1.5); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var l = l.copy(); l.remove(1.5) + "," + l.length; }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var s = ""; for (i => c in l) s += i + c.show(); s; }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var i = l.keyValueIterator(); var p = i.next(); p.key + p.value.show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> c.raw()).join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> [c, c])[1][0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> {c: c})[1].c.show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> c + 1).map(c -> c.show()).join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.filter(c -> c > 0).map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; { var f = l.map; f(c -> c)[0].show(); }; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(function(c) return c.show())[0]; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(function(c:Cents):String return c.show())[0]; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(function(c:Cents):Cents return 9.5)[0].show(); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.map(c -> (c.raw() : Float))[0] / 2; });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; [for (l in [l]) l[0].show()].join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; l.join(","); });
		Say.that({ var t = new Till(); var l:Array<Cents> = [1.5, 2.5]; Std.string(l); });
	}

	public static function withoutType():Void {
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> c + c)[1].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.map(Till.twice)[1].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.map(Till.text).join(","); });
		Say.that({ var t = new Till(); var l = t.l; l.filter(c -> c > 2)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.filter(Till.isBig).length; });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.sort((a, b) -> b.raw() - a.raw()); l[0].show(); }; });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.sort(Till.cmp); l[0].show(); }; });
		Say.that({ var t = new Till(); var l = t.l; l.concat([3.5])[2].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.slice(1)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.splice(0, 1)[0].show() + l[0].show(); }; });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.push(3.5); l.unshift(0.5); l.insert(1, 7.5); Till.shown(l); }; });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.pop().show() + l.shift().show() + l.length; }; });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.reverse(); l[0].show(); }; });
		Say.that({ var t = new Till(); var l = t.l; l.indexOf(2.5) + "," + l.contains(2.5) + "," + l.lastIndexOf(1.5); });
		Say.that({ var t = new Till(); var l = t.l; { var l = l.copy(); l.remove(1.5) + "," + l.length; }; });
		Say.that({ var t = new Till(); var l = t.l; { var s = ""; for (i => c in l) s += i + c.show(); s; }; });
		Say.that({ var t = new Till(); var l = t.l; { var i = l.keyValueIterator(); var p = i.next(); p.key + p.value.show(); }; });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> c.raw()).join(","); });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> [c, c])[1][0].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> {c: c})[1].c.show(); });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> c + 1).map(c -> c.show()).join(","); });
		Say.that({ var t = new Till(); var l = t.l; l.filter(c -> c > 0).map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; { var f = l.map; f(c -> c)[0].show(); }; });
		Say.that({ var t = new Till(); var l = t.l; l.map(function(c) return c.show())[0]; });
		Say.that({ var t = new Till(); var l = t.l; l.map(function(c:Cents):String return c.show())[0]; });
		Say.that({ var t = new Till(); var l = t.l; l.map(function(c:Cents):Cents return 9.5)[0].show(); });
		Say.that({ var t = new Till(); var l = t.l; l.map(c -> (c.raw() : Float))[0] / 2; });
		Say.that({ var t = new Till(); var l = t.l; [for (l in [l]) l[0].show()].join(","); });
		Say.that({ var t = new Till(); var l = t.l; l.join(","); });
		Say.that({ var t = new Till(); var l = t.l; Std.string(l); });
	}

	public static function copies():Void {
		Say.that({ var t = new Till();  t.l.copy().map(c -> c + c)[1].show(); });
		Say.that({ var t = new Till();  t.l.copy().map(Till.twice)[1].show(); });
		Say.that({ var t = new Till();  t.l.copy().map(Till.text).join(","); });
		Say.that({ var t = new Till();  t.l.copy().filter(c -> c > 2)[0].show(); });
		Say.that({ var t = new Till();  t.l.copy().filter(Till.isBig).length; });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.sort((a, b) -> b.raw() - a.raw()); l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.sort(Till.cmp); l[0].show(); }; });
		Say.that({ var t = new Till();  t.l.copy().concat([3.5])[2].show(); });
		Say.that({ var t = new Till();  t.l.copy().slice(1)[0].show(); });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.splice(0, 1)[0].show() + l[0].show(); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.push(3.5); l.unshift(0.5); l.insert(1, 7.5); Till.shown(l); }; });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.pop().show() + l.shift().show() + l.length; }; });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.reverse(); l[0].show(); }; });
		Say.that({ var t = new Till();  t.l.copy().indexOf(2.5) + "," + t.l.copy().contains(2.5) + "," + t.l.copy().lastIndexOf(1.5); });
		Say.that({ var t = new Till();  { var l = t.l.copy().copy(); l.remove(1.5) + "," + l.length; }; });
		Say.that({ var t = new Till();  { var s = ""; for (i => c in t.l.copy()) s += i + c.show(); s; }; });
		Say.that({ var t = new Till();  { var i = t.l.copy().keyValueIterator(); var p = i.next(); p.key + p.value.show(); }; });
		Say.that({ var t = new Till();  t.l.copy().map(c -> c.raw()).join(","); });
		Say.that({ var t = new Till();  t.l.copy().map(c -> [c, c])[1][0].show(); });
		Say.that({ var t = new Till();  t.l.copy().map(c -> {c: c})[1].c.show(); });
		Say.that({ var t = new Till();  t.l.copy().map(c -> c + 1).map(c -> c.show()).join(","); });
		Say.that({ var t = new Till();  t.l.copy().filter(c -> c > 0).map(c -> c + 1)[0].show(); });
		Say.that({ var t = new Till();  { var f = t.l.copy().map; f(c -> c)[0].show(); }; });
		Say.that({ var t = new Till();  t.l.copy().map(function(c) return c.show())[0]; });
		Say.that({ var t = new Till();  t.l.copy().map(function(c:Cents):String return c.show())[0]; });
		Say.that({ var t = new Till();  t.l.copy().map(function(c:Cents):Cents return 9.5)[0].show(); });
		Say.that({ var t = new Till();  t.l.copy().map(c -> (c.raw() : Float))[0] / 2; });
		Say.that({ var t = new Till();  [for (l in [t.l.copy()]) l[0].show()].join(","); });
		Say.that({ var t = new Till();  t.l.copy().join(","); });
		Say.that({ var t = new Till();  Std.string(t.l.copy()); });
	}
}
