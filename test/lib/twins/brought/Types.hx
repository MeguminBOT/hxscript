package twins.brought;

using twins.brought.ForTypes;

interface Able {
	var side:Float;
}

class Plain implements Able {
	public var side:Float = 1.5;

	public function new() {}

	public function own():String return this.called(1);

	public function ownValue():Int->String {
		var f = this.called;
		return f;
	}

	public function ownThis():Int->String return this.called;
}

class Below extends Plain {}

class Upon extends HostBase {
	public function new() super();
}

class Box<T> {
	public var v:T;

	public function new(v:T) this.v = v;
}

enum Hue {
	Dark;
	Light(by:Float);
}

enum abstract Rank(Int) {
	var Low = 1;
	var High = 2;
}

abstract Weight(Float) from Float {
	public function new(v:Float) this = v;
}

typedef Pack = {
	side:Float
};

/** Has functions of the names a `using` brings as well. */
class Own {
	public var side:Float = 1.5;

	public function new() {}

	public function shownAny(n:Int):String return 'own $n';

	public function shownOf(n:Int):String return 'own $n';
}

@:using(twins.brought.ForTypes.Bound)
class Tied {
	public function new() {}
}

class TiedBelow extends Tied {}

typedef Same = Tied;
typedef Again = Same;

@:forward
abstract Over(Tied) from Tied {}

@:using(twins.brought.ForTypes.Bound)
enum Cord {
	Loose;
	Tight(by:Float);
}

@:using(twins.brought.ForTypes.Bound)
typedef Rope = {
	length:Float
};

@:using(twins.brought.ForTypes.Bound)
abstract Word(String) from String {}

@:using(twins.brought.ForTypes.Bound)
interface Tying {}

class Tier implements Tying {
	public function new() {}
}

@:using(twins.brought.ForTypes.Bound)
class Both {
	public function new() {}

	public function ownly(n:Int):String return 'own $n';
}

@:using(twins.brought.ForTypes.Bound)
class Sack<T> {
	public var v:T;

	public function new(?v:T) this.v = v;
}

@:using(twins.brought.ForTypes.Bound)
enum Sort<T> {
	None;
	Some(v:T);
}

/** Hands on the names it lists only. */
@:forward(tied, calledTied)
abstract Listing(Tied) from Tied {}

@:forward
abstract Row(Array<Int>) from Array<Int> {}

/** Hands on to an abstract that hands on. */
@:forward
abstract Under(Over) from Over {}

/** Has one of each in a field and in a static. */
class Keeper {
	public static var stillPlain:Plain = new Below();
	public static var stillAny:Dynamic = {shownAny: (n:Int) -> 'own $n'};
	public static var stillAgain:Again = new Tied();
	public static var stillWord:Word = 'w';
	public static var stillRank:Rank = High;

	public var plain:Plain = new Below();
	public var any:Dynamic = {shownAny: (n:Int) -> 'own $n'};
	public var again:Again = new Tied();
	public var over:Over = new Tied();
	public var word:Word = 'w';
	public var rope:Rope = {length: 2.5};
	public var rank:Rank = High;
	public var tight:Cord = Tight(2.5);
	public var tying:Tying = new Tier();
	public var text:String = 't';
	public var whole:Int = 5;
	public var list:Array<Int> = [1, 2];

	public function new() {}

	public function plainly():Plain return plain;

	public function anything():Dynamic return any;
}

/** Gives null for such an object in every way something can. */
class Bringer {
	public static var none:Tied;
	public static var known:Tied = new Tied();

	public var own:Tied;

	public function new() {}

	public static function nothing():Tied return null;

	public static function same(p:Tied):Tied return p;

	public static function given(?p:Tied):String return p.tied(3);

	public static function kept(?p:Tied):Int->String return p.tied;
}
