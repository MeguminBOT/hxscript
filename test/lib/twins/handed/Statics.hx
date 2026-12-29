package twins.handed;

import haxe.ds.Option;
import twins.handed.Place;

/** What a script gives to static functions of the host, by the kinds of types they declare. */
class Statics {
	static function more(n:Int):Int return n + 100;
	static function shown(s:String, n:Int):String return s + n + s;

	public static function numbers():Void {
		Say.that(HostTaking.whole(4));
		Say.that(HostTaking.whole(-1));
		Say.that({ var n:Int = 7; HostTaking.whole(n); });
		Say.that({ var d:Dynamic = 7; HostTaking.whole(d); });
		Say.that({ var n:Null<Int> = 8; HostTaking.whole(n); });
		Say.that(HostTaking.broken(4));
		Say.that(HostTaking.broken(4.5));
		Say.that({ var n:Int = 7; HostTaking.broken(n); });
		Say.that({ var d:Dynamic = 5; HostTaking.broken(d); });
		Say.that({ var q:Null<Float> = 2.5; HostTaking.broken(q); });
		Say.that({ var q:Null<Int> = 3; HostTaking.broken(q); });
		Say.that(HostTaking.flag(true));
		Say.that({ var d:Dynamic = false; HostTaking.flag(d); });
		Say.that(HostTaking.flag(1 > 2));
		Say.that(HostTaking.text("a"));
		Say.that(HostTaking.text(null));
		Say.that({ var d:Dynamic = "d"; HostTaking.text(d); });
		Say.that(HostTaking.unsigned(5));
		Say.that(HostTaking.unsigned(-1));
	}

	public static function maybe():Void {
		Say.that(HostTaking.maybeWhole(4));
		Say.that(HostTaking.maybeWhole(null));
		Say.that({ var n:Null<Int> = null; HostTaking.maybeWhole(n); });
		Say.that({ var n:Int = 0; HostTaking.maybeWhole(n); });
		Say.that({ var d:Dynamic = null; HostTaking.maybeWhole(d); });
		Say.that(HostTaking.maybeBroken(4));
		Say.that(HostTaking.maybeBroken(4.5));
		Say.that(HostTaking.maybeBroken(null));
		Say.that({ var n:Null<Int> = 3; HostTaking.maybeBroken(n); });
		Say.that({ var n:Null<Float> = null; HostTaking.maybeBroken(n); });
		Say.that(HostTaking.maybeFlag(false));
		Say.that(HostTaking.maybeFlag(null));
		Say.that({ var b:Null<Bool> = true; HostTaking.maybeFlag(b); });
	}

	public static function loose():Void {
		Say.that(HostTaking.loose(1));
		Say.that(HostTaking.loose(1.5));
		Say.that(HostTaking.loose(true));
		Say.that(HostTaking.loose("t"));
		Say.that(HostTaking.loose(null));
		Say.that(HostTaking.loose([1, 2]));
		Say.that(HostTaking.loose([]));
		Say.that(HostTaking.loose(new HostItem(3)));
		Say.that(HostTaking.loose(["a" => 1]));
		Say.that(HostTaking.loose([1 => 1]));
		Say.that(HostTaking.loose(new Map<String, Int>()));
		Say.that(HostTaking.loose(() -> 1));
		Say.that(HostTaking.loose(more));
		Say.that(HostTaking.loose({x: 1}));
		Say.that(HostTaking.loose(new Place(1)));
		Say.that(HostTaking.either(3));
		Say.that(HostTaking.either("t"));
		Say.that(HostTaking.anyway(2.5));
		Say.that(HostTaking.anyway(["a"]));
		Say.that(HostTaking.kindOf(HostItem));
		Say.that(HostTaking.kindOf(String));
	}

	public static function walks():Void {
		Say.that(HostTaking.walked([1, 2, 3]));
		Say.that(HostTaking.walked([]));
		Say.that({ var list:Array<Int> = [4]; HostTaking.walked(list); });
		Say.that({ var d:Dynamic = [1, 2]; HostTaking.walked(d); });
		Say.that({ var list = new haxe.ds.List<Int>(); list.add(4); list.add(5); HostTaking.walked(list); });
		Say.that(HostTaking.walked([for (i in 0...3) i * 2]));
		Say.that(HostTaking.walkedTexts(["a", "b"]));
		Say.that({ var list = new haxe.ds.List<String>(); list.add("z"); HostTaking.walkedTexts(list); });
	}

