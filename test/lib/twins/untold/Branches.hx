package twins.untold;

import twins.untold.Till;

/** Lists of which one branch says nothing or leaves, so that the others tell what they hold. */
class Branches {
	public static function ofTheLibrary():Void {
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l.push(new Cents(7)); "" + l; });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l.push(new Cents(7)); var c:Cents = l[0]; c.show(); });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l.push(new Cents(7)); l[0].show(); });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l.push(7); var c:Cents = l[0]; c.show(); });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l[0] = 7; l[0].show(); });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l[0] = new Cents(7); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = Lambda.array(if (Till.no) [new Cents(6)] else []); l.unshift(new Cents(7)); [for (c in l) c.show()].join(","); });
		Say.that({ var l = Lambda.array(switch (Till.yes) { case true: []; case _: [new Cents(6)]; }); l.insert(0, new Cents(7)); l[0].show(); });
		Say.that({ var l = Lambda.array(Till.yes ? new Array() : [new Cents(6)]); l.push(new Cents(7)); l[0].show(); });
		Say.that({ var l = Lambda.array(Till.yes ? (Till.yes ? [] : [new Cents(6)]) : [new Cents(6)]); l.push(new Cents(7)); l[0].show(); });
	}

	public static function behindThrows():Void {
		Say.that({ var c:Cents = 1.0; c += Lambda.array(try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(try (Till.yes ? throw 1 : [new Cents(5)]) catch (e:Dynamic) [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? throw 1 : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? (Till.no ? throw 1 : []) : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(Till.no ? (Till.no ? [] : throw 1) : [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(switch (Till.yes) { case false: (Till.no ? throw 1 : []); case _: [new Cents(6)]; })[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array(try { if (Till.yes) throw 1; []; } catch (e:Dynamic) [new Cents(6)])[0]; c.show(); });
		Say.that({ var c:Cents = 1.0; c += Lambda.array({ if (Till.no) throw 1; Till.no ? [] : [new Cents(6)]; })[0]; c.show(); });
		Say.that({ var l = Lambda.array(try [] catch (e:Dynamic) [new Cents(6)]); l.push(new Cents(7)); l[0].show(); });
	}

	public static function inVariables():Void {
		Say.that({ var l = Till.yes ? [] : [new Cents(6)]; l.push(new Cents(7)); l[0].show(); });
		Say.that({ var l = (Till.yes ? [] : [new Cents(6)]).copy(); l.push(new Cents(7)); l[0].show(); });
		Say.that({ var l = Till.no ? throw 1 : [new Cents(6)]; l.push(1.5); l[1].show(); });
		Say.that({ var l = try (Till.yes ? throw 1 : []) catch (e:Dynamic) [new Cents(6)]; l.push(1.5); l[1].show(); });
		Say.that({ var l = Till.yes ? [[]] : [[new Cents(6)]]; l[0].push(new Cents(7)); l[0][0].show(); });
		Say.that({ var l = Till.yes ? [] : [1.5]; l.push(2); l[0] / 4; });
		Say.that({ var l = Lambda.array(Till.yes ? [] : [1.5]); l.push(2); l[0] / 4; });
		Say.that({ var l = Lambda.array(Till.yes ? [] : ["a"]); l.push("b"); l[0] + 1; });
	}

	public static function leftToTheFirstUse():Void {
		Say.that({ var l = Lambda.array([]); l[0] = new Cents(7); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = Lambda.array([]); l.push(new Cents(7)); (new Cents(1) + l[0]).show(); });
		Say.that({ var l = Lambda.array([]); l.push(new Cents(7)); var c = l[0]; (c + new Cents(1)).show(); });
		Say.that({ var l = Lambda.list([]); l.add(new Cents(7)); l.add(1.5); [for (c in l) c.show()].join(","); });
		Say.that({ var l = Lambda.array(Till.yes ? [] : []); l.push(new Cents(7)); l.push(1.5); l[1].show(); });
		Say.that({ var l; l = Lambda.array(Till.yes ? [] : [new Cents(6)]); l.push(new Cents(7)); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = Lambda.array([]); l.push(1.5); l.push(2); l[1] / 4; });
		Say.that({ var l = Lambda.map(Till.yes ? [] : [1], n -> new Cents(n)); l.push(new Cents(7)); (l[0] + new Cents(1)).show(); });
		Say.that({ var l = Lambda.filter(Till.yes ? [] : [new Cents(6)], c -> true); l.push(new Cents(7)); (l[0] + new Cents(1)).show(); });
	}

	public static function inFields():Void {
		Say.that(new Branch().sum());
		Say.that({ var b = new Branch(); b.own.push(new Cents(7)); (b.own[0] + new Cents(1)).show(); });
		Say.that({ var b = new Branch(); b.own[0] = new Cents(7); (b.own[0] + new Cents(1)).show(); });
		Say.that({ Branch.shared[0] = new Cents(7); (Branch.shared[0] + new Cents(1)).show(); });
		Say.that({ var c = Lambda.array(Till.yes ? [] : [new Cents(6)]).concat([new Cents(7)])[0]; (c + new Cents(1)).show(); });
		Say.that({ var o = {l: Lambda.array(Till.yes ? [] : [new Cents(6)])}; o.l.push(new Cents(7)); (o.l[0] + new Cents(1)).show(); });
	}

	public static function asWanted():Void {
		Say.that({ var l:Array<Cents> = Till.yes ? [] : null; l.push(1.5); l[0].show(); });
		Say.that({ var l:Array<Cents> = switch (Till.yes) { case true: []; case _: null; }; l.push(1.5); l[0].show(); });
		Say.that({ var l:Array<Cents> = try [] catch (e:Dynamic) null; l.push(1.5); l[0].show(); });
		Say.that({ var l:Array<Cents> = { var n = 1; n++; []; }; l.push(1.5); l[0].show(); });
		Say.that({ var f:Cents->String = Till.yes ? (c -> (c + new Cents(1)).show()) : null; f(1.5); });
		Say.that({ var f:Cents->String = if (Till.no) null else (c -> (c + new Cents(1)).show()); f(1.5); });
		Say.that({ var f:Cents->String = switch (Till.yes) { case true: (c -> (c + new Cents(1)).show()); case _: null; }; f(1.5); });
		Say.that({ var f:Cents->String = try (c -> (c + new Cents(1)).show()) catch (e:Dynamic) null; f(1.5); });
		Say.that(Till.seen(Till.yes ? [] : [new Cents(1)]));
		Say.that(Till.seen(Till.no ? [] : [1.5, new Cents(1)]));
	}
}

class Branch {
	public static var shared = Lambda.array(Till.yes ? [] : [new Cents(6)]);

	public var own = Lambda.array(Till.yes ? [] : [new Cents(6)]);

	public function new() {}

	public function sum():String {
		own.push(new Cents(7));
		return (own[0] + new Cents(1)).show();
	}
}
