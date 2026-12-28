package twins.texts;

import twins.texts.Till;

/** Texts, and what the library does with them. */
class Texts {
	public static function finding():Void {
		Say.that("abcabc".indexOf("c", 3) + "," + "abcabc".lastIndexOf("a", 2) + "," + "abc".indexOf("") + "," + "abc".lastIndexOf("c"));
		Say.that("abc".charCodeAt(1) + "," + "abc".charCodeAt(9) + "," + "abc".charAt(9) + "|" + "abc".charAt(-1));
		Say.that("abcdef".substr(-3, 2) + "|" + "abcdef".substr(2) + "|" + "abcdef".substr(1, -2) + "|" + "abcdef".substring(4, 1) + "|" + "abcdef".substring(-3, 2) + "|" + "abcdef".substring(2));
		Say.that("a,b,,c".split(",").length + "|" + "abc".split("").join("-") + "|" + "a--b--c".split("--") + "|" + "".split(",").length);
		Say.that("aBc".toUpperCase() + "aBc".toLowerCase());
		Say.that("abc" < "abd" && "abc" <= "abc" && "b" > "abc" && !("a" >= "b"));
	}

	public static function joining():Void {
		Say.that("x" + 1 + 2 + "|" + (1 + 2) + "x" + "|" + 1 + null + true + 1.5);
		Say.that(1 + 2 + "x" + 3 * 2);
		Say.that("a" + null + "|" + (null : String) + "|" + [null, "b"]);
		Say.that('n=${Till.num(3)} s=${Till.say("q")} ' + Till.flush());
		Say.that("tab\tnew\\n" + "\u00e9" + "\x41" + "\101");
		Say.that({ var s = "a"; s += 1; s += null; s += true; s; });
		Say.that("%" + "a%b".split("%").length + "$" + '$$');
		Say.that([1, 2, 3].toString() + "|" + [[1], [2, 3]] + "|" + ["a" => 1].toString());
		Say.that("" + {x: 1} + "|" + [{y: "s"}]);
	}

	public static function tools():Void {
		Say.that("\u{1F600}".length + "|" + "é".length + "|" + "é".charCodeAt(0));
		Say.that(StringTools.replace("a.b.c", ".", "-") + StringTools.trim("  x ") + "|" + StringTools.lpad("7", "0", 3) + StringTools.rpad("7", "ab", 4) + StringTools.hex(255) + StringTools.hex(10, 4));
		Say.that(StringTools.startsWith("abc", "ab") + "" + StringTools.endsWith("abc", "bc") + StringTools.contains("abc", "z") + StringTools.isSpace(" a", 0));
		Say.that(StringTools.htmlEscape("<a & \"b\">", true) + StringTools.htmlUnescape("&lt;&amp;&gt;") + StringTools.urlEncode("a b&c") + StringTools.urlDecode("a%20b"));
	}

	public static function nulls():Void {
		Say.that(Till.none() ?? "d");
		Say.that((Till.none() ?? Till.none()) ?? "e");
		Say.that(Till.nothing() ?? 5);
		Say.that({ var s:Null<String> = null; s ??= "f"; s; });
		Say.that({ var s:String = "g"; s ??= Till.say("no"); s + Till.flush(); });
		Say.that({ var o:Null<{x:Int}> = null; o?.x; });
		Say.that({ var o:Null<{x:Int}> = {x: 4}; o?.x; });
		Say.that({ var o:Null<{x:String}> = null; o?.x.length; });
		Say.that(Till.none()?.length);
		Say.that({ var a:Null<Array<Int>> = null; a?.length ?? -1; });
	}

	public static function walking():Void {
		Say.that("abc".split("").map(c -> c.charCodeAt(0)).join("+"));
		Say.that([for (w in "the quick fox".split(" ")) if (w.length > 3) w.toUpperCase()].join(" "));
	}

	public static function numbers():Void {
		Say.that({ var i = 5; "v" + i++ + i-- + --i + ++i; });
		Say.that(Std.parseInt("0x1F") + "," + Std.parseInt("12abc") + "," + Std.parseInt("x") + "," + Std.parseInt("-7") + "," + Std.parseInt(" 8"));
		Say.that(Std.parseFloat("1.5e2") + "," + Std.parseFloat("3.x") + "," + Math.isNaN(Std.parseFloat("x")));
		Say.that(Std.string(1.0) + "," + 2.50 + "," + 1e21 + "," + 0.1 + "," + -0.5);
	}

	public static function expressions():Void {
		Say.that(~/b+/.replace("abbbc", "X") + ~/(\w)(\d)/g.replace("a1b2", "$2$1") + ~/,/g.split("a,b,c").length);
		Say.that({ var r = ~/(\d+)-(\w+)/; r.match("x 12-ab y"); r.matched(0) + r.matched(1) + r.matched(2) + r.matchedLeft() + r.matchedRight() + r.matchedPos().pos + r.matchedPos().len; });
		Say.that(~/[a-z]/i.match("A") + "" + ~/^b$/m.match("a\nb"));
		Say.that(~/(\d)/g.map("a1b2", r -> "<" + r.matched(1) + ">"));
	}

	public static function matching():Void {
		Say.that(switch ("ab") { case "a": 1; case "ab" | "c": 2; case _: 3; });
		Say.that(switch ("abc".charAt(1)) { case x if (x == "b"): "yes " + x; case _: "no"; });
		Say.that(switch ("hello") { case _.length => 5: "five"; case _: "other"; });
		Say.that(switch ("A") { case _.toLowerCase() => "a": "low"; case _: "other"; });
		Say.that("abc" == "ab" + "c");
	}

	public static function json():Void {
		Say.that(haxe.Json.parse('{"a": [1, 2.5, {"b": null}], "c": "\\u00e9"}').a[2].b);
		Say.that({ var o:{a:Array<Dynamic>} = haxe.Json.parse('{"a": [1, 2.5, "s"]}'); o.a.length + o.a.join("|"); });
	}

	public static function others():Void {
		Say.that(Type.typeof("a").match(TClass(String)) + "" + ("a" is String) + (1 is String));
		Say.that(String.fromCharCode(65) + String.fromCharCode(233).length);
		Say.that({ var b = new StringBuf(); b.add("a"); b.add(1); b.addChar(66); b.addSub("hello", 1, 2); b.toString() + b.length; });
		Say.that(haxe.crypto.Md5.encode("abc") + haxe.crypto.Sha1.encode("abc") + haxe.crypto.Base64.encode(haxe.io.Bytes.ofString("héy")));
		Say.that(Lambda.map("a b c".split(" "), s -> s + s).length);
		Say.that(DateTools.format(new Date(2020, 1, 3, 4, 5, 6), "%Y-%m-%d %H:%M:%S"));
		Say.that(new Date(2020, 0, 31, 0, 0, 0).getDate() + "," + new Date(2020, 11, 25, 0, 0, 0).getMonth() + "," + new Date(2020, 1, 29, 0, 0, 0).getDay());
		Say.that(("a" : Dynamic) + 1);
		Say.that((("a" : Dynamic) : String).length);
	}
}
