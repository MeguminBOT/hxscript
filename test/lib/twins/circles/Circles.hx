package twins.circles;

import twins.circles.Piece;
import twins.circles.Reader;

/** What functions give that say nothing about it, where one needs another that needs the first. */
class Circles {
	static function isEven(n:Int) {
		if (n == 0)
			return true;
		return isOdd(n - 1);
	}

	static function isOdd(n:Int) {
		return n != 0 && isEven(n - 1);
	}

	static function walked(n:Int) {
		if (n == 0)
			return new Paces(1.5);
		return further(n - 1) + new Paces(1);
	}

	static function further(n:Int) {
		return walked(n);
	}

	static function halved(n:Int) {
		if (n < 2)
			return 7;
		var before = halved(n - 1);
		return Std.int(before / 2) + n;
	}

	static function listed(n:Int) {
		if (n == 0)
			return [0];
		var list = listed(n - 1);
		list.push(n * n);
		return list;
	}

	static function backwards(n:Int) {
		if (n > 0)
			return backwards(n - 1);
		return Word("last");
	}

	static function maybe(n:Int) {
		if (n == 0)
			return null;
		if (n > 3)
			return maybe(n - 1);
		return Word("w" + n);
	}

	static function named(n:Int) {
		if (n == 0)
			return {name: "zero", size: 0.5};
		var last = named(n - 1);
		return {name: last.name + "!", size: last.size * 2};
	}

	static function counted(n:Int, by:Int->Int) {
		if (n == 0)
			return 0;
		var inner = (k:Int) -> "k" + k;
		return by(counted(n - 1, by)) + inner(n).length;
	}

	public static function pieces():Void {
		var adder = new Adder("a # b + # c d");
		Say.that([adder.isWord(), adder.isWord()]);
		Say.that(Adder.shown(adder.sum()));
		Say.that(adder.at);
		Say.that([adder.isWord(), new Adder("+ a").isWord(), new Adder("# a b").isWord()]);
		Say.that(Adder.shown(new Adder("a + b ( c + d ) + e").sum()));
	}

	public static function answers():Void {
		Say.that([isEven(4), isEven(3), isOdd(5), isOdd(6)]);
		Say.that([halved(1), halved(2), halved(5), halved(9)]);
		Say.that([backwards(3).match(Word("last")), backwards(0).match(End)]);
		Say.that([for (n in 0...6) maybe(n)]);
		Say.that(maybe(5).match(Word("w3")));
		Say.that(counted(4, n -> n * 2));
	}

	public static function abstracts():Void {
		var all:String = walked(3);
		Say.that(all);
		Say.that((walked(2) + further(1)).get());
		Say.that([for (n in 0...3) walked(n).get()]);
	}

	public static function structures():Void {
		var list = listed(4);
		Say.that(list);
		list[7] = 1;
		Say.that(list[6] + 1);
		var last = named(3);
		Say.that([last.name, "" + last.size]);
	}
}
