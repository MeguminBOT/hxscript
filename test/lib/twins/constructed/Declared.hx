package twins.constructed;

import HostDeclared;

/** Classes over host classes whose constructors say what they take, with values given, left out, and handed on by a class between. */
class Declared {
	public static function given():Void {
		Say.that(new DeclaredPlain("a").made);
		Say.that(new DeclaredPlain("b", 1.5).made);
		Say.that(new DeclaredPlain("c", 2, 3).made);
		Say.that(new DeclaredPlain("d", 2.25, 3, true).made);
		Say.that(new DeclaredPlain("e", 2.25, 3, false, 0.5).made);
		Say.that(new DeclaredPlain("f", 2.25, 3, false, 0.75, 4).made);
		Say.that(new DeclaredPlain("g", 2.25, 3, false, 0.75, 4, new HostItem(9)).made);
		Say.that(new DeclaredPlain("h", null, null, null, 7).made);
	}

	public static function leftOut():Void {
		Say.that(new DeclaredShort().made);
		Say.that(new DeclaredShort().ease);
		Say.that(new DeclaredShort(2.5).made);
		Say.that(new DeclaredShort(2.5).ease);
		Say.that(new DeclaredNone().made);
		Say.that(new DeclaredNone().ease);
	}

	public static function worked():Void {
		Say.that(new DeclaredPlain("a", 0, 0, false, 99.5).ease);
		Say.that(new DeclaredPlain("a", 0, 0, false, -3.5).ease);
		Say.that(new DeclaredPlain("a", 0, 0, false, 12.5).ease);
		Say.that(new DeclaredPlain("a").ease);
	}

	public static function firsts():Void {
		var one:DeclaredPlain = new DeclaredPlain("a");
		var other:DeclaredPlain = new DeclaredPlain("b");
		Say.that(one.pen.width + one.pen.style);
		one.pen.width = 8;
		one.pen.style = "bold";
		Say.that(one.drawn());
		Say.that(other.drawn());
		Say.that(one.note("x") + one.note("y"));
		Say.that(other.note("z"));
		one.notes.add("w");
		Say.that(one.notes.all() + " " + other.notes.all());
	}

	public static function between():Void {
		Say.that(new DeclaredUnder().made);
		Say.that(new DeclaredUnder(0.5).made);
		Say.that(new DeclaredUnder(0.5, 70.5).made);
		Say.that(new DeclaredUnder(0.5, 70.5).ease);
		Say.that(new DeclaredUnder(null, 3).drawn());
	}

	public static function parameters():Void {
		var item:HostItem = new HostItem(5);
		var near:DeclaredNear = new DeclaredNear(null, item);
		Say.that(near.made);
		Say.that(near.target.n + near.target.twice());
		Say.that(near.reach());
		near.hear();
		Say.that(near.reach());
		Say.that(new DeclaredNear([item, new HostItem(6)]).made);
		Say.that(new DeclaredNear([new HostItem(6), item]).reach());
		Say.that(new DeclaredNear([new HostItem(6)], item, 4).reach());
		Say.that(new DeclaredNear().reach() + new DeclaredNear().made);
	}

	public static function hosts():Void {
		var item:HostItem = new HostItem(5);
		var far:HostDeclaredFor<HostItem> = new HostDeclaredFor<HostItem>([item, item], 0.5);
		var told:Array<String> = [];
		far.reached.add(on -> told.push(on.made));
		far.reached.add(on -> told.push(on.target.tag));
		Say.that(far.made + " " + far.reached.count() + " " + far.reach() + " " + told.length);
		Say.that(new HostDeclaredBelow().made + " " + new HostDeclaredBelow(1.5).made + " " + new HostDeclaredBelow(1.5, 90).ease);
		Say.that(new HostDeclared("own", 2).made + " " + new HostDeclared("own", null, 3, null, 4.5).made);
	}
}

class DeclaredPlain extends HostDeclared {
	public function new(name:String, ?x:Float, ?size:Int, ?loud:Bool, ease:Float = 0.25, count:Int = 2, ?mark:HostItem) {
		super(name, x, size, loud, ease, count, mark);
	}
}

class DeclaredShort extends HostDeclared {
	public function new(?x:Float) {
		super("short", x);
	}
}

class DeclaredNone extends HostDeclared {
	public function new() {
		super("none");
	}
}

class DeclaredUnder extends HostDeclaredBelow {
	public function new(?x:Float, zoom:Float = 0.5) {
		super(x, zoom);
	}
}

class DeclaredNear extends HostDeclaredFor<HostItem> {
	public function new(?targets:Array<HostItem>, ?target:HostItem, direction:Float = 2.5) {
		super(targets, target, direction);
	}

	public function hear():Void {
		reached.add(on -> made = on.made);
	}
}
