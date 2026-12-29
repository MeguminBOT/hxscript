package twins.untold;

import twins.untold.Till;

/** Structures, objects with type parameters and functions without types. */
class Objects {
	public static function genericCalled():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.get().show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.v.show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.all()[0].show(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); b.get().show(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); b.v.show(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); b.all()[0].show(); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; b.get().show(); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; b.v.show(); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; b.all()[0].show(); });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); b.get().show(); });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); b.v.show(); });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); b.all()[0].show(); });
	}

	public static function genericAdded():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); { var c:Cents = 1.0; c += b.get(); c.show(); }; });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); { var c:Cents = 1.0; c += b.v; c.show(); }; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); { var c:Cents = 1.0; c += b.get(); c.show(); }; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); { var c:Cents = 1.0; c += b.v; c.show(); }; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; { var c:Cents = 1.0; c += b.get(); c.show(); }; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; { var c:Cents = 1.0; c += b.v; c.show(); }; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); { var c:Cents = 1.0; c += b.get(); c.show(); }; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); { var c:Cents = 1.0; c += b.v; c.show(); }; });
	}

	public static function genericTold():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); "" + b.v; });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); "" + b.get(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); "" + b.v; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); "" + b.get(); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; "" + b.v; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; "" + b.get(); });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); "" + b.v; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); "" + b.get(); });
	}

	public static function genericCopied():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); { var d = b.get(); d.show(); }; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); { var d = b.get(); d.show(); }; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; { var d = b.get(); d.show(); }; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); { var d = b.get(); d.show(); }; });
	}

	public static function genericFilled():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); { b.put(2.5); b.v.show(); }; });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); { b.v = 2.5; b.get().show(); }; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); { b.put(2.5); b.v.show(); }; });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); { b.v = 2.5; b.get().show(); }; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; { b.put(2.5); b.v.show(); }; });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; { b.v = 2.5; b.get().show(); }; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); { b.put(2.5); b.v.show(); }; });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); { b.v = 2.5; b.get().show(); }; });
	}

	public static function genericWalked():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); [for (q in b.all()) q.show()].join(""); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(b.v); [for (q in b.all()) q.show()].join(""); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.v = b.l[0]; [for (q in b.all()) q.show()].join(""); });
		Say.that({ var b = new Bin(); Till.putIn(b, new Cents(6)); [for (q in b.all()) q.show()].join(""); });
	}

	public static function functionsCalled():Void {
		Say.that({ function f(v) return v; f(new Cents(6)).show(); });
		Say.that({ function f(v) return v; [f(new Cents(6))][0].show(); });
		Say.that({ var f = v -> v; f(new Cents(6)).show(); });
		Say.that({ var f = v -> v; [f(new Cents(6))][0].show(); });
		Say.that({ var f = function(v) { return v; }; f(new Cents(6)).show(); });
		Say.that({ var f = function(v) { return v; }; [f(new Cents(6))][0].show(); });
		Say.that({ function f(v) return v + new Cents(1); f(new Cents(6)).show(); });
		Say.that({ function f(v) return new Cents(1) + v; f(new Cents(6)).show(); });
		Say.that({ function f(v:Cents) return v; f(new Cents(6)).show(); });
		Say.that({ ((Till.no ? [] : [new Cents(6)])[0]).show(); });
		Say.that({ (Till.no ? [] : [new Cents(6)]).map(q -> q.show()).join(""); });
		Say.that({ ((Till.yes ? [new Cents(6)] : [])[0]).show(); });
		Say.that({ (Till.yes ? [new Cents(6)] : []).map(q -> q.show()).join(""); });
		Say.that({ ((if (Till.no) [] else [new Cents(6)])[0]).show(); });
		Say.that({ (if (Till.no) [] else [new Cents(6)]).map(q -> q.show()).join(""); });
		Say.that({ ((switch (Till.no) { case true: []; case _: [new Cents(6)]; })[0]).show(); });
		Say.that({ (switch (Till.no) { case true: []; case _: [new Cents(6)]; }).map(q -> q.show()).join(""); });
		Say.that({ ((switch (Till.no) { case false: [new Cents(6)]; case _: []; })[0]).show(); });
		Say.that({ (switch (Till.no) { case false: [new Cents(6)]; case _: []; }).map(q -> q.show()).join(""); });
		Say.that({ ((try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])[0]).show(); });
		Say.that({ (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []).map(q -> q.show()).join(""); });
		Say.that({ ((try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])[0]).show(); });
		Say.that({ (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]).map(q -> q.show()).join(""); });
		Say.that({ ((Till.no ? null : [new Cents(6)])[0]).show(); });
		Say.that({ (Till.no ? null : [new Cents(6)]).map(q -> q.show()).join(""); });
		Say.that({ ((Till.no ? Till.empty() : [new Cents(6)])[0]).show(); });
		Say.that({ (Till.no ? Till.empty() : [new Cents(6)]).map(q -> q.show()).join(""); });
		Say.that({ ((Till.no ? {a: []} : {a: [new Cents(6)]}).a[0]).show(); });
		Say.that({ ((Till.yes ? {a: [new Cents(6)]} : {a: []}).a[0]).show(); });
		Say.that({ ((Till.no ? {a: null} : {a: [new Cents(6)]}).a[0]).show(); });
		Say.that({ ((Till.no ? new Map() : ["a" => new Cents(6)])["a"]).show(); });
		Say.that({ ((Till.yes ? ["a" => new Cents(6)] : new Map())["a"]).show(); });
		Say.that({ ((Till.no ? [[]] : [[new Cents(6)]])[0][0]).show(); });
		Say.that({ (([[], [new Cents(6)]])[1][0]).show(); });
		Say.that({ (([[new Cents(6)], []])[0][0]).show(); });
		Say.that({ ((Till.no ? null : new Cents(6))).show(); });
		Say.that({ ((Till.yes ? new Cents(6) : null)).show(); });
		Say.that({ (([null, new Cents(6)])[1]).show(); });
		Say.that({ (([new Cents(6), null])[0]).show(); });
	}

	public static function functionsFilled():Void {
		Say.that({ function f(v) return v; { f(new Cents(6)); f(2.5).show(); }; });
		Say.that({ var f = v -> v; { f(new Cents(6)); f(2.5).show(); }; });
		Say.that({ var f = function(v) { return v; }; { f(new Cents(6)); f(2.5).show(); }; });
		Say.that({ function f(v) return v + new Cents(1); { f(new Cents(6)); f(2.5).show(); }; });
		Say.that({ function f(v) return new Cents(1) + v; { f(new Cents(6)); f(2.5).show(); }; });
		Say.that({ function f(v:Cents) return v; { f(new Cents(6)); f(2.5).show(); }; });
	}

	public static function functionsAdded():Void {
		Say.that({ function f(v) return v; { var c:Cents = 1.0; c += f(new Cents(6)); c.show(); }; });
		Say.that({ var f = v -> v; { var c:Cents = 1.0; c += f(new Cents(6)); c.show(); }; });
		Say.that({ var f = function(v) { return v; }; { var c:Cents = 1.0; c += f(new Cents(6)); c.show(); }; });
		Say.that({ function f() return Till.no ? [] : [new Cents(6)]; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return Till.yes ? [new Cents(6)] : []; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return if (Till.no) [] else [new Cents(6)]; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return switch (Till.no) { case true: []; case _: [new Cents(6)]; }; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return switch (Till.no) { case false: [new Cents(6)]; case _: []; }; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return Till.no ? null : [new Cents(6)]; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return Till.no ? Till.empty() : [new Cents(6)]; var c:Cents = 1.0; c += f()[0]; c.show(); });
		Say.that({ function f() return Till.no ? {a: []} : {a: [new Cents(6)]}; var c:Cents = 1.0; c += f().a[0]; c.show(); });
		Say.that({ function f() return Till.yes ? {a: [new Cents(6)]} : {a: []}; var c:Cents = 1.0; c += f().a[0]; c.show(); });
		Say.that({ function f() return Till.no ? {a: null} : {a: [new Cents(6)]}; var c:Cents = 1.0; c += f().a[0]; c.show(); });
		Say.that({ function f() return Till.no ? new Map() : ["a" => new Cents(6)]; var c:Cents = 1.0; c += f()["a"]; c.show(); });
		Say.that({ function f() return Till.yes ? ["a" => new Cents(6)] : new Map(); var c:Cents = 1.0; c += f()["a"]; c.show(); });
		Say.that({ function f() return Till.no ? [[]] : [[new Cents(6)]]; var c:Cents = 1.0; c += f()[0][0]; c.show(); });
		Say.that({ function f() return [[], [new Cents(6)]]; var c:Cents = 1.0; c += f()[1][0]; c.show(); });
		Say.that({ function f() return [[new Cents(6)], []]; var c:Cents = 1.0; c += f()[0][0]; c.show(); });
		Say.that({ function f() return Till.no ? null : new Cents(6); var c:Cents = 1.0; c += f(); c.show(); });
		Say.that({ function f() return Till.yes ? new Cents(6) : null; var c:Cents = 1.0; c += f(); c.show(); });
		Say.that({ function f() return [null, new Cents(6)]; var c:Cents = 1.0; c += f()[1]; c.show(); });
		Say.that({ function f() return [new Cents(6), null]; var c:Cents = 1.0; c += f()[0]; c.show(); });
	}

	public static function functionsTold():Void {
		Say.that({ function f(v) return v; "" + f(new Cents(6)); });
		Say.that({ var f = v -> v; "" + f(new Cents(6)); });
		Say.that({ var f = function(v) { return v; }; "" + f(new Cents(6)); });
		Say.that({ function f(v) return v + new Cents(1); "" + f(new Cents(6)); });
		Say.that({ function f(v) return new Cents(1) + v; "" + f(new Cents(6)); });
		Say.that({ function f(v:Cents) return v; "" + f(new Cents(6)); });
		Say.that({ "" + (Till.no ? [] : [new Cents(6)])[0]; });
		Say.that({ "" + (Till.yes ? [new Cents(6)] : [])[0]; });
		Say.that({ "" + (if (Till.no) [] else [new Cents(6)])[0]; });
		Say.that({ "" + (switch (Till.no) { case true: []; case _: [new Cents(6)]; })[0]; });
		Say.that({ "" + (switch (Till.no) { case false: [new Cents(6)]; case _: []; })[0]; });
		Say.that({ "" + (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])[0]; });
		Say.that({ "" + (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])[0]; });
		Say.that({ "" + (Till.no ? null : [new Cents(6)])[0]; });
		Say.that({ "" + (Till.no ? Till.empty() : [new Cents(6)])[0]; });
		Say.that({ "" + (Till.no ? {a: []} : {a: [new Cents(6)]}).a[0]; });
		Say.that({ "" + (Till.yes ? {a: [new Cents(6)]} : {a: []}).a[0]; });
		Say.that({ "" + (Till.no ? {a: null} : {a: [new Cents(6)]}).a[0]; });
		Say.that({ "" + (Till.no ? new Map() : ["a" => new Cents(6)])["a"]; });
		Say.that({ "" + (Till.yes ? ["a" => new Cents(6)] : new Map())["a"]; });
		Say.that({ "" + (Till.no ? [[]] : [[new Cents(6)]])[0][0]; });
		Say.that({ "" + ([[], [new Cents(6)]])[1][0]; });
		Say.that({ "" + ([[new Cents(6)], []])[0][0]; });
		Say.that({ "" + (Till.no ? null : new Cents(6)); });
		Say.that({ "" + (Till.yes ? new Cents(6) : null); });
		Say.that({ "" + ([null, new Cents(6)])[1]; });
		Say.that({ "" + ([new Cents(6), null])[0]; });
	}

	public static function functionsCopied():Void {
		Say.that({ function f(v) return v; { var d = f(new Cents(6)); d.show(); }; });
		Say.that({ var f = v -> v; { var d = f(new Cents(6)); d.show(); }; });
		Say.that({ var f = function(v) { return v; }; { var d = f(new Cents(6)); d.show(); }; });
	}

	public static function structuresCalled():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); o.l[0].show(); });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); o.l[0].show(); });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; o.l[0].show(); });
		Say.that({ var o = {l: []}; Till.take(o.l); o.l[0].show(); });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); o.l[0].show(); });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); o.l[0].show(); });
		Say.that({ var o = {v: null}; o.v = new Cents(6); o.v.show(); });
		Say.that({ var o = {v: null}; o.v = new Cents(6); (o.v + new Cents(1)).show(); });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); o.v.show(); });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); (o.v + new Cents(1)).show(); });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); o.v.show(); });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); (o.v + new Cents(1)).show(); });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); o.v.show(); });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); (o.v + new Cents(1)).show(); });
		Say.that({ var o = {m: new Map()}; o.m["a"] = new Cents(6); o.m["a"].show(); });
		Say.that({ var o = {m: new Map()}; o.m.set("a", new Cents(6)); o.m["a"].show(); });
	}

	public static function structuresAdded():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {l: []}; Till.take(o.l); { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); { var c:Cents = 1.0; c += o.l[0]; c.show(); }; });
		Say.that({ var o = {v: null}; o.v = new Cents(6); { var c:Cents = 1.0; c += o.v; c.show(); }; });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); { var c:Cents = 1.0; c += o.v; c.show(); }; });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); { var c:Cents = 1.0; c += o.v; c.show(); }; });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); { var c:Cents = 1.0; c += o.v; c.show(); }; });
		Say.that({ var o = {m: new Map()}; o.m["a"] = new Cents(6); { var c:Cents = 1.0; c += o.m["a"]; c.show(); }; });
		Say.that({ var o = {m: new Map()}; o.m.set("a", new Cents(6)); { var c:Cents = 1.0; c += o.m["a"]; c.show(); }; });
	}

	public static function structuresTold():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); "" + o.l[0]; });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); "" + o.l[0]; });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; "" + o.l[0]; });
		Say.that({ var o = {l: []}; Till.take(o.l); "" + o.l[0]; });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); "" + o.l[0]; });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); "" + o.l[0]; });
		Say.that({ var o = {v: null}; o.v = new Cents(6); "" + o.v; });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); "" + o.v; });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); "" + o.v; });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); "" + o.v; });
		Say.that({ var o = {m: new Map()}; o.m["a"] = new Cents(6); "" + o.m["a"]; });
		Say.that({ var o = {m: new Map()}; o.m.set("a", new Cents(6)); "" + o.m["a"]; });
	}

	public static function structuresWalked():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); [for (q in o.l) q.show()].join(""); });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); [for (q in o.l) q.show()].join(""); });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; [for (q in o.l) q.show()].join(""); });
		Say.that({ var o = {l: []}; Till.take(o.l); [for (q in o.l) q.show()].join(""); });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); [for (q in o.l) q.show()].join(""); });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); [for (q in o.l) q.show()].join(""); });
	}

	public static function structuresFilled():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {l: []}; Till.take(o.l); { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); { o.l.push(2.5); o.l[1].show(); }; });
		Say.that({ var o = {v: null}; o.v = new Cents(6); { o.v = 2.5; o.v.show(); }; });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); { o.v = 2.5; o.v.show(); }; });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); { o.v = 2.5; o.v.show(); }; });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); { o.v = 2.5; o.v.show(); }; });
	}

	public static function structuresCopied():Void {
		Say.that({ var o = {l: []}; o.l.push(new Cents(6)); { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {l: []}; o.l[0] = new Cents(6); { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {l: []}; o.l = [new Cents(6)]; { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {l: []}; Till.take(o.l); { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {l: []}; var k = o; k.l.push(new Cents(6)); { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {l: []}; var f = () -> { o.l.push(new Cents(6)); }; f(); { var d = o.l[0]; d.show(); }; });
		Say.that({ var o = {v: null}; o.v = new Cents(6); { var d = o.v; d.show(); }; });
		Say.that({ var o = {v: null}; if (Till.yes) o.v = new Cents(6); { var d = o.v; d.show(); }; });
		Say.that({ var o = {v: null}; var k = o; k.v = new Cents(6); { var d = o.v; d.show(); }; });
		Say.that({ var o = {v: null}; var f = () -> { o.v = new Cents(6); }; f(); { var d = o.v; d.show(); }; });
	}

	public static function functionsWalked():Void {
		Say.that({ [for (q in (Till.no ? [] : [new Cents(6)])) q.show()].join(""); });
		Say.that({ [for (q in (Till.yes ? [new Cents(6)] : [])) q.show()].join(""); });
		Say.that({ [for (q in (if (Till.no) [] else [new Cents(6)])) q.show()].join(""); });
		Say.that({ [for (q in (switch (Till.no) { case true: []; case _: [new Cents(6)]; })) q.show()].join(""); });
		Say.that({ [for (q in (switch (Till.no) { case false: [new Cents(6)]; case _: []; })) q.show()].join(""); });
		Say.that({ [for (q in (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])) q.show()].join(""); });
		Say.that({ [for (q in (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])) q.show()].join(""); });
		Say.that({ [for (q in (Till.no ? null : [new Cents(6)])) q.show()].join(""); });
		Say.that({ [for (q in (Till.no ? Till.empty() : [new Cents(6)])) q.show()].join(""); });
	}
}
