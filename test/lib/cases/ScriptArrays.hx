package cases;

import Corpus.Check;

/**
 * Arrays a script makes itself, of every element type it can declare.
 *
 * An array is one object. Giving it to a parameter, a field or a result with another element type must
 * neither copy it nor change what is in it.
 */
class ScriptArrays {
	/** What the element types below are made of. */
	static inline final TYPES:String = 'class Item implements IItem { public var n:Int; public function new(n:Int) { this.n = n; } public function get():Int return n; }\n'
		+ 'interface IItem { function get():Int; }\n'
		+ 'typedef Score = Int;\n'
		+ 'typedef Pair = {x:Int};\n'
		+ 'enum abstract Kind(Int) { var A = 1; var B = 2; }\n'
		+ 'enum abstract Word(String) { var A = "x"; var B = "y"; }\n'
		+ 'enum Shade { Red; Mix(n:Int); }';

	/** A class and one below it. */
	static inline final FAMILY:String = 'class A { public function new() {} public function name():String return "a"; }\n'
		+ 'class B extends A { public function new() { super(); } override public function name():String return "b"; }';

	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		kind(check, 'Int', '[1, 2]', '9', '9', ['1', '2']);
		kind(check, 'Float', '[1.5, 2.5]', '9.5', '9.5', ['1.5', '2.5']);
		kind(check, 'String', '["a", "b"]', '"z"', 'z', ['a', 'b']);
		kind(check, 'Bool', '[true, false]', 'true', 'true', ['true', 'false']);
		kind(check, 'Item', '[new Item(1), new Item(2)]', 'new Item(9)', '9', ['1', '2'], '.n');
		kind(check, 'Dynamic', '[1, "b"]', '9', '9', ['1', 'b']);
		kind(check, 'Any', '[1, "b"]', '9', '9', ['1', 'b']);
		kind(check, 'Array<Int>', '[[1], [2]]', '[9]', '9', ['1', '2'], '[0]');
		kind(check, 'Null<Int>', '[1, null]', '9', '9', ['1', 'null']);
		kind(check, 'Void->Int', '[function() return 1, function() return 2]', 'function() return 9', '9', ['1', '2'],
			'()');
		kind(check, 'UInt', '[1, 2]', '9', '9', ['1', '2']);
		kind(check, 'Score', '[1, 2]', '9', '9', ['1', '2']);
		kind(check, 'Kind', '[Kind.A, Kind.B]', 'Kind.A', '1', ['1', '2']);
		kind(check, 'Word', '[Word.A, Word.B]', 'Word.A', 'x', ['x', 'y']);
		kind(check, 'Shade', '[Shade.Red, Shade.Mix(3)]', 'Shade.Red', 'Red', ['Red', 'Mix(3)']);
		kind(check, 'Pair', '[{x: 1}, {x: 2}]', '{x: 9}', '9', ['1', '2'], '.x');
		kind(check, 'IItem', '[new Item(1), new Item(2)]', 'new Item(9)', '9', ['1', '2'], '.get()');
		kind(check, 'Map<String, Int>', '[["a" => 1], ["a" => 2]]', '["a" => 9]', '9', ['1', '2'], '.get("a")');

		given(check, 'floats', '[1.5, 2.5]', 'Int', '1.5,2.5');
		given(check, 'a mix', '[1, "b"]', 'Int', '1,b');
		given(check, 'a null and a number', '[null, 2]', 'Int', 'null,2');
		given(check, 'strings', '["a", "b"]', 'Int', 'a,b');
		given(check, 'bools', '[true, false]', 'Int', 'true,false');
		given(check, 'ints', '[1, 2]', 'Int', '1,2');
		given(check, 'ints', '[1, 2]', 'Float', '1,2');
		given(check, 'floats', '[1.5, 2.5]', 'Float', '1.5,2.5');
		given(check, 'ints', '[1, 2]', 'String', '1,2');
		given(check, 'a mix', '[1, "b"]', 'String', '1,b');
		given(check, 'floats', '[1.5, 2.5]', 'String', '1.5,2.5');
		given(check, 'strings', '["a", "b"]', 'String', 'a,b');
		given(check, 'ints', '[1, 0]', 'Bool', '1,0');

