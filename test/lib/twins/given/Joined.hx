package twins.given;

import twins.given.Coins;

/** What is known of a value that comes from one of several branches, of which one says nothing about its type. */
class Joined {
	static var yes:Bool = true;

	static function first<T>(l:Array<T>):T return l[0];
	static function pick<T>(l:Array<T>, or:T):T return l.length > 0 ? l[0] : or;

	public static function lists():Void {
		var no = !yes;
		var c:Cents = 1.0;
		Say.that({ var l = no ? [] : [new Cents(5)]; c += l[0]; c.show(); });
		Say.that({ var l = if (no) [] else [new Cents(5)]; c += l[0]; c.show(); });
		Say.that({ var l = switch (no) { case true: []; case _: [new Cents(5)]; } c += l[0]; c.show(); });
		Say.that({ var l = yes ? [new Cents(5)] : []; c += l[0]; c.show(); });
		Say.that({ c += (no ? [] : [new Cents(5)])[0]; c.show(); });
		Say.that({ c += (no ? [] : [new Cents(5)]).concat([new Cents(7)])[1]; c.show(); });
		Say.that({ var l = [[], [new Cents(5)]]; c += l[1][0]; c.show(); });
		Say.that({ c += [for (l in [[], [new Cents(5)]]) if (l.length > 0) l[0]][0]; c.show(); });
	}

	public static function branches():Void {
		var no = !yes;
		var c:Cents = 1.0;
		Say.that({ var l = no ? [] : (yes ? [] : [new Cents(5)]); c += l.length; c.show(); });
		Say.that({ var l = no ? [] : (no ? [] : [new Cents(5)]); c += l[0]; c.show(); });
		Say.that({ var l = no ? [[]] : [[new Cents(5)]]; c += l[0][0]; c.show(); });
		Say.that({ var l = try (no ? throw 1 : []) catch (e:Dynamic) [new Cents(5)]; c += l.length; c.show(); });
		Say.that({ var l = try (yes ? throw 1 : []) catch (e:Dynamic) [new Cents(5)]; c += l[0]; c.show(); });
		Say.that({ var l = switch (c.raw()) { case 0: []; case 1: [new Cents(1)]; case _: [new Cents(5)]; } c += l[0]; c.show(); });
		Say.that({ var l = [for (i in 0...2) i == 0 ? [] : [new Cents(5)]]; c += l[1][0]; c.show(); });
	}

	public static function handedOn():Void {
		var no = !yes;
		var c:Cents = 1.0;
		Say.that({ c += first(no ? [] : [new Cents(5)]); c.show(); });
		Say.that({ c += Lambda.array(no ? [] : [new Cents(5)])[0]; c.show(); });
		Say.that({ c += Lambda.array(yes ? [new Cents(5)] : [])[0]; c.show(); });
		Say.that({ c += first(switch (no) { case true: []; case _: [new Cents(5)]; }); c.show(); });
		Say.that({ c += first(try (yes ? throw 1 : []) catch (e:Dynamic) [new Cents(5)]); c.show(); });
		Say.that({ c += first(first(no ? [[]] : [[new Cents(5)]])); c.show(); });
		Say.that({ c += first(no ? [] : [1, 2]); c.show(); });
		Say.that({ c += pick([], new Cents(5)); c.show(); });
		Say.that({ c += pick(no ? [] : [new Cents(5)], new Cents(6)); c.show(); });
	}

	public static function others():Void {
		var no = !yes;
		var c:Cents = 1.0;
		Say.that({ var v = no ? null : new Cents(5); c += v; c.show(); });
		Say.that({ var v = no ? {a: []} : {a: [new Cents(5)]}; c += v.a[0]; c.show(); });
		Say.that({ var v = no ? {a: {b: [], c: 1}} : {a: {b: [new Cents(5)], c: 2}}; c += v.a.b[0]; c.show() + v.a.c; });
		Say.that({ var v = no ? {a: [], b: 1} : {a: [1], b: 2}; c += v.b; c.show() + v.a[0]; });
		Say.that({ var v = no ? {a: []} : {a: [new Cents(5)], b: 1}; c += v.a[0]; c.show(); });
		Say.that({ var m = no ? new Map() : ["a" => new Cents(5)]; c += m["a"]; c.show(); });
		Say.that({ var m = no ? ["b" => []] : ["a" => [new Cents(5)]]; c += m["a"][0]; c.show(); });
		Say.that({ var m = yes ? ["a" => new Cents(5)] : new Map(); c += m.get("a"); c.show(); });
		for (q in (no ? [] : [new Cents(5)]))
			c += q;
		Say.that(c.show());
		for (q in (no ? [] : [new Cents(5)]).map(q -> q))
			c += q;
		Say.that(c.show());
	}
}
