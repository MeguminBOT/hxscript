package twins.renamed;

import twins.renamed.Till.Cents;
import twins.renamed.Till.Amounts as MyAmounts;
import twins.renamed.Till.Named as MyNamed;
import twins.renamed.Till.Two as MyTwo;
import twins.renamed.Till.Of as MyOf;
import twins.renamed.Till.Shown as MyShown;
import twins.renamed.Till.One as MyOne;
import twins.renamed.Till.Maybe as MyMaybe;
import twins.renamed.Till.Deep as MyDeep;
import twins.renamed.Till.Again as MyAgain;

/** Every place a type is written in, with typedefs imported under another name. */
class Alias {
	public static function fields():Void {
		Say.that(new AliasHeld().amounts[1].show());
		Say.that(new AliasHeld().named["k"].show());
		Say.that(new AliasHeld().two.b.show());
		Say.that(new AliasHeld().of[1].show());
		Say.that(new AliasHeld().shown(2.5));
		Say.that(new AliasHeld().one.show());
		Say.that(new AliasHeld().maybe.show());
		Say.that(new AliasHeld().deep[1][0].show());
		Say.that(new AliasHeld().again[1].show());
	}

	public static function inTheConstructor():Void {
		Say.that(new AliasHeld().amountsMade[1].show());
		Say.that(new AliasHeld().namedMade["k"].show());
		Say.that(new AliasHeld().twoMade.b.show());
		Say.that(new AliasHeld().ofMade[1].show());
		Say.that(new AliasHeld().shownMade(2.5));
		Say.that(new AliasHeld().oneMade.show());
		Say.that(new AliasHeld().maybeMade.show());
		Say.that(new AliasHeld().deepMade[1][0].show());
		Say.that(new AliasHeld().againMade[1].show());
	}

	public static function statics():Void {
		Say.that(AliasHeld.amountsKept[1].show());
		Say.that(AliasHeld.namedKept["k"].show());
		Say.that(AliasHeld.twoKept.b.show());
		Say.that(AliasHeld.ofKept[1].show());
		Say.that(AliasHeld.shownKept(2.5));
		Say.that(AliasHeld.oneKept.show());
		Say.that(AliasHeld.maybeKept.show());
		Say.that(AliasHeld.deepKept[1][0].show());
		Say.that(AliasHeld.againKept[1].show());
	}

	public static function assigned():Void {
		Say.that({ var o = new AliasHeld(); o.amounts = [1.5, 2.5]; o.amounts[1].show(); });
		Say.that({ var o = new AliasHeld(); o.named = ["k" => 2.5]; o.named["k"].show(); });
		Say.that({ var o = new AliasHeld(); o.two = {a: 1.5, b: 2.5}; o.two.b.show(); });
		Say.that({ var o = new AliasHeld(); o.of = [1.5, 2.5]; o.of[1].show(); });
		Say.that({ var o = new AliasHeld(); o.shown = v -> v.show(); o.shown(2.5); });
		Say.that({ var o = new AliasHeld(); o.one = 2.5; o.one.show(); });
		Say.that({ var o = new AliasHeld(); o.maybe = 2.5; o.maybe.show(); });
		Say.that({ var o = new AliasHeld(); o.deep = [[1.5], [2.5]]; o.deep[1][0].show(); });
		Say.that({ var o = new AliasHeld(); o.again = [1.5, 2.5]; o.again[1].show(); });
	}

	public static function locals():Void {
		Say.that({ var v:MyAmounts = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:MyNamed = ["k" => 2.5]; v["k"].show(); });
		Say.that({ var v:MyTwo = {a: 1.5, b: 2.5}; v.b.show(); });
		Say.that({ var v:MyOf<Cents> = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:MyShown = v -> v.show(); v(2.5); });
		Say.that({ var v:MyOne = 2.5; v.show(); });
		Say.that({ var v:MyMaybe = 2.5; v.show(); });
		Say.that({ var v:MyDeep = [[1.5], [2.5]]; v[1][0].show(); });
		Say.that({ var v:MyAgain = [1.5, 2.5]; v[1].show(); });
	}

	public static function handedOver():Void {
		Say.that(AliasHeld.takeAmounts([1.5, 2.5]));
		Say.that(AliasHeld.takeNamed(["k" => 2.5]));
		Say.that(AliasHeld.takeTwo({a: 1.5, b: 2.5}));
		Say.that(AliasHeld.takeOf([1.5, 2.5]));
		Say.that(AliasHeld.takeShown(v -> v.show()));
		Say.that(AliasHeld.takeOne(2.5));
		Say.that(AliasHeld.takeMaybe(2.5));
		Say.that(AliasHeld.takeDeep([[1.5], [2.5]]));
		Say.that(AliasHeld.takeAgain([1.5, 2.5]));
	}

	public static function answered():Void {
		Say.that(AliasHeld.giveAmounts()[1].show());
		Say.that(AliasHeld.giveNamed()["k"].show());
		Say.that(AliasHeld.giveTwo().b.show());
		Say.that(AliasHeld.giveOf()[1].show());
		Say.that(AliasHeld.giveShown()(2.5));
		Say.that(AliasHeld.giveOne().show());
		Say.that(AliasHeld.giveMaybe().show());
		Say.that(AliasHeld.giveDeep()[1][0].show());
		Say.that(AliasHeld.giveAgain()[1].show());
	}

