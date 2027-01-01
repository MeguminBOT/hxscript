package twins.fitted;

/** Says what Haxe takes a value for. */
abstract One(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:Int):One return new One('Int');

	@:from static function ofPart(v:Float):One return new One('Float');

	@:from static function ofText(v:String):One return new One('String');

	@:from static function ofTruth(v:Bool):One return new One('Bool');

	public function said():String return this;
}

/** Says what Haxe takes a function for. */
abstract Told(String) {
	function new(said:String) this = said;

	@:from static function wholeWhole(v:Int->Int):Told return new Told('Int->Int');

	@:from static function wholePart(v:Int->Float):Told return new Told('Int->Float');

	@:from static function wholeText(v:Int->String):Told return new Told('Int->String');

	@:from static function wholeTruth(v:Int->Bool):Told return new Told('Int->Bool');

	@:from static function partWhole(v:Float->Int):Told return new Told('Float->Int');

	@:from static function partPart(v:Float->Float):Told return new Told('Float->Float');

	@:from static function partText(v:Float->String):Told return new Told('Float->String');

	@:from static function partTruth(v:Float->Bool):Told return new Told('Float->Bool');

	@:from static function textWhole(v:String->Int):Told return new Told('String->Int');

	@:from static function textPart(v:String->Float):Told return new Told('String->Float');

	@:from static function textText(v:String->String):Told return new Told('String->String');

	@:from static function textTruth(v:String->Bool):Told return new Told('String->Bool');

	public function said():String return this;
}

abstract Kept(Float->String) from Float->String {
	public function run():String return this(2.5);
}

abstract Way(String) {
	function new(said:String) this = said;

	@:from static function ofFunction(v:Float->String):Way return new Way(v(2.5));

	public function run():String return this;
}

/** Its functions take the same. */
abstract Same(String) {
	function new(said:String) this = said;

	@:from static function toText(v:Float->String):Same return new Same('text ' + v(2.5));

	@:from static function toWhole(v:Float->Int):Same return new Same('whole ' + v(2.5));

	public function run():String return this;
}

/** Its functions take another number of arguments each. */
abstract Counts(String) {
	function new(said:String) this = said;

	@:from static function ofOne(v:Float->String):Counts return new Counts('one ' + v(2.5));

	@:from static function ofTwo(v:Int->String->String):Counts return new Counts('two ' + v(3, 'x'));

	public function run():String return this;
}

abstract Differ(String) {
	function new(said:String) this = said;

	@:from static function ofPart(v:Float->String):Differ return new Differ('float ' + v(2.5));

	@:from static function ofText(v:String->String):Differ return new Differ('text ' + v('y'));

	public function run():String return this;
}

/** Its functions agree on the second argument only. */
abstract Second(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:Int->Float->String):Second return new Second('int ' + v(3, 2.5));

	@:from static function ofText(v:String->Float->String):Second return new Second('text ' + v('y', 2.5));

	public function run():String return this;
}

abstract Beside(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:Int):Beside return new Beside('n$v');

	@:from static function ofFunction(v:Float->String):Beside return new Beside(v(2.5));

	public function run():String return this;
}

abstract Given<T>(T->String) from T->String {
	public function run(v:T):String return this(v);
}

enum Shade {
	Light;
	Dark(n:Int);
}

abstract Gives(String) {
	function new(said:String) this = said;

	@:from static function ofFunction(v:Int->Shade):Gives return new Gives(Std.string(v(1)));

	public function run():String return this;
}

enum Opt<T> {
	Some(v:T);
	None;
}

class Holds {
	public var way:Way;

	public function new(way:Way) this.way = way;
}

/** A function for each of them. */
class FunctionTakers {
	public static function one(k:One):String return k.said();

	public static function none():One return '';

	public static function told(t:Told):String return t.said();

	public static function twice(t:Told, n:Int):String return t.said() + n;

	public static function kept(t:Kept):String return t.run();

	public static function way(t:Way):String return t.run();

	public static function same(t:Same):String return t.run();

	public static function counts(t:Counts):String return t.run();

	public static function differ(t:Differ):String return t.run();

	public static function second(t:Second):String return t.run();

	public static function beside(t:Beside):String return t.run();

	public static function gives(t:Gives):String return t.run();

	public static function given(t:Given<Float>):String return t.run(2.5);

	public static function maybe(?t:Way):String return t == null ? 'none' : t.run();

	public static function rest(...t:Way):String return [for (one in t) one.run()].join(',');

	public static function nullable(t:Null<Kept>):String return t.run();
}
