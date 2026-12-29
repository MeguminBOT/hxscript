package twins.handed;

import haxe.ds.Option;
import twins.handed.Place;

/** What a script gives to methods of an object of the host, by the kinds of types they declare. */
class Methods {
	static var to:HostTaker = new HostTaker();

	static function more(n:Int):Int return n + 100;
	static function shown(s:String, n:Int):String return s + n + s;

	public static function numbers():Void {
		Say.that(to.whole(4));
		Say.that(to.whole(-1));
		Say.that({ var n:Int = 7; to.whole(n); });
		Say.that({ var d:Dynamic = 7; to.whole(d); });
		Say.that({ var n:Null<Int> = 8; to.whole(n); });
		Say.that(to.broken(4));
		Say.that(to.broken(4.5));
		Say.that({ var n:Int = 7; to.broken(n); });
		Say.that({ var d:Dynamic = 5; to.broken(d); });
		Say.that({ var q:Null<Float> = 2.5; to.broken(q); });
		Say.that({ var q:Null<Int> = 3; to.broken(q); });
		Say.that(to.flag(true));
		Say.that({ var d:Dynamic = false; to.flag(d); });
		Say.that(to.flag(1 > 2));
		Say.that(to.text("a"));
		Say.that(to.text(null));
		Say.that({ var d:Dynamic = "d"; to.text(d); });
		Say.that(to.unsigned(5));
		Say.that(to.unsigned(-1));
	}

	public static function maybe():Void {
		Say.that(to.maybeWhole(4));
		Say.that(to.maybeWhole(null));
		Say.that({ var n:Null<Int> = null; to.maybeWhole(n); });
		Say.that({ var n:Int = 0; to.maybeWhole(n); });
		Say.that({ var d:Dynamic = null; to.maybeWhole(d); });
		Say.that(to.maybeBroken(4));
		Say.that(to.maybeBroken(4.5));
		Say.that(to.maybeBroken(null));
		Say.that({ var n:Null<Int> = 3; to.maybeBroken(n); });
		Say.that({ var n:Null<Float> = null; to.maybeBroken(n); });
		Say.that(to.maybeFlag(false));
		Say.that(to.maybeFlag(null));
		Say.that({ var b:Null<Bool> = true; to.maybeFlag(b); });
	}

	public static function loose():Void {
		Say.that(to.loose(1));
		Say.that(to.loose(1.5));
		Say.that(to.loose(true));
		Say.that(to.loose("t"));
		Say.that(to.loose(null));
		Say.that(to.loose([1, 2]));
		Say.that(to.loose([]));
		Say.that(to.loose(new HostItem(3)));
		Say.that(to.loose(["a" => 1]));
		Say.that(to.loose([1 => 1]));
		Say.that(to.loose(new Map<String, Int>()));
		Say.that(to.loose(() -> 1));
		Say.that(to.loose(more));
		Say.that(to.loose({x: 1}));
		Say.that(to.loose(new Place(1)));
		Say.that(to.either(3));
		Say.that(to.either("t"));
		Say.that(to.anyway(2.5));
		Say.that(to.anyway(["a"]));
		Say.that(to.kindOf(HostItem));
		Say.that(to.kindOf(String));
	}

	public static function walks():Void {
		Say.that(to.walked([1, 2, 3]));
		Say.that(to.walked([]));
		Say.that({ var list:Array<Int> = [4]; to.walked(list); });
		Say.that({ var d:Dynamic = [1, 2]; to.walked(d); });
		Say.that({ var list = new haxe.ds.List<Int>(); list.add(4); list.add(5); to.walked(list); });
		Say.that(to.walked([for (i in 0...3) i * 2]));
		Say.that(to.walkedTexts(["a", "b"]));
		Say.that({ var list = new haxe.ds.List<String>(); list.add("z"); to.walkedTexts(list); });
	}