	public static function checked():Void {
		Say.that(([1.5, 2.5] : MyAmounts)[1].show());
		Say.that((["k" => 2.5] : MyNamed)["k"].show());
		Say.that(({a: 1.5, b: 2.5} : MyTwo).b.show());
		Say.that(([1.5, 2.5] : MyOf<Cents>)[1].show());
		Say.that((v -> v.show() : MyShown)(2.5));
		Say.that((2.5 : MyOne).show());
		Say.that((2.5 : MyMaybe).show());
		Say.that(([[1.5], [2.5]] : MyDeep)[1][0].show());
		Say.that(([1.5, 2.5] : MyAgain)[1].show());
	}

	public static function inLists():Void {
		Say.that({ var v:Array<MyAmounts> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<MyNamed> = [["k" => 2.5]]; v[0]["k"].show(); });
		Say.that({ var v:Array<MyTwo> = [{a: 1.5, b: 2.5}]; v[0].b.show(); });
		Say.that({ var v:Array<MyOf<Cents>> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<MyShown> = [v -> v.show()]; v[0](2.5); });
		Say.that({ var v:Array<MyOne> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<MyMaybe> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<MyDeep> = [[[1.5], [2.5]]]; v[0][1][0].show(); });
		Say.that({ var v:Array<MyAgain> = [[1.5, 2.5]]; v[0][1].show(); });
	}

	public static function inStructures():Void {
		Say.that({ var v:{x:MyAmounts} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:MyNamed} = {x: ["k" => 2.5]}; v.x["k"].show(); });
		Say.that({ var v:{x:MyTwo} = {x: {a: 1.5, b: 2.5}}; v.x.b.show(); });
		Say.that({ var v:{x:MyOf<Cents>} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:MyShown} = {x: v -> v.show()}; v.x(2.5); });
		Say.that({ var v:{x:MyOne} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:MyMaybe} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:MyDeep} = {x: [[1.5], [2.5]]}; v.x[1][0].show(); });
		Say.that({ var v:{x:MyAgain} = {x: [1.5, 2.5]}; v.x[1].show(); });
	}

	public static function ofFunctions():Void {
		Say.that({ var f:MyAmounts->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:MyNamed->String = v -> v["k"].show(); f(["k" => 2.5]); });
		Say.that({ var f:MyTwo->String = v -> v.b.show(); f({a: 1.5, b: 2.5}); });
		Say.that({ var f:MyOf<Cents>->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:MyShown->String = v -> v(2.5); f(v -> v.show()); });
		Say.that({ var f:MyOne->String = v -> v.show(); f(2.5); });
		Say.that({ var f:MyMaybe->String = v -> v.show(); f(2.5); });
		Say.that({ var f:MyDeep->String = v -> v[1][0].show(); f([[1.5], [2.5]]); });
		Say.that({ var f:MyAgain->String = v -> v[1].show(); f([1.5, 2.5]); });
	}
}

class AliasHeld {
	public var amounts:MyAmounts = [1.5, 2.5];
	public var named:MyNamed = ["k" => 2.5];
	public var two:MyTwo = {a: 1.5, b: 2.5};
	public var of:MyOf<Cents> = [1.5, 2.5];
	public var shown:MyShown = v -> v.show();
	public var one:MyOne = 2.5;
	public var maybe:MyMaybe = 2.5;
	public var deep:MyDeep = [[1.5], [2.5]];
	public var again:MyAgain = [1.5, 2.5];
	public var amountsMade:MyAmounts;
	public var namedMade:MyNamed;
	public var twoMade:MyTwo;
	public var ofMade:MyOf<Cents>;
	public var shownMade:MyShown;
	public var oneMade:MyOne;
	public var maybeMade:MyMaybe;
	public var deepMade:MyDeep;
	public var againMade:MyAgain;
	public static var amountsKept:MyAmounts = [1.5, 2.5];
	public static var namedKept:MyNamed = ["k" => 2.5];
	public static var twoKept:MyTwo = {a: 1.5, b: 2.5};
	public static var ofKept:MyOf<Cents> = [1.5, 2.5];
	public static var shownKept:MyShown = v -> v.show();
	public static var oneKept:MyOne = 2.5;
	public static var maybeKept:MyMaybe = 2.5;
	public static var deepKept:MyDeep = [[1.5], [2.5]];
	public static var againKept:MyAgain = [1.5, 2.5];

	public function new() {
		amountsMade = [1.5, 2.5];
		namedMade = ["k" => 2.5];
		twoMade = {a: 1.5, b: 2.5};
		ofMade = [1.5, 2.5];
		shownMade = v -> v.show();
		oneMade = 2.5;
		maybeMade = 2.5;
		deepMade = [[1.5], [2.5]];
		againMade = [1.5, 2.5];
	}

	public static function takeAmounts(v:MyAmounts):String return v[1].show();
	public static function giveAmounts():MyAmounts return [1.5, 2.5];
	public static function takeNamed(v:MyNamed):String return v["k"].show();
	public static function giveNamed():MyNamed return ["k" => 2.5];
	public static function takeTwo(v:MyTwo):String return v.b.show();
	public static function giveTwo():MyTwo return {a: 1.5, b: 2.5};
	public static function takeOf(v:MyOf<Cents>):String return v[1].show();
	public static function giveOf():MyOf<Cents> return [1.5, 2.5];
	public static function takeShown(v:MyShown):String return v(2.5);
	public static function giveShown():MyShown return v -> v.show();
	public static function takeOne(v:MyOne):String return v.show();
	public static function giveOne():MyOne return 2.5;
	public static function takeMaybe(v:MyMaybe):String return v.show();
	public static function giveMaybe():MyMaybe return 2.5;
	public static function takeDeep(v:MyDeep):String return v[1][0].show();
	public static function giveDeep():MyDeep return [[1.5], [2.5]];
	public static function takeAgain(v:MyAgain):String return v[1].show();
	public static function giveAgain():MyAgain return [1.5, 2.5];
}
