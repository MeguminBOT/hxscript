package cases;

import Corpus.Check;

/** More of one thing than a small test has: calls inside calls, names, cases and long lists. */
class Sizes {
	public static function run(check:Check):Void {
		check('a static calling itself 1000 deep', 'return sum(1000);', '500500', '
			static function sum(n:Int):Int return n == 0 ? 0 : n + sum(n - 1);
		');
		check('a method calling itself 1000 deep', 'return new T().sum(1000);', '500500', '
			function new() {}
			function sum(n:Int):Int { if (n == 0) return 0; return n + sum(n - 1); }
		');
		check('a static calling itself 150 deep', 'return sum(150);', '11325',
			'static function sum(n:Int):Int return n == 0 ? 0 : n + sum(n - 1);');
		check('two methods calling each other 1000 deep', 'return new T().even(1000);', 'true', '
			function new() {}
			function even(n:Int):Bool return n == 0 ? true : odd(n - 1);
			function odd(n:Int):Bool return n == 0 ? false : even(n - 1);
		');
		check('a named local function calling itself 1000 deep',
			'function sum(n:Int):Int { return n == 0 ? 0 : n + sum(n - 1); } return sum(1000);', '500500');
		check('a closure calling itself 1000 deep',
			'var sum:Int->Int = null; sum = function(n:Int):Int return n == 0 ? 0 : n + sum(n - 1); return sum(1000);',
			'500500');
		check('an error thrown 500 deep', 'try { dig(500); return "nothing"; } catch (e:String) { return e; }',
			'bottom', '
			static function dig(n:Int):Void { if (n == 0) throw "bottom"; dig(n - 1); }
		');

		var many:Array<String> = [for (i in 0...300) 'v$i'];
		var declared:String = [for (i in 0...300) 'var v$i = $i;'].join(' ');
		var sums:String = [for (i in 0...6) 'total += ${many.slice(i * 50, i * 50 + 50).join(' + ')};'].join(' ');
		check('300 variables', '$declared var total = 0; $sums return total;', '44850');

		var few:Array<String> = many.slice(0, 40);
		check('40 variables captured by a closure',
			[for (i in 0...40) 'var v$i = $i;'].join(' ') +
				' var f = function() return ${few.join(' + ')}; return f();',
			'780');

		check('an array of 3000', 'var a = [${[for (i in 0...3000) i].join(', ')}]; return a.length + a[2999];',
			'5999');
		check('a map of 500',
			'var m = [${[for (i in 0...500) '"k$i" => $i'].join(', ')}]; return m["k499"] + m["k0"];', '499');
		check('a text of 5000',
			'var s = "${[for (i in 0...500) 'abcdefghij'].join('')}"; return s.length + s.charAt(4999);', '5000j');
		check('100 brackets inside each other',
			'return ${[for (i in 0...100) '('].join('')}1${[for (i in 0...100) ')'].join('')};', '1');
		check('a chain of 50 conditions',
			'var n = 49; ${[for (i in 0...50) 'if (n == $i) return $i;'].join(' else ')} return -1;', '49');
		check('a switch of 500 cases', 'return of(0) + of(499) + of(500);', '997', '
			static function of(n:Int):Int {
				switch (n) { ${[for (i in 0...500) 'case $i: return ${i * 2};'].join(' ')} case _: return -1; }
			}
		');
		check('1000 statements', 'var n = 0; ${[for (i in 0...1000) 'n += $i;'].join(' ')} return n;', '499500');
		check('a class of 200 fields', 'var t = new T(); return t.f0 + t.f199 + t.m0() + t.m199();', '398', '
			function new() {}
			${[for (i in 0...200) 'public var f$i:Int = $i;'].join(' ')}
			${[for (i in 0...200) 'public function m$i():Int return f$i;'].join(' ')}
		');
	}
}
