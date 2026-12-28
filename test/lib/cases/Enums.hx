package cases;

import Corpus.Check;

/** Enums and pattern matching. */
class Enums {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('constructors with arguments',
			'var e = B(3, "x"); return switch (e) { case A: "a"; case B(n, s): s + n; };', 'x3', '',
			'enum E { A; B(n:Int, s:String); }');
		check('match with a guard',
			'function f(e:E):String return switch (e) { case B(n) if (n > 5): "big"; case B(n): "n" + n; case A: "a"; }; return f(B(9)) + f(B(2)) + f(A);',
			'bign2a', '', 'enum E { A; B(n:Int); }');
		check('nested match',
			'function f(e:E):Int return switch (e) { case Add(Num(a), Num(b)): a + b; case Add(a, b): 100; case Num(n): n; }; return f(Add(Num(1), Num(2))) + f(Add(Add(Num(1), Num(1)), Num(3))) + f(Num(7));',
			'110', '', 'enum E { Num(n:Int); Add(a:E, b:E); }');
		check('recursive evaluator',
			'function ev(e:E):Int return switch (e) { case Num(n): n; case Add(a, b): ev(a) + ev(b); case Mul(a, b): ev(a) * ev(b); }; return ev(Add(Num(2), Mul(Num(3), Num(4))));',
			'14', '', 'enum E { Num(n:Int); Add(a:E, b:E); Mul(a:E, b:E); }');
		check('or patterns',
			'function f(e:E):Int return switch (e) { case A | B: 1; case C(1 | 2): 2; case C(_): 3; }; return f(A) + f(B) * 10 + f(C(2)) * 100 + f(C(5)) * 1000;',
			'3211', '', 'enum E { A; B; C(n:Int); }');
		check('or pattern that binds',
			'function f(e:E):Int return switch (e) { case L(n) | R(n): n; }; return f(L(1)) + f(R(20));', '21', '',
			'enum E { L(n:Int); R(n:Int); }');
		check('equality of enum values',
			'return [A == A, Type.enumEq(B(1), B(1)), Type.enumEq(B(1), B(2)), B(1).equals(B(1))].join(",");',
			'true,true,false,true', '', 'enum E { A; B(n:Int); }');
		check('enum index name and parameters',
			'var e = B(3); return e.getIndex() + e.getName() + e.getParameters()[0];', '1B3', '',
			'enum E { A; B(n:Int); }');
		check('enum match method', 'var e = B(3); return [e.match(B(_)), e.match(B(4)), e.match(A)].join(",");',
			'true,false,false', '', 'enum E { A; B(n:Int); }');
		check('enum by name',
			'return Std.string(Type.createEnum(E, "B", [4])) + Type.getEnumConstructs(E).join(",") + Type.allEnums(E).length;',
			'B(4)A,B,C2', '', 'enum E { A; B(n:Int); C; }');
		check('enum qualified', 'var e = E.B(2); return switch (e) { case E.A: 0; case E.B(n): n; };', '2', '',
			'enum E { A; B(n:Int); }');
		check('enum with an optional argument',
			'function f(e:E):String return switch (e) { case A(n, s): n + "" + s; }; return f(A(1)) + f(A(2, "x"));',
			'1null2x', '', 'enum E { A(n:Int, ?s:String); }');
		check('generic enum',
			'function f(o:Opt<Int>):Int return switch (o) { case Some(v): v; case None: -1; }; return f(Some(4)) + f(None);',
			'3', '', 'enum Opt<T> { Some(v:T); None; }');
		check('haxe.ds.Option', 'var o:Option<Int> = Some(3); return switch (o) { case Some(v): v; case None: 0; };',
			'3', '', 'import haxe.ds.Option;');
		check('enum constructor as a function',
			'return [1, 2].map(B).map(function(e) return switch (e) { case B(n): n * 2; default: 0; }).join(",");',
			'2,4', '', 'enum E { A; B(n:Int); }');
		check('enum in an array and a map',
			'var l = [A, B(1), B(2)]; return l.filter(function(e) return e.match(B(_))).length;', '2', '',
			'enum E { A; B(n:Int); }');
		check('switch on several values',
			'function f(a:Int, b:Bool):String return switch [a, b] { case [1, true]: "x"; case [1, _]: "y"; case [_, true]: "z"; case _: "w"; }; return f(1, true) + f(1, false) + f(2, true) + f(2, false);',
			'xyzw');
		check('array patterns',
			'function f(a:Array<Int>):String return switch (a) { case []: "e"; case [x]: "1" + x; case [1, y]: "o" + y; case [x, y]: "2" + x + y; case _: "m"; }; return f([]) + f([5]) + f([1, 7]) + f([2, 3]) + f([1, 2, 3]);',
			'e15o7223m');
		check('structure patterns',
			'function f(o:{k:String, n:Int}):String return switch (o) { case {k: "a", n: 1}: "a1"; case {k: "a", n: n}: "a" + n; case {n: 5}: "five"; case _: "no"; }; return f({k: "a", n: 1}) + f({k: "a", n: 9}) + f({k: "z", n: 5}) + f({k: "z", n: 6});',
			'a1a9fiveno');
		check('structure patterns with a field that may be missing',
			'function f(o:{n:Int, ?k:String}):String return switch (o) { case {k: null, n: 1}: "none"; case {k: k}: "k" + k; }; return f({n: 1}) + f({n: 2}) + f({n: 1, k: "x"});',
			'noneknullkx');
		check('nested structure patterns with a field that may be missing',
			'function f(l:Array<Part>):String return switch (l) { case [{of: {name: null}}]: "nameless"; case [{of: {name: n}}, _]: "two " + n; case _: "other"; }; return f([{of: {}}]) + "," + f([{of: {name: "a"}}, {of: {}}]) + "," + f([{of: {}}, {of: {}}]) + "," + f([]);',
			'nameless,two a,two null,other', '', 'typedef Named = {?name:String}; typedef Part = {of:Named};');
		check('extractor patterns',
			'function f(s:String):String return switch (s) { case _.toLowerCase() => "yes": "Y"; case _.length => 3: "three"; case _: "?"; }; return f("YES") + f("abc") + f("zz");',
			'Ythree?');
		check('extractor with a function',
			'function f(n:Int):String return switch (n) { case (_ % 2) => 0: "even"; case _: "odd"; }; return f(4) + f(3);',
			'evenodd');
		check('capture variable',
			'function f(n:Int):Int return switch (n) { case 0: 100; case var x if (x > 5): x * 2; case var x: x; }; return f(0) + f(9) + f(2);',
			'120');
		check('capture of a whole value',
			'function f(e:E):Int return switch (e) { case x = B(n) if (n > 1): x.getIndex() * 10 + n; case _: 0; }; return f(B(3)) + f(B(1));',
			'13', '', 'enum E { A; B(n:Int); }');
		check('null pattern',
			'function f(s:Null<String>):String return switch (s) { case null: "none"; case "a": "A"; case v: v; }; return f(null) + f("a") + f("q");',
			'noneAq');
		check('comparing with an enum value that is null',
			'var none:E = null; return [Type.enumEq(none, B(1)), Type.enumEq(B(1), none), Type.enumEq(none, none), Type.enumEq(B(1), B(1)), Type.enumEq(B(1), B(2)), Type.enumEq(A, B(1))].join(",");',
			'false,false,true,true,false,false', '', 'enum E { A; B(n:Int); }');
		check('regular expression in a guard',
			'function f(s:String):Int return switch (s) { case v if (~/^[0-9]+$$/.match(v)): 1; case _: 0; }; return f("12") * 10 + f("a");',
			'10');
		check('enum static extension', 'return A.label() + B(2).label();', 'ab2', '', '
			using world.T.Ext;
			enum E { A; B(n:Int); }
			class Ext { public static function label(e:E):String return switch (e) { case A: "a"; case B(n): "b" + n; } }
		');
		check('switch as a statement with blocks',
			'var r = ""; for (i in 0...3) switch (i) { case 0: { r += "z"; } case 1: r += "o"; r += "!"; default: r += "d"; } return r;',
			'zo!d');
		check('switch over an enum abstract',
			'function f(m:Mode):Int return switch (m) { case Fast: 1; case Slow: 2; }; return f(Fast) * 10 + f(Slow);',
			'12', '', 'enum abstract Mode(String) { var Fast = "f"; var Slow = "s"; }');
		check('one blank for all arguments of a constructor', 'return [for (e in [P(1, 2), Q(3), R]) switch (e) { case P(_): "p"; case Q(_): "q"; case R: "r"; }].join("");', 'pqr', '',
			'enum E { P(a:Int, b:Int); Q(a:Int); R; }');
		check('values with an argument left out compared', 'var a = B(2, "t"); var b = B(2); var c = D(A, null); var d = D(A, A); return [Type.enumEq(a, b), Type.enumEq(b, a), Type.enumEq(b, B(2)), Type.enumEq(a, B(2, "t")), a.equals(b), b.equals(B(2)), Type.enumEq(c, d), Type.enumEq(d, c), Type.enumEq(c, D(A, null)), Type.enumEq(D(b, a), D(a, b)), Type.enumEq(D(b, a), D(B(2), B(2, "t")))].join(",");',
			'false,false,true,true,false,true,false,false,true,false,true', '', 'enum E { A; B(n:Int, ?s:String); D(a:E, b:E); }');
		check('values with an argument left out in patterns', 'function f(e:E):String return switch (e) { case B(2, null): "none"; case B(2, "t"): "t"; case B(_, s): "s" + s; case D(null, _): "first"; case D(_, null): "second"; case D(B(n, null), _): "n" + n; case _: "other"; }; return [B(2), B(2, "t"), B(2, "q"), B(1), D(null, A), D(A, null), D(B(5), A), D(B(5, "x"), A), A].map(f).join(",");',
			'none,t,sq,snull,first,second,n5,other,other', '', 'enum E { A; B(n:Int, ?s:String); D(a:E, b:E); }');
		check('values with an argument left out as keys', 'var m = [B(2, "t") => 1, B(2) => 2, D(A, null) => 3]; m[D(A, A)] = 4; return [m[B(2)], m[B(2, "t")], m[D(A, null)], m[D(A, A)], m.exists(B(1)) ? 1 : 0, m.remove(B(2)) ? 1 : 0, m.exists(B(2, "t")) ? 1 : 0].join(",");',
			'2,1,3,4,0,1,1', '', 'enum E { A; B(n:Int, ?s:String); D(a:E, b:E); }');
		check('values with an argument left out looked for in a list', 'var a = B(2, "t"); var b = B(2); var c = D(A, null); var l = [a, D(A, A), b, c, A]; return [l.indexOf(b), l.indexOf(c), l.indexOf(A), l.lastIndexOf(a), l.contains(b) ? 1 : 0, l.remove(b) ? 1 : 0, l.length, l.indexOf(b), l.remove(c) ? 1 : 0, l.contains(c) ? 1 : 0].join(",");',
			'2,3,4,0,1,1,4,-1,1,0', '', 'enum E { A; B(n:Int, ?s:String); D(a:E, b:E); }');
		check('two enums with a constructor of the same name', 'var a:E = Same(1); var b = Same(2); return Type.getEnumName(Type.getEnum(a)) + " " + Type.getEnumName(Type.getEnum(b)) + Type.enumParameters(a) + Type.enumParameters(b);', 'world.E world.F[1][2]', '',
			'enum E { Same(n:Int); } enum F { Same(n:Int); }');
	}
}
