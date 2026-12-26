package cases;

import Corpus.Check;

/** The standard library as a script reaches it. */
class Library {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('Lambda',
			'var l = [3, 1, 2]; return [Lambda.has(l, 3), Lambda.exists(l, function(x) return x > 2), Lambda.foreach(l, function(x) return x > 0), Lambda.empty(l)].join(",") + [Lambda.fold(l, function(x, a) return a + x, 0), Lambda.count(l), Lambda.indexOf(l, 2), Lambda.find(l, function(x) return x < 3)].join(",");',
			'true,true,true,false6,3,2,1');
		check('using Lambda',
			'return [1, 2, 3].map(function(x) return x * 2).fold(function(x, a) return a + x, 0) + [1, 2].array().length;',
			'14', '', 'using Lambda;');
		check('Lambda flatten and flatMap',
			'return Lambda.flatten([[1], [2, 3]]).join(",") + Lambda.flatMap([1, 2], function(x) return [x, x]).join("");',
			'1,2,31122');
		check('List',
			'var l = new List<Int>(); l.add(1); l.add(2); l.push(0); return l.join(",") + l.length + l.first() + l.last() + l.pop();',
			'0,1,23020');
		check('List map and filter',
			'var l = new List<Int>(); for (i in 0...5) l.add(i); return l.filter(function(x) return x > 2).map(function(x) return x * 2).join(",");',
			'6,8');
		check('GenericStack',
			'var s = new haxe.ds.GenericStack<Int>(); s.add(1); s.add(2); return s.pop() + "," + s.first() + "," + s.isEmpty();',
			'2,1,false');
		check('BalancedTree',
			'var t = new haxe.ds.BalancedTree<Int, String>(); t.set(2, "b"); t.set(1, "a"); return [for (v in t) v].join("") + t.exists(2);',
			'abtrue');
		check('ArraySort is stable',
			'var a = [{k: 1, n: "a"}, {k: 0, n: "b"}, {k: 1, n: "c"}]; haxe.ds.ArraySort.sort(a, function(x, y) return x.k - y.k); return [for (v in a) v.n].join("");',
			'bac');
		check('Json stringify',
			'return haxe.Json.stringify([1, "a", null, true, 1.5]) + haxe.Json.stringify({a: [1]});',
			'[1,"a",null,true,1.5]{"a":[1]}');
		check('Json parse',
			'var o:Dynamic = haxe.Json.parse(\'{"a": [1, 2, {"b": "c"}], "n": null, "f": 1.5}\'); return o.a[2].b + o.a[1] + o.f + (o.n == null);',
			'c21.5true');
		check('Json pretty', 'return haxe.Json.stringify({a: 1}, null, "  ");', '{\n  "a": 1\n}');
		check('Json replacer',
			'return haxe.Json.stringify({a: 1}, function(k:Dynamic, v:Dynamic):Dynamic return k == "a" ? 5 : v);',
			'{"a":5}');
		check('Json error', 'try { haxe.Json.parse("{x"); return "no"; } catch (e:Dynamic) return "caught";', 'caught');
		check('Serializer',
			'var s = haxe.Serializer.run([1, 2, null, "a"]); var b:Array<Dynamic> = haxe.Unserializer.run(s); return s + b.length;',
			'ai1i2ny1:ah4');
		check('Bytes',
			'var b = haxe.io.Bytes.alloc(4); b.set(0, 300); b.setUInt16(1, 513); return b.get(0) + "," + b.get(1) + "," + b.get(2) + "," + b.toHex();',
			'44,1,2,2c010200');
		check('Bytes of text',
			'var b = haxe.io.Bytes.ofString("héy"); return b.length + b.toString() + b.getString(0, 1);', '4héyh');
		check('BytesBuffer',
			'var b = new haxe.io.BytesBuffer(); b.addByte(65); b.addString("bc"); return b.getBytes().toString();',
			'Abc');
		check('BytesInput and output',
			'var o = new haxe.io.BytesOutput(); o.writeInt32(258); o.writeString("x"); var i = new haxe.io.BytesInput(o.getBytes()); return i.readInt32() + i.readString(1);',
			'258x');
		check('Path',
			'var p = new haxe.io.Path("a/b/c.txt"); return [p.dir, p.file, p.ext, haxe.io.Path.join(["a", "b"]), haxe.io.Path.withoutExtension("x.y"), haxe.io.Path.normalize("a/../b")].join(",");',
			'a/b,c,txt,a/b,x,b');
		check('Md5 Sha1 Base64 Crc32',
			'return haxe.crypto.Md5.encode("a").substr(0, 6) + haxe.crypto.Sha1.encode("a").substr(0, 6) + haxe.crypto.Base64.encode(haxe.io.Bytes.ofString("hi")) + haxe.crypto.Crc32.make(haxe.io.Bytes.ofString("a"));',
			'0cc17586f7e4aGk=-390611389');
		check('Sha256', 'return haxe.crypto.Sha256.encode("a").substr(0, 10);', 'ca978112ca');
		check('Date parts',
			'var d = new Date(2020, 1, 29, 13, 5, 7); return [d.getFullYear(), d.getMonth(), d.getDate(), d.getHours(), d.getMinutes(), d.getSeconds(), d.getDay()].join(",");',
			'2020,1,29,13,5,7,6');
		check('Date text',
			'return new Date(2020, 1, 29, 13, 5, 7).toString() + DateTools.format(new Date(2020, 0, 2, 3, 4, 5), "%Y/%m/%d %H-%M");',
			'2020-02-29 13:05:072020/01/02 03-04');
		check('Date arithmetic',
			'var d = new Date(2020, 1, 28, 0, 0, 0); return DateTools.delta(d, DateTools.days(2)).getDate() + "," + DateTools.getMonthDays(d);',
			'1,29');
		check('Date from text', 'return Date.fromString("2021-03-04 05:06:07").getMinutes();', '6');
		check('Template',
			'return new haxe.Template("Hi ::name:: ::if (n > 1)::many::else::one::end::").execute({name: "Bo", n: 2});',
			'Hi Bo many');
		check('Xml parse',
			'var x = Xml.parse(\'<a k="v"><b>t</b><b/></a>\').firstElement(); var n = 0; for (e in x.elementsNamed("b")) n++; return x.nodeName + x.get("k") + n + x.firstElement().firstChild().nodeValue;',
			'av2t');
		check('Xml access',
			'var a = new haxe.xml.Access(Xml.parse(\'<r><i n="1"/><i n="2"/></r>\').firstElement()); return [for (i in a.nodes.i) i.att.n].join(",");',
			'1,2');
		check('Xml build',
			'var e = Xml.createElement("a"); e.set("k", "1"); e.addChild(Xml.createPCData("t")); return e.toString();',
			'<a k="1">t</a>');
		check('EnumFlags',
			'var f = new haxe.EnumFlags<E>(); f.set(A); f.set(C); f.unset(A); return f.has(A) + "," + f.has(C) + "," + f.toInt();',
			'false,true,4', '', 'enum E { A; B; C; }');
		check('EnumTools',
			'return haxe.EnumTools.createByName(E, "B").getName() + haxe.EnumTools.getConstructors(E).join("");',
			'BABC', '', 'enum E { A; B; C; }');
		check('Std.random in range',
			'var ok = true; for (i in 0...50) { var r = Std.random(3); if (r < 0 || r > 2) ok = false; } return ok;',
			'true');
		check('Math.random in range', 'var r = Math.random(); return r >= 0 && r < 1;', 'true');
		check('Timer stamp moves on', 'var a = haxe.Timer.stamp(); return haxe.Timer.stamp() >= a;', 'true');
		check('haxe.Log trace replaced',
			'var got = ""; var old = haxe.Log.trace; haxe.Log.trace = function(v:Dynamic, ?i:haxe.PosInfos) got += v; trace("a"); trace(1); haxe.Log.trace = old; return got;',
			'a1');
		check('ObjectMap',
			'var k = {a: 1}; var m = new haxe.ds.ObjectMap<{a:Int}, Int>(); m.set(k, 4); return m.get(k) + (m.exists({a: 1}) ? 1 : 0);',
			'4');
		check('EnumValueMap', 'var m = new haxe.ds.EnumValueMap<E, Int>(); m.set(B(1), 4); return m.get(B(1));', '4',
			'', 'enum E { A; B(n:Int); }');
		check('WeakMap free iterators',
			'var it = new haxe.iterators.ArrayIterator([1, 2]); var s = 0; for (v in it) s += v; return s;', '3');
		check('Resource missing', 'return haxe.Resource.getString("no such thing") == null;', 'true');
		check('Int64 parse', 'return haxe.Int64.toStr(haxe.Int64.parseString("9007199254740993"));',
			'9007199254740993');
		check('FPHelper', 'return haxe.io.FPHelper.floatToI32(1.5);', '1069547520');
	}
}