	public static function walksOfStructures():Void {
		Say.that(to.walked({iterator: () -> [4, 5].iterator()}));
		Say.that(to.walked({iterator: function():Iterator<Int> return 0...3}));
		Say.that({ var list = [7, 8]; to.walked({iterator: list.iterator}); });
		Say.that(to.walked({iterator: () -> new Steps(2)}));
		Say.that(to.walkedTexts({iterator: () -> ["q"].iterator()}));
	}

	public static function walksOfObjects():Void {
		Say.that(to.walked(new Row(3)));
		Say.that({ var row:Iterable<Int> = new Row(2); to.walked(row); });
		Say.that({ var row = new Row(2); to.walked({iterator: row.iterator}); });
	}

	public static function steps():Void {
		Say.that(to.stepped([1, 2].iterator()));
		Say.that(to.stepped(0...3));
		Say.that({ var left = 3; to.stepped({hasNext: () -> left > 0, next: () -> left--}); });
		Say.that({ var steps:Iterator<Int> = [5].iterator(); to.stepped(steps); });
		Say.that(to.paired(["a" => 1].keyValueIterator()));
		Say.that({ var left = 2; to.paired({hasNext: () -> left > 0, next: () -> {key: "k" + left, value: left--}}); });
	}

	public static function stepsOfObjects():Void {
		Say.that(to.stepped(new Steps(2)));
		Say.that({ var steps:Iterator<Int> = new Steps(3); to.stepped(steps); });
	}

	public static function structures():Void {
		Say.that(to.spotted({x: 1, y: 2.5}));
		Say.that(to.spotted({x: 1, y: 2}));
		Say.that(to.spotted({x: 1, y: 2, name: "n"}));
		Say.that({ var p = {x: 1, y: 2.5}; to.spotted(p); });
		Say.that({ var p:HostTaking.HostSpot = {x: 4, y: 5}; p.name = "later"; to.spotted(p); });
		Say.that({ var d:Dynamic = {x: 4, y: 5.5, name: "d"}; to.spotted(d); });
		Say.that({ var p = {x: 1, y: 3.0}; var q = to.moved(p); p.x + "," + p.y + "," + q.x + "," + q.y; });
		Say.that({ var p = to.moved({x: 1, y: 3}); p.x++; p.y += 0.5; p.x + "," + p.y; });
		Say.that(to.deep({at: {x: 1, y: 2}, list: [5, 6], call: n -> n + 1}));
		Say.that(to.deep({at: {x: 1, y: 2}, list: [5], call: more}));
		Say.that(to.spots([{x: 1, y: 2}, {x: 3, y: 4.5, name: "n"}]));
		Say.that({ var list:Array<HostTaking.HostSpot> = []; list.push({x: 6, y: 7}); to.spots(list); });
	}

	public static function objectsAsStructures():Void {
		Say.that(to.spotted(new Place(3)));
		Say.that({ var p = new Place(3); to.moved(p); p.x + "," + p.y; });
		Say.that({ var p = new Place(3); var q = to.moved(p); q.x + "," + q.y; });
	}

	public static function functions():Void {
		Say.that(to.called(n -> n + 1, 4));
		Say.that(to.called(function(n:Int):Int return n * 3, 4));
		Say.that(to.called(function(n) return n * 3, 4));
		Say.that(to.called(more, 4));
		Say.that(to.called(new Place(3).plus, 4));
		Say.that({ var by = 3; to.called(n -> n + by, 4); });
		Say.that({ var f = n -> n + 1; to.called(f, 4); });
		Say.that(to.called(more.bind(), 4));
		Say.that(to.calledBroken(v -> v + 1, 2));
		Say.that(to.calledBroken(v -> 3, 1));
		Say.that(to.calledBroken(Math.sqrt, 16));
		Say.that(to.calledTexts((s, n) -> s + n));
		Say.that(to.calledTexts(shown));
		Say.that(to.calledFlag(item -> item.n > 2, [new HostItem(2), new HostItem(5), new HostItem(7)]));
		Say.that({ var n = 0; to.calledNothing(() -> n++); n; });
		Say.that({ var n = 0; to.calledNothing(() -> { n += 5; }); n; });
		Say.that(to.calledMaybe());
		Say.that(to.calledMaybe(null));
		Say.that(to.calledMaybe(n -> n + 4));
		Say.that(to.calledOptional((?n:Int) -> n == null ? 1 : n));
		Say.that(to.calledOptional((n:Int = 7) -> n));
		Say.that(to.calledTwice(a -> b -> a * b));
	}

