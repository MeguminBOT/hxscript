package hostaim;

typedef AimOptions = {
	@:optional var axes:Axes;
	@:optional var mode:Mode;
	@:optional var scale:Float;
	@:optional var done:Aim->Void;
}

interface IAimed {
	function aimed(axes:Axes):Axes;
}

interface IMarked extends IAimed {
	function mark():String;
}

interface IOther {}

/** A list of a host with a type parameter, the way groups of game libraries are. */
class AimGroup<T:Aim> implements IAimed {
	public var members:Array<T> = [];
	public var options:AimOptions = null;
	public var changed:Axes->Mode->Void = null;

	public function new() {}

	public function add(one:T):T {
		members.push(one);
		return one;
	}

	public function first():T {
		return members[0];
	}

	public function each(f:T->Void):AimGroup<T> {
		for (one in members)
			f(one);
		return this;
	}

	public function mapped(f:Axes->Axes):Array<Axes> {
		return [for (one in members) f(one.axes)];
	}

	public function start(options:AimOptions):String {
		this.options = options;
		var aim:Aim = new Aim(options.axes, options.mode);
		if (options.done != null)
			options.done(aim);
		return aim.told() + ' x' + options.scale;
	}

	public function aimed(axes:Axes):Axes {
		return axes == Axes.Flat ? Axes.Upright : Axes.Flat;
	}

	public static function between(from:Axes, ?mode:Mode, ?on:Aim->Void):Map<String, Axes> {
		var aim:Aim = new Aim(from, mode);
		if (on != null)
			on(aim);
		return ["from" => from, "now" => aim.axes];
	}
}

class Aims extends AimGroup<Aim> {}
