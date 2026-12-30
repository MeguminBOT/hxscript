package twins.generics;

import twins.generics.Till;

/** Objects, enums and typedefs whose type parameters are an abstract or a class made of a structure. */
class Filled {
	public static function constructing():Void {
		Say.that({ var g = new Gen<Cents>(2.5); g.v.show(); });
		Say.that({ var g = new Gen<Cents>(2.5); g.get().show(); });
		Say.that({ var g = new Gen<Cents>(1, [2.5]); g.l[0].show() + g.all()[0].show(); });
		Say.that({ var g:Gen<Cents> = new Gen<Cents>(2.5); g.v = 3.5; g.v.show(); });
		Say.that({ var t = new Till(); t.show(new Gen<Cents>(2.5)); });
		Say.that({ var t = new Till(); t.list.push(new Gen<Cents>(2.5)); t.list[0].put(1).v.show(); });
	}

	public static function members():Void {
		Say.that({ var g = new Gen<Cents>(1); g.v = 2.5; g.v.show(); });
		Say.that({ var g = new Gen<Cents>(1); g.put(2.5).v.show(); });
		Say.that({ var g = new Gen<Cents>(1); g.puts([2.5, 1]); g.l[0].show() + g.l[1].show(); });
		Say.that({ var g = new Gen<Cents>(1); g.l = [2.5]; g.l.push(3); g.l[0].show() + g.l[1].show(); });
		Say.that({ var g = new Gen<Cents>(1); g.add(2.5); g.l[0].show(); });
		Say.that({ var g = new Gen<Cents>(1); g.name("a", 2.5).show(); });
		Say.that({ var g = new Gen<Cents>(1); g.m["b"] = 2.5; g.m["b"].show(); });
		Say.that({ var g = new Gen<Cents>(1); g.each(v -> v + 1).show(); });
		Say.that({ var g = new Gen<Cents>(1); g.f = v -> v + 1; g.f(2.5).show(); });
	}

	public static function structures():Void {
		Say.that({ var g = new Gen<Spot>({x: 1}); g.v.text(); });
		Say.that({ var g = new Gen<Spot>({x: 1}, [{x: 2}]); g.l[0].text(); });
		Say.that({ var g = new Gen<Spot>({x: 1}); g.v = {x: 3, c: 2.5}; g.v.text(); });
		Say.that({ var g = new Gen<Spot>({x: 1}); g.add({x: 4}); g.puts([{x: 5}]); g.l[0].text(); });
	}

	public static function extending():Void {
		Say.that(new Sub().v.show());
		Say.that(new Sub().set());
		Say.that(new Sub().pushes());
		Say.that(new Sub().whole());
		Say.that(new Sub().put(2.5).v.show());
		Say.that({ var s = new Sub(); s.v = 4.5; s.v.show(); });
		Say.that({ var s = new Sub(); s.puts([4.5]); s.l[0].show(); });
		Say.that({ var t = new Two<Spot, Cents>({x: 1}, 2.5); t.k.text() + t.v.show(); });
		Say.that({ var t = new Two<Spot, Cents>({x: 1}, 2.5); t.k = {x: 2}; t.v = 1; t.k.text() + t.v.show(); });
		Say.that({ var l = new Last(); l.k.text() + l.v.show(); });
		Say.that({ var l = new Last(); l.v = 3; l.k = {x: 9}; l.k.text() + l.v.show(); });
		Say.that({ var h:Holds<Cents> = new Holder(); h.hold(2.5); });
	}

