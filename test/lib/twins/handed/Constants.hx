package twins.handed;

import hostaim.Aim;
import hostaim.Aim.named;

class Aiming extends Aim {
	public function new() {
		super(Flat, Near(2));
	}

	public function both():String {
		center(Both);
		return told();
	}

	public function up():String {
		super.center(Upright);
		this.follow("a", Locked);
		return told();
	}

	public function own():String {
		axes = Flat;
		this.mode = Near(7);
		return told();
	}
}

/** Constants of the host's enums by their bare names, where only the place they stand in says of which type they are. */
class Constants {
	public static function arguments():Void {
		Aim.last = None;
		var aim:Aim = new Aim();
		Say.that(aim.told());
		Say.that(aim.center(Flat).told());
		Say.that(aim.center(Upright).follow("a", Locked).told());
		Say.that(aim.follow("a", Near(3)).told());
		Say.that(aim.follow("a", Near(3), 0.5).told());
		Say.that(Aim.named(Both));
		Say.that(Aim.named(Both, Locked));
		Say.that(named(Flat, Near(1)));
	}

	public static function made():Void {
		Aim.last = None;
		Say.that(new Aim(Flat).told());
		Say.that(new Aim(None, Locked).told());
		Say.that(new Aim(Near(4)).told());
	}

	public static function chosen():Void {
		Aim.last = None;
		var isFlat:Bool = 1 > 2;
		Say.that(new Aim().center(isFlat ? Flat : Upright).told());
		Say.that(new Aim().center((Both)).told());
		Say.that(new Aim().center(if (isFlat) Flat else None).told());
		Say.that(new Aim().center(switch (3) { case 3: Flat; case _: None; }).told());
	}

	public static function assigned():Void {
		Aim.last = None;
		var aim:Aim = new Aim();
		Say.that({ aim.axes = Flat; aim.told(); });
		Say.that({ aim.mode = Near(5); aim.told(); });
		Say.that({ aim.watched = Upright; aim.told(); });
		Say.that({ Aim.last = Both; aim.told(); });
		Say.that({ aim.maybe = Flat; aim.maybe == null; });
	}

	public static function compared():Void {
		Aim.last = None;
		var aim:Aim = new Aim(Flat, Locked);
		Say.that(aim.axes == Flat);
		Say.that(aim.axes != Upright);
		Say.that(aim.mode == Locked);
		Say.that(aim.mode == Idle);
		Say.that(aim.current() == Flat);
		Say.that(Aim.last == None);
	}

	public static function switched():Void {
		var aim:Aim = new Aim(Upright, Near(6));
		Say.that(switch (aim.axes) { case Flat: "flat"; case Upright: "up"; case _: "other"; });
		Say.that(switch (aim.mode) { case Idle: "idle"; case Near(n): "near " + n; case _: "other"; });
		Say.that(switch (aim.current()) { case Flat | Upright: "one"; case _: "other"; });
	}

	public static function kept():Void {
		var aim:Aim = new Aim(Flat, Locked);
		Say.that({ var held = aim.axes; held == Flat; });
		Say.that({ var held = aim.axes; held.isFlat; });
		Say.that(aim.axes.isFlat);
		Say.that(aim.current().isFlat);
		Say.that({ var held = aim.mode; held == Locked; });
	}

	public static function several():Void {
		Say.that(Aim.several([Flat, Both]));
	}

	public static function inherited():Void {
		Aim.last = None;
		Say.that(new Aiming().told());
		Say.that(new Aiming().both());
		Say.that(new Aiming().up());
		Say.that(new Aiming().own());
		Say.that({ var aiming:Aiming = new Aiming(); aiming.center(None).told(); });
	}
}
