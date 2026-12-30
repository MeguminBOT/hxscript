package twins.gaps;

import twins.gaps.Lent;

/** What is read where a list ends, or before it begins. */
class Reads {
	@:judges(cpp, hl)
	public static function ofWrittenTypes():Void {
		var a:Array<Int> = [1, 2];
		var b:Array<Float> = [1.5];
		var c:Array<Bool> = [true];
		var d:Array<String> = ["a"];
		var e:Array<Null<Int>> = [1];
		var f:Array<Dynamic> = [1];
		var g:Array<UInt> = [1];
		var h:Array<Array<Int>> = [[1]];
		Say.that(a[5]);
		Say.that(a[2]);
		Say.that(a[-1]);
		Say.that(b[5]);
		Say.that(c[5] ? 1 : 0);
		Say.that(d[5]);
		Say.that(e[5]);
		Say.that(f[5]);
		Say.that(g[5]);
		Say.that(h[5]);
		Say.that(h[0][5]);
	}

	@:judges(cpp, hl)
	public static function ofGuessedTypes():Void {
		var a = [1, 2];
		var b = [1.5, 2];
		var c = [true];
		var d = ["a"];
		var e = [1, null];
		var f = [for (i in 0...3) i];
		var g = [for (i in 0...3) i * 0.5];
		var h = [for (i in 0...3) i > 1];
		var i = [for (i in 0...3) "" + i];
		Say.that(a[5]);
		Say.that(b[5]);
		Say.that(c[5] ? 1 : 0);
		Say.that(d[5]);
		Say.that(e[5]);
		Say.that(f[5]);
		Say.that(g[5]);
		Say.that(h[5] ? 1 : 0);
		Say.that(i[5]);
	}

	@:judges(cpp, hl)
	public static function andReckonedWith():Void {
		var a = [3, 4];
		var b = [1.5];
		var c = [true];
		Say.that(a[7] + 1);
		Say.that(1 - a[7]);
		Say.that(a[7] * 2);
		Say.that(b[7] + 1);
		Say.that(b[7] * a[9]);
		Say.that(a[7] == 0);
		Say.that(a[7] < 1);
		Say.that(a[7] > -1);
		Say.that(b[7] <= 0);
		Say.that(!c[7]);
		Say.that(c[7] || true);
		Say.that(c[7] && true);
		Say.that(c[7] == false);
		Say.that(-a[7]);
		Say.that(~a[7]);
		Say.that(a[7] | 6);
		Say.that(a[a[7]]);
		Say.that(Math.max(b[4], 1));
		Say.that("" + a[7] + b[7]);
		Say.that('${a[7]} ${b[7]}');
	}

	@:judges(cpp, hl)
	public static function andKept():Void {
		var a = [1];
		var b = [1.5];
		var x = a[5];
		var y:Null<Int> = a[5];
		var z:Dynamic = a[5];
		var w:Int = a[5];
		var v = b[5];
		Say.that(x);
		Say.that(y);
		Say.that(y == null);
		Say.that(z);
		Say.that(w);
		Say.that(v);
		x += 2;
		Say.that(x);
		var o = {n: a[3], f: b[3]};
		Say.that(o);
		Say.that([a[3], 7]);
		Say.that(["k" => a[3]].get("k"));
		var f = () -> a[9];
		Say.that(f());
		Say.that(a[9] is Int);
		Say.that(Std.string(a[9]));
		Say.that(Std.string(b[9]));
	}

	@:judges(cpp, hl)
	public static function andChosenBy():Void {
		var a = [3];
		var c = [true];
		Say.that(switch (a[9]) { case 0: "zero"; case 3: "three"; case _: "other"; });
		Say.that(switch (a[0]) { case 0: "zero"; case 3: "three"; case _: "other"; });
		Say.that(c[9] ? "yes" : "no");
		Say.that(if (c[9]) "yes" else "no");
		Say.that(a[9] == 0 ? "zero" : "more");
		var n = 0;
		while (c[n]) n++;
		Say.that(n);
		do n++ while (c[n]);
		Say.that(n);
	}

	@:judges(cpp, hl)
	public static function ofAnotherModule():Void {
		Say.that(Lent.wholes[5]);
		Say.that(Lent.parts[5]);
		Say.that(Lent.truths[5] ? 1 : 0);
		Say.that(Lent.texts[5]);
		Say.that(Lent.maybes[5]);
		Say.that(Lent.loose[5]);
		Say.that(Lent.guessed[5]);
		Say.that(Lent.made()[5]);
		Say.that(Lent.guess()[5]);
		Say.that(Lent.none()[0]);
		Say.that(Lent.noParts()[0]);
		Say.that(Lent.noTexts()[0]);
	}

	@:judges(cpp, hl)
	public static function inAnotherModule():Void {
		Say.that(Lent.at([1], 5));
		Say.that(Lent.at([], 0));
		Say.that(Lent.partAt([1.5], 5));
		Say.that(Lent.partAt([], 0));
		Say.that(Lent.truthAt([true], 5) ? 1 : 0);
		Say.that(Lent.truthAt([], 0) ? 1 : 0);
		Say.that(Lent.textAt(["a"], 5));
		Say.that(Lent.maybeAt([1], 5));
		Say.that(Lent.anyAt(["a"], 5));
		Say.that(Lent.openAt([1, 2], 5));
		Say.that(Lent.more(1, 2));
	}