	public static function functionsOfObjects():Void {
		Say.that(to.calledItem(item -> item));
		Say.that(to.calledItem(item -> new HostItem(item.n + 1)));
		Say.that(to.calledList(list -> [for (v in list) v * 2]));
		Say.that(to.calledList(list -> { list.push(5); list; }));
		Say.that(to.calledList(list -> list.map(v -> v + 1)));
		Say.that(to.calledSpot(p -> {x: p.x + 1, y: p.y * 2}));
		Say.that(to.calledSpot(p -> { p.name = "told"; p; }));
		Say.that(to.calledTable(m -> { m["b"] = 2; m; }));
		Say.that(to.calledTable(m -> ["z" => m["a"]]));
		Say.that(to.sorted([3, 1, 2], (a, b) -> a - b));
		Say.that(to.sorted([3, 1, 2], (a, b) -> b - a));
		Say.that(to.sorted([3, 1, 2], Reflect.compare));
		Say.that(to.calls([n -> n + 1, more, new Place(1).plus]));
		Say.that({ var list:Array<Int->Int> = []; list.push(n -> n * 5); to.calls(list); });
	}

	public static function thrown():Void {
		Say.that(to.tried(() -> 5));
		Say.that(to.tried(() -> throw "text"));
		Say.that(to.tried(() -> throw new HostItem(4)));
		Say.that(to.tried(() -> throw 7));
		Say.that(to.tried(() -> throw new Trouble("t")));
		Say.that(to.tried(() -> { if (more(1) > 5) throw "inner"; return 1; }));
		Say.that(to.tried(() -> try throw "first" catch (e:String) throw e + "second"));
	}

	public static function lists():Void {
		Say.that(to.ints([1, 2, 3]));
		Say.that(to.ints([]));
		Say.that({ var list = [1, 2]; list.push(4); to.ints(list); });
		Say.that({ var list = []; list.push(4); list.push(5); to.ints(list); });
		Say.that(to.ints([for (i in 0...4) i]));
		Say.that(to.ints([1, 2, 3].filter(n -> n > 1)));
		Say.that({ var list = [1, 2]; to.grown(list) + "," + list.length + "," + list[2]; });
		Say.that(to.floats([1, 2.5]));
		Say.that(to.floats([1, 2]));
		Say.that({ var list:Array<Float> = [1, 2]; to.floats(list); });
		Say.that({ var list:Array<Float> = []; list.push(3); to.floats(list); });
		Say.that(to.flags([true, false, true]));
		Say.that(to.texts(["a", "b"]));
		Say.that(to.texts("a,b".split(",")));
		Say.that(to.items([new HostItem(1), new HostItem(2)]));
		Say.that(to.anything([1, "a", 2.5, null, true]));
		Say.that(to.anything([]));
		Say.that(to.nested([[1, 2], [3]]));
		Say.that(to.nested([[], [4]]));
		Say.that(to.maybes([1, null, 3]));
		Say.that({ var list:Array<Null<Int>> = [null]; list.push(5); to.maybes(list); });
	}

	public static function maps():Void {
		Say.that(to.tabled(["a" => 1, "b" => 2]));
		Say.that({ var m = new Map<String, Int>(); m["q"] = 4; to.tabled(m); });
		Say.that({ var m:Map<String, Int> = []; to.tabled(m); });
		Say.that({ var m = ["a" => 1]; to.filled(m); m["added"] + m["a"]; });
		Say.that(to.numbered([1 => "a", 2 => "b"]));
		Say.that({ var m = new Map<Int, String>(); m[5] = "f"; to.numbered(m); });
		Say.that(to.itemed([new HostItem(3) => 2]));
		Say.that({ var m = new Map<HostItem, Int>(); m[new HostItem(4)] = 3; to.itemed(m); });
	}