		mixes(check);
		calls(check);
		parameters(check);
	}

	/**
	 * Offers the kinds only a target with a `Single` has.
	 *
	 * @param check What to do with one.
	 */
	public static function singles(check:Check):Void {
		kind(check, 'Single', '[1.5, 2.5]', '9.5', '9.5', ['1.5', '2.5']);
	}

	/**
	 * One element type, through every way an array of it is passed on.
	 *
	 * @param check What to do with a case.
	 * @param type The element type.
	 * @param literal An array of two, as source.
	 * @param value What is put in, as source.
	 * @param put That value as text.
	 * @param items The two elements as text.
	 * @param show What turns one element into something with a text.
	 */
	static function kind(check:Check, type:String, literal:String, value:String, put:String, items:Array<String>,
			show:String = ''):Void {
		function ask(what:String, body:String, want:String, extra:String):Void {
			check('Array<$type>, $what', body, want, extra, TYPES);
		}

		var make:String = 'static function make():Array<$type> return $literal;';
		var add:String = 'static function add(a:Array<$type>):Void { a.push($value); }';

		ask('result, untyped local',
			'var a = make(); a.push($value); return a.length + ":" + a[0]$show + ":" + a[2]$show;',
			'3:${items[0]}:$put', make);
		ask('result, typed local',
			'var a:Array<$type> = make(); a.push($value); return a.length + ":" + a[0]$show + ":" + a[2]$show;',
			'3:${items[0]}:$put', make);
		ask('result, read at once', 'return "" + make()[0]$show;', items[0], make);
		ask('field as a result, put in', 'var a = give(); a.push($value); return held.length + ":" + held[2]$show;',
			'3:$put', 'static var held:Array<$type> = $literal; static function give():Array<$type> return held;');
		ask('typed local as an argument, put in',
			'var a:Array<$type> = $literal; add(a); return a.length + ":" + a[2]$show;', '3:$put', add);
		ask('untyped local as an argument, put in', 'var a = $literal; add(a); return a.length + ":" + a[2]$show;',
			'3:$put', add);
		ask('through a Dynamic into a field, put in',
			'var t:Array<$type> = $literal; var d:Dynamic = t; held = d; held.push($value); return t.length + ":" + t[2]$show;',
			'3:$put', 'static var held:Array<$type>;');
		ask('comprehension, copy and concat',
			'var s:Array<$type> = $literal; var a:Array<$type> = [for (x in s) x]; var b:Array<$type> = s.copy(); var c:Array<$type> = s.concat(a); c.push($value); ' +
			'return a.length + ":" + b[1]$show + ":" + c.length + ":" + c[4]$show;',
			'2:${items[1]}:5:$put', '');
		ask('from a map as an argument, put in',
			'var m = new Map<String, Array<$type>>(); m.set("k", $literal); add(m.get("k")); return m.get("k").length + ":" + m.get("k")[2]$show;',
			'3:$put', add);
		ask('null as a result and as an argument',
			'var a:Array<$type> = none(); return (a == null) + ":" + isNull(null) + ":" + isNull(a);',
			'true:true:true',
			'static function none():Array<$type> return null; static function isNull(a:Array<$type>):Bool return a == null;');
	}

	/**
	 * An array with no declared type, given to something that declares one. What was in it stays in it.
	 *
	 * @param check What to do with a case.
	 * @param what The array in words.
	 * @param literal The array as source.
	 * @param type The element type it is given to.
	 * @param shown Its two elements as text.
	 */
	static function given(check:Check, what:String, literal:String, type:String, shown:String):Void {
		function ask(how:String, body:String, want:String, ?extra:String):Void {
			check('$what given as Array<$type>, $how', body, want, extra);
		}

		var still:String = 'o[0] + "," + o[1]';
		var give:String = 'static var o = $literal; static function give():Array<$type> return o;';

		ask('argument measured', 'var o = $literal; var n = size(o); return n + ":" + $still;', '2:$shown',
			'static function size(a:Array<$type>):Int return a.length;');
		ask('argument kept', 'var o = $literal; keep(o); return held.length + ":" + $still;', '2:$shown',
			'static var held:Dynamic; static function keep(a:Array<$type>):Void { held = a; }');
		ask('argument walked', 'var o = $literal; return walk(o) + ":" + $still;', '$shown,:$shown',
			'static function walk(a:Array<$type>):String { var s = ""; for (x in a) s += x + ","; return s; }');
		ask('method argument measured', 'var o = $literal; var n = new T().size(o); return n + ":" + $still;',
			'2:$shown', 'function new() {} function size(a:Array<$type>):Int return a.length;');
		ask('typed local', 'var o = $literal; var a:Array<$type> = o; return a.length + ":" + $still;', '2:$shown');
		ask('field of the class', 'var o = $literal; held = o; return held.length + ":" + $still;', '2:$shown',
			'static var held:Array<$type>;');
		ask('field of an instance',
			'var o = $literal; var x = new T(); x.mine = o; return x.mine.length + ":" + $still;', '2:$shown',
			'var mine:Array<$type>; function new() {}');
		ask('result read at once', 'var x = give()[1]; return x + ":" + $still;', '${shown.split(',')[1]}:$shown',
			give);
		ask('result kept', 'var x = give(); return x.length + ":" + $still;', '2:$shown', give);
		ask('result walked', 'var s = ""; for (x in give()) s += x + ","; return s + ":" + $still;', '$shown,:$shown',
			give);
	}

	/** Elements that are not what the array was declared to hold. */
	static function mixes(check:Check):Void {
		var scores:String = 'static function scores():Array<Int> return [];';
		var names:String = 'static function names():Array<String> return [];';

		check('int literal where floats are declared',
			'var a:Array<Float> = make(); a.push(1.5); return a.join(",");', '1,2,1.5',
			'static function make():Array<Float> return [1, 2];');
		check('empty result, a float put in', 'var s = scores(); s.push(1.5); return s[0];', '1.5', scores);
		check('empty result in a typed local, a float put in',
			'var s:Array<Int> = scores(); s.push(1.5); return s[0];', '1.5', scores);
		check('empty result, a text put in', 'var s = scores(); s.push("x"); return s[0];', 'x', scores);
		check('empty result, null put in', 'var s = scores(); s.push(null); return "" + s[0];', 'null', scores);
		check('empty result, read out of range', 'var s = names(); return "" + s[5];', 'null', names);
		check('empty result, popped', 'var s = scores(); return "" + s.pop();', 'null', scores);
		check('float result holding ints', 'var s = scores(); return s[0] / 2;', '1.5',
			'static function scores():Array<Float> return [3];');
		check('array of a class, one below it put in',
			'var s = make(); s.push(new B()); return s[0].name() + s[1].name();', 'ab',
			'static function make():Array<A> return [new A()];', FAMILY);
		check('Array<B> given as Array<A>, put in', 'var b:Array<B> = [new B()]; add(cast b); return b.length;', '2',
			'static function add(a:Array<A>):Void { a.push(new A()); }', FAMILY);
		check('another kind of element through a Dynamic',
			'var d:Dynamic = ([new A(), 5] : Array<Dynamic>); var a:Array<A> = d; return a.length;', '2', '', FAMILY);
		check('Array<Int> through a Dynamic as Array<Float>',
			'var a:Array<Int> = [1, 2]; var d:Dynamic = a; var b:Array<Float> = d; return a.length + ":" + b.length;',
			'2:2');
		check('a Dynamic that is no array',
			'var d:Dynamic = "abc"; try { var a:Array<Int> = d; return "kept " + (a != null); } catch (e:Dynamic) { return "refused"; }', 'refused');
		check('a Dynamic structure put in an array field',
			'try { held = other(); return "kept " + Std.string((held : Dynamic).x); } catch (e:Dynamic) { return "refused"; }',
			'refused', 'static var held:Array<Int>; static function other():Dynamic return {x: 5};');
	}

	/** An index straight after a call. */
	static function calls(check:Check):Void {
		var held:String = 'static var held:Array<Int> = [1, 2]; static function ints():Array<Int> return held;';
		var ints:String = 'static function ints():Array<Int> return [1, 2];';

		check('call, then index written', 'ints()[1] = 3; return held[1];', '3', held);
		check('call, then index added to', 'ints()[1] += 3; return held[1];', '5', held);
		check('call, then index counted up', 'ints()[1]++; return held[1];', '3', held);
		check('call, then index written, held as a Dynamic', 'ints()[1] = 3; return kept[1];', '3',
			'static var kept:Dynamic = [1, 2]; static function ints():Array<Int> return kept;');
		check('call, then index in a condition', 'if (ints()[0] == 1) return "one"; return "other";', 'one', ints);
		check('call, then index in arithmetic and a text', 'return ints()[0] * 2 + ":" + ints()[1];', '2:2', ints);
		check('call, then index out of range', 'return "" + names()[7];', 'null',
			'static function names():Array<String> return ["a", "b"];');
		check('call, then index of strings and a method', 'return names()[1].toUpperCase();', 'B',
			'static function names():Array<String> return ["a", "b"];');
		check('call, then index of bools', 'return "" + flags()[1] + (flags()[0] ? "y" : "n");', 'falsey',
			'static function flags():Array<Bool> return [true, false];');
		check('call, then index of arrays', 'return grid()[1][0] + grid()[0][1];', '5',
			'static function grid():Array<Array<Int>> return [[1, 2], [3]];');
		check('call, then index of functions, called', 'return fns()[1]();', '2',
			'static function fns():Array<Void->Int> return [function() return 1, function() return 2];');
		check('method call, then index', 'return new T().list()[1];', '2.5',
			'function new() {} public function list():Array<Float> return [1.5, 2.5];');
		check('bare method call, then index', 'return new T().second();', '2.5',
			'function new() {} function list():Array<Float> return [1.5, 2.5]; public function second():Float return list()[1];');
		check('split, then index', 'return "a,b".split(",")[1];', 'b');
		check('map read, then index',
			'var m = new Map<String, Array<Int>>(); m.set("a", [4, 5]); return m.get("a")[1];', '5');
		check('call, then index with a call index inside', 'return ints()[ints()[0]];', '2', ints);
		check('local function call, then index', 'var f = function():Array<Int> return [1, 2]; return f()[1];', '2');
		check('call through super, then index', 'return new K().second();', '2', '',
			'class J { public function new() {} public function list():Array<Int> return [1, 2]; }\n' +
			'class K extends J { public function new() { super(); } override public function list():Array<Int> return [3, 4]; public function second():Int return super.list()[1]; }');
	}

	/** An array as an argument of every kind of function. */
	static function parameters(check:Check):Void {
		var add:String = 'static function add(a:Array<Float>):Void a.push(2.5);';

		check('array of a class parameter',
			'var b = new Box<Int>([1, 2]); b.add(5); return b.items.length + ":" + b.items[2];', '3:5', '',
			'class Box<X> { public var items:Array<X>; public function new(items:Array<X>) { this.items = items; } public function add(x:X):Void items.push(x); }');
		check('optional array left out and given', 'return size() + ":" + size([1, 2]) + ":" + size(null);',
			'-1:2:-1', 'static function size(?a:Array<Int>):Int return a == null ? -1 : a.length;');
		check('optional array given an untyped local', 'var x = [1, 2]; return size(x);', '6',
			'static function size(?a:Array<Int>):Int { a.push(3); return a[0] + a[1] + a[2]; }');
		check('array kept by a constructor, put in',
			'var x = [1.5]; var t = new T(x); x.push(2.5); return t.held.length;', '2',
			'public var held:Array<Float>; public function new(h:Array<Float>) { held = h; }');
		check('array kept by the constructor above, put in',
			'var x = [1.5]; var t = new K(x); x.push(2.5); return t.held.length;', '2', '',
			'class J { public var held:Array<Float>; public function new(h:Array<Float>) { held = h; } }\n' +
			'class K extends J { public function new(h:Array<Float>) { super(h); } }');
		check('array through a function value', 'var f = add; var x = [1.5]; f(x); return x.length + ":" + x[1];',
			'2:2.5', add);
		check('array through a method called on a Dynamic',
			'var t:Dynamic = new T(); var x = [1.5]; t.add(x); return x.length + ":" + x[1];', '2:2.5',
			'public function new() {} public function add(a:Array<Float>):Void a.push(2.5);');
		check('array given to a parameter of another kind',
			'var a:Array<Int> = [1, 2]; keep(cast a); return a.length + ":" + held.length;', '2:2',
			'static var held:Array<Float>; static function keep(b:Array<Float>):Void held = b;');
		check('result walked', 'var t = 0; for (x in ints()) t += x; return t;', '6',
			'static function ints():Array<Int> return [1, 2, 3];');
		check('result sorted', 'var a = ints(); a.sort(function(x, y) return x - y); return a.join(",");', '1,2,3',
			'static function ints():Array<Int> return [3, 1, 2];');
		check('typed local over a Dynamic array, walked',
			'var d:Dynamic = [1, 2, 3]; var a:Array<Int> = d; var t = 0; for (x in a) t += x; return t;', '6');
	}
}
