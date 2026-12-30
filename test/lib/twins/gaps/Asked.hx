package twins.gaps;

import twins.gaps.Lent;

/** Lists a script asks for null where nothing was put, which Haxe has hold what may be null then. */
class Asked {
	static var known = [];
	static var texts = [];

	@:judges(cpp, hl)
	public static function beforeTheFirst():Void {
		var cache = [];
		if (cache[3] == null)
			cache[3] = 5;
		Say.that(cache);
		Say.that(cache[0]);
		Say.that(cache[0] == null);
		Say.that(cache[9]);
		var other = [];
		if (other[1] != null)
			Say.that("something");
		other[1] = 0.5;
		Say.that(other);
		var third = [];
		third.push(null);
		third.push(2);
		third[4] = 7;
		Say.that(third);
		Say.that(third[3] == null);
	}

	@:judges(cpp, hl)
	public static function ofTruthValues():Void {
		var seen = [];
		if (seen[2] == null)
			seen[2] = true;
		Say.that(seen[0] == null);
		Say.that(seen[2]);
		Say.that(seen[7] == null);
	}

	@:judges(cpp, hl)
	public static function ofVariablesOfClasses():Void {
		Say.that(fib(12));
		known[15] = 1;
		Say.that(known);
		known.resize(0);
		Say.that(known[3]);
		if (texts[1] == null)
			texts[1] = "x";
		Say.that(texts);
		texts.resize(0);
	}

	static function fib(n:Int):Int {
		if (known[n] == null)
			known[n] = n < 2 ? n : fib(n - 1) + fib(n - 2);
		return known[n];
	}

	@:judges(cpp, hl)
	public static function inTheirPlace():Void {
		var a:Array<Null<Int>> = [1];
		Say.that(a[5] ?? 7);
		Say.that(a[0] ?? 7);
		a[3] ??= 8;
		Say.that(a);
		var b = [];
		Say.that(b[2] ?? 6);
		b[2] = 1;
		Say.that(b);
		var c = [];
		c[2] ??= 5;
		Say.that(c);
		var d:Array<String> = [];
		Say.that(d[2] ?? "none");
		d[2] ??= "x";
		Say.that(d);
	}

	@:judges(cpp, hl)
	public static function chosenBy():Void {
		var a:Array<Null<Int>> = [1];
		Say.that(switch (a[5]) { case null: "nothing"; case 0: "zero"; case _: "other"; });
		Say.that(switch (a[0]) { case null: "nothing"; case 0: "zero"; case _: "other"; });
		var b = [];
		Say.that(switch (b[5]) { case null: "nothing"; case 0: "zero"; case _: "other"; });
		b[1] = 0;
		Say.that(b);
	}

	@:judges(cpp, hl)
	public static function ofObjects():Void {
		var a:Array<String> = ["a"];
		var b:Array<Array<Int>> = [[1]];
		var c:Array<{v:Int}> = [{v: 1}];
		var d:Array<Board> = [];
		var e:Array<Int->Int> = [x -> x];
		Say.that(a[5] == null);
		Say.that(b[5] == null);
		Say.that(c[5] == null);
		Say.that(d[5] == null);
		Say.that(e[5] == null);
		Say.that(a[0] == null);
		a[3] = "b";
		b[3] = [4];
		c[3] = {v: 3};
		Say.that(a[2] == null);
		Say.that(b[2] == null);
		Say.that(c[2] == null);
		Say.that(a.length + b.length + c.length);
		Say.that(c[5]?.v);
		Say.that(b[5]?.length);
	}

	@:judges(cpp, hl)
	public static function onAGrid():Void {
		var g = [[1, 1], [1, 0]];
		Say.that(around(g, 0, 0));
		Say.that(around(g, 1, 1));
		Say.that(loosely(g, 0, 0));
		Say.that(loosely(g, 1, 1));
	}

	static function around(grid:Array<Array<Int>>, x:Int, y:Int):Int {
		var n:Int = 0;
		for (dy in -1...2) {
			var row = grid[y + dy];
			if (row == null)
				continue;
			for (dx in -1...2)
				if (row[x + dx] == 1)
					n++;
		}
		return n;
	}

	static function loosely(grid, x, y) {
		var n = 0;
		for (dy in -1...2) {
			var row = grid[y + dy];
			if (row == null)
				continue;
			for (dx in -1...2)
				if (row[x + dx] == 1)
					n++;
		}
		return n;
	}

	@:judges(cpp, hl)
	public static function handedOn():Void {
		var a:Array<Null<Int>> = [1];
		var b = [1];
		Say.that(Lent.takeMaybe(a[5]));
		Say.that(Lent.takeMaybe(b[5]));
		Say.that(Lent.takeText(["a"][5]));
		var c:Null<Int> = b[5];
		Say.that(c == null);
		var d:Null<Int> = a[5];
		Say.that(d == null);
	}
}
