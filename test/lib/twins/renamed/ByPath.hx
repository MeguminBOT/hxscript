package twins.renamed;

/** Every place a type is written in, with typedefs written with their whole path. */
class ByPath {
	public static function fields():Void {
		Say.that(new ByPathHeld().amounts[1].show());
		Say.that(new ByPathHeld().named["k"].show());
		Say.that(new ByPathHeld().two.b.show());
		Say.that(new ByPathHeld().of[1].show());
		Say.that(new ByPathHeld().shown(2.5));
		Say.that(new ByPathHeld().one.show());
		Say.that(new ByPathHeld().maybe.show());
		Say.that(new ByPathHeld().deep[1][0].show());
		Say.that(new ByPathHeld().again[1].show());
	}

	public static function inTheConstructor():Void {
		Say.that(new ByPathHeld().amountsMade[1].show());
		Say.that(new ByPathHeld().namedMade["k"].show());
		Say.that(new ByPathHeld().twoMade.b.show());
		Say.that(new ByPathHeld().ofMade[1].show());
		Say.that(new ByPathHeld().shownMade(2.5));
		Say.that(new ByPathHeld().oneMade.show());
		Say.that(new ByPathHeld().maybeMade.show());
		Say.that(new ByPathHeld().deepMade[1][0].show());
		Say.that(new ByPathHeld().againMade[1].show());
	}

	public static function statics():Void {
		Say.that(ByPathHeld.amountsKept[1].show());
		Say.that(ByPathHeld.namedKept["k"].show());
		Say.that(ByPathHeld.twoKept.b.show());
		Say.that(ByPathHeld.ofKept[1].show());
		Say.that(ByPathHeld.shownKept(2.5));
		Say.that(ByPathHeld.oneKept.show());
		Say.that(ByPathHeld.maybeKept.show());
		Say.that(ByPathHeld.deepKept[1][0].show());
		Say.that(ByPathHeld.againKept[1].show());
	}

	public static function assigned():Void {
		Say.that({ var o = new ByPathHeld(); o.amounts = [1.5, 2.5]; o.amounts[1].show(); });
		Say.that({ var o = new ByPathHeld(); o.named = ["k" => 2.5]; o.named["k"].show(); });
		Say.that({ var o = new ByPathHeld(); o.two = {a: 1.5, b: 2.5}; o.two.b.show(); });
		Say.that({ var o = new ByPathHeld(); o.of = [1.5, 2.5]; o.of[1].show(); });
		Say.that({ var o = new ByPathHeld(); o.shown = v -> v.show(); o.shown(2.5); });
		Say.that({ var o = new ByPathHeld(); o.one = 2.5; o.one.show(); });
		Say.that({ var o = new ByPathHeld(); o.maybe = 2.5; o.maybe.show(); });
		Say.that({ var o = new ByPathHeld(); o.deep = [[1.5], [2.5]]; o.deep[1][0].show(); });
		Say.that({ var o = new ByPathHeld(); o.again = [1.5, 2.5]; o.again[1].show(); });
	}

	public static function locals():Void {
		Say.that({ var v:twins.renamed.Till.Amounts = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:twins.renamed.Till.Named = ["k" => 2.5]; v["k"].show(); });
		Say.that({ var v:twins.renamed.Till.Two = {a: 1.5, b: 2.5}; v.b.show(); });
		Say.that({ var v:twins.renamed.Till.Of<twins.renamed.Till.Cents> = [1.5, 2.5]; v[1].show(); });
		Say.that({ var v:twins.renamed.Till.Shown = v -> v.show(); v(2.5); });
		Say.that({ var v:twins.renamed.Till.One = 2.5; v.show(); });
		Say.that({ var v:twins.renamed.Till.Maybe = 2.5; v.show(); });
		Say.that({ var v:twins.renamed.Till.Deep = [[1.5], [2.5]]; v[1][0].show(); });
		Say.that({ var v:twins.renamed.Till.Again = [1.5, 2.5]; v[1].show(); });
	}

