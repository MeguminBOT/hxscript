package twins.told;

/** Takes a function of any of these types, and says which it was. */
abstract Told(String) {
	function new(said:String) this = said;

	@:from static function fromIntToInt(v:Int->Int):Told return new Told("Int->Int");
	@:from static function fromIntToFloat(v:Int->Float):Told return new Told("Int->Float");
	@:from static function fromIntToString(v:Int->String):Told return new Told("Int->String");
	@:from static function fromIntToBool(v:Int->Bool):Told return new Told("Int->Bool");
	@:from static function fromIntToVoid(v:Int->Void):Told return new Told("Int->Void");
	@:from static function fromIntToListOfInt(v:Int->Array<Int>):Told return new Told("Int->Array<Int>");
	@:from static function fromIntToListOfString(v:Int->Array<String>):Told return new Told("Int->Array<String>");
	@:from static function fromFloatToInt(v:Float->Int):Told return new Told("Float->Int");
	@:from static function fromFloatToFloat(v:Float->Float):Told return new Told("Float->Float");
	@:from static function fromFloatToString(v:Float->String):Told return new Told("Float->String");
	@:from static function fromFloatToBool(v:Float->Bool):Told return new Told("Float->Bool");
	@:from static function fromFloatToVoid(v:Float->Void):Told return new Told("Float->Void");
	@:from static function fromFloatToListOfInt(v:Float->Array<Int>):Told return new Told("Float->Array<Int>");
	@:from static function fromFloatToListOfString(v:Float->Array<String>):Told return new Told("Float->Array<String>");
	@:from static function fromStringToInt(v:String->Int):Told return new Told("String->Int");
	@:from static function fromStringToFloat(v:String->Float):Told return new Told("String->Float");
	@:from static function fromStringToString(v:String->String):Told return new Told("String->String");
	@:from static function fromStringToBool(v:String->Bool):Told return new Told("String->Bool");
	@:from static function fromStringToVoid(v:String->Void):Told return new Told("String->Void");
	@:from static function fromStringToListOfInt(v:String->Array<Int>):Told return new Told("String->Array<Int>");
	@:from static function fromStringToListOfString(v:String->Array<String>):Told return new Told("String->Array<String>");
	@:from static function fromBoolToInt(v:Bool->Int):Told return new Told("Bool->Int");
	@:from static function fromBoolToFloat(v:Bool->Float):Told return new Told("Bool->Float");
	@:from static function fromBoolToString(v:Bool->String):Told return new Told("Bool->String");
	@:from static function fromBoolToBool(v:Bool->Bool):Told return new Told("Bool->Bool");
	@:from static function fromBoolToVoid(v:Bool->Void):Told return new Told("Bool->Void");
	@:from static function fromBoolToListOfInt(v:Bool->Array<Int>):Told return new Told("Bool->Array<Int>");
	@:from static function fromBoolToListOfString(v:Bool->Array<String>):Told return new Told("Bool->Array<String>");

	public function said():String return this;
}

/** The same for functions of two arguments. */
abstract Both(String) {
	function new(said:String) this = said;

	@:from static function fromIntsToInt(v:Int->Int->Int):Both return new Both("Int->Int->Int");
	@:from static function fromIntsToFloat(v:Int->Int->Float):Both return new Both("Int->Int->Float");
	@:from static function fromIntsToString(v:Int->Int->String):Both return new Both("Int->Int->String");
	@:from static function fromIntsToBool(v:Int->Int->Bool):Both return new Both("Int->Int->Bool");
	@:from static function fromFloatsToInt(v:Float->Float->Int):Both return new Both("Float->Float->Int");
	@:from static function fromFloatsToFloat(v:Float->Float->Float):Both return new Both("Float->Float->Float");
	@:from static function fromFloatsToString(v:Float->Float->String):Both return new Both("Float->Float->String");
	@:from static function fromFloatsToBool(v:Float->Float->Bool):Both return new Both("Float->Float->Bool");
	@:from static function fromStringsToInt(v:String->String->Int):Both return new Both("String->String->Int");
	@:from static function fromStringsToFloat(v:String->String->Float):Both return new Both("String->String->Float");
	@:from static function fromStringsToString(v:String->String->String):Both return new Both("String->String->String");
	@:from static function fromStringsToBool(v:String->String->Bool):Both return new Both("String->String->Bool");
	@:from static function fromWholeAndText(v:Int->String->String):Both return new Both("Int->String->String");
	@:from static function fromTextAndWhole(v:String->Int->String):Both return new Both("String->Int->String");

	public function said():String return this;
}

/** Takes a function in several ways, and calls it. */
abstract Run(String) {
	function new(said:String) this = said;

	@:from static function whole(v:Int->Int):Run return new Run("whole " + v(3));
	@:from static function half(v:Int->Float):Run return new Run("half " + v(3));
	@:from static function part(v:Float->Float):Run return new Run("part " + v(2.25));
	@:from static function text(v:String->String):Run return new Run("text " + v("t"));
	@:from static function test(v:Float->Bool):Run return new Run("test " + v(2.5));
	@:from static function wholes(v:Int->Array<Int>):Run return new Run("wholes " + v(3).length);
	@:from static function first(v:Bool->Bool):Run return new Run("first " + v(true));

	public function said():String return this;
}

/** Takes a list of any of these, and says which it was. */
abstract ListOf(String) {
	function new(said:String) this = said;

	@:from static function ofWholes(v:Array<Int>):ListOf return new ListOf("Int");
	@:from static function ofParts(v:Array<Float>):ListOf return new ListOf("Float");
	@:from static function ofTexts(v:Array<String>):ListOf return new ListOf("String");
	@:from static function ofTruths(v:Array<Bool>):ListOf return new ListOf("Bool");

	public function said():String return this;
}

/** What the functions here hand their arguments to. */
class Till {
	public static var n:Int = 1;
	public static var x:Float = 1.5;
	public static var names:Array<String> = ["a", "b"];
	public static function whole(i:Int):Int return i;
	public static function part(f:Float):Float return f;
	public static function text(s:String):Int return s.length;
	public static function truth(b:Bool):Bool return b;
	public static function maybe(i:Null<Int>):Int return i == null ? 0 : i;
	public static function open(v:Dynamic):Int return 1;
	public static function same<T>(v:T):T return v;
	public static function told(a:Told):String return a.said();
	public static function both(a:Both):String return a.said();
	public static function run(a:Run):String return a.said();
	public static function list(a:ListOf):String return a.said();
	public static function wholes(l:Array<Int>):Int return l.length;
	public static function parts(l:Array<Float>):Int return l.length;
}
