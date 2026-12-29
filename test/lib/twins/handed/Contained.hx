package twins.handed;

import haxe.ds.Option;
import hostaim.Axes;
import hostaim.Tints;

/** Values of the host's abstracts inside enums and classes with type parameters of the host. */
class Contained {
	static function shown(stroke:Stroke):String {
		return switch (stroke) {
			case Plain: "plain";
			case Colored(tint, width) if (width > 5): "wide " + tint.red;
			case Colored(tint, _): "thin " + tint.red + " " + (tint : String);
			case Pair([one], axes): "one " + one.red + " " + (axes == Flat);
			case Pair(tints, axes): [for (one in tints) one.red].join(",") + " " + (axes == null ? "none" : "" + axes.isFlat);
		}
	}

	public static function enums():Void {
		Say.that(shown(Plain));
		Say.that(shown(Colored(Tint.RED, 9)));
		Say.that(shown(Colored("red", 1)));
		Say.that(shown(Pair([Tint.RED])));
		Say.that(shown(Pair(["red"], Flat)));
		Say.that(shown(Pair(["red", 5], Both)));
		Say.that(shown(Pair([])));
		var by:Array<Tint>->?Axes->Stroke = Pair;
		Say.that(shown(by([Tint.RED])));
		Say.that(shown(Stroke.Pair([Tint.RED, Tint.RED])));
		Say.that(Type.enumParameters(Pair([])).length);
		var stroke = Stroke.Colored("red", 2);
		Say.that(shown(stroke));
		Say.that(stroke.match(Colored(_, 2)));
		var held:Tint = 0xFF0000;
		Say.that(shown(Colored(held, 6)));
	}

	public static function written():Void {
		var box = new Boxed<Tint>("red");
		Say.that(box.held.red);
		Say.that(box.get().red);
		Say.that(box.with(t -> t.red));
		Say.that(box.with(function(t) return t.red + 1));
		box.held = 0x010000;
		Say.that(box.held.red);
		var typed:Boxed<Axes> = new Boxed(Flat);
		Say.that(typed.held.isFlat);
		Say.that(typed.get() == Flat);
		typed.held = Upright;
		Say.that(typed.held.isFlat);
	}

	public static function inferred():Void {
		var box = new Boxed(Tint.RED);
		Say.that(box.held.red);
		Say.that(box.get().red);
		Say.that(box.with(t -> t.red));
		var tint:Tint = 0x020000;
		Say.that(new Boxed(tint).get().red);
		var axes = new Boxed(Axes.Both);
		Say.that(axes.held.isFlat);
		Say.that(axes.get() == Both);
		var text = new Boxed("red");
		Say.that(text.get().length);
	}

	public static function constructorsAsValues():Void {
		Say.that([1, 2].map(Some));
		var some = Option.Some;
		Say.that(some(5));
		var pair = Stroke.Pair;
		var plain = Stroke.Plain;
		Say.that(shown(plain));
		Say.that(shown(pair([Tint.RED], Flat)));
		Say.that(shown(pair([Tint.RED, 5], null)));
		var colored = [for (one in [1, 9]) Colored.bind(_, one)];
		Say.that([for (one in colored) shown(one(Tint.RED))]);
		var list:Array<Tint> = [Tint.RED, "red", 3];
		Say.that(shown(Pair(list, Both)));
		Say.that([for (one in list) one.red]);
		list.push("red");
		Say.that(shown(Pair(list, Both)));
	}
}
