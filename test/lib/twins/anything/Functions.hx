package twins.anything;

import twins.anything.Till;

typedef Telling = (text:String) -> String;

typedef Making<T> = Int->T;

class Keeper {
	public var text:String->String;
	public var any:Any->String;
	public var loose:Dynamic->String;
	public var making:Int->String;
	public var anyMaking:Int->Any;
	public var looseMaking:Int->Dynamic;
	public var entering:In->String;

	public function new() {}

	public dynamic function told(v:String):String return "own" + v;
}

/** Functions written without types, held where a type says what they take and give. */
class Functions {
	static function byText(f:String->String):String return f(new Out(1));
	static function byAny(f:Any->String):String return f(new Out(1));
	static function byLoose(f:Dynamic->String):String return f(new Out(1));
	static function byIn(f:In->String):String return f(1);
	static function ofText(f:Int->String):String return f(2) + "!";
	static function ofAny(f:Int->Any):String return Std.string(f(2));
	static function ofLoose(f:Int->Dynamic):String return Std.string(f(2));
	static function ofIn(f:Int->In):String return f(2).show();
	static function named(v:String):String return "n" + v;
	static function getText():String->String return v -> v + "?";

	public static function taking():Void {
		Say.that({ var f:String->String = v -> v + "!"; f(new Out(1)); });
		Say.that({ var f:Dynamic->String = v -> Std.string(v); f(new Out(1)); });
		Say.that({ var f:Any->String = v -> Std.string(v); f(new Out(1)); });
		Say.that({ var f:Null<String>->String = v -> v + "!"; f(new Out(1)); });
		Say.that({ var f:(?v:String)->String = function(?v) return v + "!"; f(new Out(1)) + f(); });
		Say.that({ var f:String->String = function(v) return v + "!"; f(new Out(1)); });
		Say.that({ var f:String->String = function(v:String):String return v + "!"; f(new Out(1)); });
		Say.that({ var f:Telling = v -> v + "!"; f(new Out(1)); });
		Say.that({ var f:String->String = null; f = v -> v + "!"; f(new Out(1)); });
		Say.that({ var f:Out->String = v -> v; f(new Out(1)); });
		Say.that({ var f:(Int, String) -> String = (n, v) -> v + n; f(2, new Out(1)); });
		Say.that({ var o = new Out(3); var f:String->String = v -> v + "!"; f(o); });
		Say.that({ var f:String->String = named; f(new Out(4)); });
		Say.that({ var f = named; f(new Out(5)); });
		Say.that({ var f:In->String = v -> v.show(); f("a") + f(1); });
		Say.that({ var f:String->Dynamic = v -> (v : Dynamic); Std.string(f(new OutText(6))); });
	}

	public static function takingElsewhere():Void {
		Say.that({ var k = new Keeper(); k.text = v -> v + "!"; k.text(new Out(1)); });
		Say.that({ var k = new Keeper(); k.any = v -> Std.string(v); k.any(new Out(1)); });
		Say.that({ var k = new Keeper(); k.loose = v -> Std.string(v); k.loose(new Out(1)); });
		Say.that({ var k = new Keeper(); k.entering = v -> v.show(); k.entering(7); });
		Say.that({ var k = new Keeper(); k.told(new Out(2)); });
		Say.that({ var k = new Keeper(); k.told = v -> v + "."; k.told(new Out(2)); });
		Say.that({ var l:Array<String->String> = [v -> v + "!"]; l[0](new Out(1)); });
		Say.that({ var m:Map<String, String->String> = ["a" => v -> v + "!"]; m["a"](new Out(1)); });
		Say.that({ var s:{f:String->String} = {f: v -> v + "!"}; s.f(new Out(1)); });
		Say.that(getText()(new Out(1)));
		Say.that(byText(v -> v + "!"));
		Say.that(byAny(v -> Std.string(v)));
		Say.that(byLoose(v -> Std.string(v)));
		Say.that(byIn(v -> v.show()));
		Say.that({ var f:String->String = v -> v + "!"; [for (o in [new Out(1), new Out(2)]) f(o)]; });
		Say.that({ var f:String->String = v -> v + "!"; var g = f.bind(new Out(3)); g(); });
	}

	public static function giving():Void {
		Say.that({ var f:Int->String = v -> new Out(v); f(1) + "!"; });
		Say.that({ var f:Int->Dynamic = v -> new Out(v); Std.string(f(1)); });
		Say.that({ var f:Int->Any = v -> new Out(v); Std.string(f(1)); });
		Say.that({ var f:Int->Null<String> = v -> new Out(v); f(1); });
		Say.that({ var f:Int->String = function(v) return new Out(v); f(1); });
		Say.that({ var f:Int->String = function(v) { if (v > 1) return new Out(v); return "n"; }; f(1) + f(2); });
		Say.that({ var f:Making<String> = v -> new Out(v); f(1); });
		Say.that({ var f:Int->In = v -> v; f(1).show(); });
		Say.that({ var f:Int->In = v -> Std.string(v); f(1).show(); });
		Say.that({ var f:Int->In = v -> Till.pass("q" + v); f(1).show(); });
		Say.that({ var f:Void->In = () -> 5; f().show(); });
		Say.that({ var f:Int->Out = v -> new Out(v); var t:String = f(1); t; });
		Say.that({ var f:Int->Dynamic = function(v):Dynamic return new Out(v); Std.string(f(1)); });
		Say.that({ var f:Int->Any = function(v):Any return new Out(v); Std.string(f(1)); });
		Say.that({ var f:Int->Dynamic = v -> new Out(v); var g:Int->Dynamic = f; var d:Dynamic = g(3); Std.string(d); });
	}

	public static function givingElsewhere():Void {
		Say.that({ var k = new Keeper(); k.making = v -> new Out(v); k.making(1); });
		Say.that({ var k = new Keeper(); k.anyMaking = v -> new Out(v); Std.string(k.anyMaking(1)); });
		Say.that({ var k = new Keeper(); k.looseMaking = v -> new Out(v); Std.string(k.looseMaking(1)); });
		Say.that({ var l:Array<Int->String> = [v -> new Out(v)]; l[0](1); });
		Say.that({ var s:{f:Int->String} = {f: v -> new Out(v)}; s.f(1); });
		Say.that(ofText(v -> new Out(v)));
		Say.that(ofAny(v -> new Out(v)));
		Say.that(ofLoose(v -> new Out(v)));
		Say.that(ofIn(v -> v));
		Say.that(ofIn(v -> Till.pass("p")));
		Say.that([1, 2].map(v -> new Out(v)).length);
		Say.that({ var l:Array<String> = [1, 2].map(v -> (new Out(v) : String)); l; });
		Say.that({ var l:Array<Dynamic> = [1, 2].map(function(v):Dynamic return new Out(v)); l; });
		Say.that({ var l:Array<Any> = [1, 2].map(function(v):Any return new Out(v)); l; });
	}
}
