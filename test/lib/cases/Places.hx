package cases;

import Corpus.Check;

/** Something a script can write to: how to get there, and what it is written as. */
typedef Place = {
	/** What it is called in a case's name. */
	var name:String;

	/** Statements that come first, for a type and a first value. */
	var before:(type:String, start:String) -> String;

	/** The place itself. */
	var at:String;

	/** Members of the class the body sits in. */
	var ?extra:(type:String, start:String) -> String;

	/** Declarations ahead of that class. */
	var ?types:(type:String, start:String) -> String;
}

/**
 * Every operator that writes, on every kind of place a script can write to.
 *
 * `x += 3` on a local, on a property with accessors and in a map are three different pieces of code, and
 * each has its own way to give the wrong answer. The answer is the same for all of them, so it is written
 * once per type. Each operator is used twice, as a value and as a statement.
 */
class Places {
	static final ALL:Array<Place> = [
		{name: 'local', before: (type, start) -> 'var x:$type = $start;', at: 'x'},
		{name: 'local without a type', before: (type, start) -> 'var x = $start;', at: 'x'},
		{
			name: 'static field',
			before: (type, start) -> '',
			at: 's',
			extra: (type, start) -> 'static var s:$type;'
		},
		{
			name: 'static field of another class',
			before: (type, start) -> '',
			at: 'Box.s',
			types: (type, start) -> 'class Box { public static var s:$type; }'
		},
		{
			name: 'static property',
			before: (type, start) -> '',
			at: 'p',
			extra: (type,
				start) ->
					'static var held:$type; static var p(get, set):$type; static function get_p():$type return held; ' +
					'static function set_p(v:$type):$type return held = v;'
		},
		{
			name: 'field of an object',
			before: (type, start) -> 'var b = new Box();',
			at: 'b.f',
			types: (type, start) -> 'class Box { public var f:$type; public function new() {} }'
		},
		{
			name: 'property of an object',
			before: (type, start) -> 'var b = new Box();',
			at: 'b.p',
			types: (type,
				start) ->
					'class Box { var held:$type; public var p(get, set):$type; public function new() {} function get_p():$type return held; ' +
					'function set_p(v:$type):$type return held = v; }'
		},
		{
			name: 'property with a setter only',
			before: (type, start) -> 'var b = new Box();',
			at: 'b.p',
			types: (type,
				start) ->
					'class Box { public var p(default, set):$type; public function new() {} function set_p(v:$type):$type return p = v; }'
		},
		{name: 'field of a structure', before: (type, start) -> 'var o:{f:$type} = {f: $start};', at: 'o.f'},
		{name: 'field of a Dynamic', before: (type, start) -> 'var o:Dynamic = {f: $start};', at: 'o.f'},
		{name: 'array slot', before: (type, start) -> 'var a:Array<$type> = [$start, $start];', at: 'a[1]'},
		{name: 'map slot', before: (type, start) -> 'var m:Map<String, $type> = ["k" => $start];', at: 'm["k"]'}
	];

	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		for (place in ALL) {
			ask(check, place, 'Int', '5', [
				'X += 3',
				'X -= 3',
				'X *= 3',
				'X %= 3',
				'X <<= 2',
				'X >>= 1',
				'X >>>= 1',
				'X &= 3',
				'X |= 8',
				'X ^= 3',
				'X++',
				'++X',
				'X--',
				'--X'
			],
				'8:8:8 2:2:2 15:15:15 2:2:2 20:20:20 2:2:2 2:2:2 1:1:1 13:13:13 6:6:6 5:6:6 6:6:6 5:4:4 4:4:4');

			ask(check, place, 'Float', '5.25',
				['X += 0.5', 'X -= 0.5', 'X *= 3', 'X /= 2', 'X %= 2', 'X++', '++X', 'X--', '--X'],
				'5.75:5.75:5.75 4.75:4.75:4.75 15.75:15.75:15.75 2.625:2.625:2.625 1.25:1.25:1.25 5.25:6.25:6.25 6.25:6.25:6.25 5.25:4.25:4.25 4.25:4.25:4.25');

			ask(check, place, 'String', '"a"', ['X = "z"', 'X += "z"', 'X += 1', 'X += null'],
				'z:z:z az:az:az a1:a1:a1 anull:anull:anull');

			ask(check, place, 'Bool', 'true', ['X = !X', 'X = X && false', 'X = false || X'],
				'false:false:false false:false:false true:true:true');

			ask(check, place, 'Null<Int>', 'null', ['X ??= 4', 'X = 3', 'X = X ?? 7'], '4:4:4 3:3:3 7:7:7');
		}

