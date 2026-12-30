package twins.told;

import twins.told.Till;
import twins.told.Till.*;

/** The same for functions that have a name, or are kept somewhere before they are given away. */
class Kept {
	static function plusOneOf(q) return q + 1;
	static function halfOf(q) return q * 0.5;
	static function textOf(q) return "" + q;
	static function overOf(q) return q > 1.5;
	static function isOf(q) return q == "a";
	static function notOf(q) return !q;
	static function handedOf(q) return whole(q);
	static function listOf(q) return [q, 1];
	static function floatOf(q) return q + 0.5;

	static function downOf(q) return q > 0 ? downOf(q - 1) : q;
	static function evenOf(q) return q == 0 ? true : oddOf(q - 1);
	static function oddOf(q) return q == 0 ? false : evenOf(q - 1);
	static function givenOn(q) return evenOf(q) ? 1.5 : 2;
	static function throughOf(q) return plusOneOf(q);
	static function mostOf(q) { var r = q; while (r > 9.5) r = r - 1; return r; }

	var kept = 1;

	function new() {}

	function plusOneIn(q) return q + 1;
	function halfIn(q) return q * 0.5;
	function textIn(q) return "" + q;
	function overIn(q) return q > 1.5;
	function isIn(q) return q == "a";
	function notIn(q) return !q;
	function handedIn(q) return whole(q);
	function listIn(q) return [q, 1];
	function floatIn(q) return q + 0.5;

	public static function methods():Void {
		Say.that(told(plusOneOf));
		Say.that(told(halfOf));
		Say.that(told(textOf));
		Say.that(told(overOf));
		Say.that(told(isOf));
		Say.that(told(notOf));
		Say.that(told(handedOf));
		Say.that(told(listOf));
		Say.that(told(floatOf));
		Say.that(told(Kept.plusOneOf));
	}

	public static function methodsOfObjects():Void {
		new Kept().tellAll();
	}

	function tellAll():Void {
		Say.that(told(plusOneIn));
		Say.that(told(halfIn));
		Say.that(told(textIn));
		Say.that(told(overIn));
		Say.that(told(isIn));
		Say.that(told(notIn));
		Say.that(told(handedIn));
		Say.that(told(listIn));
		Say.that(told(floatIn));
		Say.that(told(this.plusOneIn));
		var other = new Kept();
		Say.that(told(other.halfIn));
	}

	public static function localFunctions():Void {
		function plusOneHere(q) return q + 1;
		function halfHere(q) return q * 0.5;
		function textHere(q) return "" + q;
		function overHere(q) return q > 1.5;
		function isHere(q) return q == "a";
		function notHere(q) return !q;
		function handedHere(q) return whole(q);
		function listHere(q) return [q, 1];
		function floatHere(q) return q + 0.5;
		Say.that(told(plusOneHere));
		Say.that(told(halfHere));
		Say.that(told(textHere));
		Say.that(told(overHere));
		Say.that(told(isHere));
		Say.that(told(notHere));
		Say.that(told(handedHere));
		Say.that(told(listHere));
		Say.that(told(floatHere));
	}

	public static function variables():Void {
		var plusOneHere = q -> q + 1;
		var halfHere = q -> q * 0.5;
		var textHere = q -> "" + q;
		var overHere = q -> q > 1.5;
		var isHere = q -> q == "a";
		var notHere = q -> !q;
		var handedHere = q -> whole(q);
		var listHere = q -> [q, 1];
		var floatHere = q -> q + 0.5;
		Say.that(told(plusOneHere));
		Say.that(told(halfHere));
		Say.that(told(textHere));
		Say.that(told(overHere));
		Say.that(told(isHere));
		Say.that(told(notHere));
		Say.that(told(handedHere));
		Say.that(told(listHere));
		Say.that(told(floatHere));
	}

	public static function chosen():Void {
		var isIt = Till.n > 0;
		Say.that(told(isIt ? q -> q + 1 : q -> q + 2));
		Say.that(told((q -> q + 1)));
		Say.that(told({ var k = 1; q -> q + k; }));
		var put:Told = q -> q > 1;
		Say.that(put.said());
		put = q -> "" + q;
		Say.that(put.said());
		var all:Array<Told> = [q -> q + 1, q -> q + "a", q -> !q];
		Say.that([for (one in all) one.said()]);
		var held:{f:Told} = {f: q -> q + 0.5};
		Say.that(held.f.said());
	}

	public static function goingRound():Void {
		Say.that([told(downOf), told(evenOf), told(oddOf), told(givenOn), told(throughOf), told(mostOf)]);
		function down(q) return q > 0.5 ? down(q - 1) : 1;
		Say.that(told(down));
		function again(q) return q == "" ? q : again(q.substr(1));
		Say.that(told(again));
		Say.that([run(downOf), run(throughOf), run(mostOf)]);
	}

	public static function called():Void {
		var k = 2;
		var other = new Kept();
		function here(q) return q * k;
		var kept = q -> q * 0.5;
		Say.that([run(plusOneOf), run(halfOf), run(floatOf), run(textOf), run(overOf), run(listOf), run(notOf)]);
		Say.that([run(other.plusOneIn), run(other.halfIn), run(other.floatIn), run(other.textIn), run(other.overIn), run(other.listIn), run(other.notIn)]);
		Say.that([run(here), run(kept), run(q -> q + k), run(q -> q * 1.5), run(q -> q + 0.5), run(q -> "" + q), run(q -> q > 0.5), run(q -> [q, k]), run(q -> !q)]);
		var sum = 0;
		Say.that(run(q -> { sum += q; return sum; }));
		Say.that(sum);
		Say.that(run(function(q) { for (i in 0...2) q += i; return q; }));
	}
}
