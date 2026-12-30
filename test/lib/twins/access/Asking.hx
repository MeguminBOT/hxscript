package twins.access;

import twins.access.Handing;
import twins.access.Keeper;

/** Members of another class used where `@:access` names it. */
class Asking {
	@:access(twins.access.Keeper)
	public static function onFunctions():Void {
		var k:Keeper = new Keeper(1);
		Say.that(k.hidden());
		Say.that(k.n);
		k.n = 5;
		k.n += 2;
		k.n++;
		Say.that(k.hidden());
		Say.that(Keeper.kept(2));
		Keeper.count += 2;
		Say.that(Keeper.count);
		Keeper.count = 3;
		Say.that(k.both);
		k.both = 6;
		Say.that(k.both);
		Say.that(k.both += 1);
	}

	@:access(twins.access.Keeper)
	public static function writtenByTheClassAlone():Void {
		var k:Keeper = Keeper.made(1);
		k.r = 5;
		Say.that(k.r);
		k.r += 2;
		Say.that(k.r);
		Say.that(k.r++);
		Say.that(k.r = k.r * 2);
		Say.that(k.r);
		Keeper.t = 4;
		Keeper.t -= 1;
		Say.that(Keeper.t);
		Keeper.t = 1;
	}

	@:access(twins.access.Keeper)
	public static function inFunctionsInside():Void {
		var f = () -> Keeper.made(1).hidden();
		Say.that(f());
		var g = function(k:Keeper):Int {
			k.r = 8;
			return k.r;
		};
		Say.that(g(Keeper.made(2)));
		function h():String {
			var inner = () -> Keeper.kept(1);
			return inner();
		}
		Say.that(h());
		Say.that([1, 2].map(n -> Keeper.made(n).hidden()));
		Say.that([for (n in 0...2) Keeper.made(n).n]);
	}

	public static function onTheClass():Void {
		Say.that(Whole.asked());
		Say.that(new Whole().askedToo());
		Say.that(Whole.first);
		Say.that(new Whole().own);
		Say.that(new Whole().shown);
	}

	public static function onVariables():Void {
		Say.that(Parts.first);
		Say.that(new Parts().own);
		Say.that(new Parts().shown);
		Say.that(new Parts().set);
		Say.that(Parts.later());
		Say.that(new Parts().laterToo());
	}

	public static function onFunctionsOfTheModule():Void {
		Say.that(besideAll());
		Say.that(besideClasses);
	}

	@:access(twins.access.Keeper.hidden)
	@:access(twins.access.Keeper.count)
	public static function ofSingleMembers():Void {
		Say.that(Keeper.made(1).hidden());
		Say.that(Keeper.count);
	}

	@:access(twins.access)
	public static function ofThePackage():Void {
		Say.that(Keeper.made(1).hidden());
		Say.that(Keeper.count);
		Say.that(Sum.of(1).hidden());
	}

	@:access(twins.access.Keeper)
	public static function ofWhatExtendsIt():Void {
		var f:Further = Further.madeToo(3);
		Say.that(f.hidden());
		Say.that(f.alone());
		Say.that(f.own);
		var k:Keeper = f;
		Say.that(k.hidden());
		f.r = 4;
		Say.that(f.r);
	}

	@:access(twins.access.Sum)
	public static function ofAbstracts():Void {
		var s:Sum = new Sum(5);
		Say.that(s.hidden());
		Say.that(Sum.kept(2));
	}

	@:access(twins.access.Alone)
	public static function ofPrivateClasses():Void {
		var a = Handing.alone(4);
		Say.that(a.hidden());
		Say.that(a.n);
		Say.that(new Beside(3).show());
	}

	public static function betweenObjects():Void {
		Say.that(Keeper.made(1).put(Keeper.made(2), 5));
		Say.that(Keeper.made(1).put(Further.madeToo(2), 5));
		Say.that(Further.madeToo(1).putToo(Keeper.made(2), 5));
		Say.that(Further.madeToo(1).putToo(Further.madeToo(2), 5));
	}

	public static function atThePlaceItself():Void {
		var k:Keeper = @:privateAccess new Keeper(6);
		Say.that(@:privateAccess k.hidden());
		var f = @:privateAccess function(k:Keeper):String return k.hidden();
		Say.that(f(k));
		var g = @:privateAccess {
			var more:Keeper = new Keeper(7);
			() -> more.hidden() + more.n;
		};
		Say.that(g());
		@:privateAccess k.r = 3;
		Say.that(k.r);
		Say.that([1, 2].map(@:privateAccess n -> new Keeper(n).hidden()));
	}
}

/** One that may use everything of the other. */
@:access(twins.access.Keeper)
class Whole {
	public static var first:String = new Keeper(1).hidden();

	public var own:String = new Keeper(2).hidden();
	public var shown(get, never):String;

	public function new() {}

	function get_shown():String {
		return new Keeper(3).hidden();
	}

	public static function asked():String {
		return new Keeper(4).hidden();
	}

	public function askedToo():String {
		return new Keeper(5).hidden();
	}
}

/** One with members that may, each for itself. */
class Parts {
	@:access(twins.access.Keeper)
	public static var first:String = new Keeper(1).hidden();

	@:access(twins.access.Keeper)
	public static var later:Void->String = () -> new Keeper(6).hidden();

	@:access(twins.access.Keeper)
	public var own:String = new Keeper(2).hidden();

	@:access(twins.access.Keeper)
	public var laterToo:Void->String = () -> new Keeper(7).hidden();

	public var shown(get, never):String;
	public var set:String;

	@:access(twins.access.Keeper)
	public function new() {
		set = new Keeper(3).hidden();
	}

	@:access(twins.access.Keeper)
	function get_shown():String {
		return new Keeper(4).hidden();
	}
}

@:access(twins.access.Keeper)
function besideAll():String {
	return new Keeper(8).hidden();
}

@:access(twins.access.Keeper)
var besideClasses:String = new Keeper(9).hidden();

/** One of this module alone. */
private class Beside {
	private var n:Int;

	public function new(n:Int) {
		this.n = n;
	}

	@:access(twins.access.Keeper)
	public function show():String {
		return new Keeper(n).hidden();
	}
}
