package cases;

import Corpus.Check;

/** Arrays, comprehensions and vectors. */
class Arrays {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('literal and length', 'var a = [1, 2, 3]; return a.length;', '3');
		check('write past the end', 'var a = ["a"]; a[3] = "b"; return a.length + ":" + a[2];', '4:null');
		check('read past the end', 'var a = ["x"]; return a[5] == null;', 'true');
		check('push pop shift unshift',
			'var a = [1, 2, 3]; var r = [a.push(4), a.pop(), a.shift()]; a.unshift(9); return r.join(",") + "|" + a.join(",");',
			'4,4,1|9,2,3');
		check('insert and remove',
			'var a = [1, 2, 3, 2]; a.insert(1, 9); a.insert(-1, 8); var r = a.remove(2); return a.join(",") + r + a.remove(77);',
			'1,9,3,8,2truefalse');
		check('splice', 'var a = [1, 2, 3, 4, 5]; var b = a.splice(1, 2); return a.join(",") + "|" + b.join(",");',
			'1,4,5|2,3');
		check('splice from the end',
			'var a = [1, 2, 3, 4, 5]; var b = a.splice(-2, 5); return a.join(",") + "|" + b.join(",");', '1,2,3|4,5');
		check('slice forms',
			'var a = [1, 2, 3, 4]; return [a.slice(1).join(""), a.slice(1, 3).join(""), a.slice(-2).join(""), a.slice(0, -1).join("")].join(",");',
			'234,23,34,123');
		check('concat and copy',
			'var a = [1, 2]; var b = a.copy(); b.push(3); return a.concat(b).join(",") + a.length;', '1,2,1,2,32');
		check('sort numbers', 'var a = [3, 1, 10, 2]; a.sort(function(x, y) return x - y); return a.join(",");',
			'1,2,3,10');
		check('sort text with Reflect.compare',
			'var a = ["b", "a", "C"]; a.sort(Reflect.compare); return a.join(",");', 'C,a,b');
		check('reverse', 'var a = [1, 2, 3]; a.reverse(); return a.join(",");', '3,2,1');
		check('map and filter',
			'return [1, 2, 3, 4].filter(function(x) return x % 2 == 0).map(function(x) return x * x).join(",");',
			'4,16');
		check('indexOf forms on an array',
			'var a = [1, 2, 1]; return [a.indexOf(1), a.indexOf(1, 1), a.lastIndexOf(1), a.indexOf(5)].join(",") + a.contains(2);',
			'0,2,2,-1true');
		check('resize', 'var a = [1, 2, 3]; a.resize(1); a.resize(2); return a.length + ":" + a[0];', '2:1');
		check('index and value loop', 'var s = ""; for (i => v in ["a", "b"]) s += i + v; return s;', '0a1b');
		check('array comprehension', 'return [for (i in 0...5) if (i % 2 == 0) i * i].join(",");', '0,4,16');
		check('nested comprehension', 'return [for (i in 0...3) for (j in 0...i) i * 10 + j].join(",");', '10,20,21');
		check('while comprehension', 'var n = 5; return [while (n > 0) n--].join(",");', '5,4,3,2,1');
		check('comprehension with a block', 'return [for (i in 0...3) { var j = i + 1; j * 2; }].join(",");', '2,4,6');
		check('comprehension of functions',
			'var fs = [for (i in 0...3) function() return i]; return fs[0]() + fs[1]() * 10 + fs[2]() * 100;', '210');
		check('two dimensional array',
			'var g = [for (y in 0...2) [for (x in 0...3) x + y * 3]]; g[1][2] = 9; return g.map(function(r) return r.join("")).join("/");',
			'012/349');
		check('array of objects', 'var a = [{n: 1}, {n: 2}]; a[1].n += 5; return a[0].n + a[1].n;', '8');
		check('array iterator by hand',
			'var it = [1, 2].iterator(); var s = 0; while (it.hasNext()) s += it.next(); return s;', '3');
		check('array key value iterator',
			'var it = ["x", "y"].keyValueIterator(); var s = ""; while (it.hasNext()) { var e = it.next(); s += e.key + e.value; } return s;',
			'0x1y');
		check('array grows while looped',
			'var a = [1, 2]; var n = 0; for (v in a) { n++; if (a.length < 4) a.push(v); } return n;', '4');
		check('trailing comma in a literal', 'var a = [1, 2,]; return a.length;', '2');
		check('searching from an index counted from the end',
			'var a = [1, 2, 1, 2]; var b:Array<Dynamic> = [1, "x", 1, "x"]; var c = ["p", "q", "p"]; return [a.indexOf(1, -2), a.indexOf(1, -9), a.lastIndexOf(2, -2), a.lastIndexOf(2, -9), b.indexOf("x", -1), b.indexOf(1, -9), b.lastIndexOf("x", -2), c.indexOf("p", -1), c.lastIndexOf("q", -3)].join(",");',
			'2,0,1,-1,3,0,1,2,-1');
		check('elements outside an array of texts',
			'var a = ["p", "q"]; var i = -1; return (a[i] == null) + "," + (a[2] == null) + "," + (a[-5] == null) + "," + a.length;',
			'true,true,true,2');
		check('array of Null<Int>', 'var a:Array<Null<Int>> = [1, null, 3]; return a[1] == null;', 'true');
		check('array ending in null',
			'var a:Array<Null<Int>> = [1, null]; a.push(null); var s = a.length + ":" + a.join(",") + ":" + [for (x in a) x == null].join(","); var last = a.pop(); return s + ":" + (last == null) + a.length + ":" + a.concat([null]).length + ":" + a.indexOf(null) + ":" + a.copy().length;',
			'3:1,null,null:false,true,true:true2:3:1:2');
		check('array of nulls only',
			'var a:Array<String> = [null, null]; a.unshift(null); a.insert(1, null); return a.length + ":" + a.slice(1, 3).length + ":" + a.splice(0, 2).length + ":" + a.length + ":" + (a.shift() == null) + a.length + ":" + a.contains(null);',
			'4:2:2:2:true1:true');
		check('typed array of floats given ints', 'var a:Array<Float> = [1, 2]; a.push(3); return a[2] / 2;', '1.5');
		check('literal of one element', 'var n = 0; function f():Int { n++; return n; } var a = [f()]; return a[0] + ":" + n;', '1:1');
		check('array to text', 'return "" + [1, 2] + [];', '[1,2][]');
		check('array equality is identity', 'var a = [1]; var b = [1]; return (a == b) + "," + (a == a);',
			'false,true');
		check('array toString of text', 'return ["a", "b"].toString();', '[a,b]');
		check('vector', 'var v = new haxe.ds.Vector<Int>(3); v[0] = 4; v[2] = 5; return v.length + v[0] + v[2];', '12');
		check('vector from an array',
			'var v = haxe.ds.Vector.fromArrayCopy([3, 1, 2]); v.sort(function(a, b) return a - b); return v.toArray().join(",");',
			'1,2,3');
		check('a write asks for the array, then the place, then the value',
			'var log:Array<String> = []; var a = [1]; var of = function(l:Array<Int>):Array<Int> { log.push("l"); return l; }; var at = function(i:Int):Int { log.push("i" + i); return i; }; var to = function(v:Int):Int { log.push("v" + v); return v; }; var got = of(a)[at(3)] = to(4); return got + " " + a.join(",") + " " + log.join(",");',
			'4 1,0,0,4 l,i3,v4');
	}
}
