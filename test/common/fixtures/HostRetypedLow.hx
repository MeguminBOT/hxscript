import HostRetyped;

/** Takes the types of the topmost versions again, below a class that has others. */
class HostRetypedLow extends HostRetyped {
	override public function shades(n:Int, a:HostShade = LIGHT, b:HostWeight = THIN, c:HostWord = SHORT):String {
		return 'low$n,$a,$b,$c';
	}

	override public function basics(n:Int, a:Int = 6, b:Float = 6.5, c:String = 'h'):String {
		return 'low$n,$a,$b,$c';
	}
}
