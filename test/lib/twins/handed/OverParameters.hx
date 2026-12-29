package twins.handed;

import hostaim.Aim;
import hostaim.Aims;
import hostaim.Axes;

class Own extends AimGroup<Aim> {
	public var trail:Array<String> = [];

	public function new() {
		super();
		add(new Aim(Flat, Locked));
	}

	override public function add(one:Aim):Aim {
		trail.push("add" + (one.axes == Flat));
		return super.add(one);
	}

	override public function aimed(axes:Axes):Axes {
		return axes == Flat ? Both : super.aimed(axes);
	}

	public function best():Aim {
		for (one in members)
			if (one.axes == Flat)
				return one;
		return null;
	}
}

class Loose<T:Aim> extends AimGroup<T> {
	public var added:Int = 0;

	override public function add(one:T):T {
		added++;
		one.center(Both);
		return super.add(one);
	}
}

/** Classes of a script over a class of the host that has type parameters. */
class OverParameters {
	public static function given():Void {
		Aim.last = None;
		var own:Own = new Own();
		Say.that(own.trail);
		Say.that({ own.add(new Aim(Upright)); own.members.length; });
		Say.that(own.trail);
		Say.that(own.aimed(Flat) == Both);
		Say.that(own.aimed(Upright) == Flat);
		Say.that(own.best().told());
		Say.that(own.first().axes == Flat);
		Say.that(own is AimGroup);
		Say.that({ own.each(one -> one.axes = None); own.best() == null; });
	}

	public static function handedOn():Void {
		Aim.last = None;
		var loose:Loose<Aim> = new Loose<Aim>();
		loose.add(new Aim(Flat));
		Say.that(loose.added);
		Say.that(loose.first().axes == Both);
		Say.that(loose.first().told());
	}
}
