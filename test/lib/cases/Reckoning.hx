package cases;

import Corpus.Check;

/** How Haxe calculates with something that comes out of `Dynamic`, which goes by where it is read. */
private enum abstract Rule(Int) to Int {
	/** As with a number with a part, but for a sum, which is `Dynamic` again and wraps where both are whole ones. */
	var OPEN;

	/** As with a whole number. */
	var WHOLE;

	/** As with a number with a part, in a sum as well. */
	var BROKEN;
}

/** Something that stands in front of what is asked where that names it. */
private typedef Needed = {name:String, code:String};

/** Something that is asked about what is read, and what comes out by each `Rule`, null where that is not asked. */
private typedef Way = {code:String, gives:Array<String>};

/** Something that is done with a place first, then a `Way`. */
private typedef Change = Way & {first:String};

/** What holds something, how that is read there, and what stands around that. */
private typedef Holder = {name:String, code:String, around:String};

/**
 * Calculating with what comes out of `Dynamic`, past what an `Int` holds. Haxe has a type for what comes out, and a number with a part does
 * not wrap. What it refuses, since only whole numbers go there, wraps in a script.
 *
 * In the tables `@` is what is asked about, and `#` is where that goes.
 */
class Reckoning {
	/**
	 * What is read: what stands around it, where that is more than the usual, the rule for it, what is not asked about it, and the rules for it
	 * in each of the `HOLDERS` by their first letters.
	 */
	static final READ:Array<{name:String, code:String, ?around:String, by:Rule, ?but:Array<String>, ?held:String}> = [
		{name: 'a variable', code: 'd', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a field', code: 'h.d', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a property', code: 'h.p', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a static', code: 'Held.s', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a Dynamic', code: 'o.n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a Dynamic in one', code: 'o.o.n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element', code: 'l[0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element of a Dynamic', code: 'q[0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'an element of a list in a Dynamic', code: 'o.l[0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'of a map', code: 'm["k"]', by: WHOLE, held: 'OOWOOOWOOOOO'},
		{name: 'got from a map', code: 'm.get("k")', by: WHOLE, held: 'OOWOOOWOOOOO'},
		{name: 'of a vector', code: 'v[0]', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'of a structure', code: 'a.n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a class with a type', code: 'c.v', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered', code: 'Held.open()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by a method', code: 'h.f()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by one of a Dynamic', code: 'o.f()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by a function out of Dynamic', code: 'g()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by a function', code: 'k()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'given back as it is', code: 'Held.same(d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'taken out of a list', code: 'l.copy().pop()', by: OPEN, held: 'OOWOOOWOOOOO'},
		{name: 'read by its name', code: 'Reflect.field(o, "n")', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'parsed', code: 'haxe.Json.parse("2000000000")', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'in parentheses', code: '(d)', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'marked', code: '(@:noted d)', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'written as what it is', code: '(d : Dynamic)', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a whole one written as Dynamic', code: '(i : Dynamic)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'cast', code: '(cast d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'cast and written as Dynamic', code: '(cast d : Dynamic)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'a choice', code: '(yes ? d : d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'a choice with a whole one', code: '(yes ? d : 1)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a switch', code: '(switch (yes) { case true: d; case false: d; })', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a block', code: '({ var x = 1; d; })', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'of a try', code: '(try d catch (e:Dynamic) d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'a sum', code: '(d + 0)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'a product', code: '(u * 2)', by: BROKEN, held: 'BBBBBBBBBBB-'},
		{name: 'a difference', code: '(u - -1000000000)', by: BROKEN, held: 'BBBBBBBBBBB-'},
		{name: 'negated twice', code: '(-(-d))', by: BROKEN, held: 'BBBBBBBBBBB-'},
		{name: 'in place of null', code: '(z ?? d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'with something in place of null', code: '(d ?? 1)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'put into a variable', code: '(d = i)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'a field of an element of a Dynamic', code: 'e[0].n', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'a field in one of an element of a Dynamic', code: 'e[0].o.n', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'an element in one of a Dynamic', code: 'e[0].l[0]', by: WHOLE, but: ['@ + 0.5'], held: 'WW-WWWWWWWWO'},
		{name: 'answered by one in a Dynamic', code: 'e[0].f()', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'an element of an element', code: 'w[0][0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'a field of an element', code: 'w[1].n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element of a list in an element', code: 'w[1].l[0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'answered by an element', code: 'w[2]()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by one of an element', code: 'w[1].f()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a field of one of a map', code: 't["a"].n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a field of one got from a map', code: 't.get("a").n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element of one of a map', code: 't["b"][0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'a field of what is answered', code: 'Held.whole().n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element in what is answered', code: 'Held.whole().l[0]', by: BROKEN, held: 'WWWWWWWWWWWO'},
		{name: 'a field of a cast', code: '(cast o).n', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'a field of what is written as Dynamic', code: '(o : Dynamic).n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'a field of what is written as one that has it', code: '(a : {n:Dynamic}).n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of one that extends a class with a type', code: 'own.v', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by an abstract', code: 'bag.first()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of an abstract', code: 'bag[0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by an abstract with a type', code: 'sack.first()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of an abstract with a type', code: 'sack[0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'changed', code: '(d *= 1)', by: WHOLE, but: ['@ + 2000000000', '2000000000 + @', '@ + @'], held: 'WWW--W-WW---'},
		{name: 'added to', code: '(d += 0)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'written as what may be null', code: '(d : Null<Dynamic>)', by: WHOLE, held: 'OOWOOOWOOOOO'},
		{name: 'an element written as what it is', code: '(l[0] : Dynamic)', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'an element of a Dynamic written as one', code: '(q[0] : Dynamic)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'of a map written as Dynamic', code: '(m["k"] : Dynamic)', by: WHOLE, held: 'WWWOOWWWWOOO'},
		{name: 'a product written as Dynamic', code: '(u * 2 : Dynamic)', by: WHOLE, but: ['@ + 2000000000', '2000000000 + @', '@ + @'], held: 'WWW--W-WW---'},
		{name: 'of a list of one', code: '[d][0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a list of two', code: '[d, d][0]', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a list with a whole one', code: '[d, 1][0]', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a list a loop makes', code: '[for (y in l) y][0]', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a map as it is written', code: '["a" => d]["a"]', by: WHOLE, held: 'OOWOOOWOOOOO'},
		{name: 'of a structure as it is written', code: '({n: d}).n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered in place', code: '(() -> d)()', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'answered by one without a type', code: 'Held.loose(d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'the first of a list', code: 'Held.first(l)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'made by a function that is given', code: 'Held.made(() -> d)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'found in a list', code: 'Lambda.find(l, y -> true)', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a list that is mapped', code: 'l.map(y -> y)[0]', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a copy', code: 'l.copy()[0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a part of a list', code: 'l.concat(l)[0]', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a variable that may be null', code: 'y', by: OPEN, around: 'var y:Null<Dynamic> = d; #', held: 'OOWOOOWOOOOO'},
		{name: 'of a loop', code: 'y', by: OPEN, around: 'for (y in l) { # }', held: 'WWWOOWWWWOOO'},
		{name: 'of a loop over a map', code: 'y', by: WHOLE, around: 'for (y in m) { # }', held: 'WWWWWWWWWWWO'},
		{name: 'of a loop over keys and values', code: 'y', by: OPEN, around: 'for (key => y in m) { # }', held: 'WWWOOWWWWOOO'},
		{name: 'taken by a pattern', code: 'y', by: OPEN, around: 'switch (d) { case y: # }', held: 'WWWOOWWWWOOO'},
		{name: 'taken out of a structure', code: 'y', by: OPEN, around: 'switch (a) { case {n: y}: # }', held: 'WWWOOWWWWOOO'},
		{name: 'taken out of a list by a pattern', code: 'y', by: OPEN, around: 'switch (l) { case [y]: # case _: }', held: 'WWWOOWWWWOOO'},
		{name: 'taken out of an enum', code: 'y', by: OPEN, around: 'switch (Loose(d)) { case Loose(y): # case _: }', held: 'WWWOOWWWWOOO'},
		{name: 'taken out of an enum with a type', code: 'y', by: WHOLE, around: 'var some:haxe.ds.Option<Dynamic> = haxe.ds.Option.Some(d); switch (some) { case Some(y): # case _: }', held: 'WWWWWWWWWWWO'},
		{name: 'caught', code: 'y', by: OPEN, around: 'try { throw d; } catch (y:Dynamic) { # }', held: 'WWWOOWWWWOOO'},
		{name: 'of an argument', code: 'y', by: OPEN, around: 'function given(y:Dynamic) { # } given(d);', held: 'WWWOOWWWWOOO'},
		{name: 'of an argument that may be left out', code: 'y', by: OPEN, around: 'function given(?y:Dynamic) { # } given(d);', held: 'OOWOOOWOOOOO'},
		{name: 'of an argument with a value of its own', code: 'y', by: OPEN, around: 'function given(y:Dynamic = 1) { # } given(d);', held: 'WWWOOWWWWOOO'},
		{name: 'of an argument with a question mark and a value', code: 'y', by: OPEN, around: 'function given(?y:Dynamic = 1) { # } given(d);', held: 'OOWOOOWOOOOO'},
		{name: 'of the rest of the arguments', code: 'y[0]', by: WHOLE, around: 'function given(...y:Dynamic) { # } given(d);', held: 'WWWOOWWWWOOO'},
		{name: 'of an argument without a type', code: 'y', by: WHOLE, around: 'function given(y) { # } given(d);'},
		{name: 'of an argument of what is handed on', code: 'y', by: WHOLE, around: 'Held.given(y -> { # });'},
		{name: 'of an argument of what a list is given', code: 'y', by: WHOLE, around: 'l.map(function(y) { # return 0; });'},
		{name: 'the first of a List', code: 'y.first()', by: OPEN, around: 'var y = new List<Dynamic>(); y.add(d); #', held: 'OOWOOOWOOOOO'},
		{name: 'the next of an iterator', code: 'y.next()', by: OPEN, around: 'var y = ([d, d, d] : Array<Dynamic>).iterator(); #', held: 'WWWOOWWWWOOO'},
		{name: 'got from what any map is', code: 'y.get("k")', by: OPEN, around: 'var y:haxe.Constraints.IMap<String, Dynamic> = m; #', held: 'OOWOOOWOOOOO'},
		{name: 'of a class whose type is told', code: '(new Of(d)).v', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a list made of what is walked', code: 'Lambda.array(l)[0]', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'the next of a map', code: 'm.iterator().next()', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'of a structure in a list', code: '([{n: d}])[0].n', by: OPEN, held: 'WWWOOWWWWOOO'},
		{name: 'answered by a function out of a list', code: '([() -> d])[0]()', by: WHOLE, held: 'WWWWWWWWWWWO'},
		{name: 'of a variable that is set later', code: 'y', by: WHOLE, around: 'var y; y = d; #', held: 'WWWWWWWWWWWO'},
		{name: 'of a list that is filled', code: 'y[0]', by: WHOLE, around: 'var y = []; y.push(d); #', held: 'WWWWWWWWWWWO'},
		{name: 'of a variable that began as null', code: 'y', by: WHOLE, around: 'var y = null; y = d; #', held: 'WWWWWWWWWWWO'},
		{name: 'of a variable', code: 'y', by: WHOLE, around: 'var y = d; #', held: 'WWWWWWWWWWWO'},
		{name: 'of a declared one', code: 'y', by: OPEN, around: 'var y:Dynamic = d; #', held: 'WWWOOWWWWOOO'}
	];

	/** What is calculated with it, which holds 2000000000, and what comes out by each rule. Nobody asks for the rest by 0 of a whole number. */
	static final WAYS:Array<Way> = [
		{code: '@ * 2', gives: ['4000000000', '-294967296', '4000000000']},
		{code: '2 * @', gives: ['4000000000', '-294967296', '4000000000']},
		{code: '@ * i', gives: ['4e+18', '-1651507200', '4e+18']},
		{code: '@ * @', gives: ['4e+18', '-1651507200', '4e+18']},
		{code: '@ * 2 * 2', gives: ['8000000000', '-589934592', '8000000000']},
		{code: '@ * -2', gives: ['-4000000000', '294967296', '-4000000000']},
		{code: '@ * 0.5', gives: ['1000000000', '1000000000', '1000000000']},
		{code: '@ - low', gives: ['4147483648', '-147483648', '4147483648']},
		{code: '-2000000000 - @', gives: ['-4000000000', '294967296', '-4000000000']},
		{code: '@ + 2000000000', gives: ['-294967296', '-294967296', '4000000000']},
		{code: '2000000000 + @', gives: ['-294967296', '-294967296', '4000000000']},
		{code: '@ + @', gives: ['-294967296', '-294967296', '4000000000']},
		{code: '@ + 0.5', gives: ['2000000000.5', '2000000000.5', '2000000000.5']},
		{code: '@ + 1 - 1', gives: ['2000000000', '2000000000', '2000000000']},
		{code: '@ % 7', gives: ['5', '5', '5']},
		{code: '@ % 0', gives: ['NaN', null, 'NaN']},
		{code: '-@', gives: ['-2000000000', '-2000000000', '-2000000000']},
		{code: '@ / 1 * 2', gives: ['4000000000', '4000000000', '4000000000']},
		{code: '@ * 2 + 2000000000', gives: ['6000000000', '1705032704', '6000000000']},
		{code: '-@ - 2000000000', gives: ['-4000000000', '294967296', '-4000000000']}
	];

	/** Which of these are asked about what lies in a holder. */
	static final HELD:Array<Int> = [0, 9, 18, 19, 7];

	/** What holds something, how that is read there, and what stands around that. */
	static final HOLDERS:Array<Holder> = [
		{name: 'a variable', code: 'x', around: 'var x = @; #'},
		{name: 'a variable set later', code: 'x', around: 'var x; x = @; #'},
		{name: 'a variable that was null', code: 'x', around: 'var x = null; x = @; #'},
		{name: 'a structure', code: 's.n', around: 'var s = {n: @}; #'},
		{name: 'a list', code: 's[0]', around: 'var s = [@]; #'},
		{name: 'an empty list', code: 's[0]', around: 'var s = []; s.push(@); #'},
		{name: 'a map', code: 's["a"]', around: 'var s = ["a" => @]; #'},
		{name: 'a function', code: 's()', around: 'function s() return @; #'},
		{name: 'an arrow function', code: 's()', around: 'var s = () -> @; #'},
		{name: 'a loop', code: 'x', around: 'for (x in [@]) { # }'},
		{name: 'a pattern', code: 'x', around: 'switch (@) { case x: # }'},
		{name: 'a declared variable', code: 'x', around: 'var x:Dynamic = @; #'}
	];

	/** What can be changed, and the rule for it. */
	static final PLACES:Array<{name:String, code:String, by:Rule}> = [
		{name: 'a variable', code: 'd', by: OPEN},
		{name: 'a field', code: 'h.d', by: OPEN},
		{name: 'a property', code: 'h.q', by: OPEN},
		{name: 'a property that is only set by a function', code: 'h.w', by: OPEN},
		{name: 'a static', code: 'Held.s', by: OPEN},
		{name: 'of a Dynamic', code: 'o.n', by: OPEN},
		{name: 'of a Dynamic in one', code: 'o.o.n', by: OPEN},
		{name: 'an element', code: 'l[0]', by: OPEN},
		{name: 'of a map', code: 'm["k"]', by: WHOLE},
		{name: 'of a structure', code: 'a.n', by: OPEN},
		{name: 'of a class with a type', code: 'c.v', by: OPEN},
		{name: 'a field of an element', code: 'w[1].n', by: OPEN},
		{name: 'a field of one of a map', code: 't["a"].n', by: OPEN},
		{name: 'a field of an element of a Dynamic', code: 'e[0].n', by: BROKEN},
		{name: 'a field in one of an element of a Dynamic', code: 'e[0].o.n', by: BROKEN},
		{name: 'of one that extends a class with a type', code: 'own.v', by: OPEN}
	];

	/** What is done with it and what is asked for then, and what that is by each rule. */
	static final CHANGES:Array<Change> = [
		{first: '@ = top; @ += 1; ', code: '@', gives: ['-2147483648', '-2147483648', '-2147483648']},
		{first: '@ = top; ', code: '(@ += 1)', gives: ['-2147483648', '-2147483648', '-2147483648']},
		{first: '@ = top; @ += @; ', code: '@', gives: ['-2', '-2', null]},
		{first: '@ = low; @ -= 1; ', code: '@', gives: ['-2147483649', '2147483647', '2147483647']},
		{first: '@ = top; @ *= 2; ', code: '@', gives: ['4294967294', '-2', '-2']},
		{first: '@ = top; ', code: '(@ *= 2)', gives: ['4294967294', '-2', '-2']},
		{first: '@ = top; @ *= @; ', code: 'Math.round(@ / 1e16)', gives: ['461', '0', null]},
		{first: '@ = 0; @ *= -1; ', code: '1 / @ < 0', gives: ['true', 'false', 'false']},
		{first: '@ = 1; @ %= 0; ', code: '@', gives: ['NaN', null, null]},
		{first: '@ = -4; @ %= 2; ', code: '1 / @ < 0', gives: ['true', 'false', 'false']},
		{first: '@ = 1; @ /= 2; ', code: '@', gives: ['0.5', '0.5', null]},
		{first: '@ = 1; for (x in 0...40) @ *= 2; ', code: '@', gives: ['1099511627776', '0', '0']},
		{first: '@ = top; @ = @ * 2; ', code: '@', gives: ['4294967294', '-2', '4294967294']},
		{first: '@ = top; @ = @ + 1; ', code: '@', gives: ['-2147483648', '-2147483648', '2147483648']},
		{first: '@ = low; ', code: '-@', gives: ['2147483648', '-2147483648', '2147483648']}
	];

	/** Counting it, which is adding 1 or taking it away. */
	static final COUNTS:Array<Change> = [
		{first: '@ = top; ', code: '[Std.string(@++), Std.string(@)].join(" ")', gives: ['2147483647 -2147483648', '2147483647 -2147483648', '2147483647 -2147483648']},
		{first: '@ = top; ', code: '[Std.string(++@), Std.string(@)].join(" ")', gives: ['-2147483648 -2147483648', '-2147483648 -2147483648', '-2147483648 -2147483648']},
		{first: '@ = low; ', code: '[Std.string(@--), Std.string(@)].join(" ")', gives: ['-2147483648 -2147483649', '-2147483648 2147483647', '-2147483648 2147483647']},
		{first: '@ = low; --@; ', code: '@', gives: ['-2147483649', '2147483647', '2147483647']},
		{first: '@ = top; @++; ', code: '@', gives: ['-2147483648', '-2147483648', '-2147483648']}
	];

	/**
	 * Kinds of what is calculated with, and another one of the kind for what is taken away. Of each the sum, the product and the difference with
	 * every other one: whether that goes past what an `Int` holds or wraps.
	 */
	static final KINDS:Array<{name:String, code:String, less:String, goes:String}> = [
		{name: 'what is declared Dynamic', code: 'd', less: 'dj', goes: 'WPP WPP WPP WPP WPP WPP PPP WPP WPP PPP'},
		{name: 'one of a map', code: 'm["k"]', less: 'mj["k"]', goes: 'WPP WWW WWW WWW WPP WPP PPP WWW WWW PPP'},
		{name: 'a choice', code: '(yes ? d : d)', less: '(yes ? dj : dj)', goes: 'WPP WWW WWW WWW PPP PPP PPP WWW WWW PPP'},
		{name: 'a cast', code: '(cast d)', less: '(cast dj)', goes: 'WPP WWW WWW WWW PPP PPP PPP WWW WWW PPP'},
		{name: 'an element of a Dynamic', code: 'q[0]', less: 'qj[0]', goes: 'WPP WPP PPP PPP PPP PPP PPP WPP PPP PPP'},
		{name: 'a field of one', code: 'e[0].n', less: 'oj[0].n', goes: 'WPP WPP PPP PPP PPP PPP PPP WPP PPP PPP'},
		{name: 'a product', code: '(u * 2)', less: '(u * -2)', goes: 'PPP PPP PPP PPP PPP PPP PPP PPP PPP PPP'},
		{name: 'a sum', code: '(d + 0)', less: '(dj + 0)', goes: 'WPP WWW WWW WWW WPP WPP PPP WWW WWW PPP'},
		{name: 'a whole one', code: 'i', less: 'j', goes: 'WPP WWW WWW WWW PPP PPP PPP WWW WWW PPP'},
		{name: 'one with a part', code: 'fi', less: 'fj', goes: 'PPP PPP PPP PPP PPP PPP PPP PPP PPP PPP'}
	];

	/** What is hashed or made up, which is all lost in Haxe on HashLink but for that in a map. */
	static final HASHES:Array<{name:String, first:String, code:String, gives:Int}> = [
		{name: 'a field of a Dynamic', first: 'var s:Dynamic = {seed: 5}; for (n in 0...2) s.seed = s.seed * 1103515245 + 12345;', code: '(s.seed >>> 16) & 0x7fff', gives: 8457},
		{name: 'a variable', first: 'var s:Dynamic = 5; for (n in 0...2) s = s * 1103515245 + 12345;', code: '(s >>> 16) & 0x7fff', gives: 8457},
		{name: 'an element', first: 'var s:Array<Dynamic> = [5]; for (n in 0...2) s[0] = s[0] * 1103515245 + 12345;', code: '(s[0] >>> 16) & 0x7fff', gives: 8457},
		{name: 'of a map', first: 'var s:Map<String, Dynamic> = ["a" => 5]; for (n in 0...2) s["a"] = s["a"] * 1103515245 + 12345;', code: '(s["a"] >>> 16) & 0x7fff', gives: 8457},
		{name: 'of a structure', first: 'var s:{seed:Dynamic} = {seed: 5}; for (n in 0...2) s.seed = s.seed * 1103515245 + 12345;', code: '(s.seed >>> 16) & 0x7fff', gives: 8457},
		{name: 'a field', first: 'h.d = 5; for (n in 0...2) h.d = h.d * 1103515245 + 12345;', code: '(h.d >>> 16) & 0x7fff', gives: 8457},
		{name: 'a static', first: 'Held.s = 5; for (n in 0...2) Held.s = Held.s * 1103515245 + 12345;', code: '(Held.s >>> 16) & 0x7fff', gives: 8457},
		{name: 'changed in place', first: 'var s:Dynamic = 5; for (n in 0...2) { s *= 1103515245; s += 12345; }', code: '(s >>> 16) & 0x7fff', gives: 8457},
		{name: 'by a function in it', first: 'var s:Dynamic = 5; function next() { s = s * 1103515245 + 12345; return (s >>> 16) & 0x7fff; } next();', code: 'next()', gives: 8457},
		{name: 'answered', first: 'function next(v:Dynamic):Dynamic return v * 1103515245 + 12345;', code: '(next(next(5)) >>> 16) & 0x7fff', gives: 8457},
		{name: 'answered without a type', first: 'function next(v:Dynamic) { var x:Dynamic = v * 1103515245 + 12345; return x; }', code: '(next(5) >>> 16) & 0x7fff', gives: 18655},
		{name: 'given to what moves it', first: 'function moved(v:Dynamic) return (v >>> 16) & 0x7fff;', code: 'moved(d * 1103515245 + 12345)', gives: 3304},
		{name: 'of a text', first: 'var s:Dynamic = 7; for (n in 0...8) s = s * 31 + StringTools.fastCodeAt("hxscript", n);', code: 's | 0', gives: -685057310},
		{name: 'with what is moved up', first: 'var s:Dynamic = 0; for (n in 0...8) { s = (s << 5) - s + StringTools.fastCodeAt("hxscript", n); s = s & s; }', code: 's', gives: -917777957},
		{name: 'with other bits', first: 'var s:Dynamic = 0x811c9dc5; for (n in 0...8) s = (s ^ StringTools.fastCodeAt("hxscript", n)) * 16777619;', code: 's ^ 0', gives: -1264874222},
		{name: 'of what a list holds', first: 'var s:Dynamic = 1; for (y in ([d, 77, d] : Array<Dynamic>)) s = s * 31 + y;', code: 's & 0x7fffffff', gives: 2002167218},
		{name: 'of several fields', first: 'var s:Dynamic = {a: 123456789, b: 362436069}; var x:Dynamic = s.a * 69069 + s.b * 1812433253;', code: '(x >>> 3) & 0xffff', gives: 5989},
		{name: 'in another list', first: 'var s:Dynamic = {seeds: [5, 6]}; for (n in 0...2) s.seeds[0] = s.seeds[0] * 1103515245 + 12345;', code: '(s.seeds[0] >>> 16) & 0x7fff', gives: 8457},
		{name: 'made a whole one', first: '', code: 'Std.int(d * 3)', gives: 1705032704},
		{name: 'rounded down', first: '', code: 'Math.floor(d * 3)', gives: 1705032704}
	];

	/** What Haxe refuses, since only a whole number goes there. */
	static final KEPT:Array<{name:String, first:String, code:String, gives:Int}> = [
		{name: 'between bits', first: '', code: '(d * 2) & 0x7fffffff', gives: 1852516352},
		{name: 'and a sum between bits', first: '', code: '(d * 1103515245 + 12345) & 0x7fffffff', gives: 216544313},
		{name: 'without parentheses', first: '', code: 'd * 1103515245 + 12345 & 0x7fffffff', gives: 216544313},
		{name: 'of a field of a Dynamic', first: '', code: '(o.n * 1103515245 + 12345) & 0x7fffffff', gives: 216544313},
		{name: 'of an element of a Dynamic', first: '', code: '(q[0] * 1103515245 + 2147483647) & 0x7fffffff', gives: 216531967},
		{name: 'behind the other bits', first: '', code: '0x7fffffff & (d * 1103515245)', gives: 216531968},
		{name: 'moved without its sign', first: '', code: '(d * 2) >>> 1', gives: 2000000000},
		{name: 'moved down', first: '', code: '(d * 2) >> 1', gives: -147483648},
		{name: 'moved up', first: '', code: '(d * 2) << 1', gives: -589934592},
		{name: 'with all bits of nothing', first: '', code: '(d * 3) | 0', gives: 1705032704},
		{name: 'with other bits', first: '', code: '(d * 3) ^ 1', gives: 1705032705},
		{name: 'with all bits turned', first: '', code: '~(d * 2)', gives: 294967295},
		{name: 'a difference between bits', first: '', code: '(-2000000000 - d) & 0xffff', gives: 55296},
		{name: 'negated between bits', first: '', code: '-(d * 2) & 0xffff', gives: 55296},
		{name: 'of a choice between bits', first: '', code: '(yes ? d * 2 : 1) & 0x7fffffff', gives: 1852516352},
		{name: 'of a choice of what to do between bits', first: '', code: '(if (yes) { var x = 1; d * 2; } else 1) & 0x7fffffff', gives: 1852516352},
		{name: 'of a switch between bits', first: '', code: '(switch (yes) { case true: d * 2; case false: 1; }) & 0x7fffffff', gives: 1852516352},
		{name: 'for an Int', first: 'var x:Int = d * 2;', code: 'x', gives: -294967296},
		{name: 'for what was an Int', first: 'var x = 1; x = d * 2;', code: 'x', gives: -294967296},
		{name: 'for what is changed as an Int', first: 'var x = 5; x += d * 2;', code: 'x', gives: -294967291},
		{name: 'in a hash', first: 'var x = 7; for (n in 0...3) x = x * 31 + d * 31;', code: 'x', gives: 1938987673},
		{name: 'given for an Int', first: '', code: 'Held.number(d * 2)', gives: -294967296},
		{name: 'answered as an Int', first: 'function doubled(v:Dynamic):Int return v * 2;', code: 'doubled(d)', gives: -294967296},
		{name: 'with what changes bits', first: 'var x = 0x7fffffff; x &= d * 2;', code: 'x', gives: 1852516352},
		{name: 'among whole ones', first: 'var x = [1]; x[0] = d * 2;', code: 'x[0]', gives: -294967296},
		{name: 'put among whole ones', first: 'var x = [1]; x.push(d * 2);', code: 'x[1]', gives: -294967296},
		{name: 'as the end of a loop', first: 'var x = 0; for (n in 0...(d * 2 & 3) + 1) x++;', code: 'x', gives: 1},
		{name: 'kept in a variable, then between bits', first: 'var x = d * 1103515245 + 12345;', code: 'x & 0x7fffffff', gives: 216544313},
		{name: 'put into a variable, then between bits', first: 'var x; x = d * 1103515245 + 12345;', code: 'x & 0x7fffffff', gives: 216544313},
		{name: 'kept in one and then in another', first: 'var x = d * 1103515245 + 12345; var y = x; var w = y;', code: 'w & 0x7fffffff', gives: 216544313},
		{name: 'kept in a structure', first: 'var x = {n: d * 1103515245 + 12345};', code: 'x.n & 0x7fffffff', gives: 216544313},
		{name: 'kept in a list', first: 'var x = [d * 1103515245 + 12345];', code: 'x[0] & 0x7fffffff', gives: 216544313},
		{name: 'put into a list', first: 'var x = []; x.push(d * 1103515245 + 12345);', code: 'x[0] & 0x7fffffff', gives: 216544313},
		{name: 'kept in a map', first: 'var x = ["a" => d * 1103515245 + 12345];', code: 'x["a"] & 0x7fffffff', gives: 216544313},
		{name: 'walked', first: 'var y = 0; for (x in [d * 1103515245 + 12345]) y = x & 0x7fffffff;', code: 'y', gives: 216544313},
		{name: 'taken by a pattern', first: 'var y = 0; switch (d * 1103515245 + 12345) { case x: y = x & 0x7fffffff; }', code: 'y', gives: 216544313},
		{name: 'answered by a function', first: 'function x() return d * 1103515245 + 12345;', code: 'x() & 0x7fffffff', gives: 216544313},
		{name: 'answered by an arrow function', first: 'var x = () -> d * 1103515245 + 12345;', code: 'x() & 0x7fffffff', gives: 216544313},
		{name: 'given to a function', first: 'function x(v) { var y = v; return y & 0x7fffffff; }', code: 'x(d * 1103515245 + 12345)', gives: 216544313},
		{name: 'of a variable that goes between bits', first: 'var x = d * 1; x = x * 1103515245 + 12345; x = x & 0x7fffffff;', code: 'x', gives: 216544313},
		{name: 'of a variable that is counted', first: 'var x = d * 1; x += 2000000000;', code: 'x ^ 1', gives: -294967295},
		{name: 'of a variable that is counted down', first: 'var x = d * -1; x -= 2000000000;', code: 'x ^ 1', gives: 294967297},
		{name: 'of a variable that is multiplied', first: 'var x = d * 1; x *= 1103515245;', code: 'x & 0x7fffffff', gives: 216531968}
	];

	/** What is another way in a script, on purpose. */
	static final APART:Array<{name:String, first:String, code:String, gives:String}> = [
		{name: 'a product that fits, in a Dynamic', first: 'var x:Dynamic = u * 2;', code: 'x + 2000000000', gives: '-294967296'},
		{name: 'a part in what is taken for a whole one', first: 'm["k"] = 1.25;', code: 'm["k"] * 2', gives: '2.5'}
	];

	/** @param check Runs one case. */
	public static function run(check:Check):Void {
		inline function ask(name:String, asked:Array<String>, want:Array<String>):Void {
			var code:String = 'var r = []; ${asked.join(' ')} return r.join(" | ");';
			var before:String = needed(BEFORE, code).join(' ');
			check(name, '$before $code', want.join(' | '), '', needed(TYPES, before + code).join('\n'));
		}

		for (one in READ) {
			var ways:Array<Way> = WAYS.filter(way -> way.gives[one.by] != null && one.but?.contains(way.code) != true);
			ask('with ${one.name}', [for (way in ways) taken('"" + (${way.code})', one.around, one.code)], [for (way in ways) way.gives[one.by]]);
			if (one.held == null)
				continue;

			var held:Array<{by:Holder, rule:Int}> = [for (at => by in HOLDERS) if (one.held.charAt(at) != '-') {by: by, rule: 'OWB'.indexOf(one.held.charAt(at))}];
			ask('held ${one.name}', [
				for (in_ in held)
					for (way in HELD)
						taken('"" + (${StringTools.replace(WAYS[way].code, '@', in_.by.code)})', StringTools.replace(one.around ?? '#', '#', in_.by.around), one.code)
			], [for (in_ in held) for (way in HELD) WAYS[way].gives[in_.rule]]);
		}

		for (place in PLACES) {
			var ways:Array<Change> = CHANGES.filter(way -> way.gives[place.by] != null);
			ask('changing ${place.name}', [for (way in ways) taken('Std.string(${way.code})', way.first + '#', place.code)], [for (way in ways) way.gives[place.by]]);
			ask('counting ${place.name}', [for (way in COUNTS) taken('Std.string(${way.code})', way.first + '#', place.code)], [for (way in COUNTS) way.gives[place.by]]);
		}

		for (one in KINDS) {
			var all:String = one.goes.split(' ').join('');
			ask('beside ${one.name}', [for (other in KINDS) for (code in ['+ ${other.code}', '* ${other.code}', '- ${other.less}']) taken('"" + (${one.code} $code)')],
				[for (at in 0...all.length) (at % 3 == 1 ? ['4e+18', '-1651507200'] : ['4000000000', '-294967296'])[all.charAt(at) == 'P' ? 0 : 1]]);
		}

		for (one in HASHES)
			ask('hashing ${one.name}', [taken('"" + (${one.code})', one.first + ' #')], [Std.string(one.gives)]);
		for (one in KEPT)
			ask('a whole number ${one.name}', [taken('"" + (${one.code})', one.first + ' #')], [Std.string(one.gives)]);
		for (one in APART)
			ask('another way ${one.name}', [taken('"" + (${one.code})', one.first + ' #')], [one.gives]);
	}

	/**
	 * @param code What is asked.
	 * @param around What stands around that, or null for nothing.
	 * @param place What it is asked about, or null for nothing.
	 * @return One thing that is asked for, or what it raises.
	 */
	static function taken(code:String, ?around:String, ?place:String):String {
		var all:String = 'try { ${StringTools.replace(around ?? '#', '#', 'r.push($code);')} } catch (raised:Dynamic) { r.push("threw " + raised); }';
		return place == null ? all : StringTools.replace(all, '@', place);
	}

	/** @return What has to stand in front of something: each of those that are named in it, or in one that is. */
	static function needed(all:Array<Needed>, code:String):Array<String> {
		var found:Array<String> = [];
		for (i in 1...all.length + 1) {
			var one:Needed = all[all.length - i];
			if (new EReg('\\b${one.name}\\b', '').match(code)) {
				code += one.code;
				found.unshift(one.code);
			}
		}
		return found;
	}

	/** What a case begins with. */
	static final BEFORE:Array<Needed> = [
		{name: 'i', code: 'var i = 2000000000;'},
		{name: 'low', code: 'var low = -2147483647 - 1;'},
		{name: 'top', code: 'var top = 2147483647;'},
		{name: 'yes', code: 'var yes = true;'},
		{name: 'd', code: 'var d:Dynamic = i;'},
		{name: 'u', code: 'var u:Dynamic = 1000000000;'},
		{name: 'h', code: 'var h = new Held();'},
		{name: 'Held', code: 'Held.s = i;'},
		{name: 'o', code: 'var o:Dynamic = {n: i, o: {n: i}, f: () -> i, l: [i]};'},
		{name: 'l', code: 'var l:Array<Dynamic> = [i];'},
		{name: 'q', code: 'var q:Dynamic = [i];'},
		{name: 'm', code: 'var m:Map<String, Dynamic> = ["k" => i];'},
		{name: 'v', code: 'var v = new haxe.ds.Vector<Dynamic>(1); v[0] = i;'},
		{name: 'a', code: 'var a:{n:Dynamic} = {n: i};'},
		{name: 'c', code: 'var c = new Of<Dynamic>(i);'},
		{name: 'g', code: 'var g:Dynamic = () -> i;'},
		{name: 'k', code: 'var k:Void->Dynamic = () -> i;'},
		{name: 'z', code: 'var z:Null<Int> = null;'},
		{name: 'e', code: 'var e:Dynamic = [{n: i, o: {n: i}, l: [i], f: () -> i}];'},
		{name: 'w', code: 'var w:Array<Dynamic> = [[i], {n: i, l: [i], f: () -> i}, () -> i];'},
		{name: 't', code: 'var t:Map<String, Dynamic> = ["a" => {n: i, l: [i]}, "b" => [i]];'},
		{name: 'own', code: 'var own = new Own(i);'},
		{name: 'bag', code: 'var bag:Bag = [d];'},
		{name: 'sack', code: 'var sack:Sack<Dynamic> = [d];'},
		{name: 'j', code: 'var j = -2000000000;'},
		{name: 'fi', code: 'var fi:Float = i;'},
		{name: 'fj', code: 'var fj:Float = j;'},
		{name: 'dj', code: 'var dj:Dynamic = j;'},
		{name: 'qj', code: 'var qj:Dynamic = [j];'},
		{name: 'mj', code: 'var mj:Map<String, Dynamic> = ["k" => j];'},
		{name: 'oj', code: 'var oj:Dynamic = [{n: j}];'}
	];

	/** The types a case has. */
	static final TYPES:Array<Needed> = [
		{name: 'Held', code: '
			class Held {
				public static var s:Dynamic = 2000000000;
				public var d:Dynamic = 2000000000;
				public var p(get, never):Dynamic;
				public var q(get, set):Dynamic;
				public var w(default, set):Dynamic = 0;
				var kept:Dynamic = 0;
				public function new() {}
				function get_p():Dynamic return d;
				function get_q():Dynamic return kept;
				function set_q(v:Dynamic):Dynamic return kept = v;
				function set_w(v:Dynamic):Dynamic return w = v;
				public function f():Dynamic return d;
				public static function open():Dynamic return 2000000000;
				public static function whole():Dynamic return {n: 2000000000, l: [2000000000]};
				public static function number(v:Int):Int return v;
				public static function loose(v:Dynamic) return v;
				public static function same<T>(v:T):T return v;
				public static function first<T>(l:Array<T>):T return l[0];
				public static function made<T>(f:Void->T):T return f();
				public static function given(f:Dynamic->Void):Void f(2000000000);
			}
		'},
		{name: 'Of', code: '
			class Of<T> {
				public var v:T;
				public function new(v:T) { this.v = v; }
			}
		'},
		{name: 'Own', code: '
			class Own extends Of<Dynamic> {
				public function new(v:Dynamic) { super(v); }
			}
		'},
		{name: 'Loose', code: '
			enum Kept {
				Loose(v:Dynamic);
				Nothing;
			}
		'},
		{name: 'Bag', code: '
			abstract Bag(Array<Dynamic>) from Array<Dynamic> {
				public function first():Dynamic return this[0];
				@:arrayAccess public function at(i:Int):Dynamic return this[i];
			}
		'},
		{name: 'Sack', code: '
			abstract Sack<T>(Array<T>) from Array<T> {
				public function first():T return this[0];
				@:arrayAccess public function at(i:Int):T return this[i];
			}
		'}
	];
}
