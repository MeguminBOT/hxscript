package twins.access;

using twins.access.Bringing.One;
using twins.access.Bringing.Two;
using twins.access.Bringing.Three;
using twins.access.Bringing.Texts;
using twins.access.Bringing.Wholes;
using twins.access.Bringing.Parts;

/** Which of several functions a `using` brings, where some are of private classes and some take only certain types. */
class Bringing {
	public static function theLastNamed():Void {
		Say.that("a".tell());
		Say.that("a".other());
		Say.that(1.tell());
	}

	public static function byWhatAnElementIs():Void {
		Say.that(["a"].sorted());
		Say.that([1].sorted());
		Say.that([1.5].sorted());
		Say.that(["a"].all());
		Say.that([1].all());
		Say.that([true].all());
	}

	public static function byTypedefs():Void {
		var x = {x: 0};
		var plain:Plain = x;
		var a:First = x;
		var b:Second = x;
		var c:Third = x;
		var d:Fourth = x;
		Say.that(x.mark());
		Say.that(plain.mark());
		Say.that(a.mark());
		Say.that(b.mark());
		Say.that(c.mark());
		Say.that(d.mark());
		Say.that(new Marked(x).b.mark());
		Say.that(new Marked(x).c.mark());
		Say.that(([x] : Array<Second>)[0].mark());
		Say.that(([x] : Array<Third>)[0].mark());
	}
}

/** Something with values of such types. */
class Marked {
	public var b:Second;
	public var c:Third;

	public function new(x:Plain) {
		b = x;
		c = x;
	}
}

private class One {
	public static function tell(s:String):String {
		return 'one';
	}

	public static function other(s:String):String {
		return 'one';
	}

	public static function mark(x:{x:Int}):String {
		return 'unmarked';
	}
}

class Two {
	public static function tell(s:String):String {
		return 'two';
	}

	public static function other(s:String):String {
		return 'two';
	}
}

private class Three {
	public static function tell(s:Int):String {
		return 'three';
	}
}

private class Texts {
	public static function sorted<T:String, A:Array<T>>(list:A):String {
		return 'texts';
	}

	public static function all<T>(list:Array<T>):String {
		return 'any';
	}
}

private class Wholes {
	public static function sorted<T:Int, A:Array<T>>(list:A):String {
		return 'wholes';
	}
}

private class Parts {
	public static function sorted<T:Float, A:Array<T>>(list:A):String {
		return 'parts';
	}

	public static function all<T:Float>(list:Array<T>):String {
		return 'numbers';
	}
}

private typedef Plain = {x:Int};

@:using(twins.access.Bringing.FirstTools) private typedef First = {x:Int};
@:using(twins.access.Bringing.SecondTools) private typedef Second = {x:Int};
@:using(twins.access.Bringing.ThirdTools) private typedef Third = Second;
private typedef Fourth = Third;

class FirstTools {
	public static function mark(x:{x:Int}):String {
		return 'first';
	}
}

class SecondTools {
	public static function mark(x:{x:Int}):String {
		return 'second';
	}
}

class ThirdTools {
	public static function mark(x:{x:Int}):String {
		return 'third';
	}
}
