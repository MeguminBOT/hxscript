package cases;

import Corpus.Check;

/**
 * Arrays of the host in the hands of a script that declares an element type for them.
 *
 * Whatever the script calls its elements, it is holding the host's own array: what it puts in, the host
 * finds there. A static target stores an array by its element type, so every kind is a separate way for
 * that to go wrong, and each goes through locals, arguments, fields and results.
 */
class HostArrays {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		kind(check, 'ints', 'Int', '9', '9', ['1', '2']);
		kind(check, 'ints', 'Float', '9', '9', ['1', '2']);
		kind(check, 'ints', 'Dynamic', '9', '9', ['1', '2']);
		kind(check, 'ints', 'Any', '9', '9', ['1', '2']);
		kind(check, 'floats', 'Float', '9.5', '9.5', ['1.5', '2.5']);
		kind(check, 'floats', 'Int', '9', '9', ['1.5', '2.5']);
		kind(check, 'floats', 'Dynamic', '9.5', '9.5', ['1.5', '2.5']);
		kind(check, 'strings', 'String', '"z"', 'z', ['a', 'b']);
		kind(check, 'strings', 'Dynamic', '"z"', 'z', ['a', 'b']);
		kind(check, 'bools', 'Bool', 'true', 'true', ['true', 'false']);
		kind(check, 'bools', 'Dynamic', 'true', 'true', ['true', 'false']);
		kind(check, 'objs', 'HostItem', 'new HostItem(9)', '9', ['1', '2'], '.n');
		kind(check, 'objs', 'Dynamic', 'new HostItem(9)', '9', ['1', '2'], '.n');
		kind(check, 'dyns', 'Dynamic', '"z"', 'z', ['1', 'two', '3.5']);
		kind(check, 'dynInts', 'Dynamic', '9', '9', ['1', '2']);
		kind(check, 'dynInts', 'Int', '9', '9', ['1', '2']);
		kind(check, 'uints', 'UInt', '9', '9', ['5', '6']);
		kind(check, 'uints', 'Int', '9', '9', ['5', '6']);
		kind(check, 'scores', 'HostLists.HostScore', '9', '9', ['10', '20']);
		kind(check, 'scores', 'Int', '9', '9', ['10', '20']);
		kind(check, 'kinds', 'HostLists.HostListKind', '9', '9', ['1', '2']);
		kind(check, 'kinds', 'Int', '9', '9', ['1', '2']);
		kind(check, 'names', 'HostLists.HostName', '"z"', 'z', ['x', 'y']);
		kind(check, 'names', 'String', '"z"', 'z', ['x', 'y']);
		kind(check, 'nullable', 'Null<Int>', '9', '9', ['1', 'null']);
		kind(check, 'nullable', 'Int', '9', '9', ['1', 'null']);
		kind(check, 'nested', 'Array<Int>', '[9]', '9', ['1', '3'], '[0]');
		kind(check, 'fns', 'Void->Int', 'function() return 9', '9', ['4', '5'], '()');

