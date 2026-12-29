package twins.handed;

import hostaim.Tints;

/** What a host takes as a value of an abstract, given as something its functions make one of. */
class Made {
	public static function arguments():Void {
		Say.that(new Tints("red").told());
		Say.that(new Tints("four", "red").told());
		Say.that(new Tints([1, 2, 3]).told());
		var tints:Tints = new Tints(5);
		Say.that(tints.told());
		Say.that(tints.paint("red").told());
		Say.that(tints.paint("three", 2).told());
		Say.that(tints.paint([0, 1, 0]).told());
		Say.that(tints.paint(7).told());
		var text:String = "red";
		Say.that(tints.paint(text).told());
		var parts:Array<Int> = [2, 0, 1];
		Say.that(tints.paint(parts).told());
		Say.that(tints.paint(Tint.RED).told());
	}

	public static function statics():Void {
		Say.that(Tints.mixed("red").red);
		Say.that(Tints.mixed("red", 1).red);
		Say.that(Tints.mixed([0, 0, 2], "red").red);
		Say.that((Tints.mixed(1, "a") : Int));
	}

	public static function fields():Void {
		var tints:Tints = new Tints(0);
		tints.tint = "red";
		Say.that(tints.told());
		Say.that(tints.tint.red);
		tints.watched = "red";
		Say.that(tints.told());
		tints.watched = [0, 0, 9];
		Say.that(tints.told());
		Tints.last = "red";
		Say.that(tints.told());
		Say.that(Tints.last.red);
		Say.that((tints.tint = "red").red);
		Say.that({ var shown:String = tints.watched = "abcd"; shown; });
	}

	public static function insides():Void {
		var tints:Tints = new Tints(0);
		Say.that(tints.several(["red", 3, [0, 0, 1]]));
		Say.that(tints.several([]));
		Say.that(tints.start({tint: "red"}));
		Say.that(tints.start({tint: 4, other: "red"}));
		Say.that(tints.start({tint: [0, 1, 1], other: "ab"}));
	}

	public static function functions():Void {
		var tints:Tints = new Tints("red");
		Say.that(tints.each(function(t) return "red"));
		Say.that(tints.each(t -> t.red));
		Say.that(tints.each(function(t):Tint return "abc"));
		tints.by = function(t) return "red";
		Say.that((tints.by(1) : Int));
		Say.that((tints.by("four") : Int));
	}

	public static function texts():Void {
		var tints:Tints = new Tints("red");
		Say.that(tints.named(tints.tint));
		Say.that(tints.named(Tint.RED));
		var tint:Tint = 5;
		Say.that(tints.named(tint));
		var text:String = tints.tint;
		Say.that(text);
	}

	public static function inherited():Void {
		var over:MadeOver = new MadeOver();
		Say.that(over.told());
		Say.that(over.change());
		Say.that(over.paint("red").told());
		over.tint = "abc";
		Say.that(over.told());
	}
}

/** The same through a class of the script that extends the host's. */
class MadeOver extends Tints {
	public function new() {
		super("red", "two");
	}

	public function change():String {
		tint = "four";
		this.watched = "red";
		paint("red");
		return told() + " " + super.paint([0, 0, 1]).told();
	}
}
