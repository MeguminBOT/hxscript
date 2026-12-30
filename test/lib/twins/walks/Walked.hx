package twins.walks;

import twins.walks.Seats;

/** Loops over what a class of its own walks, where a field and a method have the same name or a method is given another value. */
class Walked {
	static function links():Links<String> return new Links<String>().add("a").add("b").add("c");

	public static function throughLinks():Void {
		var l = links();
		Say.that([for (v in l) v]);
		Say.that([for (i => v in l) i + v]);
		Say.that([l.drop(), l.drop()]);
		Say.that([for (v in l.add("d")) v]);
		Say.that(l.length);
	}

	public static function byHand():Void {
		var i = links().iterator();
		Say.that([while (i.hasNext()) i.next()]);
		Say.that(all(links().iterator()));
		Say.that(pairs(links().keyValueIterator()));
	}

	static function all<T>(i:Iterator<T>):Array<T> return [while (i.hasNext()) i.next()];

	static function pairs<T>(i:KeyValueIterator<Int, T>):Array<String> {
		return [while (i.hasNext()) { var p = i.next(); p.key + Std.string(p.value); }];
	}

	public static function byTheLibrary():Void {
		var l = links();
		Say.that(Lambda.array(l));
		Say.that(Lambda.map(l, v -> v + "!"));
		Say.that(Lambda.count(l));
		Say.that(Lambda.fold(l, (v, all) -> all + v, ""));
	}

	public static function reboundFunctions():Void {
		Say.that([for (v in new Down(3)) v]);
		var left = 2;
		var d = new Down(9);
		d.hasNext = () -> left > 0;
		d.next = () -> left-- * 10;
		Say.that([for (v in d) v]);
		Say.that(all(new Down(2)));
	}

	@:judges(cpp) public static function reboundFunctionsByTheLibrary():Void {
		Say.that(Lambda.array({iterator: () -> new Down(3)}));
	}
}