	public static function walksOfStructures():Void {
		Say.that(HostTaking.walked({iterator: () -> [4, 5].iterator()}));
		Say.that(HostTaking.walked({iterator: function():Iterator<Int> return 0...3}));
		Say.that({ var list = [7, 8]; HostTaking.walked({iterator: list.iterator}); });
		Say.that(HostTaking.walked({iterator: () -> new Steps(2)}));
		Say.that(HostTaking.walkedTexts({iterator: () -> ["q"].iterator()}));
	}

	public static function walksOfObjects():Void {
		Say.that(HostTaking.walked(new Row(3)));
		Say.that({ var row:Iterable<Int> = new Row(2); HostTaking.walked(row); });
		Say.that({ var row = new Row(2); HostTaking.walked({iterator: row.iterator}); });
	}

	public static function steps():Void {
		Say.that(HostTaking.stepped([1, 2].iterator()));
		Say.that(HostTaking.stepped(0...3));
		Say.that({ var left = 3; HostTaking.stepped({hasNext: () -> left > 0, next: () -> left--}); });
		Say.that({ var steps:Iterator<Int> = [5].iterator(); HostTaking.stepped(steps); });
		Say.that(HostTaking.paired(["a" => 1].keyValueIterator()));
		Say.that({ var left = 2; HostTaking.paired({hasNext: () -> left > 0, next: () -> {key: "k" + left, value: left--}}); });
	}

	public static function stepsOfObjects():Void {
		Say.that(HostTaking.stepped(new Steps(2)));
		Say.that({ var steps:Iterator<Int> = new Steps(3); HostTaking.stepped(steps); });
	}

	public static function structures():Void {
		Say.that(HostTaking.spotted({x: 1, y: 2.5}));
		Say.that(HostTaking.spotted({x: 1, y: 2}));
		Say.that(HostTaking.spotted({x: 1, y: 2, name: "n"}));
		Say.that({ var p = {x: 1, y: 2.5}; HostTaking.spotted(p); });
		Say.that({ var p:HostTaking.HostSpot = {x: 4, y: 5}; p.name = "later"; HostTaking.spotted(p); });
		Say.that({ var d:Dynamic = {x: 4, y: 5.5, name: "d"}; HostTaking.spotted(d); });
		Say.that({ var p = {x: 1, y: 3.0}; var q = HostTaking.moved(p); p.x + "," + p.y + "," + q.x + "," + q.y; });
		Say.that({ var p = HostTaking.moved({x: 1, y: 3}); p.x++; p.y += 0.5; p.x + "," + p.y; });
		Say.that(HostTaking.deep({at: {x: 1, y: 2}, list: [5, 6], call: n -> n + 1}));
		Say.that(HostTaking.deep({at: {x: 1, y: 2}, list: [5], call: more}));
		Say.that(HostTaking.spots([{x: 1, y: 2}, {x: 3, y: 4.5, name: "n"}]));
		Say.that({ var list:Array<HostTaking.HostSpot> = []; list.push({x: 6, y: 7}); HostTaking.spots(list); });
	}

	public static function objectsAsStructures():Void {
		Say.that(HostTaking.spotted(new Place(3)));
		Say.that({ var p = new Place(3); HostTaking.moved(p); p.x + "," + p.y; });
		Say.that({ var p = new Place(3); var q = HostTaking.moved(p); q.x + "," + q.y; });
	}

	public static function functions():Void {
		Say.that(HostTaking.called(n -> n + 1, 4));
		Say.that(HostTaking.called(function(n:Int):Int return n * 3, 4));
		Say.that(HostTaking.called(function(n) return n * 3, 4));
		Say.that(HostTaking.called(more, 4));
		Say.that(HostTaking.called(new Place(3).plus, 4));
		Say.that({ var by = 3; HostTaking.called(n -> n + by, 4); });
		Say.that({ var f = n -> n + 1; HostTaking.called(f, 4); });
		Say.that(HostTaking.called(more.bind(), 4));
		Say.that(HostTaking.calledBroken(v -> v + 1, 2));
		Say.that(HostTaking.calledBroken(v -> 3, 1));
		Say.that(HostTaking.calledBroken(Math.sqrt, 16));
		Say.that(HostTaking.calledTexts((s, n) -> s + n));
		Say.that(HostTaking.calledTexts(shown));
		Say.that(HostTaking.calledFlag(item -> item.n > 2, [new HostItem(2), new HostItem(5), new HostItem(7)]));
		Say.that({ var n = 0; HostTaking.calledNothing(() -> n++); n; });
		Say.that({ var n = 0; HostTaking.calledNothing(() -> { n += 5; }); n; });
		Say.that(HostTaking.calledMaybe());
		Say.that(HostTaking.calledMaybe(null));
		Say.that(HostTaking.calledMaybe(n -> n + 4));
		Say.that(HostTaking.calledOptional((?n:Int) -> n == null ? 1 : n));
		Say.that(HostTaking.calledOptional((n:Int = 7) -> n));
		Say.that(HostTaking.calledTwice(a -> b -> a * b));
	}

