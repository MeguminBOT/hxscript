/** What takes more arguments than HashLink itself hands on to a function it has as a value, which are nine. */
class HostWide {
	/** What it was made with. */
	public var made:String;

	/** What the last call of `note` was given. */
	public var noted:String = "";

	public function new(kind:String, bubbles:Bool = true, cancels:Bool = false, ?x:Float, ?y:Float, ?related:Array<Int>, held:Bool = false,
			alt:Bool = false, shift:Bool = false, down:Bool = false, delta:Int = 3, scale:Float = 1.5, count:Int = 1) {
		made = '$kind $bubbles $cancels $x $y ${related == null ? -1 : related.length} $held $alt $shift $down $delta $scale $count';
	}

	/** @return Its arguments as one text. */
	public function row(a:Int, b:Float, c:String, d:Bool, e:Array<Int>, f:Float, g:Int, h:Null<Int>, i:Float, j:Float, k:Float):String {
		return '$a $b $c $d ${e == null ? -1 : e.length} $f $g $h $i $j $k';
	}

	/** Keeps its arguments as one text. */
	public function note(a:Float, b:Float, c:Float, d:Float, e:Int, f:Int, g:Int, h:Int, i:Int, j:Int):Void {
		noted = '$a $b $c $d $e $f $g $h $i $j';
	}

	/** @return What `row` gives, which may be a script's. */
	public function ask():String {
		return row(1, 2.5, "c", true, [4, 5], 6.5, 7, null, 9.5, 10.5, 11.5);
	}

	/** @return The sum of its arguments. */
	public static function sum(a:Float, b:Float, c:Float, d:Float, e:Float, f:Float, g:Float, h:Float, i:Float, j:Float, k:Float, l:Float):Float {
		return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10 + k * 11 + l * 12;
	}

	/** @return The sum of its arguments, by turns whole and not. */
	public static function turns(a:Int, b:Float, c:Int, d:Float, e:Int, f:Float, g:Int, h:Float, i:Int, j:Float):Int {
		return Std.int(a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10);
	}

	/** @return The sum of its arguments, of which some are kept in half the room. */
	public static function halves(a:HostHalf, b:Int, c:HostHalf, d:HostHalf, e:Int, f:HostHalf, g:HostHalf, h:Float, i:HostHalf, j:HostHalf, k:HostHalf, l:HostHalf):HostHalf {
		return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10 + k * 11 + l * 12;
	}

	/** @return Whether every second one is true and the others are not. */
	public static function flags(a:Bool, b:Bool, c:Bool, d:Bool, e:Bool, f:Bool, g:Bool, h:Bool, i:Bool, j:Bool):Bool {
		return a && !b && c && !d && e && !f && g && !h && i && !j;
	}

	/** @return The last thing it is given. */
	public static function last(a:Dynamic, b:Dynamic, c:Dynamic, d:Dynamic, e:Dynamic, f:Dynamic, g:Dynamic, h:Dynamic, i:Dynamic, j:Dynamic):Dynamic {
		return j ?? a;
	}

	/** @return What a function gives that is called with 10 numbers. */
	public static function through(f:(Int, Int, Int, Int, Int, Int, Int, Int, Int, Int)->String):String {
		return f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
	}
}

/** A number kept in half the room where the target has such. */
private typedef HostHalf = #if (cpp || hl) Single #else Float #end;
