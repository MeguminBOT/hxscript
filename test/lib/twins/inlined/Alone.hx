package twins.inlined;

import twins.inlined.Branches;

/** Inline methods and accessors, which Haxe writes into the place that calls them: what is in front of the dot may be null. */
class Alone {
	static function tree():Branch<Int> return new Branch<Int>(new Branch<Int>(null, 1, null), 2, new Branch<Int>(null, 3, new Branch<Int>(null, 4, null)));

	public static function methods():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Say.that([none.height(), some.height(), some.left.height(), some.left.left.height()]);
		Say.that([none.three(), some.three()]);
		Say.that([none.me() == null, some.me() == some]);
		Say.that([none.orElse(some) == some, none.orElse(none) == null, some.orElse(none) == some]);
		Say.that([none.leftHeight(), some.leftHeight()]);
		Say.that([none.weight(), some.weight()]);
	}

	public static function askingEachOther():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Say.that([none.twice(), some.twice()]);
		Say.that([none.twiceByThis(), some.twiceByThis()]);
		Say.that([none.deeper(), some.deeper()]);
	}

	public static function arguments():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Say.that([none.plus(), none.plus(1), none.plus(1, "n"), some.plus(), some.plus(1), some.plus(1, "n")]);
		Say.that([none.name(), none.name("yours"), some.name(), some.name("yours")]);
		var seen:Array<Int> = [];
		Say.that([none.ifThere(b -> seen.push(b.value)), some.ifThere(b -> seen.push(b.value))]);
		Say.that(seen);
		Say.that([none.all([]), some.all([]), some.right.all([9])]);
	}

	public static function accessors():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Say.that([none.depth, some.depth, some.left.left.depth]);
		Say.that([none.label, some.label]);
		none.label = "changed";
		Say.that(none.label);
		Say.that(none.label = "again");
		some.label = "changed";
		some.label += "!";
		Say.that([none.label, some.label]);
	}

	public static function counting():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Branch.asked = 0;
		Say.that([none.counted(), some.counted(), none.counted()]);
		Say.that(Branch.asked);
	}

	static function find(b:Branch<Int>, value:Int):Branch<Int> {
		if (b == null || b.value == value)
			return b;
		return value < b.value ? find(b.left, value) : find(b.right, value);
	}

	public static function fromAnywhere():Void {
		var some:Branch<Int> = tree();
		var list:Array<Branch<Int>> = [some, null, some.right];
		Say.that([for (b in list) b.height()]);
		Say.that([for (i in 0...4) list[i].depth]);
		var map:Map<String, Branch<Int>> = ["a" => some];
		Say.that([map.get("a").height(), map.get("b").height(), map["b"].depth]);
		Say.that([find(some, 4).height(), find(some, 7).height()]);
		Say.that('${find(some, 1).height()} ${find(some, 0).label}');
		var held = {b: (null : Branch<Int>)};
		Say.that(held.b.height() + held.b.depth);
		var ask = () -> held.b.height() - 1;
		Say.that(ask());
		held.b = some;
		Say.that(ask());
		var left:Int = 0;
		var at:Branch<Int> = some;
		while (at.height() > 0) {
			left++;
			at = at.right;
		}
		Say.that(left);
	}

	static function heightOf<T>(b:Branch<T>):Int return b.height();

	public static function generic():Void {
		Say.that([heightOf((null : Branch<String>)), heightOf(tree())]);
	}

	public static function inherited():Void {
		var none:Twig = null;
		var some:Twig = new Twig("t");
		Say.that([none.height(), some.height()]);
		Say.that([none.heightAndOne(), some.heightAndOne()]);
		Say.that([none.said(), some.said()]);
		Say.that([none.label, some.label]);
		Say.that([none.orElse(some) == some]);
	}

	public static function underAnAbstract():Void {
		var none:Grove = (null : Branch<Int>);
		var some:Grove = tree();
		Say.that([none.trees(), some.trees()]);
		Say.that([none.height(), some.height()]);
		Say.that([none.depth, some.depth]);
	}

	public static function before():Void {
		var none:Said = null;
		var some:Said = new Said();
		Said.log = [];
		Say.that([none.first(), some.first()]);
		Say.that([none.told(1), some.told(2)]);
		Say.that(Said.log);
	}

	@:judges(hl)
	public static function othersFail():Void {
		var none:Said = null;
		Said.log = [];
		Say.that(try Std.string(none.plain()) catch (e:Dynamic) "failed");
		Say.that(try Std.string(none.cleared()) catch (e:Dynamic) "failed");
		Say.that(Said.log);
	}

	public static function untold():Void {
		var none = null;
		var some = tree();
		for (i in 0...3) {
			Say.that(none == null);
			none = i == 0 ? some.left : null;
			Say.that([none.height(), none.depth]);
		}
	}

	public static function safely():Void {
		var none:Branch<Int> = null;
		var some:Branch<Int> = tree();
		Say.that([none?.height(), some?.height()]);
		Say.that([none?.depth, some?.left?.depth, some?.left?.left?.depth]);
		Say.that(none?.height() ?? 9);
	}
}