	public static function handedOver():Void {
		Say.that(ByPathHeld.takeAmounts([1.5, 2.5]));
		Say.that(ByPathHeld.takeNamed(["k" => 2.5]));
		Say.that(ByPathHeld.takeTwo({a: 1.5, b: 2.5}));
		Say.that(ByPathHeld.takeOf([1.5, 2.5]));
		Say.that(ByPathHeld.takeShown(v -> v.show()));
		Say.that(ByPathHeld.takeOne(2.5));
		Say.that(ByPathHeld.takeMaybe(2.5));
		Say.that(ByPathHeld.takeDeep([[1.5], [2.5]]));
		Say.that(ByPathHeld.takeAgain([1.5, 2.5]));
	}

	public static function answered():Void {
		Say.that(ByPathHeld.giveAmounts()[1].show());
		Say.that(ByPathHeld.giveNamed()["k"].show());
		Say.that(ByPathHeld.giveTwo().b.show());
		Say.that(ByPathHeld.giveOf()[1].show());
		Say.that(ByPathHeld.giveShown()(2.5));
		Say.that(ByPathHeld.giveOne().show());
		Say.that(ByPathHeld.giveMaybe().show());
		Say.that(ByPathHeld.giveDeep()[1][0].show());
		Say.that(ByPathHeld.giveAgain()[1].show());
	}

	public static function checked():Void {
		Say.that(([1.5, 2.5] : twins.renamed.Till.Amounts)[1].show());
		Say.that((["k" => 2.5] : twins.renamed.Till.Named)["k"].show());
		Say.that(({a: 1.5, b: 2.5} : twins.renamed.Till.Two).b.show());
		Say.that(([1.5, 2.5] : twins.renamed.Till.Of<twins.renamed.Till.Cents>)[1].show());
		Say.that((v -> v.show() : twins.renamed.Till.Shown)(2.5));
		Say.that((2.5 : twins.renamed.Till.One).show());
		Say.that((2.5 : twins.renamed.Till.Maybe).show());
		Say.that(([[1.5], [2.5]] : twins.renamed.Till.Deep)[1][0].show());
		Say.that(([1.5, 2.5] : twins.renamed.Till.Again)[1].show());
	}

	public static function inLists():Void {
		Say.that({ var v:Array<twins.renamed.Till.Amounts> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Named> = [["k" => 2.5]]; v[0]["k"].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Two> = [{a: 1.5, b: 2.5}]; v[0].b.show(); });
		Say.that({ var v:Array<twins.renamed.Till.Of<twins.renamed.Till.Cents>> = [[1.5, 2.5]]; v[0][1].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Shown> = [v -> v.show()]; v[0](2.5); });
		Say.that({ var v:Array<twins.renamed.Till.One> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Maybe> = [2.5]; v[0].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Deep> = [[[1.5], [2.5]]]; v[0][1][0].show(); });
		Say.that({ var v:Array<twins.renamed.Till.Again> = [[1.5, 2.5]]; v[0][1].show(); });
	}

	public static function inStructures():Void {
		Say.that({ var v:{x:twins.renamed.Till.Amounts} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:twins.renamed.Till.Named} = {x: ["k" => 2.5]}; v.x["k"].show(); });
		Say.that({ var v:{x:twins.renamed.Till.Two} = {x: {a: 1.5, b: 2.5}}; v.x.b.show(); });
		Say.that({ var v:{x:twins.renamed.Till.Of<twins.renamed.Till.Cents>} = {x: [1.5, 2.5]}; v.x[1].show(); });
		Say.that({ var v:{x:twins.renamed.Till.Shown} = {x: v -> v.show()}; v.x(2.5); });
		Say.that({ var v:{x:twins.renamed.Till.One} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:twins.renamed.Till.Maybe} = {x: 2.5}; v.x.show(); });
		Say.that({ var v:{x:twins.renamed.Till.Deep} = {x: [[1.5], [2.5]]}; v.x[1][0].show(); });
		Say.that({ var v:{x:twins.renamed.Till.Again} = {x: [1.5, 2.5]}; v.x[1].show(); });
	}

	public static function ofFunctions():Void {
		Say.that({ var f:twins.renamed.Till.Amounts->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:twins.renamed.Till.Named->String = v -> v["k"].show(); f(["k" => 2.5]); });
		Say.that({ var f:twins.renamed.Till.Two->String = v -> v.b.show(); f({a: 1.5, b: 2.5}); });
		Say.that({ var f:twins.renamed.Till.Of<twins.renamed.Till.Cents>->String = v -> v[1].show(); f([1.5, 2.5]); });
		Say.that({ var f:twins.renamed.Till.Shown->String = v -> v(2.5); f(v -> v.show()); });
		Say.that({ var f:twins.renamed.Till.One->String = v -> v.show(); f(2.5); });
		Say.that({ var f:twins.renamed.Till.Maybe->String = v -> v.show(); f(2.5); });
		Say.that({ var f:twins.renamed.Till.Deep->String = v -> v[1][0].show(); f([[1.5], [2.5]]); });
		Say.that({ var f:twins.renamed.Till.Again->String = v -> v[1].show(); f([1.5, 2.5]); });
	}
}

