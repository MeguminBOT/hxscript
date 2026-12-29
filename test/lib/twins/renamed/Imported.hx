package twins.renamed;

import twins.renamed.Till;

/** Every place a type is written in, with typedefs of another module. */
class Imported {
	public static function fields():Void {
		Say.that(new ImportedHeld().amounts[1].show());
		Say.that(new ImportedHeld().named["k"].show());
		Say.that(new ImportedHeld().two.b.show());
		Say.that(new ImportedHeld().of[1].show());
		Say.that(new ImportedHeld().shown(2.5));
		Say.that(new ImportedHeld().one.show());
		Say.that(new ImportedHeld().maybe.show());
		Say.that(new ImportedHeld().deep[1][0].show());
		Say.that(new ImportedHeld().again[1].show());
	}

	public static function inTheConstructor():Void {
		Say.that(new ImportedHeld().amountsMade[1].show());
		Say.that(new ImportedHeld().namedMade["k"].show());
		Say.that(new ImportedHeld().twoMade.b.show());
		Say.that(new ImportedHeld().ofMade[1].show());
		Say.that(new ImportedHeld().shownMade(2.5));
		Say.that(new ImportedHeld().oneMade.show());
		Say.that(new ImportedHeld().maybeMade.show());
		Say.that(new ImportedHeld().deepMade[1][0].show());
		Say.that(new ImportedHeld().againMade[1].show());
	}

	public static function statics():Void {
		Say.that(ImportedHeld.amountsKept[1].show());
		Say.that(ImportedHeld.namedKept["k"].show());
		Say.that(ImportedHeld.twoKept.b.show());
		Say.that(ImportedHeld.ofKept[1].show());
		Say.that(ImportedHeld.shownKept(2.5));
		Say.that(ImportedHeld.oneKept.show());
		Say.that(ImportedHeld.maybeKept.show());
		Say.that(ImportedHeld.deepKept[1][0].show());
		Say.that(ImportedHeld.againKept[1].show());
	}

	public static function assigned():Void {
		Say.that({ var o = new ImportedHeld(); o.amounts = [1.5, 2.5]; o.amounts[1].show(); });
		Say.that({ var o = new ImportedHeld(); o.named = ["k" => 2.5]; o.named["k"].show(); });
		Say.that({ var o = new ImportedHeld(); o.two = {a: 1.5, b: 2.5}; o.two.b.show(); });
		Say.that({ var o = new ImportedHeld(); o.of = [1.5, 2.5]; o.of[1].show(); });
		Say.that({ var o = new ImportedHeld(); o.shown = v -> v.show(); o.shown(2.5); });
		Say.that({ var o = new ImportedHeld(); o.one = 2.5; o.one.show(); });
		Say.that({ var o = new ImportedHeld(); o.maybe = 2.5; o.maybe.show(); });
		Say.that({ var o = new ImportedHeld(); o.deep = [[1.5], [2.5]]; o.deep[1][0].show(); });
		Say.that({ var o = new ImportedHeld(); o.again = [1.5, 2.5]; o.again[1].show(); });
	}

	public static function locals():Void {
		Say.that({ var v:Amounts = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:Named = ["k" => 2.5]; v["k"].show(); });
		Say.that({ var v:Two = {a: 1.5, b: 2.5}; v.b.show(); });
		Say.that({ var v:Of<Cents> = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:Shown = v -> v.show(); v(2.5); });
		Say.that({ var v:One = 2.5; v.show(); });
		Say.that({ var v:Maybe = 2.5; v.show(); });
		Say.that({ var v:Deep = [[1.5], [2.5]]; v[1][0].show(); });
		Say.that({ var v:Again = [1.5, 2.5]; v[1].show(); });
	}

	public static function handedOver():Void {
		Say.that(ImportedHeld.takeAmounts([1.5, 2.5]));
		Say.that(ImportedHeld.takeNamed(["k" => 2.5]));
		Say.that(ImportedHeld.takeTwo({a: 1.5, b: 2.5}));
		Say.that(ImportedHeld.takeOf([1.5, 2.5]));
		Say.that(ImportedHeld.takeShown(v -> v.show()));
		Say.that(ImportedHeld.takeOne(2.5));
		Say.that(ImportedHeld.takeMaybe(2.5));
		Say.that(ImportedHeld.takeDeep([[1.5], [2.5]]));
		Say.that(ImportedHeld.takeAgain([1.5, 2.5]));
	}

	public static function answered():Void {
		Say.that(ImportedHeld.giveAmounts()[1].show());
		Say.that(ImportedHeld.giveNamed()["k"].show());
		Say.that(ImportedHeld.giveTwo().b.show());
		Say.that(ImportedHeld.giveOf()[1].show());
		Say.that(ImportedHeld.giveShown()(2.5));
		Say.that(ImportedHeld.giveOne().show());
		Say.that(ImportedHeld.giveMaybe().show());
		Say.that(ImportedHeld.giveDeep()[1][0].show());
		Say.that(ImportedHeld.giveAgain()[1].show());
	}

