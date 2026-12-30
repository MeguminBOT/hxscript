package twins.left;

import HostSparing;

/** Calls of functions of the host that leave out an argument in the middle, which Haxe tells by the types. */
class Hosts {
	static function base(kept:Int):HostBase {
		var made:HostBase = new HostBase();
		made.kept = kept;
		return made;
	}

	public static function types():Void {
		var type:Class<HostBase> = HostBase;
		var by:() -> HostBase = () -> base(4);
		var again:Bool = true;
		Say.that(HostSparing.made(HostBase));
		Say.that(HostSparing.made(HostBase, true));
		Say.that(HostSparing.made(HostBase, true, false));
		Say.that(HostSparing.made(() -> base(4)));
		Say.that(HostSparing.made(() -> base(4), true));
		Say.that(HostSparing.made(HostBase, () -> base(5), true, false));
		Say.that(HostSparing.made(true));
		Say.that(HostSparing.made(true, false));
		Say.that(HostSparing.made());
		Say.that(HostSparing.made(null, true));
		Say.that(HostSparing.made(type, again));
		Say.that(HostSparing.made(by, again));
		Say.that(HostSparing.made(by));
		Say.that(HostSparing.made(again));
		Say.that(HostSparing.made(HostBase.new));
		Say.that(HostSparing.made(HostBase.new, false, false));
	}

	public static function groups():Void {
		var group:HostSparingGroup<HostBase> = new HostSparingGroup<HostBase>();
		Say.that(group.recycle(HostBase).kept);
		Say.that(group.told);
		Say.that(group.recycle(HostBase, true).kept);
		Say.that(group.told);
		Say.that(group.recycle(HostBase.new).kept);
		Say.that(group.told);
		Say.that(group.recycle(HostBase, () -> base(3), true).kept);
		Say.that(group.told);

		var own:HostSparingGroup<Spared> = new HostSparingGroup<Spared>();
		Say.that(own.recycle(Spared.new).name());
		Say.that(own.told);
		Say.that(own.recycle(() -> new Spared()).name());
		Say.that(own.told);
		Say.that(own.recycle(Spared.new, true, false).name());
		Say.that(own.told);
		Say.that(own.recycle(null, Spared.new).name());
		Say.that(own.told);
		Say.that(group.members.length + own.members.length);
	}

	/** A class of a script that the host makes an object of. */
	public static function classes():Void {
		var group:HostSparingGroup<Spared> = new HostSparingGroup<Spared>();
		Say.that(group.recycle(Spared).name());
		Say.that(group.told);
		Say.that(group.recycle(Spared, true).name());
		Say.that(group.told);
		Say.that(group.recycle(Spared, () -> new Spared(), true).name());
		Say.that(group.told);
	}

	public static function structures():Void {
		var style:HostSparingStyle = {width: 3};
		var name:String = "by name";
		Say.that(HostSparing.drawn({width: 2}));
		Say.that(HostSparing.drawn({width: 2}, 1.5));
		Say.that(HostSparing.drawn("a"));
		Say.that(HostSparing.drawn("a", 1.5));
		Say.that(HostSparing.drawn(1.5));
		Say.that(HostSparing.drawn(2));
		Say.that(HostSparing.drawn(style, name));
		Say.that(HostSparing.drawn(style, 1.5));
		Say.that(HostSparing.drawn(name));
		Say.that(HostSparing.opened({size: 2}));
		Say.that(HostSparing.opened({size: 2}, 7));
		Say.that(HostSparing.opened({}, 7));
		Say.that(HostSparing.opened("a", 7));
		Say.that(HostSparing.opened("a"));
		Say.that(HostSparing.opened(7));
		Say.that(HostSparing.opened(name, 7));
	}

	public static function lists():Void {
		var names:Map<String, Int> = ["a" => 4];
		var row:Array<Int> = [1, 2];
		Say.that(HostSparing.named(["a" => 1]));
		Say.that(HostSparing.named(["a" => 1], 5));
		Say.that(HostSparing.named([1, 2, 3]));
		Say.that(HostSparing.named([1, 2, 3], 5));
		Say.that(HostSparing.named(5));
		Say.that(HostSparing.named(names, row));
		Say.that(HostSparing.named(names, 6));
		Say.that(HostSparing.named(row, 6));
		Say.that(HostSparing.named(row));
	}

