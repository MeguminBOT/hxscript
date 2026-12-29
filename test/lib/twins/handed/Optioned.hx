package twins.handed;

import hostaim.Aim;
import hostaim.Aims;
import twins.handed.Place;

/** Types that only the host's declarations tell: of the fields of a structure, of what a function is called with, of what a list holds. */
class Optioned {
	static function group():Aims {
		Aim.last = None;
		var aims:Aims = new Aims();
		aims.add(new Aim(Flat, Locked));
		aims.add(new Aim(Upright));
		return aims;
	}

	public static function structures():Void {
		var aims:Aims = group();
		Say.that(aims.start({axes: Flat, mode: Near(2), scale: 2}));
		Say.that(aims.start({axes: Upright, scale: 0.5}));
		Say.that(aims.start({axes: Both, mode: Locked, done: aim -> aim.axes = Flat}));
		Say.that({ aims.start({axes: Both, mode: Locked}); aims.options.axes == Both; });
		Say.that(aims.options.mode == Locked);
		Say.that({ aims.options = {axes: Flat, mode: Near(1)}; aims.options.axes.isFlat; });
		Say.that({ aims.options.mode = Idle; aims.options.mode == Idle; });
		Say.that({ aims.options.axes = Upright; aims.options.axes.isFlat; });
	}

	public static function callbacks():Void {
		var aims:Aims = group();
		var seen:Array<Bool> = [];
		aims.each(function(one) seen.push(one.axes == Flat));
		aims.each(one -> seen.push(one.axes.isFlat));
		Say.that(seen);
		aims.each(function(one) one.axes = Both);
		Say.that([for (one in aims.members) one.told()]);
		aims.each(one -> one.center(Flat).follow("b", Locked));
		Say.that([for (one in aims.members) one.told()]);
		Say.that(aims.mapped(function(axes):hostaim.Axes return axes == Flat ? Upright : Flat).length);
		Say.that({ aims.first().center(None); aims.mapped(function(axes):hostaim.Axes return axes == None ? Both : None)[0] == Both; });
	}

	public static function kept():Void {
		var aims:Aims = group();
		var told:Array<String> = [];
		aims.changed = function(axes, mode) told.push((axes == Flat) + " " + (mode == Idle) + " " + axes.isFlat);
		aims.changed(Flat, Idle);
		aims.changed(Upright, Near(3));
		Say.that(told);
	}

	public static function held():Void {
		var aims:Aims = group();
		Say.that(aims.members[0].axes == Flat);
		Say.that(aims.members[0].axes.isFlat);
		Say.that(aims.first().axes.isFlat);
		Say.that({ aims.first().axes = Upright; aims.first().axes == Upright; });
		Say.that({ aims.members[1].mode = Locked; aims.members[1].mode == Locked; });
		var flat:Int = 0;
		for (one in aims.members)
			if (one.axes == Upright)
				flat++;
		Say.that(flat);
		Say.that(aims.add(new Aim(None)).axes == None);
		Say.that(aims.aimed(Flat) == Upright);
		Say.that(aims.aimed(Upright).isFlat);
	}

	public static function maps():Void {
		Say.that(AimGroup.between(Flat)["from"] == Flat);
		Say.that(AimGroup.between(Flat, Locked)["now"].isFlat);
		Say.that(AimGroup.between(Flat, null, aim -> aim.axes = Upright)["now"] == Upright);
		var all = AimGroup.between(Flat, Near(1), aim -> aim.axes = None);
		Say.that(all["now"] == None);
		Say.that({ var n:Int = 0; for (one in all) if (one == Flat) n++; n; });
	}

	public static function behindInterfaces():Void {
		var one:IAimed = group();
		Say.that(one.aimed(Flat) == Upright);
		Say.that(one.aimed(Upright).isFlat);
	}

	public static function typed():Void {
		var aims:AimGroup<Aim> = group();
		Say.that(aims.first().axes == Flat);
		Say.that({ aims.first().center(Both); aims.first().axes == Both; });
		var bare = group();
		Say.that(bare.first().axes == Flat);
		var inside = {aims: group()};
		Say.that(inside.aims.first().axes == Flat);
		Say.that(inside.aims.members[1].axes.isFlat);
		var list:Array<Aim> = [new Aim(Flat), new Aim(None)];
		Say.that(list[0].axes == Flat);
		Say.that([for (one in list) one.axes.isFlat]);
		Say.that(list.filter(one -> one.axes == None).length);
	}

	public static function converted():Void {
		var aims:Aims = group();
		var three:Cents = 3;
		Say.that(aims.start({axes: Flat, scale: three}));
		Say.that(aims.first().follow(three).told());
	}
}
