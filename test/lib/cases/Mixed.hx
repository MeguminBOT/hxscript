package cases;

import Corpus.Check;

/** A value as it is written, as a text, and the type a variable for such ones has. */
private typedef Kind = {
	var code:String;
	var text:String;
	var type:String;
}

/** What a class without a written type does with whatever it is given. */
private typedef Way = {
	var name:String;
	var members:String;

	/** What is asked for, with `%` for the value. */
	var asked:String;

	/** What that is, with `%` for the value as a text. */
	var gives:String;
}

/**
 * Places without a written type that get values of several sorts, such as a number and then a text. Haxe refuses that, and
 * a script does it all the time: what comes first does not say there what anything else becomes. Whatever goes in comes out
 * again, null and what is out of `Dynamic` as well.
 */
class Mixed {
	static final WHOLE:Kind = {code: '1', text: '1', type: 'Null<Int>'};
	static final PART:Kind = {code: '0.5', text: '0.5', type: 'Null<Float>'};
	static final TEXT:Kind = {code: '"a"', text: 'a', type: 'String'};
	static final TRUTH:Kind = {code: 'true', text: 'true', type: 'Null<Bool>'};
	static final NOTHING:Kind = {code: 'null', text: 'null', type: 'Dynamic'};
	static final LIST:Kind = {code: '[1, 2]', text: '[1,2]', type: 'Array<Int>'};
	static final OBJECT:Kind = {code: 'new Thing(3)', text: 'thing3', type: 'Thing'};
	static final CONSTANT:Kind = {code: 'Tone.Dark', text: 'Dark', type: 'Tone'};
	static final FUNCTION:Kind = {code: 'Say.five', text: 'function', type: 'Void->Int'};

	/** What goes into one place, one after the other. */
	static final PAIRS:Array<Array<Kind>> = [
		[WHOLE, TEXT], [WHOLE, NOTHING], [WHOLE, PART], [WHOLE, TRUTH], [PART, TEXT], [PART, NOTHING], [PART, TRUTH], [TRUTH, NOTHING], [TRUTH, WHOLE], [TEXT, WHOLE], [TEXT, PART],
		[LIST, WHOLE], [LIST, TEXT], [OBJECT, WHOLE], [CONSTANT, PART], [FUNCTION, WHOLE], [WHOLE, FUNCTION]
	];

	static final WAYS:Array<Way> = [
		{name: 'handed back', members: 'static function way(v) return v;', asked: 'way(%)', gives: '%'},
		{name: 'handed back by a variable', members: 'static function way(v) { var x = v; return x; }', asked: 'way(%)', gives: '%'},
		{name: 'handed back by a function inside', members: 'static function way(v) { function back(q) return q; return back(v); }', asked: 'way(%)', gives: '%'},
		{name: 'handed back where it is not null', members: 'static function way(v) return v == null ? null : v;', asked: 'way(%)', gives: '%'},
		{name: 'handed on', members: 'static function way(v) return further(v); static function further(v) return v;', asked: 'way(%)', gives: '%'},
		{name: 'chosen', members: 'static function way(v, isOne) return isOne ? v : null;', asked: 'way(%, true)', gives: '%'},
		{name: 'given to a function', members: 'static function way(f, v) return f(v);', asked: 'way(x -> x, %)', gives: '%'},
		{name: 'kept in a static', members: 'static var kept = null; static function way(v) { kept = v; return kept; }', asked: 'way(%)', gives: '%'},
		{name: 'kept in a static and read elsewhere', members: 'static var kept = null; static function way(v) kept = v; static function read() return kept;', asked: '{ way(%); read(); }', gives: '%'},
		{name: 'gathered in a static list', members: 'static var all = []; static function way(v) { all.push(v); return all[all.length - 1]; }', asked: 'way(%)', gives: '%'},
		{name: 'put into a list', members: 'static function way(l, v) { l.push(v); return l; }', asked: 'way([], %)', gives: '[%]'},
		{name: 'twice in a list', members: 'static function way(v) return [v, v];', asked: 'way(%)', gives: '[%,%]'},
		{name: 'in a list beside another argument', members: 'static function way(a, b) return [a, b];', asked: 'way(%, 1)', gives: '[%,1]'},
		{name: 'walked', members: 'static function way(v) return [for (x in [v]) x];', asked: 'way(%)', gives: '[%]'},
		{name: 'in a map', members: 'static function way(v) return ["a" => v];', asked: 'way(%)["a"]', gives: '%'},
		{name: 'in a structure', members: 'static function way(v) return {held: v};', asked: 'way(%).held', gives: '%'},
		{name: 'in an object', members: 'static function way(v) return new Box(v);', asked: 'way(%).held', gives: '%'}
	];