	public static function checked():Void {
		Say.that(([1.5, 2.5] : Amounts)[1].show());
		Say.that((["k" => 2.5] : Named)["k"].show());
		Say.that(({a: 1.5, b: 2.5} : Two).b.show());
		Say.that(([1.5, 2.5] : Of<Cents>)[1].show());
		Say.that((v -> v.show() : Shown)(2.5));
		Say.that((2.5 : One).show());
		Say.that((2.5 : Maybe).show());
		Say.that(([[1.5], [2.5]] : Deep)[1][0].show());
		Say.that(([1.5, 2.5] : Again)[1].show());
	}

	public static function inLists():Void {
		Say.that({ var v:Array<Amounts> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<Named> = [["k" => 2.5]]; v[0]["k"].show(); });
		Say.that({ var v:Array<Two> = [{a: 1.5, b: 2.5}]; v[0].b.show(); });
		Say.that({ var v:Array<Of<Cents>> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<Shown> = [v -> v.show()]; v[0](2.5); });
		Say.that({ var v:Array<One> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<Maybe> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<Deep> = [[[1.5], [2.5]]]; v[0][1][0].show(); });
		Say.that({ var v:Array<Again> = [[1.5, 2.5]]; v[0][1].show(); });
	}

	public static function inStructures():Void {
		Say.that({ var v:{x:Amounts} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:Named} = {x: ["k" => 2.5]}; v.x["k"].show(); });
		Say.that({ var v:{x:Two} = {x: {a: 1.5, b: 2.5}}; v.x.b.show(); });
		Say.that({ var v:{x:Of<Cents>} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:Shown} = {x: v -> v.show()}; v.x(2.5); });
		Say.that({ var v:{x:One} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:Maybe} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:Deep} = {x: [[1.5], [2.5]]}; v.x[1][0].show(); });
		Say.that({ var v:{x:Again} = {x: [1.5, 2.5]}; v.x[1].show(); });
	}

	public static function ofFunctions():Void {
		Say.that({ var f:Amounts->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:Named->String = v -> v["k"].show(); f(["k" => 2.5]); });
		Say.that({ var f:Two->String = v -> v.b.show(); f({a: 1.5, b: 2.5}); });
		Say.that({ var f:Of<Cents>->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:Shown->String = v -> v(2.5); f(v -> v.show()); });
		Say.that({ var f:One->String = v -> v.show(); f(2.5); });
		Say.that({ var f:Maybe->String = v -> v.show(); f(2.5); });
		Say.that({ var f:Deep->String = v -> v[1][0].show(); f([[1.5], [2.5]]); });
		Say.that({ var f:Again->String = v -> v[1].show(); f([1.5, 2.5]); });
	}
}

class ImportedHeld {
	public var amounts:Amounts = [1.5, 2.5];
	public var named:Named = ["k" => 2.5];
	public var two:Two = {a: 1.5, b: 2.5};
	public var of:Of<Cents> = [1.5, 2.5];
	public var shown:Shown = v -> v.show();
	public var one:One = 2.5;
	public var maybe:Maybe = 2.5;
	public var deep:Deep = [[1.5], [2.5]];
	public var again:Again = [1.5, 2.5];
	public var amountsMade:Amounts;
	public var namedMade:Named;
	public var twoMade:Two;
	public var ofMade:Of<Cents>;
	public var shownMade:Shown;
	public var oneMade:One;
	public var maybeMade:Maybe;
	public var deepMade:Deep;
	public var againMade:Again;
	public static var amountsKept:Amounts = [1.5, 2.5];
	public static var namedKept:Named = ["k" => 2.5];
	public static var twoKept:Two = {a: 1.5, b: 2.5};
	public static var ofKept:Of<Cents> = [1.5, 2.5];
	public static var shownKept:Shown = v -> v.show();
	public static var oneKept:One = 2.5;
	public static var maybeKept:Maybe = 2.5;
	public static var deepKept:Deep = [[1.5], [2.5]];
	public static var againKept:Again = [1.5, 2.5];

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

	public static function takeAmounts(v:Amounts):String return v[1].show();
	public static function giveAmounts():Amounts return [1.5, 2.5];
	public static function takeNamed(v:Named):String return v["k"].show();
	public static function giveNamed():Named return ["k" => 2.5];
	public static function takeTwo(v:Two):String return v.b.show();
	public static function giveTwo():Two return {a: 1.5, b: 2.5};
	public static function takeOf(v:Of<Cents>):String return v[1].show();
	public static function giveOf():Of<Cents> return [1.5, 2.5];
	public static function takeShown(v:Shown):String return v(2.5);
	public static function giveShown():Shown return v -> v.show();
	public static function takeOne(v:One):String return v.show();
	public static function giveOne():One return 2.5;
	public static function takeMaybe(v:Maybe):String return v.show();
	public static function giveMaybe():Maybe return 2.5;
	public static function takeDeep(v:Deep):String return v[1][0].show();
	public static function giveDeep():Deep return [[1.5], [2.5]];
	public static function takeAgain(v:Again):String return v[1].show();
	public static function giveAgain():Again return [1.5, 2.5];
}
