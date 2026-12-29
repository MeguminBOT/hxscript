package cases;

import Corpus.Check;

/** Text: its methods, interpolation and regular expressions. */
class Strings {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('charAt and code', 'var s = "hello"; return s.charAt(1) + s.charCodeAt(0) + s.charAt(9);', 'e104');
		check('char code constant', 'return "A".code + "\\n".code;', '75');
		check('fast code at', 'return StringTools.fastCodeAt("AB", 1);', '66');
		check('substr forms',
			'var s = "abcdef"; return [s.substr(2), s.substr(1, 2), s.substr(-2), s.substr(-3, 2)].join(",");',
			'cdef,bc,ef,de');
		check('substring forms',
			'var s = "abcdef"; return [s.substring(2), s.substring(1, 3), s.substring(3, 1), s.substring(-1, 2)].join(",");',
			'cdef,bc,bc,ab');
		check('indexOf forms',
			'var s = "banana"; return [s.indexOf("an"), s.indexOf("an", 2), s.lastIndexOf("an"), s.indexOf("x")].join(",");',
			'1,3,3,-1');
		check('split forms',
			'return "a,b,,c".split(",").length + "abc".split("").join("-") + "abc".split("x").length;', '4a-b-c1');
		check('case changes', 'return "aBc".toUpperCase() + "aBc".toLowerCase();', 'ABCabc');
		check('length of text with accents', 'return "héllo".length;', '5');
		check('escapes', 'return "a\\tb\\\\c\\"d\\\'e\\x41\\u0042";', 'a	b\\c"d\'eAB');
		check('interpolation', 'var a = 3; var o = {n: 4}; return \'$$a $${a + 1} $${o.n} $$$$a\';', '3 4 4 $$a');
		check('interpolation with nested quotes',
			'var a = ["x", "y"]; return \'v: $${a.join("-")} $${a.map(function(s) return \'<$$s>\').join("")}\';',
			'v: x-y <x><y>');
		check('text over several lines', 'var s = "a\nb"; return s.length;', '3');
		check('StringBuf',
			'var b = new StringBuf(); b.add(1); b.add("x"); b.addChar(65); b.addSub("hello", 1, 2); return b.toString() + b.length;',
			'1xAel5');
		check('trim family',
			'return "[" + StringTools.trim("  a ") + "][" + StringTools.ltrim("  a ") + "][" + StringTools.rtrim(" a  ") + "]";',
			'[a][a ][ a]');
		check('pad family', 'return StringTools.lpad("7", "0", 3) + StringTools.rpad("7", "-", 3);', '0077--');
		check('starts ends contains',
			'return [StringTools.startsWith("hello", "he"), StringTools.endsWith("hello", "lo"), StringTools.contains("hello", "ell")].join(",");',
			'true,true,true');
		check('replace and hex',
			'return StringTools.replace("a-b-c", "-", "+") + StringTools.hex(255, 4) + StringTools.hex(255);',
			'a+b+c00FFFF');
		check('url and html escapes',
			'return StringTools.urlEncode("a b&c") + StringTools.urlDecode("a%20b") + StringTools.htmlEscape("<a>") + StringTools.htmlUnescape("&lt;");',
			'a%20b%26ca b&lt;a&gt;<');
		check('using StringTools', 'return " x ".trim().lpad("-", 3) + "abc".startsWith("ab");', '--xtrue', '',
			'using StringTools;');
		check('characters of a text', 'var n = 0; for (c in "abc") n += c; return n;', '294', '', 'using StringTools;');
		check('index and character of a text', 'var s = ""; for (i => c in "abc") s += i + ":" + c + " "; return s;',
			'0:97 1:98 2:99', '', 'using StringTools;');
		check('fromCharCode', 'return String.fromCharCode(72) + String.fromCharCode(105);', 'Hi');
		check('text of values',
			'return [Std.string(null), Std.string(true), Std.string([1, 2]), Std.string([[1], [2, 3]]), Std.string("s")].join("|");',
			'null|true|[1,2]|[[1],[2,3]]|s');
		check('text of an object', 'var s = Std.string({a: 1}); return s.indexOf("a") >= 0 && s.indexOf("1") >= 0;',
			'true');
		check('text of an enum', 'return Std.string(Kind.A) + Std.string(Kind.B(3)) + Std.string(Kind.C("x", [1]));',
			'AB(3)C(x,[1])', '', 'enum Kind { A; B(n:Int); C(s:String, l:Array<Int>); }');
		check('text of a class with toString', 'return "" + new P(3) + Std.string(new P(4));', 'P3P4', '',
			'class P { var n:Int; public function new(n:Int) this.n = n; public function toString():String return "P" + n; }');
		check('text joined from objects with toString', 'return [new P(1), new P(2)].join("+");', 'P1+P2', '',
			'class P { var n:Int; public function new(n:Int) this.n = n; public function toString():String return "P" + n; }');
		check('null in a text', 'var s:String = null; return "a" + s;', 'anull');
		check('methods of a text kept as values',
			'var low = "ABC".toLowerCase; var at = "xyz".charAt; var cut = "a-b".split; var all:Array<Dynamic> = [low]; return low() + at(1) + cut("-").length + all[0]() + Reflect.callMethod("abc", "abc".indexOf, ["c"]);',
			'abcy2abc2');
		check('regular expression match',
			'var r = ~/([a-z]+)([0-9]+)/; return r.match("--ab12--") + r.matched(1) + r.matched(2) + r.matchedLeft() + r.matchedRight() + r.matchedPos().pos + r.matchedPos().len;',
			'trueab12----24');
		check('regular expression replace',
			'return ~/[aeiou]/g.replace("banana", "*") + ~/(a)(n)/.replace("banana", "$$2$$1");', 'b*n*n*bnaana');
		check('regular expression split', 'return ~/[,;]/g.split("a,b;c").join("|");', 'a|b|c');
		check('regular expression map',
			'return ~/[0-9]+/g.map("a1b22", function(r) return "<" + r.matched(0) + ">");', 'a<1>b<22>');
		check('regular expression options',
			'return [~/abc/i.match("xABC"), ~/^b/m.match("a\\nb"), new EReg("a+", "").match("caat")].join(",");',
			'true,true,true');
		check('regular expression over a range',
			'var r = ~/a/; return r.matchSub("abca", 1) + ":" + r.matchedPos().pos;', 'true:3');
		check('regular expression walks the text',
			'var r = ~/[0-9]/; var s = "a1b2c3"; var o = ""; while (r.match(s)) { o += r.matched(0); s = r.matchedRight(); } return o;',
			'123');
		check('unicode text', 'var s:UnicodeString = "añb"; return s.length + s.charAt(1);', '3ñ');
		check('text of an object whose toString has no result type', 'var v = new V(2); return "" + v + Std.string(v) + [v].join(",") + [v, v] + v.toString();', '<2><2><2>[<2>,<2>]<2>', '',
			'class V { var n:Int; public function new(n) this.n = n; public function toString() return "<" + n + ">"; }');
	}
}