	@:judges(cpp, hl)
	public static function byTypeParameters():Void {
		var maybe:Null<Int> = 1;
		Say.that(Lent.listOf("a")[5]);
		Say.that(Lent.listOf(maybe)[5]);
		Say.that(Lent.like(["a"])[5]);
		Say.that(Lent.like([maybe])[5]);
		var a:Array<Int> = Lent.empty();
		var b:Array<Float> = Lent.empty();
		var c:Array<String> = Lent.empty();
		Say.that(a[5]);
		Say.that(b[5]);
		Say.that(c[5]);
	}

	@:judges(cpp, hl)
	public static function ofCopies():Void {
		var a = [1, 2, 3];
		var b = [1.5, 2.5];
		Say.that(a.copy()[5]);
		Say.that(a.concat([4])[9]);
		Say.that(a.slice(1)[5]);
		Say.that(a.splice(0, 1)[5]);
		Say.that(a.filter(x -> x > 2)[5]);
		Say.that(a.map(x -> x * 2)[5]);
		Say.that(a.map(x -> x * 0.5)[5]);
		Say.that(a.map(x -> "" + x)[5]);
		Say.that(a.map(function(x:Int):Int return x)[5]);
		Say.that(b.map(x -> x + 1)[5]);
		Say.that(b.map(x -> Std.int(x))[5]);
		Say.that(b.copy()[5]);
		Say.that("1 2".split(" ")[5]);
		Say.that("1 2".split(" ").map(Std.parseInt)[5]);
		Say.that("1 2".split(" ").map(Std.parseFloat)[5]);
		Say.that([for (x in ["1"]) Std.parseInt(x)][5]);
		Say.that(Lambda.map([1], x -> x + 1)[5]);
	}

	@:judges(cpp, hl)
	public static function ofChoices():Void {
		var yes = Lent.wholes.length > 0;
		var a = yes ? [1, 2] : null;
		var b = switch (Lent.wholes.length) { case 0: [1]; case _: [2, 3]; };
		var c = try [1, 2] catch (e:Dynamic) [3];
		var d = if (yes) [1.5] else [2.5];
		var e = {
			var inner = [1];
			inner;
		};
		var f = null;
		f = [1];
		var g;
		g = [1.5];
		Say.that(a[5]);
		Say.that(b[5]);
		Say.that(c[5]);
		Say.that(d[5]);
		Say.that(e[5]);
		Say.that(f[5]);
		Say.that(g[5]);
		Say.that((yes ? [1] : [2])[5]);
		Say.that([[1], [2]][1][5]);
	}

	@:judges(cpp, hl)
	public static function insideOthers():Void {
		var rows = [[1, 2], [3]];
		var maps = ["a" => [1], "b" => [2]];
		var deep = {list: [1.5], more: {list: [1]}};
		Say.that(rows[1][5]);
		for (row in rows)
			Say.that(row[3]);
		Say.that([for (row in rows) row[1]]);
		Say.that(maps["a"][5]);
		Say.that(maps.get("b")[5]);
		for (key => list in maps)
			Say.that(list[4]);
		Say.that(deep.list[5]);
		Say.that(deep.more.list[5]);
		Say.that([for (i in 0...3) [for (j in 0...2) i * j]][2][5]);
	}

	@:judges(cpp, hl)
	public static function ofObjects():Void {
		var b = new Board();
		Say.that(b.cells[5]);
		Say.that(b.rows[1][5]);
		Say.that(b.parts[0]);
		Say.that(b.truths[0] ? 1 : 0);
		Say.that(b.names[0]);
		Say.that(b.row.cells[5]);
		Say.that(b.row.names[5]);
		Say.that(b.row.parts[5]);
		Say.that(b.row.truths[5] ? 1 : 0);
		Say.that(b.sum(5));
		Say.that(b.first());
		Say.that(Board.last[3]);
		b.next = b;
		Say.that(b.next.next.cells[5]);
		Say.that(b?.next?.cells[5]);
	}

	@:judges(cpp, hl)
	public static function ofTypeParametersOfClasses():Void {
		var c = new Shelf<String>();
		Say.that(c.list[5]);
		Say.that(c.put(2, "x").list);
	}

	/** Haxe answers null here on hxcpp, where a list made by a function with type parameters can hold anything. */
	@:judges(hl)
	public static function ofNumbersInTypeParameters():Void {
		Say.that(Lent.listOf(1)[5]);
		Say.that(Lent.listOf(1.5)[5]);
		Say.that(Lent.like([1])[5]);
		Say.that(Lent.like([1.5])[5]);
		Say.that(Lambda.array(["a" => 1])[5]);
		var a = new Shelf<Int>();
		var b = new Shelf<Float>();
		a.list.push(1);
		Say.that(a.list[5]);
		Say.that(b.list[5]);
	}

	/** Haxe leaves null in the gap here on hxcpp, for the same reason. */
	@:judges(hl)
	public static function writtenThroughTypeParameters():Void {
		var a = new Shelf<Int>();
		var b = new Shelf<Float>();
		a.list.push(1);
		Say.that(a.put(3, 4).list);
		Say.that(b.put(2, 0.5).list);
	}

	@:judges(cpp, hl)
	public static function ofMaybesInTypeParameters():Void {
		var a = new Shelf<Null<Int>>();
		Say.that(a.list[5]);
		Say.that(a.put(2, 5).list);
	}

	@:judges(cpp, hl)
	public static function ofNamedTypes():Void {
		var a:Array<Whole> = [1];
		var b:Parts = [1.5];
		var c:Array<Maybe> = [1];
		Say.that(a[5]);
		Say.that(b[5]);
		Say.that(c[5]);
		a[3] = 2;
		b[3] = 2.5;
		c[3] = 2;
		Say.that(a);
		Say.that(b);
		Say.that(c);
	}
}
