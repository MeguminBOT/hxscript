package twins.access;

import twins.access.Told;

/** Calls of functions that are told where the call is written, in another module than those. */
class Telling {
	static var ready:Void->String = () -> Told.alone();
	static var first:String = Told.alone();

	var own:String = Told.last(1);

	function new() {}

	public static function statics():Void {
		Say.that(Told.alone());
		Say.that(Told.last(2));
		Say.that(Told.afterOne(3));
		Say.that(Told.afterOne(3, 4));
		Say.that(Told.first());
		Say.that(Told.first("s"));
		Say.that(Told.given());
		Say.that(Told.given(5));
	}

	public static function objects():Void {
		var t:Told = new Told();
		Say.that(t.made);
		Say.that(t.ofObject());
		var u:ToldToo = new ToldToo();
		Say.that(u.made);
		Say.that(u.ofObject());
		Say.that(u.here());
	}

	public static function values():Void {
		Say.that(ready());
		Say.that(first);
		Say.that(new Telling().own);
		Say.that(Told.calling(() -> Told.alone()));
		Say.that([1, 2].map(n -> Told.last(n)));
	}

	public static function handedOver():Void {
		Say.that(Told.alone(null));
		Say.that(Told.last(1, null));
		Say.that(Told.alone({fileName: 'f', lineNumber: 1, className: 'c', methodName: 'm'}));
		Say.that(outer());
	}

	static function outer(?p:haxe.PosInfos):String {
		return Told.alone(p);
	}
}
