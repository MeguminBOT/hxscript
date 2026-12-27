package cases;

import Corpus.Check;

/** Maps of every key type. */
class Maps {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('map literal of text keys', 'var m = ["a" => 1, "b" => 2]; return m["a"] + m.get("b");', '3');
		check('map literal of int keys', 'var m = [1 => "x", 5 => "y"]; return m[5] + m.exists(1) + m.exists(2);',
			'ytruefalse');
		check('map set remove exists',
			'var m = new Map<String, Int>(); m.set("a", 1); m["b"] = 2; var r = m.remove("a"); return r + "," + m.remove("z") + "," + m.exists("a") + "," + m["b"];',
			'true,false,false,2');
		check('missing key', 'var m = ["a" => 1]; return m["zz"] == null;', 'true');
		check('map keys and values sorted',
			'var m = ["b" => 2, "a" => 1]; var k = [for (x in m.keys()) x]; k.sort(Reflect.compare); var v = [for (x in m) x]; v.sort(Reflect.compare); return k.join("") + v.join("");',
			'ab12');
		check('map key value loop',
			'var m = ["b" => 2, "a" => 1]; var s = 0; for (k => v in m) s += v * k.length; return s;', '3');
		check('map comprehension', 'var m = [for (i in 0...3) i => i * i]; return m[2] + m[1];', '5');
		check('map copy and clear',
			'var m = [1 => 1]; var c = m.copy(); m.clear(); return Lambda.count(m) + "," + Lambda.count(c);', '0,1');
		check('map of objects as keys',
			'var a = {n: 1}; var b = {n: 1}; var m = new Map<{n:Int}, String>(); m[a] = "a"; m[b] = "b"; return m[a] + m[b];',
			'ab');
		check('map of class instances as keys',
			'var a = new K(); var b = new K(); var m:Map<K, Int> = [a => 1, b => 2]; return m[a] * 10 + m[b];', '12',
			'', 'class K { public function new() {} }');
		check('map of enum values as keys',
			'var m = new Map<Kind, Int>(); m[A] = 1; m[B(2)] = 2; return m[A] + m[B(2)] * 10 + (m.exists(B(3)) ? 1 : 0);',
			'21', '', 'enum Kind { A; B(n:Int); }');
		check('map as an argument', 'function f(m:Map<String, Int>):Int return m["k"]; return f(["k" => 7]);', '7');
		check('map text', 'var m = ["a" => 1]; return m.toString();', '[a => 1]');
		check('map in a map', 'var m = ["a" => ["b" => 3]]; m["a"]["c"] = 4; return m["a"]["b"] + m["a"]["c"];', '7');
		check('string map class',
			'var m = new haxe.ds.StringMap<Int>(); m.set("a", 3); return m.get("a") + (m.exists("b") ? 1 : 0);', '3');
		check('int map class', 'var m = new haxe.ds.IntMap<String>(); m.set(3, "c"); return m.get(3);', 'c');
		check('empty map typed', 'var m:Map<Int, String> = []; m[1] = "a"; return m[1];', 'a');
		check('text keys that look like numbers',
			'var m = ["1" => "a", "01" => "b", "1.0" => "c"]; m.set("2", "d"); m.remove("1"); var keys = [for (k in m.keys()) k + ":" + Std.isOfType(k, String)]; keys.sort(Reflect.compare); return keys.join(",") + "|" + m.exists("1") + m.get("01") + m.exists("");',
			'01:true,1.0:true,2:true|falsebfalse');
		check('text keys that a target uses itself',
			'var names = ["toString", "hasOwnProperty", "__proto__", "constructor", "length", "__index", "h", "__class__", ""]; var m = new Map<String, Int>(); var before = [for (n in names) m.exists(n)]; for (i => n in names) m[n] = i; var keys = [for (k in m.keys()) k]; return before.contains(true) + "," + [for (n in names) m[n]].join("") + "," + keys.length + "," + m.remove("__proto__") + m.exists("__proto__");',
			'false,012345678,9,truefalse');
		check('int keys at the ends of the range',
			'var m = [-1 => "a", 0 => "b", 2147483647 => "c", -2147483648 => "d"]; var keys = [for (k in m.keys()) k]; keys.sort(Reflect.compare); return keys.join(",") + m[-1] + m[0] + m[2147483647] + m[-2147483648];',
			'-2147483648,-1,0,2147483647abcd');
		check('a key holding null',
			'var m = ["a" => null]; m["b"] = null; return m.exists("a") + "," + (m["a"] == null) + "," + m.exists("b") + "," + [for (k in m.keys()) k].length + "," + m.remove("a") + m.exists("a");',
			'true,true,true,2,truefalse');
		check('map stored in a field', 'held["x"] = 3; held["x"] += 2; return held["x"];', '5',
			'static var held:Map<String, Int> = new Map();');
		check('empty literal put into a declared map',
			'var m:Map<String, Int> = ["a" => 1]; m = []; m["b"] = 2; return m.exists("a") + "," + m["b"];', 'false,2');
		check('enum values as keys of a literal',
			'var m = [B(1) => "one", A => "a", B(2) => "two"]; return m.get(B(1)) + m.get(B(2)) + m.get(A) + m.exists(B(3));',
			'onetwoafalse', '', 'enum E { A; B(i:Int); }');
		check('kind of a map with enum values as keys',
			'var m = [B(1) => 1]; return (m is haxe.ds.EnumValueMap) + "," + (m is haxe.ds.StringMap);', 'true,false', '',
			'enum E { A; B(i:Int); }');
		check('empty map as a text', 'return new Map<String, Int>().toString() + new Map<{}, Int>().toString();', '[][]');
	}
}
