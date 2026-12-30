package twins.access;

import haxe.PosInfos;

/** Which class and which member a call tells the function it calls it is written in. */
class Positions {
	/** @return The names, without the package around the twins. */
	public static function at(?p:PosInfos):String {
		return p.className.substr(p.className.indexOf('.') + 1) + ' ' + p.methodName;
	}

	static var first:String = at();
	static var firsts:Array<String> = [for (i in 0...2) at()];
	static var inside:Void->String = () -> at();
	static var begun:String;

	var own:String = at();
	var ownInside:Void->String = () -> at();
	var made:String;
	var shown(get, set):String;

	static function __init__():Void {
		begun = at();
	}

	function new() {
		made = at();
	}

	function get_shown():String {
		return at();
	}

	function set_shown(v:String):String {
		return made = v + at();
	}

	function asked():String {
		return at();
	}

	public static function statics():Void {
		Say.that(first);
		Say.that(firsts);
		Say.that(inside());
		Say.that(begun);
		Say.that(at());
	}

	public static function objects():Void {
		var p:Positions = new Positions();
		Say.that(p.own);
		Say.that(p.ownInside());
		Say.that(p.made);
		Say.that(p.shown);
		p.shown = 'x ';
		Say.that(p.made);
		Say.that(p.asked());
	}

	public static function functionsInside():Void {
		var f = () -> at();
		Say.that(f());
		function named():String {
			return at();
		}
		Say.that(named());
		function outer():String {
			var inner = function():String return at();
			return inner();
		}
		Say.that(outer());
		Say.that([1].map(n -> at() + n));
	}

	public static function abstracts():Void {
		Say.that(Way.first);
		Say.that(new Way(1).ask());
		Say.that(Way.made);
		Say.that(Way.asked());
		Say.that(new Way(2).shown);
		Say.that(-new Way(2));
		Say.that(Choice.first);
		Say.that(One.ask());
	}

	public static function ofTheModule():Void {
		Say.that(besideFirst);
		Say.that(beside());
		Say.that(besideInside());
	}

	public static function others():Void {
		Say.that(new Below().own);
		Say.that(new Below().asked());
		Say.that(new Below().askedToo());
		Say.that(new Apart().own);
		Say.that(new Apart().ask());
	}
}

/** The same in an abstract. */
abstract Way(Int) {
	public static var first:String = Positions.at();
	public static var made:String;

	public var shown(get, never):String;

	public function new(n:Int) {
		this = n;
		made = Positions.at();
	}

	function get_shown():String {
		return Positions.at();
	}

	public function ask():String {
		return Positions.at();
	}

	public static function asked():String {
		return Positions.at();
	}

	@:op(-A) function negated():String {
		return Positions.at();
	}
}

enum abstract Choice(Int) {
	var One = 1;

	public static var first:String = Positions.at();

	public function ask():String {
		return Positions.at();
	}
}

@:access(twins.access.Positions)
class Below extends Positions {
	public function new() {
		super();
	}

	public function askedToo():String {
		return Positions.at();
	}
}

private class Apart {
	public var own:String = Positions.at();

	public function new() {}

	public function ask():String {
		return Positions.at();
	}
}

var besideFirst:String = Positions.at();
var besideInside:Void->String = () -> Positions.at();

function beside():String {
	return Positions.at();
}