	public static function abstracts():Void {
		var item:HostItem = new HostItem(6);
		var at:HostVec = new HostVec(3, 4);
		var axes:HostAxes = HostAxes.XY;
		Say.that(HostSparing.chosen(X));
		Say.that(HostSparing.chosen(Y, true));
		Say.that(HostSparing.chosen("a"));
		Say.that(HostSparing.chosen("a", true));
		Say.that(HostSparing.chosen(true));
		Say.that(HostSparing.chosen(axes, false));
		Say.that(HostSparing.placed(new HostVec(3, 4)));
		Say.that(HostSparing.placed(new HostVec(3, 4), "a"));
		Say.that(HostSparing.placed(new HostItem(5)));
		Say.that(HostSparing.placed(new HostItem(5), "a"));
		Say.that(HostSparing.placed("a"));
		Say.that(HostSparing.placed(at, item));
		Say.that(HostSparing.placed(at, "b"));
		Say.that(HostSparing.placed(item, "b"));
		Say.that(HostSparing.placed(item));
	}

	public static function functions():Void {
		var name:String = "by name";
		var twice:Int -> Int = n -> n * 2;
		var eight:() -> Int = () -> 8;
		Say.that(HostSparing.called(n -> n + 1));
		Say.that(HostSparing.called(n -> n + 1, "a"));
		Say.that(HostSparing.called("a"));
		Say.that(HostSparing.called("a", () -> 9));
		Say.that(HostSparing.called(n -> n + 1, () -> 9));
		Say.that(HostSparing.called(twice, name));
		Say.that(HostSparing.called(twice, eight));
		Say.that(HostSparing.called(name, eight));
		Say.that(HostSparing.called(name));
		Say.that(HostSparing.called(twice));
	}

	public static function enums():Void {
		var way:HostSparingWay = Around(3);
		Say.that(HostSparing.ways(HostSparingWay));
		Say.that(HostSparing.ways(HostSparingWay, 4));
		Say.that(HostSparing.ways(Straight));
		Say.that(HostSparing.ways(Around(2), 4));
		Say.that(HostSparing.ways(HostItem));
		Say.that(HostSparing.ways(HostItem, 4));
		Say.that(HostSparing.ways(4));
		Say.that(HostSparing.ways(way));
		Say.that(HostSparing.ways(way, HostItem));
		Say.that(HostSparing.ways(way, 5));
	}

	public static function parameters():Void {
		var item:HostItem = new HostItem(6);
		var rate:Float = 0.5;
		Say.that(HostSparing.first(new HostItem(3)));
		Say.that(HostSparing.first(new HostItem(3), 0.5));
		Say.that(HostSparing.first(new HostItem(3), one -> one.n + 1));
		Say.that(HostSparing.first(new HostItem(3), "a"));
		Say.that(HostSparing.first(0.5));
		Say.that(HostSparing.first(0.5, "a"));
		Say.that(HostSparing.first("a"));
		Say.that(HostSparing.first(item, rate));
		Say.that(HostSparing.first(rate));
		Say.that(new HostSparingOf<HostItem>(new HostItem(3)).told);
		Say.that(new HostSparingOf<HostItem>(0.5).told);
		Say.that(new HostSparingOf<HostItem>(new HostItem(3), one -> one.n + 2, "a").told);
		Say.that(new HostSparingOf<HostItem>("a").told);
		Say.that(new HostSparingOf(item, rate).told);
		Say.that(new HostSparingOf<HostItem>(rate, "b").told);
	}

	public static function objects():Void {
		var name:String = "by name";
		var row:Map<String, Int> = ["a" => 1];
		var one:HostSparing = new HostSparing(() -> {});
		Say.that(one.told);
		Say.that(new HostSparing("a").told);
		Say.that(new HostSparing("a", 4).told);
		Say.that(new HostSparing(() -> {}, 4).told);
		Say.that(new HostSparing(["a" => 1]).told);
		Say.that(new HostSparing(row, 4).told);
		Say.that(new HostSparing(name, row).told);
		Say.that(new HostSparing(5).told);
		Say.that(one.drawnBy({width: 2}));
		Say.that(one.drawnBy({width: 2}, 4));
		Say.that(one.drawnBy(() -> 7));
		Say.that(one.drawnBy(() -> 7, 4));
		Say.that(one.drawnBy(["a", "b"]));
		Say.that(one.drawnBy(["a", "b"], 4));
		Say.that(one.drawnBy(4));
		Say.that(one.drawnBy({width: 2}, ["a"]));
	}
}

class Spared extends HostBase {
	public function new() {
		super();
		kept = 9;
	}

	public function name():String {
		return 'spared $kept';
	}
}