class ByPathHeld {
	public var amounts:twins.renamed.Till.Amounts = [1.5, 2.5];
	public var named:twins.renamed.Till.Named = ["k" => 2.5];
	public var two:twins.renamed.Till.Two = {a: 1.5, b: 2.5};
	public var of:twins.renamed.Till.Of<twins.renamed.Till.Cents> = [1.5, 2.5];
	public var shown:twins.renamed.Till.Shown = v -> v.show();
	public var one:twins.renamed.Till.One = 2.5;
	public var maybe:twins.renamed.Till.Maybe = 2.5;
	public var deep:twins.renamed.Till.Deep = [[1.5], [2.5]];
	public var again:twins.renamed.Till.Again = [1.5, 2.5];
	public var amountsMade:twins.renamed.Till.Amounts;
	public var namedMade:twins.renamed.Till.Named;
	public var twoMade:twins.renamed.Till.Two;
	public var ofMade:twins.renamed.Till.Of<twins.renamed.Till.Cents>;
	public var shownMade:twins.renamed.Till.Shown;
	public var oneMade:twins.renamed.Till.One;
	public var maybeMade:twins.renamed.Till.Maybe;
	public var deepMade:twins.renamed.Till.Deep;
	public var againMade:twins.renamed.Till.Again;
	public static var amountsKept:twins.renamed.Till.Amounts = [1.5, 2.5];
	public static var namedKept:twins.renamed.Till.Named = ["k" => 2.5];
	public static var twoKept:twins.renamed.Till.Two = {a: 1.5, b: 2.5};
	public static var ofKept:twins.renamed.Till.Of<twins.renamed.Till.Cents> = [1.5, 2.5];
	public static var shownKept:twins.renamed.Till.Shown = v -> v.show();
	public static var oneKept:twins.renamed.Till.One = 2.5;
	public static var maybeKept:twins.renamed.Till.Maybe = 2.5;
	public static var deepKept:twins.renamed.Till.Deep = [[1.5], [2.5]];
	public static var againKept:twins.renamed.Till.Again = [1.5, 2.5];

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

	public static function takeAmounts(v:twins.renamed.Till.Amounts):String return v[1].show();
	public static function giveAmounts():twins.renamed.Till.Amounts return [1.5, 2.5];
	public static function takeNamed(v:twins.renamed.Till.Named):String return v["k"].show();
	public static function giveNamed():twins.renamed.Till.Named return ["k" => 2.5];
	public static function takeTwo(v:twins.renamed.Till.Two):String return v.b.show();
	public static function giveTwo():twins.renamed.Till.Two return {a: 1.5, b: 2.5};
	public static function takeOf(v:twins.renamed.Till.Of<twins.renamed.Till.Cents>):String return v[1].show();
	public static function giveOf():twins.renamed.Till.Of<twins.renamed.Till.Cents> return [1.5, 2.5];
	public static function takeShown(v:twins.renamed.Till.Shown):String return v(2.5);
	public static function giveShown():twins.renamed.Till.Shown return v -> v.show();
	public static function takeOne(v:twins.renamed.Till.One):String return v.show();
	public static function giveOne():twins.renamed.Till.One return 2.5;
	public static function takeMaybe(v:twins.renamed.Till.Maybe):String return v.show();
	public static function giveMaybe():twins.renamed.Till.Maybe return 2.5;
	public static function takeDeep(v:twins.renamed.Till.Deep):String return v[1][0].show();
	public static function giveDeep():twins.renamed.Till.Deep return [[1.5], [2.5]];
	public static function takeAgain(v:twins.renamed.Till.Again):String return v[1].show();
	public static function giveAgain():twins.renamed.Till.Again return [1.5, 2.5];
}