	public static function enums():Void {
		Say.that(to.chosen(Some(4)));
		Say.that(to.chosen(None));
		Say.that({ var o:Option<Int> = Some(2); to.chosen(o); });
		Say.that(to.axes(HostAxes.X));
		Say.that({ var axes = HostAxes.Y; to.axes(axes); });
		Say.that(to.vec(new HostVec(3, 4)));
		Say.that(to.picked(HostTaking.HostPick.Second));
		Say.that(to.picked(2));
	}

	public static function generic():Void {
		Say.that(to.same(5) + 1);
		Say.that(to.same("a").length);
		Say.that(to.same(new HostItem(3)).twice());
		Say.that(to.same([1, 2]).length);
		Say.that(to.same({x: 1}).x);
		Say.that(to.same(new Place(4)).plus(1));
		Say.that(to.same(n -> n + 1)(3));
		Say.that(to.firstOf([4, 5]) + 1);
		Say.that(to.firstOf(["abc"]).length);
		Say.that(to.firstOf([new Place(6)]).x);
		Say.that(to.through([1, 2], n -> n * 2));
		Say.that(to.through(["a", "bc"], s -> s.length));
		Say.that(to.through([1, 2], n -> "t" + n));
		Say.that(to.through([1, 2], n -> new HostItem(n))[1].twice());
		Say.that(to.through([1, 2], n -> new Place(n))[1].plus(1));
	}

	public static function counted():Void {
		Say.that(to.rest("a"));
		Say.that(to.rest("a", 1));
		Say.that(to.rest("a", 1, 2, 3));
		Say.that(to.rest("a", ...[4, 5]));
		Say.that({ var list = [1, 2, 3]; to.rest("a", ...list); });
		Say.that(to.given());
		Say.that(to.given(5));
		Say.that(to.given(5, 2));
		Say.that(to.given(5, 2.5, false));
		Say.that(to.given(5, 2.5, false, "z"));
		Say.that(to.given(5, 2.5, false, "z", n -> n * 2));
		Say.that(to.given("z"));
		Say.that(to.given(5, "z"));
		Say.that(to.given(false));
		Say.that(to.given(n -> n + 1));
	}

	public static function kept():Void {
		var got = "";
		Say.that(to.kept());
		to.answer = n -> n * 3;
		to.told = (s, v) -> got = s + v;
		to.spot = {x: 1, y: 2};
		to.table = ["a" => 1];
		to.walk = [1, 2];
		to.list = [3, 4];
		Say.that(to.kept());
		Say.that(got);
		Say.that(to.answer(2));
		Say.that(to.spot.x + to.spot.y);
		Say.that(to.table["a"]);
		Say.that(to.list.length);
		to.spot.x = 9;
		to.table["b"] = 3;
		to.list.push(8);
		to.answer = more;
		to.walk = {iterator: () -> 0...2};
		Say.that(to.kept());
		to = new HostTaker(n -> n + 1, {x: 1, y: 2}, ["a" => 1], [1, 2], [3]);
		Say.that(to.kept());
		to = new HostTaker(null, null, null, {iterator: () -> [4].iterator()});
		Say.that(to.kept());
		to = new HostTaker();
		Say.that(to.kept());
	}

	public static function converted():Void {
		var cents:Cents = 5;
		Say.that(to.whole(cents));
		Say.that(to.whole(new Cents(6)));
		Say.that(to.whole(Grade.High));
		Say.that(to.maybeWhole(cents));
		Say.that(to.maybeBroken(cents));
		Say.that(to.called(n -> cents + n, 4));
	}

	public static function convertedByFunctions():Void {
		var cents:Cents = 5;
		Say.that(to.text(cents));
		Say.that(to.flag(cents));
		Say.that(to.walked(cents));
		Say.that(to.text(Grade.High));
	}
}