	public static function enumsAndTypedefs():Void {
		Say.that({ var m:Maybe<Cents> = Some(2.5); switch (m) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Maybe<Spot> = Some({x: 2}); switch (m) { case Some(v): v.text(); case None: "none"; }; });
		Say.that({ var l:Array<Maybe<Cents>> = [Some(1), None, Some(2.5)]; switch (l[2]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var p:Pair<Cents, Spot> = {a: 2.5, b: {x: 1}}; p.a.show() + p.b.text(); });
		Say.that({ var p:Pair<Int, Cents> = Till.pair(1, (2.5 : Cents)); p.b.show(); });
		Say.that({ var m:Many<Cents> = [1, 2.5]; m[1].show(); });
		Say.that({ var m:Named<Cents> = ["a" => 2.5]; m["a"].show(); });
		Say.that({ var m:Named<Cents> = new Named<Cents>(); m["a"] = 2.5; m["a"].show(); });
		Say.that({ var m:Maps<Cents> = v -> v + 1; m(2.5).show(); });
		Say.that({ var b:Both<Cents> = {list: [2.5], one: 1}; b.list[0].show() + b.one.show(); });
		Say.that({ var b:Both<Cents> = {list: []}; b.list.push(2.5); b.one = 2; b.list[0].show() + b.one.show(); });
		Say.that({ var t:Tills = new Tills(2.5); t.v.show(); });
		Say.that({ var t:Tills = Till.make(2.5); t.v = 1; t.v.show(); });
	}

	public static function comparing():Void {
		var low:Gen<Int> = new Gen<Int>(2);
		var high:Gen<Int> = new Gen<Int>(5);
		var half:Gen<Float> = new Gen<Float>(2.5);
		var text:Gen<String> = new Gen<String>('b');
		var three:Int = 3;
		Say.that([three < low.v, three > low.v, low.v < three, low.v <= 2, 2 >= low.v, low.v < high.v, high.v <= low.v].join(' '));
		Say.that([three < half.v, half.v < three, half.v >= low.v, low.v > half.v, half.v == 2.5, low.v == 2, high.v != 5].join(' '));
		Say.that([text.v < 'c', 'a' > text.v, text.v == 'b', text.v <= text.v].join(' '));
		Say.that([least([high, low]), least([low, high]), least([])].join(' '));
	}

	static function least(all:Array<Gen<Int>>):Int {
		var found:Int = 100;
		for (one in all)
			if (one.v < found)
				found = one.v;
		return found;
	}

	public static function functions():Void {
		Say.that(new Till().same((2.5 : Cents)).show());
		Say.that({ var c:Cents = new Till().same(2.5); c.show(); });
		Say.that({ var l:Many<Many<Cents>> = [[1], [2.5]]; l[1][0].show(); });
		Say.that({ var g = Till.make(1); g.l.push(2.5); g.l[0].show(); });
	}

	public static function nested():Void {
		Say.that({ var g = new Gen<Array<Cents>>([1, 2.5]); g.v[1].show(); });
		Say.that({ var g = new Gen<Array<Cents>>([1]); g.v.push(2.5); g.v = g.v.concat([3]); g.v[1].show() + g.v[2].show(); });
		Say.that({ var g = new Gen<Pair<Cents, Int>>({a: 2.5, b: 1}); g.v.a.show(); });
		Say.that({ var g = new Gen<Cents->Cents>(v -> v + 1); g.v(2.5).show(); });
	}

	public static function grids():Void {
		Say.that({ var g = new Grid<Cents>(2, 2, 1.5); g.get(1, 1).show() + g.last.show(); });
		Say.that({ var g = new Grid<Cents>(2, 2, 1.5); g.set(1, 0, 2.5); g.get(1, 0).show() + g.row(0)[1].show(); });
		Say.that({ var g = new Grid<Cents>(2, 1, 1.5); g.map(c -> c.show()).join(","); });
		Say.that({ var g = new Grid<Cents>(2, 1, 1.5); g.set(1, 0, 3); g.find(c -> c.raw() > 200).show(); });
		Say.that({ var g = new Grid<Cents>(2, 1, 1.5); var s = ""; for (c in g) s += c.show(); s; });
		Say.that({ var g = new Grid<Cents>(2, 1, 1.5); var s = 0; for (c in g.row(0)) s += c.raw(); s; });
		Say.that(new Colors().sum());
		Say.that(new Colors().one());
		Say.that(new Colors().change());
		Say.that({ var c = new Colors(); c.set(1, 1, 7); c.last.show() + c.get(0, 0).show(); });
		Say.that({ var p = new Pool<Spot>(() -> {x: 1}); var a = p.get(); p.put(a); p.put({x: 2, c: 1.5}); p.get().text() + p.get().text() + p.size(); });
		Say.that({ var g = new Grid<Null<Cents>>(2, 1, null); g.set(0, 0, 2.5); (g.get(0, 0) : Cents).show() + (g.get(1, 0) == null); });
		Say.that({ var g = new Grid<Float>(2, 1, 1); g.set(0, 0, 3); g.get(0, 0) / 2 + g.last; });
		Say.that({ var g = new Grid<Array<Cents>>(1, 1, []); g.get(0, 0).push(2.5); g.set(0, 0, g.get(0, 0).concat([1])); [for (c in g.get(0, 0)) c.show()].join(","); });
	}
}
