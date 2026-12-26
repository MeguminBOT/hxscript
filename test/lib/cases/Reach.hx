package cases;

import Corpus.Check;

/**
 * What of the standard library a script finds in an ordinary build, member by member.
 *
 * A script reaches the library by reflection, so what is there is what the host's build kept. The rest of
 * these lists use the library in passing; this one names every part of it a script may count on, whatever
 * the host itself uses. `sys` is not here: what a script may do to files and processes is the host's to
 * decide.
 */
class Reach {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		texts(check);
		values(check);
		dates(check);
		collections(check);
		streams(check);
		codes(check);
		others(check);
	}

	static function texts(check:Check):Void {
		check('StringTools, filling and searching',
			'return [StringTools.hex(255, 4), StringTools.lpad("7", "0", 3), StringTools.rpad("7", "0", 3), "" + StringTools.startsWith("abc", "ab"), "" + StringTools.endsWith("abc", "bc"), "" + StringTools.contains("abc", "b")].join("|");',
			'00FF|007|700|true|true|true');
		check('StringTools, spaces and replacing',
			'return [StringTools.trim("  ab  "), StringTools.ltrim("  ab"), StringTools.rtrim("ab  "), StringTools.replace("a-b-c", "-", "+"), "" + StringTools.isSpace("a b", 1)].join("|");',
			'ab|ab|ab|a+b+c|true');
		check('StringTools, codes',
			'return StringTools.fastCodeAt("A", 0) + "," + StringTools.unsafeCodeAt("A", 0) + "," + StringTools.isEof(StringTools.fastCodeAt("A", 1));',
			'65,65,true');
		check('StringTools, html and url',
			'return [StringTools.htmlEscape("<a>&\\"", true), StringTools.htmlUnescape("&lt;a&gt;&amp;"), StringTools.urlEncode("a b&c"), StringTools.urlDecode("a%20b%26c")].join("|");',
			'&lt;a&gt;&amp;&quot;|<a>&|a%20b%26c|a b&c');
		check('StringTools, iterators',
			'return [for (c in StringTools.iterator("ab")) c].join(",") + "|" + [for (i => c in StringTools.keyValueIterator("ab")) i + ":" + c].join(",");',
			'97,98|0:97,1:98');
		check('using StringTools',
			'return "  x ".trim() + "abc".contains("b") + "7".lpad("0", 3) + "a-b".replace("-", "+");', 'xtrue007a+b',
			'', 'using StringTools;');
		check('StringBuf',
			'var b = new StringBuf(); b.add("a"); b.add(1); b.addChar(66); b.addSub("hello", 1, 3); return b.toString() + b.length;',
			'a1Bell6');
		check('EReg, groups and places',
			'var r = new EReg("(b+)(c)?", "i"); return r.match("aBBd") + "," + r.matched(0) + "," + r.matched(1) + "," + (r.matched(2) == null) + "," + r.matchedLeft() + "," + r.matchedRight() + "," + r.matchedPos().pos + "," + r.matchedPos().len;',
			'true,BB,BB,true,a,d,1,2');
		check('EReg, replace, split, map and escape',
			'return [~/[0-9]+/g.replace("a1b22", "#"), ~/,\\s*/g.split("a, b,c").join("/"), ~/[a-z]/g.map("ab1", function(e) return e.matched(0).toUpperCase()), EReg.escape("a.b*c")].join("|");',
			'a#b#|a/b/c|AB1|a\\.b\\*c');
		check('EReg, matchSub', 'var r = ~/b/; return r.matchSub("abcb", 2) + ":" + r.matchedPos().pos;', 'true:3');
		check('UnicodeString', 'var s:UnicodeString = "h\u00e9\u00e9"; return s.length + ":" + s.charCodeAt(1);',
			'3:233');
	}

	static function values(check:Check):Void {
		check('Std, parsing',
			'return [Std.parseInt("0x1F"), Std.int(Std.parseFloat("1.5e2")), Std.int(-1.5)].join(",") + (Std.parseInt("x") == null) + Math.isNaN(Std.parseFloat("x"));',
			'31,150,-1truetrue');
		check('Math, rounding',
			'return [Math.abs(-2), Math.min(1, 2), Math.max(1, 2), Math.floor(1.7), Math.ceil(1.2), Math.round(1.5), Math.ffloor(1.7), Math.fceil(1.2), Math.fround(2.5)].join(",");',
			'2,1,2,1,2,2,1,2,3');
		check('Math, curves',
			'return [Math.sqrt(9), Math.pow(2, 10), Math.sin(0), Math.cos(0), Math.tan(0), Math.asin(0), Math.acos(1), Math.atan(0), Math.atan2(0, 1), Math.exp(0), Math.log(1)].join(",");',
			'3,1024,0,1,0,0,0,0,0,1,0');
		check('Math, constants',
			'return Math.round(Math.PI * 100) + "," + Math.isNaN(Math.NaN) + "," + Math.isFinite(Math.POSITIVE_INFINITY) + "," + (Math.NEGATIVE_INFINITY < 0);',
			'314,true,false,true');
		check('Reflect, properties and copies',
			'var o = {a: 1, f: function(n:Int) return n + 1}; var c = Reflect.copy(o); Reflect.setProperty(c, "a", 5); return Reflect.getProperty(c, "a") + "," + o.a + "," + Reflect.callMethod(o, o.f, [2]) + "," + Reflect.compare(1, 2) + "," + Reflect.compare("b", "a");',
			'5,1,3,-1,1');
		check('Reflect, questions',
			'var o = {f: function(n:Int) return n + 1}; return [Reflect.isFunction(o.f), Reflect.isObject(o), Reflect.isObject(1), Reflect.compareMethods(o.f, o.f), Reflect.isEnumValue(haxe.ds.Option.None)].join(",");',
			'true,true,false,true,true');
		check('Reflect, makeVarArgs',
			'var f:Dynamic = Reflect.makeVarArgs(function(a:Array<Dynamic>):Dynamic return a.length); return f(1, 2, 3);',
			'3');
		check('Type, enums',
			'var o = Type.createEnum(haxe.ds.Option, "Some", [3]); return [Type.enumConstructor(o), "" + Type.enumIndex(o), Type.enumParameters(o).join("/"), "" + Type.enumEq(o, haxe.ds.Option.Some(3)), Type.getEnumConstructs(haxe.ds.Option).join("/"), Type.getEnumName(Type.getEnum(o)), Std.string(Type.createEnumIndex(haxe.ds.Option, 1))].join(",");',
			'Some,0,3,true,Some/None,haxe.ds.Option,None');
		check('Type, classes',
			'return [Type.getClassName(Type.getClass("x")), Type.getClassName(Type.resolveClass("haxe.ds.StringMap")), "" + (Type.resolveClass("no.Such") == null), "" + (Type.getSuperClass(haxe.ds.StringMap) == null), "" + (Type.resolveEnum("haxe.ds.Option") == haxe.ds.Option)].join(",");',
			'String,haxe.ds.StringMap,true,true,true');
		check('Type, createInstance',
			'var m:Dynamic = Type.createInstance(haxe.ds.StringMap, []); m.set("a", 1); return m.get("a");', '1');
		check('haxe.Int64',
			'var a = haxe.Int64.ofInt(5); var b = haxe.Int64.make(1, 0); return haxe.Int64.toStr(a * b + a) + "," + haxe.Int64.toInt(a) + "," + (a < b) + "," + b.high + "," + b.low;',
			'21474836485,5,true,1,0');
		check('haxe.Int64, dividing',
			'var r = haxe.Int64.divMod(haxe.Int64.ofInt(17), haxe.Int64.ofInt(5)); return haxe.Int64.toStr(r.quotient) + "," + haxe.Int64.toStr(r.modulus) + "," + haxe.Int64.toStr(haxe.Int64.fromFloat(4294967296.0));',
			'3,2,4294967296');
		check('haxe.Int32', 'var a:haxe.Int32 = 2147483647; a++; return a;', '-2147483648');
		check('haxe.DynamicAccess',
			'var d:haxe.DynamicAccess<Int> = {}; d["a"] = 1; d.set("b", 2); var k = d.keys(); k.sort(Reflect.compare); return k.join("") + d.get("a") + d.exists("c") + d.remove("a");',
			'ab1falsetrue');
		check('haxe.extern.EitherType',
			'var v:haxe.extern.EitherType<Int, String> = 3; var w:haxe.extern.EitherType<Int, String> = "x"; return "" + v + w;',
			'3x');
	}

	static function dates(check:Check):Void {
		check('Date, parts in UTC',
			'var d = Date.fromTime(86400000.0 * 365); return [d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate(), d.getUTCHours(), d.getUTCMinutes(), d.getUTCSeconds(), d.getUTCDay()].join(",");',
			'1971,0,1,0,0,0,5');
		check('Date, now',
			'var d = Date.now(); return (d.getTime() > 1.6e12) + "," + (d.getTimezoneOffset() == Date.fromTime(d.getTime()).getTimezoneOffset());',
			'true,true');
		check('DateTools, spans',
			'var p = DateTools.parse(DateTools.days(1) + DateTools.hours(2) + DateTools.minutes(3) + DateTools.seconds(4) + 5); return [p.days, p.hours, p.minutes, p.seconds, Std.int(p.ms)].join(",") + "|" + DateTools.make(p);',
			'1,2,3,4,5|93784005');
		check('haxe.Timer, made and stopped',
			'var t = haxe.Timer.delay(function() {}, 1000); t.stop(); return t != null;', 'true');
	}

	static function collections(check:Check):Void {
		check('Lambda, the rest of it',
			'var l = [3, 1, 2]; return [Lambda.mapi(l, function(i, x) return i * x).join("/"), "" + Lambda.count(l, function(x) return x > 1), "" + Lambda.indexOf(l, 2), "" + Lambda.find(l, function(x) return x < 3), "" + Lambda.findIndex(l, function(x) return x < 3), "" + Lambda.concat(l, [9]).length, "" + Lambda.list(l).length, "" + Lambda.foldi(l, function(x, a, i) return a + x * i, 0)].join(",");',
			'0/1/4,2,2,1,1,4,3,5');
		check('Lambda, iter',
			'var s = 0; Lambda.iter([1, 2], function(x) s += x); return s + Lambda.array(["a" => 5]).length;', '4');
		check('List, the rest of it',
			'var l = new List<Int>(); l.add(1); l.add(2); l.add(3); var r = l.remove(2); return l.toString() + r + l.isEmpty() + [for (i => v in l) i + ":" + v].join(",");',
			'{1, 3}truefalse0:1,1:3');
		check('haxe.ds.StringMap',
			'var m = new haxe.ds.StringMap<Int>(); m.set("a", 1); m.set("b", 2); var c = m.copy(); m.remove("a"); var keys = [for (k in c.keys()) k]; keys.sort(Reflect.compare); m.clear(); return keys.join("") + c.get("a") + m.exists("b") + [for (v in c) v].length;',
			'ab1false2');
		check('haxe.ds.IntMap',
			'var m = new haxe.ds.IntMap<String>(); m.set(1, "a"); m.set(2, "b"); var c = m.copy(); m.remove(1); var keys = [for (k in c.keys()) k]; keys.sort(Reflect.compare); m.clear(); return keys.join("") + c.get(1) + m.exists(2) + [for (k => v in c) v].length;',
			'12afalse2');
		check('haxe.ds.HashMap',
			'var m = new haxe.ds.HashMap<K, String>(); m.set(new K(1), "a"); return m.get(new K(1)) + m.exists(new K(2));',
			'afalse', '',
			'class K { var n:Int; public function new(n:Int) { this.n = n; } public function hashCode():Int return n; }');
		check('haxe.ds.ReadOnlyArray', 'var a:haxe.ds.ReadOnlyArray<Int> = [1, 2]; return a[1] + a.length;', '4');
		check('haxe.ds.Either',
			'var e:haxe.ds.Either<Int, String> = haxe.ds.Either.Right("x"); return switch (e) { case Left(n): "l" + n; case Right(s): "r" + s; };',
			'rx');
		check('haxe.ds.Vector',
			'var v = new haxe.ds.Vector<Int>(3); for (i in 0...3) v[i] = i + 1; var w = v.copy(); haxe.ds.Vector.blit(v, 0, w, 1, 2); return v.join(",") + "|" + w.toArray().join(",") + "|" + v.map(function(x) return x * 2).join(",") + "|" + v.length;',
			'1,2,3|1,1,2|2,4,6|3');
		check('haxe.iterators',
			'return [for (k => v in new haxe.iterators.ArrayKeyValueIterator(["a"])) k + v].join("") + [for (c in new haxe.iterators.StringIterator("a")) c].join("");',
			'0a97');
		check('IntIterator', 'return [for (i in new IntIterator(0, 3)) i].join("");', '012');
		check('library types imported',
			'var m = new IntMap<String>(); m.set(1, Json.stringify([1])); return m.get(1) + Md5.encode("a").substr(0, 4) + Bytes.ofString("ab").length + Path.extension("a.b");',
			'[1]0cc12b', '',
			'import haxe.ds.IntMap; import haxe.Json; import haxe.crypto.Md5; import haxe.io.Bytes; import haxe.io.Path;');
	}

	static function streams(check:Check):Void {
		check('haxe.io.Bytes, numbers',
			'var b = haxe.io.Bytes.alloc(16); b.setDouble(0, 1.5); b.setFloat(8, 2.5); b.setInt32(12, -7); return [b.getDouble(0), b.getFloat(8), b.getInt32(12), b.sub(8, 8).length, b.compare(b)].join(",") + haxe.io.Bytes.ofHex("0aff").toHex();',
			'1.5,2.5,-7,8,00aff');
		check('haxe.io.Bytes, blit and fill',
			'var b = haxe.io.Bytes.alloc(4); b.fill(0, 4, 1); b.blit(1, haxe.io.Bytes.ofHex("0aff"), 0, 2); return b.toHex() + b.getUInt16(1);',
			'010aff0165290');
		check('haxe.io.BytesInput',
			'var i = new haxe.io.BytesInput(haxe.io.Bytes.ofString("ab\\ncd")); var l = i.readLine(); var c = i.readByte(); return l + c + i.readAll().toString() + i.position;',
			'ab99d5');
		check('haxe.io.BytesOutput, big endian',
			'var o = new haxe.io.BytesOutput(); o.bigEndian = true; o.writeInt16(258); o.writeByte(7); o.writeFloat(1); return o.length + o.getBytes().toHex();',
			'70102073f800000');
		check('haxe.io.Eof',
			'try { new haxe.io.BytesInput(haxe.io.Bytes.alloc(0)).readByte(); return "no"; } catch (e:haxe.io.Eof) { return "eof"; }',
			'eof');
		check('haxe.io.StringInput', 'var i = new haxe.io.StringInput("a\\nb"); return i.readLine() + i.readLine();',
			'ab');
		check('haxe.io.Path, the rest of it',
			'return [haxe.io.Path.directory("a/b.c"), haxe.io.Path.extension("a/b.c"), haxe.io.Path.withExtension("a/b.c", "d"), haxe.io.Path.withoutDirectory("a/b.c"), haxe.io.Path.addTrailingSlash("a"), haxe.io.Path.removeTrailingSlashes("a//"), "" + haxe.io.Path.isAbsolute("/a")].join(",");',
			'a,c,a/b.d,b.c,a/,a,true');
		check('haxe.io.UInt8Array', 'var u = new haxe.io.UInt8Array(4); u[1] = 300; return u[1] + "," + u.length;',
			'44,4');
		check('haxe.io.Float32Array', 'var f = haxe.io.Float32Array.fromArray([1.5, 2.5]); return f[1] + f.length;',
			'4.5');
		check('haxe.io.Int32Array', 'var f = haxe.io.Int32Array.fromArray([1, -2]); f[0] = 5; return f[0] + f[1];',
			'3');
	}

	static function codes(check:Check):Void {
		check('haxe.crypto.Base64',
			'return haxe.crypto.Base64.decode("aGk=").toString() + haxe.crypto.Base64.urlEncode(haxe.io.Bytes.ofString("??>"));',
			'hiPz8-');
		check('haxe.crypto.Sha224', 'return haxe.crypto.Sha224.encode("a").substr(0, 8);', 'abd37534');
		check('haxe.crypto.Adler32', 'return haxe.crypto.Adler32.make(haxe.io.Bytes.ofString("a"));', '6422626');
		check('haxe.crypto.Hmac',
			'return new haxe.crypto.Hmac(haxe.crypto.Hmac.HashMethod.MD5).make(haxe.io.Bytes.ofString("key"), haxe.io.Bytes.ofString("The quick brown fox jumps over the lazy dog")).toHex().substr(0, 8);',
			'80070713');
		check('haxe.crypto.BaseCode', 'return haxe.crypto.BaseCode.encode("hi", "0123456789abcdef");', '6869');
		check('haxe.format',
			'return haxe.format.JsonPrinter.print([1], null, null) + haxe.format.JsonParser.parse("[2]")[0];', '[1]2');
		check('haxe.Serializer, more than arrays',
			'var o:Dynamic = haxe.Unserializer.run(haxe.Serializer.run({a: [1.5], m: ["k" => 1], b: haxe.io.Bytes.ofString("hi")})); return o.a[0] + "," + o.m.get("k") + "," + o.b.toString();',
			'1.5,1,hi');
		check('Xml, made by hand',
			'var x = Xml.createDocument(); var a = Xml.createElement("a"); a.set("k", "v"); a.addChild(Xml.createCData("<")); a.addChild(Xml.createComment("c")); x.addChild(a); return x.toString() + [for (k in a.attributes()) k].join("") + a.exists("k") + (a.nodeType == Xml.Element);',
			'<a k="v"><![CDATA[<]]><!--c--></a>ktruetrue');
		check('haxe.xml.Printer', 'return haxe.xml.Printer.print(Xml.parse("<a><b/></a>"), false);', '<a><b/></a>');
	}

	static function others(check:Check):Void {
		check('haxe.exceptions',
			'try { throw new haxe.exceptions.NotImplementedException(); } catch (e:haxe.Exception) { return e.message + new haxe.exceptions.ArgumentException("n", "bad").argument; }',
			'Not implementedn');
		check('haxe.ValueException', 'return new haxe.ValueException(3).value;', '3');
		check('haxe.CallStack',
			'return (haxe.CallStack.callStack().length >= 0) + "," + (haxe.CallStack.toString([haxe.CallStack.StackItem.Module("A")]).indexOf("A") > 0);',
			'true,true');
		check('haxe.Http, made',
			'var h = new haxe.Http("http://localhost"); h.addHeader("a", "b"); h.setParameter("c", "d"); return h.url;',
			'http://localhost');
		check('haxe.Log',
			'return haxe.Log.formatOutput("x", {fileName: "A.hx", lineNumber: 3, className: "A", methodName: "f"});',
			'A.hx:3: x');
	}
}
