typedef HostScore = Int;

typedef HostPoint = {
	var x:Int;
	var y:Float;
	@:optional var name:String;
}

enum abstract HostListKind(Int) from Int to Int {
	var A = 1;
	var B = 2;
}

enum abstract HostName(String) from String to String {
	var X = 'x';
	var Y = 'y';
}

/**
 * Host arrays of every element kind, for scripts to read, write and pass on.
 *
 * A static target stores an array by its element type, so an array crossing between the host and a
 * script has to stay the same array and keep that storage. Each kind is a separate way for that to fail.
 */
class HostLists {
	public static var ints:Array<Int>;
	public static var floats:Array<Float>;
	public static var strings:Array<String>;
	public static var bools:Array<Bool>;
	public static var objs:Array<HostItem>;
	public static var dyns:Array<Dynamic>;
	public static var dynInts:Array<Dynamic>;
	public static var uints:Array<UInt>;
	public static var scores:Array<HostScore>;
	public static var kinds:Array<HostListKind>;
	public static var names:Array<HostName>;
	public static var nested:Array<Array<Int>>;
	public static var nullable:Array<Null<Int>>;
	public static var fns:Array<Void->Int>;
	public static var takers:Array<HostItem->Int->Void>;
	public static var points:Array<HostPoint>;

	#if (cpp || hl || java)
	public static var singles:Array<Single>;
	#end

	#if cpp
	public static var bytes:Array<cpp.UInt8>;
	#end

	/** Puts every array back to what a case expects to find. */
	public static function reset():Void {
		ints = [1, 2];
		floats = [1.5, 2.5];
		strings = ['a', 'b'];
		bools = [true, false];
		objs = [new HostItem(1), new HostItem(2)];
		dyns = [1, 'two', 3.5];
		dynInts = [1, 2];
		uints = [5, 6];
		scores = [10, 20];
		kinds = [A, B];
		names = [X, Y];
		nested = [[1, 2], [3]];
		nullable = [1, null];
		fns = [() -> 4, () -> 5];
		takers = [];
		points = [{x: 1, y: 1.5}];

		#if (cpp || hl || java)
		singles = [1.5, 2.5];
		#end

		#if cpp
		bytes = [7, 8];
		#end
	}

	/** Reads what the arrays hold as the host's own code does, by the types it declared. */
	public static function readNested():String {
		var said:String = '';
		for (i in 0...nested.length) {
			var sum:Int = 0;
			for (n in nested[i])
				sum += n;
			said += sum + ';';
		}
		return said;
	}

	public static function readNullable():String {
		var said:String = '';
		for (i in 0...nullable.length) {
			var n:Null<Int> = nullable[i];
			said += (n == null ? 'none' : '' + (n + 1)) + ';';
		}
		return said;
	}

	public static function readPoints():String {
		var said:String = '';
		for (i in 0...points.length)
			said += (points[i].x + points[i].y) + '' + points[i].name + ';';
		return said;
	}

	public static function callFns():String {
		var said:String = '';
		for (i in 0...fns.length)
			said += (fns[i]() + 1) + ';';
		return said;
	}

	public static function growFns():Void {
		for (i in 0...5)
			fns.push(() -> i);
	}

	public static function callTakers():Void {
		for (i in 0...takers.length)
			takers[i](objs[0], i);
	}

	public static function getInts():Array<Int> {
		return ints;
	}

	public static function getObjs():Array<HostItem> {
		return objs;
	}

	public static function getDyns():Array<Dynamic> {
		return dyns;
	}

	public static function noInts():Array<Int> {
		return null;
	}

	public static function sum(a:Array<Int>):Int {
		var total:Int = 0;
		for (n in a)
			total += n;
		return total;
	}

	public static function pushObj(a:Array<HostItem>, n:Int):Int {
		a.push(new HostItem(n));
		return a.length;
	}
}
