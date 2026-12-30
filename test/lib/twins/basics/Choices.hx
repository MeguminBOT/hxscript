package twins.basics;

import twins.basics.Till;

/** What a pattern is that names a value by a cast, as the serializer of the standard library does for classes. */
class Choices {
	static inline var LIMIT:Int = 5;
	static inline var NAME:String = "limit";

	static function ofClass(v:Class<Dynamic>):String {
		return switch (v) {
			case cast Array: "list";
			case cast String: "text";
			case cast Till | cast Choices: "one of these";
			case null: "null";
			case _: "another";
		}
	}

	static function ofWhole(v:Int):String {
		return switch (v) {
			case (cast LIMIT) | 7: "limit";
			case cast 2: "two";
			case 3 | cast 4: "three or four";
			case n if (n > 100): "large";
			case _: "another";
		}
	}

	static function ofText(v:String):String {
		return switch (v) {
			case cast NAME: "named";
			case cast "a" | cast "b": "letter";
			case _: "another";
		}
	}

	static function ofBoth(a:Class<Dynamic>, b:Int):String {
		return switch [a, b] {
			case [cast Array, cast LIMIT]: "list, limit";
			case [cast String, _]: "text";
			case [_, cast LIMIT]: "limit";
			case _: "neither";
		}
	}

	public static function classes():Void {
		Say.that([ofClass(Array), ofClass(String), ofClass(Till), ofClass(Choices), ofClass(Date), ofClass(null)]);
		Say.that([ofClass(Type.getClass([])), ofClass(Type.getClass("")), ofClass(Type.getClass(new Till()))]);
	}

	public static function constants():Void {
		Say.that([ofWhole(5), ofWhole(7), ofWhole(2), ofWhole(3), ofWhole(4), ofWhole(101), ofWhole(1)]);
		Say.that([ofText("limit"), ofText("a"), ofText("b"), ofText("c")]);
	}

	public static function several():Void {
		Say.that([ofBoth(Array, 5), ofBoth(Array, 1), ofBoth(String, 5), ofBoth(String, 1)]);
	}
}
