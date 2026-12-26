typedef HostScore = Int;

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

		#if (cpp || hl || java)
		singles = [1.5, 2.5];
		#end

		#if cpp
		bytes = [7, 8];
		#end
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
