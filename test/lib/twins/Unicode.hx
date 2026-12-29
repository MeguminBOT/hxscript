package twins;

/** A text that counts characters rather than what the platform stores them in, and what stays one of those. */
class Unicode {
	static var held:UnicodeString = "\u{1f602}z\u044f";
	static var plain:String = "\u{1f602}b";

	public static function sums():Void {
		var s:UnicodeString = held;
		var t:UnicodeString = "d\u{1f604}";
		var u:String = "e\u{1f604}";
		Say.that((s + t).length);
		Say.that((s + u).length);
		Say.that((u + s).length);
		Say.that((s + plain).length);
		Say.that((plain + s).length);
		Say.that((s + "x").length);
		Say.that(("x" + s).length);
		Say.that((s + t + u).length);
		Say.that((s + (t + u)).length);
		Say.that((s + ("" + u)).length);
		Say.that({ var x = s + u; x.length; });
		Say.that({ var x = u + s; x.length; });
		Say.that({ var x:String = s + u; x.length; });
		Say.that({ var x:UnicodeString = u + u; x.length; });
		Say.that(s + t);
		Say.that(s + u);
		Say.that(u + s);
	}

	public static function changed():Void {
		var s:UnicodeString = held;
		s += "x";
		Say.that(s.length);
		s += plain;
		Say.that(s.length);
		s += (plain : UnicodeString);
		Say.that(s.length);
		Say.that((s += "\u{1f604}").length);
		Say.that((s += s).length);
		var list:Array<UnicodeString> = [s, "\u{1f604}"];
		list[1] += "a\u{1f604}";
		Say.that(list[1].length);
		Say.that([for (one in list) one.length]);
		var o:{text:UnicodeString} = {text: "\u{1f604}"};
		o.text += plain;
		Say.that(o.text.length);
		var before:UnicodeString = held;
		held += plain;
		Say.that(held.length);
		held = before;
		Say.that(held.length);
	}

	public static function compared():Void {
		var s:UnicodeString = held;
		var same:UnicodeString = "\u{1f602}z\u044f";
		var less:String = "\u{1f602}z";
		Say.that([s == same, s != same, s == less, s != less, less == s]);
		Say.that([s > less, s >= less, s < less, s <= less, less < s, less > s]);
		Say.that([s >= same, s <= same, s > same, s < same]);
		Say.that({ var n:UnicodeString = null; n == null; });
		Say.that(switch (s) { case "\u{1f602}z\u044f": "found"; case _: "none"; });
	}

	public static function parts():Void {
		var s:UnicodeString = held + "abc";
		Say.that([for (i in -1...8) s.charAt(i)]);
		Say.that([for (i in -1...8) s.charCodeAt(i)]);
		Say.that([for (i in 0...7) s.substr(i, 2)]);
		Say.that([for (i in 0...7) s.substring(i, 4)]);
		Say.that([s.substr(-2), s.substr(-3, 2), s.substr(2), s.substring(3), s.substring(4, 1)]);
		Say.that([s.indexOf("z"), s.indexOf("\u044f"), s.indexOf("a", 4), s.indexOf("q"), s.lastIndexOf("z"), s.lastIndexOf("c", 3)]);
		Say.that([s.toUpperCase(), s.toLowerCase(), s.toString()]);
		Say.that(s.split("z").length);
		Say.that(s.substr(0, 1).length);
	}

	public static function walked():Void {
		var s:UnicodeString = held + plain;
		Say.that([for (c in s) c]);
		Say.that([for (i => c in s) i + ":" + c]);
		var all:UnicodeString = "";
		for (c in s)
			all += String.fromCharCode(c < 0xFFFF ? c : 0x41);
		Say.that(all);
		Say.that(all.length);
	}

	public static function handed():Void {
		function count(s:UnicodeString):Int return s.length;
		function text(s:String):Int return s.length;
		Say.that([count(held), count(plain), count("\u{1f602}")]);
		Say.that([text(held), text(plain), text(held + plain)]);
		Say.that(count(held + plain));
		Say.that(count(plain + plain));
		var kept:Map<String, UnicodeString> = ["a" => held, "b" => plain];
		Say.that(kept["a"].length + kept["b"].length);
		Say.that((kept["b"] + "\u{1f602}").length);
		Say.that(UnicodeString.validate(haxe.io.Bytes.ofString(held), UTF8));
	}
}
