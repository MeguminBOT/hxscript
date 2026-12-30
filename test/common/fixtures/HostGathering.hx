/** Functions of the host with a rest argument, in every place a script can call one. */
class HostGathering {
	public var seen:String;

	public function new(first:String, ...more:Int) {
		seen = first + more.toArray().join('+');
	}

	public function joined(by:String, ...parts:String):String {
		return seen + ':' + parts.toArray().join(by);
	}

	/** Calls the method above, which a script may override. */
	public function asked():String {
		return joined('-', 'x', 'y');
	}

	public function summed(...all:Int):Int {
		var sum:Int = 0;
		for (one in all)
			sum += one;
		return sum;
	}

	public function noted(mark:String, ?by:Float, ...all:Float):Void {
		seen += mark + by + all.length;
	}

	/** Calls the two above, which a script may override. */
	public function told():String {
		noted('n', 0.5, 1, 2.5);
		noted('m');
		return seen + summed(1, 2, 3) + summed();
	}

	public static function count(...all:Dynamic):Int {
		return all.length;
	}

	public static function halves(...all:Float):Float {
		var sum:Float = 0;
		for (one in all)
			sum += one / 2;
		return sum;
	}

	public static function between(a:Int, ?b:Int, ...rest:String):String {
		return a + ',' + b + ',' + rest.toArray().join(';');
	}

	public static function spots(...all:{x:Int}):Int {
		var sum:Int = 0;
		for (one in all)
			sum += one.x;
		return sum;
	}

	public static function chained(start:Int, ...steps:Int->Int):Int {
		for (step in steps)
			start = step(start);
		return start;
	}

	public static function behind(text:String, ...more:Int):String {
		return text + more.length;
	}
}

/** Takes a list of functions where it is made, and more with a method. */
class HostChain {
	var steps:Array<Int->Int>;

	public function new(steps:Array<Int->Int>, ?start:Int) {
		this.steps = steps;
		this.start = start == null ? 1 : start;
	}

	public var start:Int;

	/** Asked with a number and without one. */
	public var listener:(?n:Int) -> String;

	public static var anyone:(text:String, ?half:Float) -> String;

	public function heard():String {
		return listener() + listener(3);
	}

	public static function everyone():String {
		return anyone('a') + anyone('b', 1.5);
	}

	public function telling(f:(?half:Float, ?flag:Bool) -> String):String {
		return f() + f(2.5) + f(0.5, true);
	}

	public function maybe(?f:(?n:Null<Int>) -> String):String {
		return f == null ? 'nobody' : f() + f(4);
	}

	public function with(more:Array<Int->Int>):HostChain {
		steps = steps.concat(more);
		return this;
	}

	public function run():Int {
		var at:Int = start;
		for (step in steps)
			at = step(at);
		return at;
	}
}