	/** The same in a program without a class, `way` being a function in it. */
	static final LOCAL:Array<Way> = [
		{name: 'handed back', members: 'function way(v) return v;', asked: 'way(%)', gives: '%'},
		{name: 'kept in a variable', members: 'var kept = null; function way(v) { kept = v; return kept; }', asked: 'way(%)', gives: '%'},
		{name: 'put into a list', members: 'function way(l, v) { l.push(v); return l; }', asked: 'way([], %)', gives: '[%]'},
		{name: 'in a structure', members: 'function way(v) return {held: v};', asked: 'way(%).held', gives: '%'}
	];

	/** @param check Runs one case. */
	public static function run(check:Check):Void {
		for (way in WAYS) {
			var classes:String = [for (i => pair in PAIRS) classFor(i, pair, way)].join('\n');
			check(way.name, 'return [${[for (i in 0...PAIRS.length) 'Pair$i.ask()'].join(', ')}].join(" | ");', [for (pair in PAIRS) wanted(pair, way)].join(' | '), '', HELD + classes);
		}
		for (way in LOCAL)
			for (pair in [[WHOLE, TEXT], [WHOLE, NOTHING], [PART, NOTHING], [TRUTH, NOTHING], [TEXT, WHOLE], [FUNCTION, WHOLE]])
				check('${way.name} in a program, ${pair[0].code} and then ${pair[1].code}', 'var any:Dynamic = {text: "t", part: 0.5, none: null}; var none:${pair[0].type} = null; ${way.members} return [${asked(pair, way)}].join(" ");',
					wanted(pair, way), '', HELD);
		check('held by a list that is walked', 'var r = []; r.push(Two.said(Two.first([], 1))); r.push(Two.said(Two.first([], Say.five))); r.push(Two.said(Two.second([], Say.five))); r.push(Two.said(Two.second([], 1))); return r.join(" ");',
			'[1] [function] [function] [1]', '',
			HELD + 'class Two { public static function first(l, v) { l.push(v); return l; } public static function second(l, v) { l.push(v); return l; } public static function said(v:Dynamic):String return Say.said(v); }');
	}

	/** @return A class that does it with two values, and then with some that say nothing of their type. */
	static function classFor(number:Int, pair:Array<Kind>, way:Way):String {
		return 'class Pair$number { static var any:Dynamic = {text: "t", part: 0.5, none: null}; static var none:${pair[0].type} = null; ${way.members} public static function ask():String return [${asked(pair, way)}].join(" "); }';
	}

	static function asked(pair:Array<Kind>, way:Way):String {
		return [for (code in [pair[0].code, pair[1].code, 'any.text', 'any.part', 'any.none', 'none']) 'Say.of(() -> ${StringTools.replace(way.asked, '%', code)})'].join(', ');
	}

	static function wanted(pair:Array<Kind>, way:Way):String {
		return [for (text in [pair[0].text, pair[1].text, 't', '0.5', 'null', 'null']) StringTools.replace(way.gives, '%', text)].join(' ');
	}

	/** What every case has with it. */
	static final HELD:String = '
		class Thing { public var n:Int; public function new(n:Int) this.n = n; public function toString():String return "thing" + n; }
		class Box { public var held:Dynamic; public function new(held:Dynamic) this.held = held; }
		enum Tone { Dark; Light(n:Int); }
		class Say {
			public static function five() return 5;
			public static function of(f:Void->Dynamic):String return try said(f()) catch (e:Dynamic) "threw " + e;
			public static function said(v:Dynamic):String {
				if (Reflect.isFunction(v)) return "function";
				return Std.isOfType(v, Array) ? "[" + [for (x in (v : Array<Dynamic>)) said(x)].join(",") + "]" : Std.string(v);
			}
		}
	';
}
