package twins.given;

/** What a field starts with, where the type of what is written there decides how it is taken. */
class Firsts {
	static var whole:Int = 3;
	static var part:Float = 4;
	static var maybe:Null<Int> = null;
	static var any:Dynamic = 5;
	static var word:Dynamic = "w";

	static var byLiteral:Taken = 3;
	static var byWhole:Taken = whole;
	static var byPart:Taken = part;
	static var byMaybe:Taken = maybe;
	static var byAny:Taken = any;
	static var byCast:Taken = cast "raw";
	static var byCall:Taken = give();
	static var byClass:Taken = Firsts.part;
	static var list:Array<Taken> = [whole, part, any];
	static var loose:Int = any;
	static var text:String = word;

	static function give():Float return 6;

	public static function statics():Void {
		Say.that(byLiteral.tell());
		Say.that(byWhole.tell());
		Say.that(byPart.tell());
		Say.that(byMaybe.tell());
		Say.that(byAny.tell());
		Say.that(byCast.tell());
		Say.that(byCall.tell());
		Say.that(byClass.tell());
		Say.that([for (one in list) one.tell()]);
		Say.that(loose + 1);
		Say.that(text.length);
	}

	public static function fields():Void {
		var o = new Starting(7);
		Say.that(o.byLiteral.tell());
		Say.that(o.byWhole.tell());
		Say.that(o.byPart.tell());
		Say.that(o.byAny.tell());
		Say.that(o.byCast.tell());
		Say.that([for (one in o.list) one.tell()]);
		Say.that(o.loose + 1);
		Say.that(o.given.tell());
	}
}

class Starting {
	static var whole:Int = 3;
	static var part:Float = 4;
	static var any:Dynamic = 5;

	public var byLiteral:Taken = 3;
	public var byWhole:Taken = whole;
	public var byPart:Taken = part;
	public var byAny:Taken = Starting.any;
	public var byCast:Taken = cast "raw";
	public var list:Array<Taken> = [whole, part, any];
	public var loose:Int = any;
	public var given:Taken;

	public function new(v:Float) given = v;
}

abstract Taken(String) {
	@:from static function ofFloat(v:Float):Taken return cast "float";
	@:from static function ofInt(v:Int):Taken return cast "int" + v;
	@:from static function ofAny(v:Dynamic):Taken return cast "any" + v;

	public function tell():String return this;
}