	public static function functionsOfObjects():Void {
		Say.that(HostTaking.calledItem(item -> item));
		Say.that(HostTaking.calledItem(item -> new HostItem(item.n + 1)));
		Say.that(HostTaking.calledList(list -> [for (v in list) v * 2]));
		Say.that(HostTaking.calledList(list -> { list.push(5); list; }));
		Say.that(HostTaking.calledList(list -> list.map(v -> v + 1)));
		Say.that(HostTaking.calledSpot(p -> {x: p.x + 1, y: p.y * 2}));
		Say.that(HostTaking.calledSpot(p -> { p.name = "told"; p; }));
		Say.that(HostTaking.calledTable(m -> { m["b"] = 2; m; }));
		Say.that(HostTaking.calledTable(m -> ["z" => m["a"]]));
		Say.that(HostTaking.sorted([3, 1, 2], (a, b) -> a - b));
		Say.that(HostTaking.sorted([3, 1, 2], (a, b) -> b - a));
		Say.that(HostTaking.sorted([3, 1, 2], Reflect.compare));
		Say.that(HostTaking.calls([n -> n + 1, more, new Place(1).plus]));
		Say.that({ var list:Array<Int->Int> = []; list.push(n -> n * 5); HostTaking.calls(list); });
	}

	public static function thrown():Void {
		Say.that(HostTaking.tried(() -> 5));
		Say.that(HostTaking.tried(() -> throw "text"));
		Say.that(HostTaking.tried(() -> throw new HostItem(4)));
		Say.that(HostTaking.tried(() -> throw 7));
		Say.that(HostTaking.tried(() -> throw new Trouble("t")));
		Say.that(HostTaking.tried(() -> { if (more(1) > 5) throw "inner"; return 1; }));
		Say.that(HostTaking.tried(() -> try throw "first" catch (e:String) throw e + "second"));
	}

	public static function lists():Void {
		Say.that(HostTaking.ints([1, 2, 3]));
		Say.that(HostTaking.ints([]));
		Say.that({ var list = [1, 2]; list.push(4); HostTaking.ints(list); });
		Say.that({ var list = []; list.push(4); list.push(5); HostTaking.ints(list); });
		Say.that(HostTaking.ints([for (i in 0...4) i]));
		Say.that(HostTaking.ints([1, 2, 3].filter(n -> n > 1)));
		Say.that({ var list = [1, 2]; HostTaking.grown(list) + "," + list.length + "," + list[2]; });
		Say.that(HostTaking.floats([1, 2.5]));
		Say.that(HostTaking.floats([1, 2]));
		Say.that({ var list:Array<Float> = [1, 2]; HostTaking.floats(list); });
		Say.that({ var list:Array<Float> = []; list.push(3); HostTaking.floats(list); });
		Say.that(HostTaking.flags([true, false, true]));
		Say.that(HostTaking.texts(["a", "b"]));
		Say.that(HostTaking.texts("a,b".split(",")));
		Say.that(HostTaking.items([new HostItem(1), new HostItem(2)]));
		Say.that(HostTaking.anything([1, "a", 2.5, null, true]));
		Say.that(HostTaking.anything([]));
		Say.that(HostTaking.nested([[1, 2], [3]]));
		Say.that(HostTaking.nested([[], [4]]));
		Say.that(HostTaking.maybes([1, null, 3]));
		Say.that({ var list:Array<Null<Int>> = [null]; list.push(5); HostTaking.maybes(list); });
	}

	public static function maps():Void {
		Say.that(HostTaking.tabled(["a" => 1, "b" => 2]));
		Say.that({ var m = new Map<String, Int>(); m["q"] = 4; HostTaking.tabled(m); });
		Say.that({ var m:Map<String, Int> = []; HostTaking.tabled(m); });
		Say.that({ var m = ["a" => 1]; HostTaking.filled(m); m["added"] + m["a"]; });
		Say.that(HostTaking.numbered([1 => "a", 2 => "b"]));
		Say.that({ var m = new Map<Int, String>(); m[5] = "f"; HostTaking.numbered(m); });
		Say.that(HostTaking.itemed([new HostItem(3) => 2]));
		Say.that({ var m = new Map<HostItem, Int>(); m[new HostItem(4)] = 3; HostTaking.itemed(m); });
	}