		check('host calls a function a script wrote into its array',
			'HostLists.fns[0] = function() return 9; return HostLists.callFns();', '10;6;');
		check('host calls a function a script pushed',
			'HostLists.fns.push(function() return 9); HostLists.fns.insert(0, () -> 7); return HostLists.callFns();', '8;5;6;10;');
		check('host calls the functions of an array a script gave it',
			'HostLists.fns = [function() return 9, () -> 1]; HostLists.fns.push(() -> 2); return HostLists.callFns();', '10;2;3;');
		check('function a script pushed is found and taken out again',
			'var f = function() return 9; HostLists.fns.push(f); HostLists.fns.push(() -> 3); var had = HostLists.fns.contains(f) + ":" + HostLists.fns.indexOf(f); return had + HostLists.fns.remove(f) + HostLists.callFns();',
			'true:2true5;6;4;');
		check('host array of functions grown by the host and written by a script',
			'HostLists.growFns(); HostLists.fns.push(() -> 8); return HostLists.callFns();', '5;6;1;2;3;4;5;9;');
		check('host calls a function with arguments a script pushed',
			'var got = ""; HostLists.takers.push(function(item, i) got += item.n + ":" + i + ";"); HostLists.takers.push(function(item:HostItem, i:Int) got += item.twice() + i); HostLists.callTakers(); return got;',
			'1:0;3');
		check('host reads the arrays a script put into its array',
			'HostLists.nested.push([9, 1]); HostLists.nested.unshift([4]); HostLists.nested[1] = [5]; return HostLists.readNested();',
			'4;5;3;10;');
		check('host reads the numbers a script put among its nullable ones',
			'HostLists.nullable.push(9); HostLists.nullable.push(null); HostLists.nullable[0] = 4; HostLists.nullable.insert(1, 6); return HostLists.readNullable();',
			'5;7;none;10;none;');
		check('host reads the structures a script put into its array',
			'HostLists.points.push({x: 2, y: 2.5}); HostLists.points[0] = {y: 3, x: 4, name: "q"}; HostLists.points.unshift({x: 0, y: 0.25, name: "f"}); return HostLists.readPoints();',
			'0.25f;7q;4.5null;');
		check('host reads the structures of an array a script gave it',
			'HostLists.points = [{x: 2, y: 2.5}]; HostLists.points[0].x = 6; return HostLists.readPoints();', '8.5null;');
		check('host function result, typed local shared',
			'var a:Array<Int> = HostLists.getInts(); a.push(4); return HostLists.ints.length + ":" + a[2];', '3:4');
		check('host function result, untyped local shared',
			'var a = HostLists.getInts(); a.push(4); return HostLists.ints.length + ":" + a[2];', '3:4');
		check('host function result, argument shared',
			'add(HostLists.getInts()); return HostLists.ints.length + ":" + HostLists.ints[2];', '3:4',
			'static function add(a:Array<Int>):Void a.push(4);');
		check('host list spread into a call', 'return all(...HostLists.ints) + ":" + one(5, ...HostLists.getInts());', '3:5-1,2',
			'static function all(...v:Int):Int { var s = 0; for (x in v) s += x; return s; } static function one(a:Int, ...v:Int):String return a + "-" + v.toArray().join(",");');
		check('host function result read at once', 'return HostLists.getInts()[1];', '2');
		check('host function result written at once', 'HostLists.getInts()[1] = 7; return HostLists.ints[1];', '7');
		check('host function result compound written at once',
			'HostLists.getInts()[1] += 7; return HostLists.ints[1];', '9');
		check('host function result added up', 'return HostLists.getInts()[0] + HostLists.getInts()[1];', '3');
		check('host function objects read at once', 'return HostLists.getObjs()[1].n;', '2');
		check('host function dynamic read at once', 'return HostLists.getDyns()[1];', 'two');
		check('host function null result into a typed local',
			'var a:Array<Int> = HostLists.noInts(); return a == null;', 'true');
		check('host function null result as an argument', 'return isNull(HostLists.noInts());', 'true',
			'static function isNull(a:Array<Int>):Bool return a == null;');
		check('script array to a host parameter', 'var a = [1, 2, 3]; return HostLists.sum(a);', '6');
		check('script typed array to a host parameter', 'var a:Array<Int> = [1, 2, 3]; return HostLists.sum(a);', '6');
		check('script array of host objects to a host parameter, shared',
			'var a:Array<HostItem> = [new HostItem(1)]; HostLists.pushObj(a, 5); return a.length + ":" + a[1].n;',
			'2:5');
		check('script untyped array of host objects to a host parameter, shared',
			'var a = [new HostItem(1)]; HostLists.pushObj(a, 5); return a.length + ":" + a[a.length - 1].n;', '2:5');
		check('script array assigned to a host field, shared',
			'var a:Array<Int> = [1]; HostLists.ints = a; a.push(2); return HostLists.ints.length + ":" + HostLists.sum(HostLists.ints);',
			'2:3');
		check('script untyped array assigned to a host field, shared',
			'var a = [1]; HostLists.ints = a; a.push(2); return HostLists.ints.length + ":" + HostLists.sum(HostLists.ints);',
			'2:3');
	}

	/**
	 * Offers the kinds only a target with a `Single` has.
	 *
	 * @param check What to do with one.
	 */
	public static function singles(check:Check):Void {
		kind(check, 'singles', 'Single', '9.5', '9.5', ['1.5', '2.5']);
		kind(check, 'singles', 'Float', '9.5', '9.5', ['1.5', '2.5']);
	}

	/**
	 * Offers the kinds only hxcpp has.
	 *
	 * @param check What to do with one.
	 */
	public static function bytes(check:Check):Void {
		kind(check, 'bytes', 'cpp.UInt8', '9', '9', ['7', '8']);
		kind(check, 'bytes', 'Int', '9', '9', ['7', '8']);
	}

	/**
	 * One host array under one element type, through every way a script takes hold of it.
	 *
	 * @param check What to do with a case.
	 * @param field Which of `HostLists`.
	 * @param type The element type the script declares.
	 * @param value What it puts in, as source.
	 * @param put That value as text.
	 * @param items What the array starts with, as text.
	 * @param show What turns one element into something with a text.
	 */
	static function kind(check:Check, field:String, type:String, value:String, put:String, items:Array<String>,
			show:String = ''):Void {
		var host:String = 'HostLists.$field';
		var last:String = '$host[$host.length - 1]$show';
		var grown:String = '${items.length + 1}:$put';
		var walked:String = items.join(',') + ',';

		function ask(what:String, body:String, want:String, ?extra:String):Void {
			check('$field as Array<$type>, $what', body, want, extra);
		}

		ask('typed local, put in', 'var a:Array<$type> = $host; a.push($value); return $host.length + ":" + $last;',
			grown);
		ask('typed local, read and written',
			'var a:Array<$type> = $host; var x = a[0]$show; a[1] = $value; return x + ":" + a[1]$show + ":" + $host[1]$show;',
			'${items[0]}:$put:$put');
		ask('typed local, the same array',
			'var a:Array<$type> = $host; var d:Dynamic = a; var e:Dynamic = $host; return d == e;', 'true');

		ask('argument, put in', 'add($host); return $host.length + ":" + $last;', grown,
			'static function add(a:Array<$type>):Void { a.push($value); }');
		ask('method argument, put in', 'new T().add($host); return $host.length + ":" + $last;', grown,
			'function new() {} function add(a:Array<$type>):Void { a.push($value); }');
		ask('argument, walked', 'return walk($host);', walked,
			'static function walk(a:Array<$type>):String { var s = ""; for (x in a) s += x$show + ","; return s; }');
		ask('argument, walked by index', 'return walk($host);', walked,
			'static function walk(a:Array<$type>):String { var s = ""; for (i in 0...a.length) s += a[i]$show + ","; return s; }');
		ask('argument, emptied', 'clear($host); return $host.length;', '0',
			'static function clear(a:Array<$type>):Void { while (a.length > 0) a.pop(); }');
		ask('argument, reversed and searched', 'turn($host); return $host[0]$show;', items[items.length - 1],
			'static function turn(a:Array<$type>):Void { a.reverse(); a.indexOf(a[0]); }');
		ask('argument, the same array', 'return same($host, $host);', 'true',
			'static function same(a:Array<$type>, b:Dynamic):Bool { var d:Dynamic = a; return d == b; }');

		ask('field, put in', 'keep = $host; keep.push($value); return $host.length + ":" + keep.length;',
			'${items.length + 1}:${items.length + 1}', 'static var keep:Array<$type>;');

		var give:String = 'function new() {} static function give():Array<$type> return $host; function own():Array<$type> return $host;';

		ask('result, read at once', 'return give()[0]$show + ":" + give()[1]$show;', '${items[0]}:${items[1]}', give);
		ask('result, read into a local', 'var x = give()[1]; return x$show;', items[1], give);
		ask('result, read into a Dynamic', 'var x:Dynamic = give()[1]; return x$show;', items[1], give);
		ask('result of a method, read at once', 'return new T().own()[1]$show;', items[1], give);
		ask('result, written at once', 'give()[1] = $value; return $host[1]$show;', put, give);
		ask('result, compared at once', 'return give()[0] == give()[0];', 'true', give);
	}
}
