package twins.basics;

/** Texts with a character that is a zero, which is not their end. */
class Zeros {
	static function cut(text:String, by:String):String {
		return text.split(by).join("|");
	}

	static function named(text:String):String {
		return switch (text) {
			case "": "empty";
			case "\x00": "zero";
			case _: "another";
		}
	}

	public static function alone():Void {
		var zero = "\x00";
		Say.that([zero.length, "".length, "\x00".charCodeAt(0)]);
		Say.that([zero == "", "" == zero, zero != "", zero == "\x00", "\x00" == ""]);
		Say.that([zero > "", "" < zero, "\x00" <= ""]);
		Say.that([Reflect.compare(zero, ""), Reflect.compare("", zero), Reflect.compare(zero, "\x00")]);
		Say.that([named(""), named(zero), named("\x00"), named("a")]);
		Say.that(["\x00", ""].indexOf(""));
	}

	public static function loosely():Void {
		var held:Dynamic = "\x00";
		var empty:Dynamic = "";
		Say.that([held == "", held == empty, held == "\x00", empty == "\x00", empty == ""]);
	}

	public static function cutting():Void {
		Say.that([cut("abc", "\x00"), cut("abc", ""), cut("abc", "b")]);
		Say.that(StringTools.replace("abc", "\x00", "-"));
		Say.that(StringTools.replace("abc", "", "-"));
		Say.that("abc".indexOf("\x00"));
	}

	public static function made():Void {
		var zero = String.fromCharCode(0);
		Say.that([zero.length, zero == "", zero == "\x00"]);
		Say.that([("a" + zero).length, "a" + zero == "a", "a" + zero > "a"]);
		Say.that(cut("a" + zero + "b", zero));
	}
}
