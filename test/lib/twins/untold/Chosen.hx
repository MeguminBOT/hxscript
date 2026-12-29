package twins.untold;

import twins.untold.Till;

/** Variables that start with nothing, and lists of which one branch is empty. */
class Chosen {
	public static function variablesCalled():Void {
		Say.that({ var v = null; v = new Cents(6); v.show(); });
		Say.that({ var v = null; v = new Cents(6); (v + new Cents(1)).show(); });
		Say.that({ var v = null; v = new Cents(6); [v][0].show(); });
		Say.that({ var v = null; v = new Cents(6); { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; v = new Cents(6); Till.one(v); });
		Say.that({ var v = null; v = new Cents(6); { v += new Cents(1); v.show(); }; });
		Say.that({ var v; v = new Cents(6); v.show(); });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); v.show(); });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); (v + new Cents(1)).show(); });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); [v][0].show(); });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); Till.one(v); });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); { v += new Cents(1); v.show(); }; });
		Say.that({ var v = null; v = Till.give(); v.show(); });
		Say.that({ var v = null; v = Till.give(); (v + new Cents(1)).show(); });
		Say.that({ var v = null; v = Till.give(); [v][0].show(); });
		Say.that({ var v = null; v = Till.give(); { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; v = Till.give(); Till.one(v); });
		Say.that({ var v = null; v = Till.give(); { v += new Cents(1); v.show(); }; });
		Say.that({ var v; v = Till.give(); v.show(); });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); v.show(); });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); (v + new Cents(1)).show(); });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); [v][0].show(); });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); Till.one(v); });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); { v += new Cents(1); v.show(); }; });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); v.show(); });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); (v + new Cents(1)).show(); });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); [v][0].show(); });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); Till.one(v); });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); { v += new Cents(1); v.show(); }; });
		Say.that({ var v = null; v = Till.made()[0]; v.show(); });
		Say.that({ var v = null; v = Till.made()[0]; (v + new Cents(1)).show(); });
		Say.that({ var v = null; v = Till.made()[0]; [v][0].show(); });
		Say.that({ var v = null; v = Till.made()[0]; { var f = () -> v; f().show(); }; });
		Say.that({ var v = null; v = Till.made()[0]; Till.one(v); });
		Say.that({ var v = null; v = Till.made()[0]; { v += new Cents(1); v.show(); }; });
		Say.that({ var v; v = Till.made()[0]; v.show(); });
	}

	public static function variablesAdded():Void {
		Say.that({ var v = null; v = new Cents(6); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v; v = new Cents(6); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v = null; v = Till.give(); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v; v = Till.give(); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v = null; v = Till.made()[0]; { var c:Cents = 1.0; c += v; c.show(); }; });
		Say.that({ var v; v = Till.made()[0]; { var c:Cents = 1.0; c += v; c.show(); }; });
	}

	public static function variablesTold():Void {
		Say.that({ var v = null; v = new Cents(6); "" + v; });
		Say.that({ var v = null; v = new Cents(6); "" + (v == new Cents(6)); });
		Say.that({ var v; v = new Cents(6); "" + v; });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); "" + v; });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); "" + (v == new Cents(6)); });
		Say.that({ var v = null; v = Till.give(); "" + v; });
		Say.that({ var v = null; v = Till.give(); "" + (v == new Cents(6)); });
		Say.that({ var v; v = Till.give(); "" + v; });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); "" + v; });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); "" + (v == new Cents(6)); });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); "" + v; });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); "" + (v == new Cents(6)); });
		Say.that({ var v = null; v = Till.made()[0]; "" + v; });
		Say.that({ var v = null; v = Till.made()[0]; "" + (v == new Cents(6)); });
		Say.that({ var v; v = Till.made()[0]; "" + v; });
	}

	public static function variablesFilled():Void {
		Say.that({ var v = null; v = new Cents(6); { v = 2.5; v.show(); }; });
		Say.that({ var v; v = new Cents(6); { v = 2.5; v.show(); }; });
		Say.that({ var v = null; if (Till.yes) v = new Cents(6); { v = 2.5; v.show(); }; });
		Say.that({ var v = null; v = Till.give(); { v = 2.5; v.show(); }; });
		Say.that({ var v; v = Till.give(); { v = 2.5; v.show(); }; });
		Say.that({ var v = null; var f = () -> { v = new Cents(6); }; f(); { v = 2.5; v.show(); }; });
		Say.that({ var v = null; for (i in 0...1) v = new Cents(6); { v = 2.5; v.show(); }; });
		Say.that({ var v = null; v = Till.made()[0]; { v = 2.5; v.show(); }; });
		Say.that({ var v; v = Till.made()[0]; { v = 2.5; v.show(); }; });
	}

	public static function eitherCalled():Void {
		Say.that({ var x = Till.no ? [] : [new Cents(6)]; x[0].show(); });
		Say.that({ var x = Till.same(Till.no ? [] : [new Cents(6)]); x[0].show(); });
		Say.that({ var x = Till.yes ? [new Cents(6)] : []; x[0].show(); });
		Say.that({ var x = Till.same(Till.yes ? [new Cents(6)] : []); x[0].show(); });
		Say.that({ var x = if (Till.no) [] else [new Cents(6)]; x[0].show(); });
		Say.that({ var x = Till.same(if (Till.no) [] else [new Cents(6)]); x[0].show(); });
		Say.that({ var x = switch (Till.no) { case true: []; case _: [new Cents(6)]; }; x[0].show(); });
		Say.that({ var x = Till.same(switch (Till.no) { case true: []; case _: [new Cents(6)]; }); x[0].show(); });
		Say.that({ var x = switch (Till.no) { case false: [new Cents(6)]; case _: []; }; x[0].show(); });
		Say.that({ var x = Till.same(switch (Till.no) { case false: [new Cents(6)]; case _: []; }); x[0].show(); });
		Say.that({ var x = try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []; x[0].show(); });
		Say.that({ var x = Till.same(try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []); x[0].show(); });
		Say.that({ var x = try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; x[0].show(); });
		Say.that({ var x = Till.same(try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]); x[0].show(); });
		Say.that({ var x = Till.no ? null : [new Cents(6)]; x[0].show(); });
		Say.that({ var x = Till.same(Till.no ? null : [new Cents(6)]); x[0].show(); });
		Say.that({ var x = Till.no ? Till.empty() : [new Cents(6)]; x[0].show(); });
		Say.that({ var x = Till.same(Till.no ? Till.empty() : [new Cents(6)]); x[0].show(); });
		Say.that({ var x = Till.no ? {a: []} : {a: [new Cents(6)]}; x.a[0].show(); });
		Say.that({ var x = Till.same(Till.no ? {a: []} : {a: [new Cents(6)]}); x.a[0].show(); });
		Say.that({ var x = Till.yes ? {a: [new Cents(6)]} : {a: []}; x.a[0].show(); });
		Say.that({ var x = Till.same(Till.yes ? {a: [new Cents(6)]} : {a: []}); x.a[0].show(); });
		Say.that({ var x = Till.no ? {a: null} : {a: [new Cents(6)]}; x.a[0].show(); });
		Say.that({ var x = Till.same(Till.no ? {a: null} : {a: [new Cents(6)]}); x.a[0].show(); });
		Say.that({ var x = Till.no ? new Map() : ["a" => new Cents(6)]; x["a"].show(); });
		Say.that({ var x = Till.same(Till.no ? new Map() : ["a" => new Cents(6)]); x["a"].show(); });
		Say.that({ var x = Till.yes ? ["a" => new Cents(6)] : new Map(); x["a"].show(); });
		Say.that({ var x = Till.same(Till.yes ? ["a" => new Cents(6)] : new Map()); x["a"].show(); });
		Say.that({ var x = Till.no ? [[]] : [[new Cents(6)]]; x[0][0].show(); });
		Say.that({ var x = Till.same(Till.no ? [[]] : [[new Cents(6)]]); x[0][0].show(); });
		Say.that({ var x = [[], [new Cents(6)]]; x[1][0].show(); });
		Say.that({ var x = Till.same([[], [new Cents(6)]]); x[1][0].show(); });
		Say.that({ var x = [[new Cents(6)], []]; x[0][0].show(); });
		Say.that({ var x = Till.same([[new Cents(6)], []]); x[0][0].show(); });
		Say.that({ var x = Till.no ? null : new Cents(6); x.show(); });
		Say.that({ var x = Till.same(Till.no ? null : new Cents(6)); x.show(); });
		Say.that({ var x = Till.yes ? new Cents(6) : null; x.show(); });
		Say.that({ var x = Till.same(Till.yes ? new Cents(6) : null); x.show(); });
		Say.that({ var x = [null, new Cents(6)]; x[1].show(); });
		Say.that({ var x = Till.same([null, new Cents(6)]); x[1].show(); });
		Say.that({ var x = [new Cents(6), null]; x[0].show(); });
		Say.that({ var x = Till.same([new Cents(6), null]); x[0].show(); });
	}

	public static function eitherAdded():Void {
		Say.that({ var x = Till.no ? [] : [new Cents(6)]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? [] : [new Cents(6)]); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.yes ? [new Cents(6)] : []; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(Till.yes ? [new Cents(6)] : []); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = if (Till.no) [] else [new Cents(6)]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(if (Till.no) [] else [new Cents(6)]); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = switch (Till.no) { case true: []; case _: [new Cents(6)]; }; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(switch (Till.no) { case true: []; case _: [new Cents(6)]; }); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = switch (Till.no) { case false: [new Cents(6)]; case _: []; }; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(switch (Till.no) { case false: [new Cents(6)]; case _: []; }); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.no ? null : [new Cents(6)]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? null : [new Cents(6)]); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.no ? Till.empty() : [new Cents(6)]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? Till.empty() : [new Cents(6)]); var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.no ? {a: []} : {a: [new Cents(6)]}; var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? {a: []} : {a: [new Cents(6)]}); var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.yes ? {a: [new Cents(6)]} : {a: []}; var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.same(Till.yes ? {a: [new Cents(6)]} : {a: []}); var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.no ? {a: null} : {a: [new Cents(6)]}; var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? {a: null} : {a: [new Cents(6)]}); var c:Cents = 1.0; c += x.a[0]; c.show(); });
		Say.that({ var x = Till.no ? new Map() : ["a" => new Cents(6)]; var c:Cents = 1.0; c += x["a"]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? new Map() : ["a" => new Cents(6)]); var c:Cents = 1.0; c += x["a"]; c.show(); });
		Say.that({ var x = Till.yes ? ["a" => new Cents(6)] : new Map(); var c:Cents = 1.0; c += x["a"]; c.show(); });
		Say.that({ var x = Till.same(Till.yes ? ["a" => new Cents(6)] : new Map()); var c:Cents = 1.0; c += x["a"]; c.show(); });
		Say.that({ var x = Till.no ? [[]] : [[new Cents(6)]]; var c:Cents = 1.0; c += x[0][0]; c.show(); });
		Say.that({ var x = Till.same(Till.no ? [[]] : [[new Cents(6)]]); var c:Cents = 1.0; c += x[0][0]; c.show(); });
		Say.that({ var x = [[], [new Cents(6)]]; var c:Cents = 1.0; c += x[1][0]; c.show(); });
		Say.that({ var x = Till.same([[], [new Cents(6)]]); var c:Cents = 1.0; c += x[1][0]; c.show(); });
		Say.that({ var x = [[new Cents(6)], []]; var c:Cents = 1.0; c += x[0][0]; c.show(); });
		Say.that({ var x = Till.same([[new Cents(6)], []]); var c:Cents = 1.0; c += x[0][0]; c.show(); });
		Say.that({ var x = Till.no ? null : new Cents(6); var c:Cents = 1.0; c += x; c.show(); });
		Say.that({ var x = Till.same(Till.no ? null : new Cents(6)); var c:Cents = 1.0; c += x; c.show(); });
		Say.that({ var x = Till.yes ? new Cents(6) : null; var c:Cents = 1.0; c += x; c.show(); });
		Say.that({ var x = Till.same(Till.yes ? new Cents(6) : null); var c:Cents = 1.0; c += x; c.show(); });
		Say.that({ var x = [null, new Cents(6)]; var c:Cents = 1.0; c += x[1]; c.show(); });
		Say.that({ var x = Till.same([null, new Cents(6)]); var c:Cents = 1.0; c += x[1]; c.show(); });
		Say.that({ var x = [new Cents(6), null]; var c:Cents = 1.0; c += x[0]; c.show(); });
		Say.that({ var x = Till.same([new Cents(6), null]); var c:Cents = 1.0; c += x[0]; c.show(); });
	}

	public static function eitherTold():Void {
		Say.that({ var x = Till.no ? [] : [new Cents(6)]; "" + x[0]; });
		Say.that({ var x = Till.yes ? [new Cents(6)] : []; "" + x[0]; });
		Say.that({ var x = if (Till.no) [] else [new Cents(6)]; "" + x[0]; });
		Say.that({ var x = switch (Till.no) { case true: []; case _: [new Cents(6)]; }; "" + x[0]; });
		Say.that({ var x = switch (Till.no) { case false: [new Cents(6)]; case _: []; }; "" + x[0]; });
		Say.that({ var x = try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []; "" + x[0]; });
		Say.that({ var x = try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; "" + x[0]; });
		Say.that({ var x = Till.no ? null : [new Cents(6)]; "" + x[0]; });
		Say.that({ var x = Till.no ? Till.empty() : [new Cents(6)]; "" + x[0]; });
		Say.that({ var x = Till.no ? {a: []} : {a: [new Cents(6)]}; "" + x.a[0]; });
		Say.that({ var x = Till.yes ? {a: [new Cents(6)]} : {a: []}; "" + x.a[0]; });
		Say.that({ var x = Till.no ? {a: null} : {a: [new Cents(6)]}; "" + x.a[0]; });
		Say.that({ var x = Till.no ? new Map() : ["a" => new Cents(6)]; "" + x["a"]; });
		Say.that({ var x = Till.yes ? ["a" => new Cents(6)] : new Map(); "" + x["a"]; });
		Say.that({ var x = Till.no ? [[]] : [[new Cents(6)]]; "" + x[0][0]; });
		Say.that({ var x = [[], [new Cents(6)]]; "" + x[1][0]; });
		Say.that({ var x = [[new Cents(6)], []]; "" + x[0][0]; });
		Say.that({ var x = Till.no ? null : new Cents(6); "" + x; });
		Say.that({ var x = Till.yes ? new Cents(6) : null; "" + x; });
		Say.that({ var x = [null, new Cents(6)]; "" + x[1]; });
		Say.that({ var x = [new Cents(6), null]; "" + x[0]; });
	}

	public static function reckonedAdded():Void {
		Say.that({ var c:Cents = 1.0; c += (Till.no ? [] : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(Till.no ? [] : [new Cents(6)]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? [] : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (Till.no ? [] : [new Cents(6)])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? [] : [new Cents(6)]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? [] : [new Cents(6)]).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? [new Cents(6)] : [])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(Till.yes ? [new Cents(6)] : []); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.yes ? [new Cents(6)] : [])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (Till.yes ? [new Cents(6)] : [])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? [new Cents(6)] : []).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? [new Cents(6)] : []).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (if (Till.no) [] else [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(if (Till.no) [] else [new Cents(6)]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(if (Till.no) [] else [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (if (Till.no) [] else [new Cents(6)])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (if (Till.no) [] else [new Cents(6)]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (if (Till.no) [] else [new Cents(6)]).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case true: []; case _: [new Cents(6)]; })[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(switch (Till.no) { case true: []; case _: [new Cents(6)]; }); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(switch (Till.no) { case true: []; case _: [new Cents(6)]; })[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (switch (Till.no) { case true: []; case _: [new Cents(6)]; })) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case true: []; case _: [new Cents(6)]; }).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case true: []; case _: [new Cents(6)]; }).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case false: [new Cents(6)]; case _: []; })[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(switch (Till.no) { case false: [new Cents(6)]; case _: []; }); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(switch (Till.no) { case false: [new Cents(6)]; case _: []; })[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (switch (Till.no) { case false: [new Cents(6)]; case _: []; })) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case false: [new Cents(6)]; case _: []; }).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (switch (Till.no) { case false: [new Cents(6)]; case _: []; }).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) [])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? null : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(Till.no ? null : [new Cents(6)]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? null : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (Till.no ? null : [new Cents(6)])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? null : [new Cents(6)]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? null : [new Cents(6)]).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? Till.empty() : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf(Till.no ? Till.empty() : [new Cents(6)]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? Till.empty() : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; for (q in (Till.no ? Till.empty() : [new Cents(6)])) c += q; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? Till.empty() : [new Cents(6)]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? Till.empty() : [new Cents(6)]).concat([new Cents(1)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? {a: []} : {a: [new Cents(6)]}).a[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? {a: [new Cents(6)]} : {a: []}).a[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? {a: null} : {a: [new Cents(6)]}).a[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? new Map() : ["a" => new Cents(6)])["a"]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? ["a" => new Cents(6)] : new Map())["a"]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? [[]] : [[new Cents(6)]])[0][0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([[], [new Cents(6)]])[1][0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([[new Cents(6)], []])[0][0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.no ? null : new Cents(6)); c.show(); });
		Say.that({ var c:Cents = 1.0; c += (Till.yes ? new Cents(6) : null); c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([null, new Cents(6)])[1]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([new Cents(6), null])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Till.firstOf([new Cents(6), null]); c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([new Cents(6), null]).map(q -> q)[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += ([new Cents(6), null]).concat([new Cents(1)])[0]; c.show(); });
	}

	public static function eitherFilled():Void {
		Say.that({ var x = Till.no ? [] : [new Cents(6)]; x.push(2.5); x[1].show(); });
		Say.that({ var x = Till.yes ? [new Cents(6)] : []; x.push(2.5); x[1].show(); });
		Say.that({ var x = if (Till.no) [] else [new Cents(6)]; x.push(2.5); x[1].show(); });
		Say.that({ var x = switch (Till.no) { case true: []; case _: [new Cents(6)]; }; x.push(2.5); x[1].show(); });
		Say.that({ var x = switch (Till.no) { case false: [new Cents(6)]; case _: []; }; x.push(2.5); x[1].show(); });
		Say.that({ var x = try (Till.no ? throw 1 : [new Cents(6)]) catch (e:Dynamic) []; x.push(2.5); x[1].show(); });
		Say.that({ var x = try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; x.push(2.5); x[1].show(); });
		Say.that({ var x = Till.no ? null : [new Cents(6)]; x.push(2.5); x[1].show(); });
		Say.that({ var x = Till.no ? Till.empty() : [new Cents(6)]; x.push(2.5); x[1].show(); });
	}
}
