package twins.renamed;

import twins.renamed.Till.Cents;

/** Every place a type is written in, with typedefs of the same module. */
class Own {
	public static function fields():Void {
		Say.that(new OwnHeld().amounts[1].show());
		Say.that(new OwnHeld().named["k"].show());
		Say.that(new OwnHeld().two.b.show());
		Say.that(new OwnHeld().of[1].show());
		Say.that(new OwnHeld().shown(2.5));
		Say.that(new OwnHeld().one.show());
		Say.that(new OwnHeld().maybe.show());
		Say.that(new OwnHeld().deep[1][0].show());
		Say.that(new OwnHeld().again[1].show());
	}

	public static function inTheConstructor():Void {
		Say.that(new OwnHeld().amountsMade[1].show());
		Say.that(new OwnHeld().namedMade["k"].show());
		Say.that(new OwnHeld().twoMade.b.show());
		Say.that(new OwnHeld().ofMade[1].show());
		Say.that(new OwnHeld().shownMade(2.5));
		Say.that(new OwnHeld().oneMade.show());
		Say.that(new OwnHeld().maybeMade.show());
		Say.that(new OwnHeld().deepMade[1][0].show());
		Say.that(new OwnHeld().againMade[1].show());
	}

	public static function statics():Void {
		Say.that(OwnHeld.amountsKept[1].show());
		Say.that(OwnHeld.namedKept["k"].show());
		Say.that(OwnHeld.twoKept.b.show());
		Say.that(OwnHeld.ofKept[1].show());
		Say.that(OwnHeld.shownKept(2.5));
		Say.that(OwnHeld.oneKept.show());
		Say.that(OwnHeld.maybeKept.show());
		Say.that(OwnHeld.deepKept[1][0].show());
		Say.that(OwnHeld.againKept[1].show());
	}

	public static function assigned():Void {
		Say.that({ var o = new OwnHeld(); o.amounts = [1.5, 2.5]; o.amounts[1].show(); });
		Say.that({ var o = new OwnHeld(); o.named = ["k" => 2.5]; o.named["k"].show(); });
		Say.that({ var o = new OwnHeld(); o.two = {a: 1.5, b: 2.5}; o.two.b.show(); });
		Say.that({ var o = new OwnHeld(); o.of = [1.5, 2.5]; o.of[1].show(); });
		Say.that({ var o = new OwnHeld(); o.shown = v -> v.show(); o.shown(2.5); });
		Say.that({ var o = new OwnHeld(); o.one = 2.5; o.one.show(); });
		Say.that({ var o = new OwnHeld(); o.maybe = 2.5; o.maybe.show(); });
		Say.that({ var o = new OwnHeld(); o.deep = [[1.5], [2.5]]; o.deep[1][0].show(); });
		Say.that({ var o = new OwnHeld(); o.again = [1.5, 2.5]; o.again[1].show(); });
	}

	public static function locals():Void {
		Say.that({ var v:OwnAmounts = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:OwnNamed = ["k" => 2.5]; v["k"].show(); });
		Say.that({ var v:OwnTwo = {a: 1.5, b: 2.5}; v.b.show(); });
		Say.that({ var v:OwnOf<Cents> = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:OwnShown = v -> v.show(); v(2.5); });
		Say.that({ var v:OwnOne = 2.5; v.show(); });
		Say.that({ var v:OwnMaybe = 2.5; v.show(); });
		Say.that({ var v:OwnDeep = [[1.5], [2.5]]; v[1][0].show(); });
		Say.that({ var v:OwnAgain = [1.5, 2.5]; v[1].show(); });
	}

	public static function handedOver():Void {
		Say.that(OwnHeld.takeAmounts([1.5, 2.5]));
		Say.that(OwnHeld.takeNamed(["k" => 2.5]));
		Say.that(OwnHeld.takeTwo({a: 1.5, b: 2.5}));
		Say.that(OwnHeld.takeOf([1.5, 2.5]));
		Say.that(OwnHeld.takeShown(v -> v.show()));
		Say.that(OwnHeld.takeOne(2.5));
		Say.that(OwnHeld.takeMaybe(2.5));
		Say.that(OwnHeld.takeDeep([[1.5], [2.5]]));
		Say.that(OwnHeld.takeAgain([1.5, 2.5]));
	}

	public static function answered():Void {
		Say.that(OwnHeld.giveAmounts()[1].show());
		Say.that(OwnHeld.giveNamed()["k"].show());
		Say.that(OwnHeld.giveTwo().b.show());
		Say.that(OwnHeld.giveOf()[1].show());
		Say.that(OwnHeld.giveShown()(2.5));
		Say.that(OwnHeld.giveOne().show());
		Say.that(OwnHeld.giveMaybe().show());
		Say.that(OwnHeld.giveDeep()[1][0].show());
		Say.that(OwnHeld.giveAgain()[1].show());
	}

	public static function checked():Void {
		Say.that(([1.5, 2.5] : OwnAmounts)[1].show());
		Say.that((["k" => 2.5] : OwnNamed)["k"].show());
		Say.that(({a: 1.5, b: 2.5} : OwnTwo).b.show());
		Say.that(([1.5, 2.5] : OwnOf<Cents>)[1].show());
		Say.that((v -> v.show() : OwnShown)(2.5));
		Say.that((2.5 : OwnOne).show());
		Say.that((2.5 : OwnMaybe).show());
		Say.that(([[1.5], [2.5]] : OwnDeep)[1][0].show());
		Say.that(([1.5, 2.5] : OwnAgain)[1].show());
	}

