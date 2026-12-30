package twins.gaps;

import twins.gaps.Lent;

/** Lists that are made without saying what they hold, read outside after or before something tells. */
class Learned {
	static var shared = [];
	static var sharedParts = [];

	var own = [];
	var ownText = [];

	public function new() {}

	@:judges(cpp, hl)
	public static function byWhatIsPut():Void {
		Say.that({ var l = []; l.push(1); "" + l[5]; });
		Say.that({ var l = []; l.push(1.5); "" + l[5]; });
		Say.that({ var l = []; l.push("a"); "" + l[5]; });
		Say.that({ var l = []; l.push(true); l[5] ? "yes" : "no"; });
		Say.that({ var l = []; l[2] = 1; "" + l[1] + l[5]; });
		Say.that({ var l = []; l[2] = 1.5; "" + l[1] + l[5]; });
		Say.that({ var l = []; l[2] = "a"; "" + l[1] + l[5]; });
		Say.that({ var l = []; l.unshift(4); "" + l[5]; });
		Say.that({ var l = []; l.insert(0, 4); "" + l[5]; });
		Say.that({ var l = []; var v:Null<Int> = 4; l.push(v); "" + l[5]; });
		Say.that({ var l = []; l.push([1]); "" + l[5]; });
	}

	@:judges(cpp, hl)
	public static function byWhatIsPutLater():Void {
		Say.that({ var l = []; var s = "" + (l[5] + 1); l.push(1); s; });
		Say.that({ var l = []; var s = l[5] ? "yes" : "no"; l.push(true); s; });
		Say.that({ var l = []; var s = l[5] > 1; l.push(1); s; });
		Say.that({ var l = []; var s = l[5] == 0; l.push(1); s; });
		Say.that({ var l = []; var s = l[5] == 0.5; l.push(1); s; });
		Say.that({ var l = []; var s = !l[5]; l.push(true); s; });
		Say.that({ var l = []; var s = 0.5 * l[5]; l.push(1); s; });
	}

	@:judges(cpp, hl)
	public static function byWhoTakesIt():Void {
		Say.that({ var l = []; Lent.take(l); "" + l[5]; });
		Say.that({ var l = []; Lent.putPart(l, 1, 2.5); "" + l[0] + l[5]; });
		Say.that({ var l = []; Lent.putText(l, 1, "x"); "" + l[0] + l[5]; });
		Say.that({ var l = []; Lent.both([1], l); "" + l[3]; });
		Say.that({ var l = []; Lent.both(l, [1.5]); "" + l[3]; });
		Say.that({ var l = []; Lent.both(l, ["a"]); "" + l[3]; });
		Say.that({ var l = []; Lent.at(l, 3); "" + l[3]; });
		Say.that({ var l = []; var m:Array<Int> = l; "" + l[3] + m[3]; });
		Say.that({ var l = []; var o:Row = {cells: l, names: [], parts: [], truths: []}; "" + l[3] + o.cells[3]; });
		Say.that({ var l = []; var b = new Board(); b.cells = l; "" + l[3] + b.cells[3]; });
		Say.that({ var l = []; var f = function(m:Array<Int>):Int return m[2]; "" + f(l) + l[3]; });
	}

	@:judges(cpp, hl)
	public static function byWhatItIsGivenTo():Void {
		Say.that({ var l = []; var v:Int = l[5]; l.push(2); v; });
		Say.that({ var l = []; Lent.takeOne(l[5]); });
		Say.that({ var l = []; var v:Float = l[5]; l.push(2.5); v; });
		Say.that({ var l = []; var v:Array<Int> = [l[5], 1]; v; });
		Say.that({ var l = []; Lent.wholes.indexOf(l[5]); });
	}

	@:judges(cpp, hl)
	public static function ofOneElement():Void {
		Say.that({ var l = [null]; l.push(1); "" + l[5]; });
		Say.that({ var l = [null, 1]; "" + l[5]; });
		Say.that({ var l = [1, null]; "" + l[5]; });
		Say.that({ var l = [null, "a"]; "" + l[5]; });
		Say.that({ var l = [1, 0.5]; "" + l[5]; });
		Say.that({ var l = [0.5, 1]; "" + l[5]; });
	}

	@:judges(cpp, hl)
	public static function ofVariablesOfClasses():Void {
		shared.push(4);
		Say.that("" + shared[5]);
		shared[3] = 1;
		Say.that("" + shared);
		shared.resize(0);
		sharedParts[1] = 0.5;
		Say.that("" + sharedParts + sharedParts[4]);
		sharedParts.resize(0);
		var a = new Learned();
		a.own.push(3);
		Say.that("" + a.own[5]);
		a.own[2] = 5;
		Say.that("" + a.own);
		a.ownText[1] = "x";
		Say.that("" + a.ownText + a.ownText[4]);
	}

	@:judges(cpp, hl)
	public static function ofFunctionsWithoutTypes():Void {
		Say.that("" + wholeAt([1, 2], 5));
		Say.that("" + partAt([1.5, 2], 5));
		Say.that("" + textAt(["a"], 5));
		Say.that("" + putTo([1], 3));
		Say.that("" + sum([1, 2]));
		var f = l -> l[4];
		Say.that("" + f([1]));
		var g = function(l, i) return l[i];
		Say.that("" + g([0.5], 4));
	}

	static function wholeAt(l, i) return l[i];

	static function partAt(l, i) return l[i];

	static function textAt(l, i) return l[i];

	static function putTo(l, i) {
		l[i] = 7;
		return l;
	}

	static function sum(l) {
		var s = 0;
		for (i in 0...5)
			s += l[i];
		return s;
	}
}
