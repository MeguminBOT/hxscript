package cases;

import Corpus.Check;

/** Spellings: conditional code, comments, module level names, literals. */
class Syntax {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('conditional code', '#if (haxe_ver >= 4) var a = "new"; #else var a = "old"; #end return a;', 'new');
		check('conditional not and or',
			'var s = ""; #if !nothing_like_this s += "a"; #end #if (nothing_like_this || !other_thing) s += "b"; #end #if (nothing_like_this && x) s += "c"; #elseif true s += "d"; #end return s;',
			'abd');
		check('comments', '/* a */ var a = 1; // b\n return /* c */ a;', '1');
		check('semicolons left out after braces',
			'var a = 1; if (a == 1) { a = 2; } for (i in 0...1) { a++; } return a;', '3');
		check('metadata on an expression', 'var a = @:keep 3; return @:privateAccess a;', '3');
		check('cast without a type', 'var a:Dynamic = 3; var b:Int = cast a; return b + 1;', '4');
		check('untyped', 'var a = untyped 3; return a + 1;', '4');
		check('several variables in one var', 'var a = 1, b = 2, c:String = "x"; return c + a + b;', 'x12');
		check('final locals', 'final a = 3; final b:Int = 4; return a * b;', '12');
		check('inline locals', 'inline function f(a:Int):Int return a * 2; return f(4);', '8');
		check('long expression over lines', 'return 1\n + 2\n + (3\n * 4);', '15');
		check('unicode in names of text keys',
			'var o:Dynamic = {}; Reflect.setField(o, "ключ", 3); return Reflect.field(o, "ключ");', '3');
		check('chained method calls over lines',
			'return [1, 2, 3]\n .map(function(x) return x + 1)\n .filter(function(x) return x > 2)\n .join(",");',
			'3,4');
		check('dollar in single quotes', 'var n = 2; return \'a$$n-$${n * 2}b\';', 'a2-4b');
		check('keyword like field names',
			'var o = {"default": 1, "in": 2}; return Reflect.field(o, "default") + Reflect.field(o, "in");', '3');
		check('static call on a full path', 'return haxe.io.Path.extension("a.b") + StringTools.trim(" c ");', 'bc');
		check('type parameters in new', 'var a = new Array<Array<Int>>(); a.push([1]); return a[0][0];', '1');
		check('local type annotation with a function', 'var f:(Int, Int) -> Int = (a, b) -> a + b; return f(1, 2);',
			'3');
		check('nested ternary with assignment', 'var a = 0; var b = true ? (a = 3) : 4; return a + b;', '6');
		check('empty statements', 'var a = 1; {}; return a;', '1');
		check('object as the last expression', 'var f = function() return {a: 1}; return f().a;', '1');
		check('if in an argument', 'function f(a:Int):Int return a; return f(if (true) 1 else 2);', '1');
		check('regular expression after a parenthesis', 'return (~/a/.match("cat")) ? 1 : 0;', '1');
		check('a bracket behind a closed statement begins another',
			'var a = 1; var f = function() { switch (a) { case 1: a = 2; case _: } [for (i in 0...a) i * 2]; }; var g = function() { if (a > 0) { a++; } (a + 1); }; f(); g(); if (true) {} [a].push(1); return a;',
			'3');
		check('negative literal in a call', 'return Math.abs(-3) - -2;', '5');
		check('module level function', 'return helper(4) + LEVEL;', '108', '', '
			function helper(n:Int):Int return n * 2;
			final LEVEL = 100;
		');
		check('module level variable', 'total += 3; total++; return total;', '5', '', 'var total:Int = 1;');
		check('private module class', 'return new Hidden().n;', '3', '',
			'private class Hidden { public var n = 3; public function new() {} }');
	}
}
