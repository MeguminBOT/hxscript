package twins.gaps;

import twins.gaps.Lent;

/** What stands where a list was made longer without putting anything there. */
class Writes {
	@:judges(cpp, hl)
	public static function behindTheEnd():Void {
		var a:Array<Int> = [1];
		var b:Array<Float> = [];
		var c:Array<String> = ["a"];
		var d:Array<Null<Int>> = [1];
		var e:Array<Dynamic> = [1];
		var f:Array<Array<Int>> = [];
		a[3] = 4;
		b[2] = 1.5;
		c[2] = "b";
		d[3] = 4;
		e[3] = 4;
		f[2] = [1];
		Say.that(a);
		Say.that(b);
		Say.that(c);
		Say.that(d);
		Say.that(e);
		Say.that(f);
		Say.that(a.length + b.length + c.length);
	}

	@:judges(cpp, hl)
	public static function ofTruthValues():Void {
		var a:Array<Bool> = [true];
		a[3] = true;
		Say.that([for (x in a) x ? 1 : 0]);
		var b = [];
		b[2] = true;
		Say.that([for (x in b) x ? 1 : 0]);
		b.resize(5);
		Say.that([for (x in b) x ? 1 : 0]);
		Say.that(b.length);
		b[7] = !b[6];
		Say.that([for (x in b) x ? 1 : 0]);
	}

	@:judges(cpp, hl)
	public static function ofGuessedTypes():Void {
		var a = [1];
		var b = [1.5];
		var c = [for (i in 0...2) i];
		a[3] = 4;
		b[3] = 4;
		c[4] = 4;
		Say.that(a);
		Say.that(b);
		Say.that(c);
		var d = [];
		d[2] = 1;
		Say.that(d);
		var e = [];
		e[2] = 1.5;
		Say.that(e);
		var f = [];
		f[2] = "x";
		Say.that(f);
		var g = [];
		g[1] = [1, 2];
		Say.that(g);
	}

	@:judges(cpp, hl)
	public static function reckoned():Void {
		var a = [1];
		var b = [1.5];
		a[3] += 4;
		a[5]++;
		a[7] -= 2;
		a[9] |= 6;
		a[11] *= 3;
		a[13] ^= 5;
		Say.that(a);
		b[2] += 0.5;
		b[4] -= 1;
		b[6] *= 2;
		b[8]--;
		Say.that(b);
		Say.that(a[20]++);
		Say.that(++a[22]);
		Say.that(a[24] += 5);
		Say.that(a[26] = 6);
		Say.that(a.length);
		Say.that(a[25]);
	}

	/** The C++ compiler chooses on hxcpp whether the index or the value comes first. */
	@:judges(hl)
	public static function inOrder():Void {
		var log:Array<String> = [];
		var a = [1];
		var of = function(l:Array<Int>):Array<Int> {
			log.push("l");
			return l;
		};
		var at = function(i:Int):Int {
			log.push("i" + i);
			return i;
		};
		var to = function(v:Int):Int {
			log.push("v" + v);
			return v;
		};
		Say.that(of(a)[at(3)] = to(4));
		Say.that(a);
		Say.that(log);
	}

	@:judges(cpp, hl)
	public static function onceEach():Void {
		var log:Array<String> = [];
		var a = [1];
		var of = function(l:Array<Int>):Array<Int> {
			log.push("l");
			return l;
		};
		var at = function(i:Int):Int {
			log.push("i" + i);
			return i;
		};
		var to = function(v:Int):Int {
			log.push("v" + v);
			return v;
		};
		Say.that(of(a)[at(3)] = 4);
		Say.that(of(a)[at(5)] += to(4));
		Say.that(of(a)[at(7)]++);
		Say.that(++of(a)[at(9)]);
		Say.that(of(a)[at(20)]);
		Say.that(a);
		Say.that(log);
	}

	@:judges(cpp, hl)
	public static function madeLonger():Void {
		var a:Array<Int> = [1];
		var b:Array<Float> = [1.5];
		var c:Array<String> = ["a"];
		var d:Array<Null<Int>> = [1];
		a.resize(3);
		b.resize(3);
		c.resize(3);
		d.resize(3);
		Say.that(a);
		Say.that(b);
		Say.that(c);
		Say.that(d);
		a.resize(1);
		a.resize(2);
		Say.that(a);
		var e = [];
		e.resize(2);
		e[0] = 1;
		Say.that(e);
		var f = [];
		f.resize(2);
		f[0] = "x";
		Say.that(f);
	}

	@:judges(cpp, hl)
	public static function andWalked():Void {
		var a = [1];
		a[3] = 4;
		var s = 0;
		for (x in a)
			s += x;
		Say.that(s);
		for (i => x in a)
			Say.that(i * 10 + x);
		Say.that(a.map(x -> x + 1));
		Say.that(a.filter(x -> x == 0));
		Say.that(a.indexOf(0));
		Say.that(a.contains(0));
		Say.that(a.join(","));
		Say.that(a.copy());
		Say.that(a.concat([5]));
		Say.that(a.slice(1));
		a.sort((x, y) -> x - y);
		Say.that(a);
		a.reverse();
		Say.that(a);
		Say.that(a.pop());
		Say.that(a.shift());
		a.insert(9, 8);
		Say.that(a);
	}

	@:judges(cpp, hl)
	public static function ofAnotherModule():Void {
		Say.that(Lent.put([1], 3, 4));
		Say.that(Lent.put([], 2, 4));
		Say.that(Lent.putPart([], 2, 0.5));
		Say.that(Lent.putText([], 2, "x"));
		Say.that(Lent.putAny([1], 3, 4));
		Say.that(Lent.putAny([0.5], 3, 4));
		Say.that(Lent.putAny(["a"], 3, "x"));
		Say.that(Lent.longer([1], 4));
		Say.that(Lent.longer([], 2));
		Lent.opened[2] = 5;
		Say.that(Lent.opened);
		Say.that(Lent.opened[9]);
	}

	@:judges(cpp, hl)
	public static function ofObjects():Void {
		var b = new Board();
		b.grow();
		Say.that(b.cells);
		Say.that(b.parts);
		Say.that([for (x in b.truths) x ? 1 : 0]);
		Say.that(b.names);
		b.rows[1][4] = 9;
		b.rows[3] = [1];
		Say.that(b.rows);
		b.row.cells[3] = 9;
		b.row.names[3] = "z";
		b.row.parts[3] = 9;
		b.row.truths[2] = true;
		Say.that(b.row.cells);
		Say.that(b.row.names);
		Say.that(b.row.parts);
		Say.that([for (x in b.row.truths) x ? 1 : 0]);
		b.row.extra = [];
		b.row.extra[2] = 3;
		Say.that(b.row.extra);
		Board.last[2] = 6;
		Say.that(Board.last);
		Board.last.resize(0);
		Say.that(Board.last[1]);
	}

	@:judges(cpp, hl)
	public static function counted():Void {
		var counts = [];
		for (c in [3, 1, 3, 0])
			counts[c]++;
		Say.that(counts);
		var sums = [];
		for (c in [2, 0])
			sums[c] += 0.5;
		Say.that(sums);
		var seen = [];
		for (c in [3, 1])
			seen[c] = true;
		Say.that([for (x in seen) x ? 1 : 0]);
		var grid = [for (y in 0...2) []];
		grid[0][2] = 1;
		grid[1][1] = 2;
		Say.that(grid);
	}
}