	public static function inLists():Void {
		Say.that({ var v:Array<OwnAmounts> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<OwnNamed> = [["k" => 2.5]]; v[0]["k"].show(); });
		Say.that({ var v:Array<OwnTwo> = [{a: 1.5, b: 2.5}]; v[0].b.show(); });
		Say.that({ var v:Array<OwnOf<Cents>> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<OwnShown> = [v -> v.show()]; v[0](2.5); });
		Say.that({ var v:Array<OwnOne> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<OwnMaybe> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<OwnDeep> = [[[1.5], [2.5]]]; v[0][1][0].show(); });
		Say.that({ var v:Array<OwnAgain> = [[1.5, 2.5]]; v[0][1].show(); });
	}

	public static function inStructures():Void {
		Say.that({ var v:{x:OwnAmounts} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:OwnNamed} = {x: ["k" => 2.5]}; v.x["k"].show(); });
		Say.that({ var v:{x:OwnTwo} = {x: {a: 1.5, b: 2.5}}; v.x.b.show(); });
		Say.that({ var v:{x:OwnOf<Cents>} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:OwnShown} = {x: v -> v.show()}; v.x(2.5); });
		Say.that({ var v:{x:OwnOne} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:OwnMaybe} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:OwnDeep} = {x: [[1.5], [2.5]]}; v.x[1][0].show(); });
		Say.that({ var v:{x:OwnAgain} = {x: [1.5, 2.5]}; v.x[1].show(); });
	}

	public static function ofFunctions():Void {
		Say.that({ var f:OwnAmounts->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:OwnNamed->String = v -> v["k"].show(); f(["k" => 2.5]); });
		Say.that({ var f:OwnTwo->String = v -> v.b.show(); f({a: 1.5, b: 2.5}); });
		Say.that({ var f:OwnOf<Cents>->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:OwnShown->String = v -> v(2.5); f(v -> v.show()); });
		Say.that({ var f:OwnOne->String = v -> v.show(); f(2.5); });
		Say.that({ var f:OwnMaybe->String = v -> v.show(); f(2.5); });
		Say.that({ var f:OwnDeep->String = v -> v[1][0].show(); f([[1.5], [2.5]]); });
		Say.that({ var f:OwnAgain->String = v -> v[1].show(); f([1.5, 2.5]); });
	}
}

typedef OwnAmounts = Array<Cents>;
typedef OwnNamed = Map<String, Cents>;
typedef OwnTwo = {a:Cents, b:Cents};
typedef OwnOf<T> = Array<T>;
typedef OwnShown = Cents->String;
typedef OwnOne = Cents;
typedef OwnMaybe = Null<Cents>;
typedef OwnDeep = Array<Array<Cents>>;
typedef OwnAgain = OwnAmounts;

class OwnHeld {
	public var amounts:OwnAmounts = [1.5, 2.5];
	public var named:OwnNamed = ["k" => 2.5];
	public var two:OwnTwo = {a: 1.5, b: 2.5};
	public var of:OwnOf<Cents> = [1.5, 2.5];
	public var shown:OwnShown = v -> v.show();
	public var one:OwnOne = 2.5;
	public var maybe:OwnMaybe = 2.5;
	public var deep:OwnDeep = [[1.5], [2.5]];
	public var again:OwnAgain = [1.5, 2.5];
	public var amountsMade:OwnAmounts;
	public var namedMade:OwnNamed;
	public var twoMade:OwnTwo;
	public var ofMade:OwnOf<Cents>;
	public var shownMade:OwnShown;
	public var oneMade:OwnOne;
	public var maybeMade:OwnMaybe;
	public var deepMade:OwnDeep;
	public var againMade:OwnAgain;
	public static var amountsKept:OwnAmounts = [1.5, 2.5];
	public static var namedKept:OwnNamed = ["k" => 2.5];
	public static var twoKept:OwnTwo = {a: 1.5, b: 2.5};
	public static var ofKept:OwnOf<Cents> = [1.5, 2.5];
	public static var shownKept:OwnShown = v -> v.show();
	public static var oneKept:OwnOne = 2.5;
	public static var maybeKept:OwnMaybe = 2.5;
	public static var deepKept:OwnDeep = [[1.5], [2.5]];
	public static var againKept:OwnAgain = [1.5, 2.5];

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

	public static function takeAmounts(v:OwnAmounts):String return v[1].show();
	public static function giveAmounts():OwnAmounts return [1.5, 2.5];
	public static function takeNamed(v:OwnNamed):String return v["k"].show();
	public static function giveNamed():OwnNamed return ["k" => 2.5];
	public static function takeTwo(v:OwnTwo):String return v.b.show();
	public static function giveTwo():OwnTwo return {a: 1.5, b: 2.5};
	public static function takeOf(v:OwnOf<Cents>):String return v[1].show();
	public static function giveOf():OwnOf<Cents> return [1.5, 2.5];
	public static function takeShown(v:OwnShown):String return v(2.5);
	public static function giveShown():OwnShown return v -> v.show();
	public static function takeOne(v:OwnOne):String return v.show();
	public static function giveOne():OwnOne return 2.5;
	public static function takeMaybe(v:OwnMaybe):String return v.show();
	public static function giveMaybe():OwnMaybe return 2.5;
	public static function takeDeep(v:OwnDeep):String return v[1][0].show();
	public static function giveDeep():OwnDeep return [[1.5], [2.5]];
	public static function takeAgain(v:OwnAgain):String return v[1].show();
	public static function giveAgain():OwnAgain return [1.5, 2.5];
}
