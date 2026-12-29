package twins.given;

/** Writing where only some may write. */
class Allowed {
	public static function byAllow():Void {
		var b = new Box();
		b.shown = 4;
		Say.that(b.shown);
		b.shown += 2;
		Say.that(b.shown);
		Say.that(b.shown++);
		Say.that(b.shown);
		Box.held = 5;
		Say.that(Box.held);
		Box.held *= 3;
		Say.that(Box.held);
	}

	public static function byAccess():Void {
		var o = new Shut();
		@:privateAccess o.shown = 6;
		Say.that(o.shown);
		@:privateAccess o.shown -= 2;
		Say.that(o.shown);
		@:privateAccess Shut.held = 7;
		Say.that(Shut.held);
		@:privateAccess Shut.held++;
		Say.that(Shut.held);
	}
}

class Box {
	@:allow(twins.given.Allowed) public static var held(default, null):Int = 1;

	@:allow(twins.given.Allowed) public var shown(default, null):Int = 1;

	public function new() {}
}

class Shut {
	public static var held(default, null):Int = 1;

	public var shown(default, null):Int = 1;

	public function new() {}
}
