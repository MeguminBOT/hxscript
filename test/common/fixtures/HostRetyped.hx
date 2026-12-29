/** A shade, held as a number. */
@:build(hxscript.macro.Abstract.build())
enum abstract HostShade(Int) from Int to Int {
	var DARK = 2;
	var LIGHT = 9;
}

/** A weight, held as a fraction. */
@:build(hxscript.macro.Abstract.build())
enum abstract HostWeight(Float) from Float to Float {
	var THIN = 0.5;
	var THICK = 2.5;
}

/** A word, held as a text. */
@:build(hxscript.macro.Abstract.build())
enum abstract HostWord(String) from String to String {
	var SHORT = 's';
	var LONG = 'long';
}

/** The topmost version of each method. */
class HostRetypedTop {
	public function new() {}

	public function shades(n:Int, a:HostShade = DARK, b:HostWeight = THICK, c:HostWord = LONG):String {
		return 'top$n,$a,$b,$c';
	}

	public function basics(n:Int, a:Int = 3, b:Float = 1.5, c:String = 'd'):String {
		return 'top$n,$a,$b,$c';
	}

	public function flags(n:Int, a:Bool = true, b:Bool = false):String {
		return 'top$n,$a,$b';
	}

	public function perhaps(n:Int, a:Null<Int> = 3, b:Null<HostWeight> = THIN, c:Null<HostWord> = SHORT):String {
		return 'top$n,$a,$b,$c';
	}

	public function tight(n:Int, a:Int = 3, b:Float = 1.5, c:String = 'd'):String {
		return 'top$n,$a,$b,$c';
	}

	/** Calls one of them with more and more of its arguments. */
	public function ask(name:String):String {
		return switch (name) {
			case 'shades': [shades(1), shades(2, LIGHT), shades(3, 7, 0.25), shades(4, DARK, THIN, SHORT)].join(' ');
			case 'basics': [basics(1), basics(2, 8), basics(3, 8, 0.25), basics(4, 8, 0.25, 'z')].join(' ');
			case 'flags': [flags(1), flags(2, false), flags(3, true, true), flags(4, false, false)].join(' ');
			case 'perhaps': [perhaps(1), perhaps(2, 8), perhaps(3, null, 0.25), perhaps(4, 8, null, 'z')].join(' ');
			case 'tight': [tight(1), tight(2, 8), tight(3, 8, 0.25), tight(4, 8, 0.25, 'z')].join(' ');
			case _: throw 'no $name';
		}
	}
}

/**
 * Declares the arguments of each with other types and other default values, as `FlxSpriteGroup.makeGraphic` takes an `Int` where
 * the one of `FlxSprite` takes a color.
 */
class HostRetyped extends HostRetypedTop {
	override public function shades(n:Int, a:Int = 4, b:Float = 3.5, c:String = 'e'):String {
		return 'mid$n,$a,$b,$c';
	}

	override public function basics(n:Int, a:HostShade = LIGHT, b:HostWeight = THIN, c:HostWord = SHORT):String {
		return 'mid$n,$a,$b,$c';
	}

	override public function flags(n:Int, a:Bool = false, b:Bool = true):String {
		return 'mid$n,$a,$b';
	}

	override public function perhaps(n:Int, a:Null<HostShade> = LIGHT, b:Null<Float> = 4.5, c:Null<String> = 'g'):String {
		return 'mid$n,$a,$b,$c';
	}

	override public function tight(n:Int, a:Dynamic = 5, b:Dynamic = 5.5, c:Dynamic = 'f'):String {
		return 'mid$n,$a,$b,$c';
	}
}
