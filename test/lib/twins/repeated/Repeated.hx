package twins.repeated;

import twins.repeated.Till;

/** Functions, objects, lists and maps of which each use may tell something else. */
class Repeated {
	public static function functions():Void {
		Say.that({ Till.gather(new Cents(1), new Cents(2)); Till.gather(1.5, 2.5).join(","); });
		Say.that({ Till.gather(new Cents(1), new Cents(2)); Till.gather("a", "b").join(","); });
		Say.that({ Till.gather(1.5, 2.5); Till.gather(new Cents(1), new Cents(2))[0].show(); });
		Say.that({ Till.gather(new Cents(1), new Cents(2)); Till.gather(1, 2)[0] + 1; });
		Say.that({ Till.mapped(new Cents(1)); Till.mapped(2.5)["b"]; });
		Say.that({ Till.mapped(2.5); Till.mapped(new Cents(1))["b"].show(); });
		Say.that({ Till.mapped(new Cents(1)); Till.mapped("x").get("a"); });
		Say.that({ Till.wrapped(new Cents(1)); Till.wrapped(2.5)[0][0]; });
		Say.that({ Till.wrapped(new Cents(1)); var w = Till.wrapped([1, 2]); w[0].push([3]); "" + w; });
		Say.that({ Till.wrapped(2.5); Till.wrapped(new Cents(1))[0][0].show(); });
		Say.that({ Till.kept(new Cents(1)); Till.kept(2.5).v; });
		Say.that({ Till.kept(2.5); Till.kept(new Cents(1)).v.show(); });
		Say.that({ Till.kept(new Cents(1)); Till.kept("z").v; });
		Say.that({ Till.each([1, 2], i -> new Cents(i)); Till.each([1, 2], i -> i * 1.5).join(","); });
		Say.that({ Till.each([1, 2], i -> i * 1.5); Till.each([1, 2], i -> new Cents(i))[1].show(); });
		Say.that({ Till.each([1, 2], i -> new Cents(i)); Till.each([1, 2], i -> "s" + i).join(","); });
		Say.that({ Till.group([new Cents(1), new Cents(2)], c -> c.show()); Till.group([1.5, 2.5, 1.5], c -> "" + c)["1.5"].length; });
		Say.that({ Till.group([1.5, 2.5], c -> "" + c); Till.group([new Cents(1), new Cents(2)], c -> c.show())["c2"][0].show(); });
		Say.that({ Till.bins(new Cents(1)); Till.bins(2.5); });
		Say.that({ Till.bins(new Cents(1)); Till.bins("q"); });
		Say.that({ Till.bins(2.5); Till.bins(new Cents(1)).show(); });
	}

	public static function reckoned():Void {
		Say.that({ Till.texts(3) + Till.texts(2); });
		Say.that({ Till.sums(4).show() + Till.sums(3).show(); });
		Say.that({ Till.grid(3) + Till.grid(2); });
	}

	public static function objects():Void {
		Say.that({ var a = new Bin(); a.put(new Cents(1)); a.copy(); var b = new Bin(); b.put(2.5); b.copy().v; });
		Say.that({ var a = new Bin(); a.put(2.5); a.copy(); var b = new Bin(); b.put(new Cents(3)); b.copy().v.show(); });
	}

	public static function lists():Void {
		Say.that({ var l = []; l.push(1.5); l.push(2); l.join(","); });
		Say.that({ var l = []; l.push(1); l.push(2); var c:Cents = 1.0; c += new Cents(l[0]); c.show(); });
		Say.that({ var l:Array<Dynamic> = []; l.push(new Cents(1)); l.push("a"); l.push(2.5); "" + l[1] + l[2]; });
		Say.that({ var o = {n: 1, l: [], m: null}; o.l.push(new Cents(2)); o.m = "x"; o.l[0].show() + o.m + o.n; });
		Say.that({ var out = ""; for (i in 0...3) { var l = []; l.push(new Cents(i)); l.push(1.5); out += l[1].show() + l.length; } out; });
		Say.that({ var l = []; for (i in 0...3) l.push({c: new Cents(i), n: i}); l[2].c.show() + l[2].n; });
		Say.that({ var l = []; for (i in 0...3) l.push({c: new Cents(i), n: i}); [for (q in l) q.c.show()].join(""); });
		Say.that({ var l = []; l.push(() -> new Cents(1)); l[0]().show(); });
		Say.that({ var l = []; l.push(null); l.push(new Cents(2)); l[1].show(); });
		Say.that({ var l = []; l.unshift(new Cents(2)); l.insert(0, 2.5); l[0].show() + l[1].show(); });
		Say.that({ var l = []; var k = l.copy(); k.push(new Cents(2)); l.push(2.5); l[0].show(); });
		Say.that({ var l = []; var k = l.concat([new Cents(3)]); k[0].show(); });
		Say.that({ var l = [new Cents(1)]; var e = []; e = l; e[0].show(); });
		Say.that({ var l = []; l.push(new Cents(3)); l.sort((a, b) -> a.raw() - b.raw()); l.pop().show(); });
		Say.that({ var l = []; l.push(new Cents(3)); l.filter(c -> c.raw() > 1)[0].show(); });
		Say.that({ var l = []; l.push(new Cents(3)); l = []; l.push(1.5); l[0].show(); });
	}

	public static function maps():Void {
		Say.that({ var m = new Map(); m[new Cents(1)] = "a"; [for (k in m.keys()) k.show()].join(""); });
		Say.that({ var m = new Map(); m.set(new Cents(1), "a"); [for (k => v in m) k.show() + v].join(""); });
		Say.that({ var m = new Map(); m[1] = []; m[1].push(new Cents(4)); m[1][0].show(); });
	}
}