	public static function enums():Void {
		Say.that(HostTaking.chosen(Some(4)));
		Say.that(HostTaking.chosen(None));
		Say.that({ var o:Option<Int> = Some(2); HostTaking.chosen(o); });
		Say.that(HostTaking.axes(HostAxes.X));
		Say.that({ var axes = HostAxes.Y; HostTaking.axes(axes); });
		Say.that(HostTaking.vec(new HostVec(3, 4)));
		Say.that(HostTaking.picked(HostTaking.HostPick.Second));
		Say.that(HostTaking.picked(2));
	}

	public static function generic():Void {
		Say.that(HostTaking.same(5) + 1);
		Say.that(HostTaking.same("a").length);
		Say.that(HostTaking.same(new HostItem(3)).twice());
		Say.that(HostTaking.same([1, 2]).length);
		Say.that(HostTaking.same({x: 1}).x);
		Say.that(HostTaking.same(new Place(4)).plus(1));
		Say.that(HostTaking.same(n -> n + 1)(3));
		Say.that(HostTaking.firstOf([4, 5]) + 1);
		Say.that(HostTaking.firstOf(["abc"]).length);
		Say.that(HostTaking.firstOf([new Place(6)]).x);
		Say.that(HostTaking.through([1, 2], n -> n * 2));
		Say.that(HostTaking.through(["a", "bc"], s -> s.length));
		Say.that(HostTaking.through([1, 2], n -> "t" + n));
		Say.that(HostTaking.through([1, 2], n -> new HostItem(n))[1].twice());
		Say.that(HostTaking.through([1, 2], n -> new Place(n))[1].plus(1));
	}

	public static function counted():Void {
		Say.that(HostTaking.rest("a"));
		Say.that(HostTaking.rest("a", 1));
		Say.that(HostTaking.rest("a", 1, 2, 3));
		Say.that(HostTaking.rest("a", ...[4, 5]));
		Say.that({ var list = [1, 2, 3]; HostTaking.rest("a", ...list); });
		Say.that(HostTaking.given());
		Say.that(HostTaking.given(5));
		Say.that(HostTaking.given(5, 2));
		Say.that(HostTaking.given(5, 2.5, false));
		Say.that(HostTaking.given(5, 2.5, false, "z"));
		Say.that(HostTaking.given(5, 2.5, false, "z", n -> n * 2));
		Say.that(HostTaking.given("z"));
		Say.that(HostTaking.given(5, "z"));
		Say.that(HostTaking.given(false));
		Say.that(HostTaking.given(n -> n + 1));
	}

	public static function kept():Void {
		var got = "";
		Say.that(HostTaking.kept());
		HostTaking.answer = n -> n * 3;
		HostTaking.told = (s, v) -> got = s + v;
		HostTaking.spot = {x: 1, y: 2};
		HostTaking.table = ["a" => 1];
		HostTaking.walk = [1, 2];
		HostTaking.list = [3, 4];
		Say.that(HostTaking.kept());
		Say.that(got);
		Say.that(HostTaking.answer(2));
		Say.that(HostTaking.spot.x + HostTaking.spot.y);
		Say.that(HostTaking.table["a"]);
		Say.that(HostTaking.list.length);
		HostTaking.spot.x = 9;
		HostTaking.table["b"] = 3;
		HostTaking.list.push(8);
		HostTaking.answer = more;
		HostTaking.walk = {iterator: () -> 0...2};
		Say.that(HostTaking.kept());
		HostTaking.reset();
		Say.that(HostTaking.kept());
	}

	public static function converted():Void {
		var cents:Cents = 5;
		Say.that(HostTaking.whole(cents));
		Say.that(HostTaking.whole(new Cents(6)));
		Say.that(HostTaking.whole(Grade.High));
		Say.that(HostTaking.maybeWhole(cents));
		Say.that(HostTaking.maybeBroken(cents));
		Say.that(HostTaking.called(n -> cents + n, 4));
	}

	public static function convertedByFunctions():Void {
		var cents:Cents = 5;
		Say.that(HostTaking.text(cents));
		Say.that(HostTaking.flag(cents));
		Say.that(HostTaking.walked(cents));
		Say.that(HostTaking.text(Grade.High));
	}
}