		insideMethods(check);
		reachedOnce(check);
	}

	/**
	 * One type of place under each of its operators.
	 *
	 * @param check What to do with the case.
	 * @param place The place.
	 * @param type What it holds.
	 * @param start What it holds before each operator.
	 * @param uses The operators, with `X` for the place.
	 * @param want For each, what it answers as a value, what it leaves then, and what it leaves as a statement.
	 */
	static function ask(check:Check, place:Place, type:String, start:String, uses:Array<String>, want:String):Void {
		var body:StringBuf = new StringBuf();
		body.add('var r:Array<String> = []; ');
		body.add(place.before(type, start));

		for (use in uses) {
			var written:String = StringTools.replace(use, 'X', place.at);
			body.add(' ${place.at} = $start; r.push(($written) + ":" + ${place.at}); ${place.at} = $start; $written; r[r.length - 1] += ":" + ${place.at};');
		}

		body.add(' return r.join(" ");');

		check('$type in a ${place.name}', body.toString(), want,
			place.extra == null ? null : place.extra(type, start),
			place.types == null ? null : place.types(type, start));
	}

	/** Places only code inside a method has: its own fields by their bare name, and locals a closure shares. */
	static function insideMethods(check:Check):Void {
		check('bare fields in a method', 'return new Box().go();', '8:8 6.25:6.25 az:az 5:6 4:4', '',
			'class Box { var n:Int = 5; var f:Float = 5.25; var s:String = "a"; public function new() {} public function go():String { var r = [(n += 3) + ":" + n, (++f) + ":" + f, (s += "z") + ":" + s]; ' +
			'n = 5; r.push((n++) + ":" + n); n = 5; r.push((this.n -= 1) + ":" + this.n); return r.join(" "); } }');
		check('bare property in a method', 'return new Box().go();', '8:8 8:9 18:18|3', '',
			'class Box { var held:Int = 5; var sets:Int = 0; var p(get, set):Int; public function new() {} function get_p():Int return held; ' +
			'function set_p(v:Int):Int { sets++; return held = v; } public function go():String { var r = [(p += 3) + ":" + p, (p++) + ":" + p, (p *= 2) + ":" + p]; return r.join(" ") + "|" + sets; } }');
		check('bare field of the class above', 'return new Sub().go();', '8:8 15:15', '',
			'class Base { var n:Int = 5; public function new() {} } class Sub extends Base { public function new() { super(); } ' +
			'public function go():String { var a = (n += 3) + ":" + n; n = 5; return a + " " + (n *= 3) + ":" + n; } }');
		check('local a closure writes',
			'var x = 5; var f = function():Int return x += 3; var a = f(); var b = f(); return a + ":" + b + ":" + x;',
			'8:11:11');
		check('local a closure counts',
			'var x = 5; var f = function():Int return x++; var a = f(); var b = f(); return a + ":" + b + ":" + x;',
			'5:6:7');
		check('float local a closure divides',
			'var x = 5.0; var f = function():Float return x /= 2; var a = f(); var b = f(); return a + ":" + b + ":" + x;',
			'2.5:1.25:1.25');
		check('argument written', 'return f(5) + ":" + g(5);', '8:2.5',
			'static function f(n:Int):Int { n += 3; return n; } static function g(n:Float):Float { n /= 2; return n; }');
	}

	/** What stands in front of an operator is evaluated once, whatever it is. */
	static function reachedOnce(check:Check):Void {
		var next:String = 'static var asked:Int = 0; static function next():Int return asked++;';
		var held:String = 'class Box { public static var asked:Int = 0; public static var held:Box = new Box(); public var f:Int = 5; public var g:Array<Int> = [5, 6]; public var p(get, set):Int; '
			+
			'function get_p():Int return f; function set_p(v:Int):Int return f = v; function new() {} public static function give():Box { asked++; return held; } }';

		check('index counted up, as a statement',
			'var a = [5, 6]; var i = 0; a[i++] += 1; return i + ":" + a.join(",");', '1:6,6');
		check('index counted up, as a value',
			'var a = [5, 6]; var i = 0; var r = (a[i++] += 1); return i + ":" + r + ":" + a.join(",");', '1:6:6,6');
		check('index counted up, then counted',
			'var a = [5, 6]; var i = 0; var r = a[i++]++; return i + ":" + r + ":" + a.join(",");', '1:5:6,6');
		check('index from a call', 'var a = [5, 6]; a[next()] *= 2; a[next()]--; return asked + ":" + a.join(",");',
			'2:10,5', next);
		check('map key from a call',
			'var m = [0 => 5, 1 => 6]; m[next()] += 1; return asked + ":" + m[0] + "," + m[1];', '1:6,6', next);
		check('object from a call, its field',
			'Box.give().f += 3; var r = Box.give().f++; return Box.asked + ":" + r + ":" + Box.held.f;', '2:8:9', '',
			held);
		check('object from a call, its property',
			'Box.give().p += 3; var r = Box.give().p++; return Box.asked + ":" + r + ":" + Box.held.f;', '2:8:9', '',
			held);
		check('object from a call, a slot of its array',
			'Box.give().g[1] += 3; var r = Box.give().g[1]--; return Box.asked + ":" + r + ":" + Box.held.g.join(",");',
			'2:9:5,8', '', held);
	}
}
