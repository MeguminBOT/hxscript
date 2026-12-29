package twins.untold;

import twins.untold.Till;

/** Empty lists, and everything that puts something into them. */
class Written {
	public static function putCalled():Void {
		Say.that({ var l = []; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; l.push(new Cents(6)); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = []; l.push(new Cents(6)); (new Cents(1) + l[0]).show(); });
		Say.that({ var l = []; l.push(new Cents(6)); l.pop().show(); });
		Say.that({ var l = []; l.push(new Cents(6)); Till.one(l[0]); });
		Say.that({ var l = []; l.push(new Cents(6)); Till.firstOf(l).show(); });
		Say.that({ var l = []; l.push(new Cents(6)); { var s = ""; for (i => q in l) s += i + q.show(); s; }; });
		Say.that({ var l = []; l.push(new Cents(6)); { var t = l.copy(); t[0].show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); Std.string(l[0]); });
		Say.that({ var l = []; l.push(new Cents(6)); { l[0] += new Cents(1); l[0].show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); Till.seen(l); });
		Say.that({ var l = []; l.push(new Cents(6)); l.join("-"); });
		Say.that({ var l = []; l.push(new Cents(6)); l.concat([new Cents(1)])[0].show(); });
		Say.that({ var l = []; l.push(new Cents(6)); l.slice(0, 1)[0].show(); });
		Say.that({ var l = []; l.push(new Cents(6)); { var o = {l: l}; o.l[0].show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); { var n:Null<Cents> = l[0]; n.show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = []; l[0] = new Cents(6); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = []; l[0] = new Cents(6); (new Cents(1) + l[0]).show(); });
		Say.that({ var l = []; l[0] = new Cents(6); l.pop().show(); });
		Say.that({ var l = []; l[0] = new Cents(6); Till.one(l[0]); });
		Say.that({ var l = []; l[0] = new Cents(6); Till.firstOf(l).show(); });
		Say.that({ var l = []; l[0] = new Cents(6); { var s = ""; for (i => q in l) s += i + q.show(); s; }; });
		Say.that({ var l = []; l[0] = new Cents(6); { var t = l.copy(); t[0].show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); Std.string(l[0]); });
		Say.that({ var l = []; l[0] = new Cents(6); { l[0] += new Cents(1); l[0].show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); Till.seen(l); });
		Say.that({ var l = []; l[0] = new Cents(6); l.join("-"); });
		Say.that({ var l = []; l[0] = new Cents(6); l.concat([new Cents(1)])[0].show(); });
		Say.that({ var l = []; l[0] = new Cents(6); l.slice(0, 1)[0].show(); });
		Say.that({ var l = []; l[0] = new Cents(6); { var o = {l: l}; o.l[0].show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); { var n:Null<Cents> = l[0]; n.show(); }; });
		Say.that({ var l = []; l.unshift(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; l.insert(0, new Cents(6)); l[0].show(); });
		Say.that({ var l = []; l = [new Cents(6)]; l[0].show(); });
		Say.that({ var l = []; l = Till.made(); l[0].show(); });
		Say.that({ var l = []; l.push(Till.give()); l[0].show(); });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); l[0].show(); });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); l[0].show(); });
		Say.that({ var l = []; l.push((6 : Cents)); l[0].show(); });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); l[0].show(); });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; l[0].v.show(); });
	}

	public static function putAdded():Void {
		Say.that({ var l = []; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.unshift(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.insert(0, new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l = [new Cents(6)]; { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l = Till.made(); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.push(Till.give()); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.push((6 : Cents)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; { var c:Cents = 1.0; c += l[0].v; c.show(); }; });
	}

	public static function putTold():Void {
		Say.that({ var l = []; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; l.push(new Cents(6)); "" + l.indexOf(new Cents(6)) + l.contains(new Cents(6)); });
		Say.that({ var l = []; l.push(new Cents(6)); "" + l; });
		Say.that({ var l = []; l.push(new Cents(6)); "" + (l[0] == new Cents(6)); });
		Say.that({ var l = []; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = []; l[0] = new Cents(6); "" + l.indexOf(new Cents(6)) + l.contains(new Cents(6)); });
		Say.that({ var l = []; l[0] = new Cents(6); "" + l; });
		Say.that({ var l = []; l[0] = new Cents(6); "" + (l[0] == new Cents(6)); });
		Say.that({ var l = []; l.unshift(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; l.insert(0, new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; l = [new Cents(6)]; "" + l[0]; });
		Say.that({ var l = []; l = Till.made(); "" + l[0]; });
		Say.that({ var l = []; l.push(Till.give()); "" + l[0]; });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); "" + l[0]; });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); "" + l[0]; });
		Say.that({ var l = []; l.push((6 : Cents)); "" + l[0]; });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); "" + l[0]; });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; "" + l[0].v; });
	}

	public static function putWalked():Void {
		Say.that({ var l = []; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.unshift(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.insert(0, new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l = [new Cents(6)]; [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l = Till.made(); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.push(Till.give()); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.push((6 : Cents)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; [for (q in l) q.v.show()].join(""); });
	}

	public static function inFunctionsCalled():Void {
		Say.that({ var l = []; l.push(new Cents(6)); l.map(q -> q.show()).join(","); });
		Say.that({ var l = []; l.push(new Cents(6)); l.filter(q -> q.raw() > 0)[0].show(); });
		Say.that({ var l = []; l.push(new Cents(6)); { l.sort((a, b) -> a.raw() - b.raw()); l[0].show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); Lambda.map(l, q -> q.show()).join(","); });
		Say.that({ var l = []; l.push(new Cents(6)); Lambda.fold(l, (q, s:Cents) -> s + q, new Cents(1)).show(); });
		Say.that({ var l = []; l.push(new Cents(6)); { var f = () -> l[0]; f().show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); l.map(q -> q.show()).join(","); });
		Say.that({ var l = []; l[0] = new Cents(6); l.filter(q -> q.raw() > 0)[0].show(); });
		Say.that({ var l = []; l[0] = new Cents(6); { l.sort((a, b) -> a.raw() - b.raw()); l[0].show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); Lambda.map(l, q -> q.show()).join(","); });
		Say.that({ var l = []; l[0] = new Cents(6); Lambda.fold(l, (q, s:Cents) -> s + q, new Cents(1)).show(); });
		Say.that({ var l = []; l[0] = new Cents(6); { var f = () -> l[0]; f().show(); }; });
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; function f(v) { l.push(v); return l; } f(new Cents(6))[0].show(); });
		Say.that({ var l = []; function f(v) { l.push(v); return l; } { f(new Cents(6)); l[0].show(); }; });
	}

	public static function putCopied():Void {
		Say.that({ var l = []; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.unshift(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.insert(0, new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l = [new Cents(6)]; { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l = Till.made(); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.push(Till.give()); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.push((6 : Cents)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; { var d = l[0]; d.v.show(); }; });
	}

	public static function putFilled():Void {
		Say.that({ var l = []; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.unshift(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.insert(0, new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l = [new Cents(6)]; { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l = Till.made(); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.push(Till.give()); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.push(Till.yes ? new Cents(6) : new Cents(7)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l = l.concat([new Cents(6)]); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.push((6 : Cents)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.remove(new Cents(1)); l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.push(null); l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l.push(new Cents(6)); l.push(new Cents(7)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; l[0] = {v: new Cents(6)}; { l.push({v: 2.5}); l[1].v.show(); }; });
	}

	public static function handedCalled():Void {
		Say.that({ var l = []; Till.take(l); l[0].show(); });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); l[0].show(); });
		Say.that({ var l = []; Till.put(l, new Cents(6)); l[0].show(); });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); l[0].show(); });
	}

	public static function handedAdded():Void {
		Say.that({ var l = []; Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; Till.put(l, new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function handedTold():Void {
		Say.that({ var l = []; Till.take(l); "" + l[0]; });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); "" + l[0]; });
		Say.that({ var l = []; Till.put(l, new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); "" + l[0]; });
	}

	public static function handedWalked():Void {
		Say.that({ var l = []; Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; Till.put(l, new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); [for (q in l) q.show()].join(","); });
	}

	public static function handedCopied():Void {
		Say.that({ var l = []; Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; Till.put(l, new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); { var d = l[0]; d.show(); }; });
	}

	public static function handedFilled():Void {
		Say.that({ var l = []; Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; Till.run(() -> l.push(new Cents(6))); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; Till.put(l, new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; Till.same(l).push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; (l : Array<Cents>).push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
	}

	public static function copiedCalled():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); l[0].show(); });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); l[0].show(); });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; var f = v -> { l.push(v); return l; }; f(new Cents(6))[0].show(); });
		Say.that({ var l = []; var f = v -> { l.push(v); return l; }; { f(new Cents(6)); l[0].show(); }; });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); l[0][0].show(); });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); l[0][0].show(); });
	}

	public static function copiedAdded():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var f = v -> { l.push(v); return l; }; { f(new Cents(6)); var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
	}

	public static function copiedTold():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); "" + l[0]; });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); "" + l[0]; });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; var f = v -> { l.push(v); return l; }; { f(new Cents(6)); "" + l[0]; }; });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); "" + l[0][0]; });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); "" + l[0][0]; });
	}

	public static function copiedWalked():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); [for (q in l) q[0].show()].join(""); });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); [for (q in l) q[0].show()].join(""); });
	}

	public static function copiedCopied():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); { var d = l[0]; d[0].show(); }; });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); { var d = l[0]; d[0].show(); }; });
	}

	public static function copiedFilled():Void {
		Say.that({ var l = []; var k = new Cents(6); l.push(k); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; var f = () -> { l.push(new Cents(6)); }; f(); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; var k = l; k.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; var o = {l: l}; o.l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; var k:Array<Cents> = l; k.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; var f = v -> { l.push(v); return l; }; { f(new Cents(6)); f(2.5)[1].show(); }; });
		Say.that({ var l = []; var k = []; k.push(new Cents(6)); l.push(k); { l[0].push(2.5); l[0][1].show(); }; });
		Say.that({ var l = []; var k = []; l.push(k); k.push(new Cents(6)); { l[0].push(2.5); l[0][1].show(); }; });
	}

	public static function inBranchesCalled():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); l[0].show(); });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } l[0].show(); });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} l[0].show(); });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } l[0].show(); });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); l[0].show(); });
	}

	public static function inBranchesAdded():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function inBranchesTold():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); "" + l[0]; });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } "" + l[0]; });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} "" + l[0]; });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } "" + l[0]; });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); "" + l[0]; });
	}

	public static function inBranchesWalked():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } [for (q in l) q.show()].join(","); });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
	}

	public static function inBranchesCopied():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } { var d = l[0]; d.show(); }; });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
	}

	public static function inBranchesFilled():Void {
		Say.that({ var l = []; if (Till.yes) l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; for (i in 0...2) l.push(new Cents(i + 6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; switch (Till.yes) { case true: l.push(new Cents(6)); case _: } { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; try l.push(new Cents(6)) catch (e:Dynamic) {} { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; { { l.push(new Cents(6)); } } { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; while (l.length < 1) l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
	}

	public static function inFunctionsAdded():Void {
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = []; function f(v) { l.push(v); return l; } { f(new Cents(6)); var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function inFunctionsTold():Void {
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); "" + l[0]; });
		Say.that({ var l = []; function f(v) { l.push(v); return l; } { f(new Cents(6)); "" + l[0]; }; });
	}

	public static function inFunctionsWalked():Void {
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); [for (q in l) q.show()].join(","); });
	}

	public static function inFunctionsCopied():Void {
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); { var d = l[0]; d.show(); }; });
	}

	public static function inFunctionsFilled():Void {
		Say.that({ var l = []; function add(c:Cents) l.push(c); add(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = []; function f(v) { l.push(v); return l; } { f(new Cents(6)); f(2.5)[1].show(); }; });
	}

	public static function nestedCalled():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); l[0][0].show(); });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); l[0][0].show(); });
		Say.that({ var l = []; l[0] = [new Cents(6)]; l[0][0].show(); });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); l[0][0].show(); });
		Say.that({ var l = []; l.push({v: new Cents(6)}); l[0].v.show(); });
	}

	public static function nestedAdded():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
		Say.that({ var l = []; l[0] = [new Cents(6)]; { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); { var c:Cents = 1.0; c += l[0][0]; c.show(); }; });
		Say.that({ var l = []; l.push({v: new Cents(6)}); { var c:Cents = 1.0; c += l[0].v; c.show(); }; });
	}

	public static function nestedTold():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); "" + l[0][0]; });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); "" + l[0][0]; });
		Say.that({ var l = []; l[0] = [new Cents(6)]; "" + l[0][0]; });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); "" + l[0][0]; });
		Say.that({ var l = []; l.push({v: new Cents(6)}); "" + l[0].v; });
	}

	public static function nestedWalked():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); [for (q in l) q[0].show()].join(""); });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); [for (q in l) q[0].show()].join(""); });
		Say.that({ var l = []; l[0] = [new Cents(6)]; [for (q in l) q[0].show()].join(""); });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); [for (q in l) q[0].show()].join(""); });
		Say.that({ var l = []; l.push({v: new Cents(6)}); [for (q in l) q.v.show()].join(""); });
	}

	public static function nestedFilled():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); { l[0].push(2.5); l[0][1].show(); }; });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); { l[0].push(2.5); l[0][1].show(); }; });
		Say.that({ var l = []; l[0] = [new Cents(6)]; { l[0].push(2.5); l[0][1].show(); }; });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); { l[0].push(2.5); l[0][1].show(); }; });
		Say.that({ var l = []; l.push({v: new Cents(6)}); { l.push({v: 2.5}); l[1].v.show(); }; });
	}

	public static function nestedCopied():Void {
		Say.that({ var l = []; l.push([new Cents(6)]); { var d = l[0]; d[0].show(); }; });
		Say.that({ var l = []; l.push([]); l[0].push(new Cents(6)); { var d = l[0]; d[0].show(); }; });
		Say.that({ var l = []; l[0] = [new Cents(6)]; { var d = l[0]; d[0].show(); }; });
		Say.that({ var l = []; l[0] = []; l[0][0] = new Cents(6); { var d = l[0]; d[0].show(); }; });
		Say.that({ var l = []; l.push({v: new Cents(6)}); { var d = l[0]; d.v.show(); }; });
	}
}
