package twins.over;

import HostSilent;

using twins.over.Hosts;

/** First values above and below a constructor that has nothing to call. */
class Quiet extends HostSilent {
	public var y:Int = 6;
	public var z:Int;

	public function new(z:Int) {
		seen.push("new" + x + y);
		this.z = z + x;
	}
}

class Quieter extends HostSilent {
	public var w:String = "w";
}

class Quietest extends Quieter {
	public function new() {
		seen.push(w + x);
	}
}

/** One more class of the host in between. */
class Stiller extends HostStill {
	public var y:Int = 6;

	public function new() {
		below += x + y;
	}

	override public function visit(n:Int):String return "s" + super.visit(n);
}

/** Overrides what calls itself in the host, and calls that. */
class Deep extends HostSilent {
	public function new() {}

	override public function down(n:Int):Int {
		seen.push("s" + n);
		return super.down(n) + 10;
	}

	override public function odd(n:Int):Bool {
		seen.push("O" + n);
		return super.odd(n);
	}

	override public function visit(n:Int):String {
		return n > 2 ? super.visit(n) : "s" + n + HostSilent.visitAgain(this, n + 1);
	}
}

/** One more level, with the call of the one above in between. */
class Deeper extends Deep {
	override public function down(n:Int):Int {
		seen.push("t" + n);
		return super.down(n) + 100;
	}

	override public function even(n:Int):Bool {
		seen.push("E" + n);
		return super.even(n);
	}

	override public function visit(n:Int):String return "t" + super.visit(n);
}

/** Leaves out the function in the middle of the chain. */
class Skipping extends Deep {
	public var asked:Int = 0;

	override public function even(n:Int):Bool {
		asked++;
		return n > 5 || super.even(n);
	}
}

/** Takes the place of functions that are values in the host. */
class Replacing extends HostSilent {
	var name:String;

	public function new(name:String) this.name = name;

	override public dynamic function told(n:Int):String return name + n;

	override public dynamic function heard():Void seen.push("own");

	public function own():String return told(7) + this.told(8);
}

class ReplacingAgain extends Replacing {
	override public dynamic function told(n:Int):String return "again" + n;
}

/** Gives them another value in its constructor. */
class Assigning extends HostSilent {
	public var count:Int = 0;

	public function new() {
		told = n -> "c" + n + count;
		heard = () -> count++;
		heard = () -> count += 2;
	}

	public function own():String return told(7) + this.told(8);
}

/** Declares one itself. */
@:keep class Holding {
	public var a:Int = 1;

	public function new() {}

	public dynamic function f():Int return a;

	public function g():Int return f();
}

/** Has no constructor of its own over one that asks for the place. */
class Situated extends HostPlacing {
	override public function told2(n:Int, ?pos:haxe.PosInfos):String return "own" + super.told2(n);

	public function both():String return told2(1) + told2(2, {fileName: "f", lineNumber: 1, className: "c", methodName: "m"});
}

class PlacedWithOne extends HostPlacing {
	public function new(name:String) {
		super(name, "one");
	}

	override public dynamic function told(n:Int):String return "own" + n;
}

/** Classes over a class of the host without a constructor, with functions that call themselves and functions that are values. */
class Hosts {
	public static function quiet():Void {
		var q = new Quiet(1);
		Say.that(q.x + "," + q.y + "," + q.z);
		Say.that(q.trail());
		var r = new Quietest();
		Say.that(r.w + r.x);
		Say.that(r.trail());
		Say.that(r.ask());
		var s = new Stiller();
		Say.that(s.below);
		Say.that(s.visit(1));
		Say.that(HostSilent.visitAgain(s, 2));
	}

	public static function deep():Void {
		var d = new Deep();
		Say.that(d.down(3));
		Say.that(d.trail());
		Say.that(d.even(3));
		Say.that(d.trail());
		Say.that(d.odd(2));
		Say.that(d.trail());
		Say.that(d.visit(0));
		var h:HostSilent = d;
		Say.that(h.down(1));
		Say.that(h.visit(1));
		Say.that(h.trail());
	}

	public static function deeper():Void {
		var d = new Deeper();
		Say.that(d.down(2));
		Say.that(d.trail());
		Say.that(d.even(4));
		Say.that(d.trail());
		Say.that(d.visit(1));
		var s = new Skipping();
		Say.that(s.odd(5));
		Say.that(s.asked);
		Say.that(s.even(6));
		Say.that(s.asked);
	}

	public static function replacing():Void {
		var r = new Replacing("r");
		Say.that(r.ask());
		Say.that(r.own());
		Say.that(r.trail());
		r.told = n -> "x" + n;
		Say.that(r.ask());
		Say.that(r.own());
		Say.that(new Replacing("s").ask());
		var a = new ReplacingAgain("a");
		Say.that(a.ask() + a.own());
		var h:HostSilent = a;
		h.told = n -> "h" + n;
		h.heard = () -> h.seen.push("later");
		Say.that(a.ask() + a.own());
		Say.that(a.trail());
		var kept = a.told;
		Say.that(kept(3));
	}

	public static function assigning():Void {
		var a = new Assigning();
		Say.that(a.ask());
		Say.that(a.own());
		Say.that(a.count);
		var plain = new Quietest();
		plain.trail();
		plain.told = n -> plain.x + "-" + n;
		Say.that(plain.ask());
		Say.that(plain.trail());
	}

	public static function placed():Void {
		var p = new Situated("a");
		Say.that(p.at.unpacked());
		Say.that(new Situated("b", "c").at.unpacked());
		Say.that(p.told2(1));
		Say.that(p.both());
		var o = new PlacedWithOne("o");
		Say.that(o.at.unpacked());
		Say.that(o.seen);
		Say.that(p.trail());
	}

	public static function listed():Void {
		var r = new Replacing("r");
		var own = Reflect.fields(r);
		own.sort(Reflect.compare);
		Say.that(own);
		var all = Type.getInstanceFields(Replacing);
		all.sort(Reflect.compare);
		Say.that(all);
		var h = Reflect.fields(new Holding());
		h.sort(Reflect.compare);
		Say.that(h);
		Say.that(Reflect.isFunction(Reflect.field(r, "told")));
		Say.that(Reflect.callMethod(r, Reflect.field(r, "told"), [4]));
		Reflect.setField(r, "told", (n:Int) -> "set" + n);
		Say.that(r.ask());
		var loose:Dynamic = r;
		loose.told = (n:Int) -> "loose" + n;
		Say.that(r.told(1) + loose.told(2));
	}

	/** The package has another name for a script. */
	static function unpacked(at:String):String return at.split("twins.").join("").split("world.").join("");
}
