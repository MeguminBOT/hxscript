package twins.begun;

/** A name for what a list or a map holds, given by the function that takes it. */
abstract Kind(String) {
	function new(said:String) this = said;
	@:from static function ofWholes(v:Array<Int>):Kind return new Kind("Int");
	@:from static function ofParts(v:Array<Float>):Kind return new Kind("Float");
	@:from static function ofTexts(v:Array<String>):Kind return new Kind("String");
	public function said():String return this;
}

/** The same for maps. */
abstract Chart(String) {
	function new(said:String) this = said;
	@:from static function ofWholes(v:Map<String, Int>):Chart return new Chart("Int");
	@:from static function ofParts(v:Map<String, Float>):Chart return new Chart("Float");
	@:from static function ofTexts(v:Map<String, String>):Chart return new Chart("String");
	@:from static function ofWholesByNumber(v:Map<Int, Int>):Chart return new Chart("Int by Int");
	@:from static function ofPartsByNumber(v:Map<Int, Float>):Chart return new Chart("Float by Int");
	public function said():String return this;
}

/** Lists that do not say what they hold, in fields of an object. */
class Rack {
	public var own = [];
	public var mine = [];
	public var there = [];
	public var texts = [];
	var other = [];

	public function new() {}

	public function look():String {
		other.map(q -> q + "a");
		return Kinds.list(other);
	}
}

/** What a list or a map holds that does not say so, by what is done with it first. Nothing it is asked for tells it before. */
class Kinds {
	static var kept = [];
	static var pushed = [];

	public static function list(k:Kind):String return k.said();

	static function map(k:Chart):String return k.said();

	public static function byFunctions():Void {
		Say.that({ var l = []; l.map(q -> q + 1); list(l); });
		Say.that({ var l = []; l.map(q -> q + 0.5); list(l); });
		Say.that({ var l = []; l.map(q -> 0.5 + q); list(l); });
		Say.that({ var l = []; l.map(q -> q * 0.5); list(l); });
		Say.that({ var l = []; l.map(q -> q - 0.5); list(l); });
		Say.that({ var l = []; l.map(q -> q + "a"); list(l); });
		Say.that({ var l = []; l.map(q -> 1); l.push(0.5); list(l); });
		Say.that({ var l = []; l.filter(q -> q > 0.5); l.push(1); list(l); });
		Say.that({ var l = []; l.filter(q -> true).push(0.5); list(l); });
		Say.that({ var l = []; l.sort((a, b) -> a > b ? 1 : -1); l.push(5); list(l); });
		Say.that({ var l = []; l.sort((a, b) -> Std.int(a - b)); list(l); });
		Say.that({ var l = []; var f = q -> q + 0.5; l.map(f); list(l); });
		Say.that({ var l = []; var f = q -> q; l.push(f(0.5)); list(l); });
	}

	public static function bySteps():Void {
		Say.that({ var l = []; for (one in l) one + 0.5; list(l); });
		Say.that({ var l = []; for (one in l) one + 1; list(l); });
		Say.that({ var l = []; for (one in l) one + "a"; list(l); });
	}

	public static function byTheFirst():Void {
		Say.that({ var l = []; l.push(1); l.map(q -> q + 0.5); list(l); });
		Say.that({ var l = []; l.map(q -> q + 0.5); l.push(1); list(l); });
		Say.that({ var l = []; l.push(0.5); l.push(1); list(l); });
		Say.that({ var l = []; l.push(1); l.push(2); list(l); });
		Say.that({ var l = []; l.concat([0.5]); l.push(1); list(l); });
		Say.that({ var l = []; l.indexOf(0.5); l.push(1); list(l); });
	}

	public static function ofWhatIsMade():Void {
		Say.that({ var l = []; var k = l.map(q -> q + "a"); list(k) + list(l); });
		Say.that({ var l = []; var k = l.map(q -> q + 0.5); list(k) + list(l); });
		Say.that({ var l = []; var k = l.map(q -> q + 0.5); list(l) + list(k); });
		Say.that({ var l = [1]; var k = l.map(q -> q + 0.5); list(k); });
		Say.that({ var l:Array<Int> = [1]; var k = l.map(q -> q + 0.5); list(k); });
		Say.that({ var l:Array<Int> = [1]; list(l.map(q -> q + 0.5)); });
		Say.that({ var l:Array<Int> = []; list(l.map(q -> q + 0.5)); });
	}

	public static function byOtherNames():Void {
		Say.that({ var l = []; var h = l; h.push(0.5); l.push(1); list(l); });
		Say.that({ var l = []; var h = l; h.map(q -> q + 0.5); l.push(1); list(l); });
		Say.that({ var l = []; var s = {own: l}; s.own.push(0.5); l.push(1); list(l); });
		Say.that({ var l = []; var s = {own: l}; s.own.map(q -> q + 0.5); l.push(1); list(l); });
		Say.that({ var l = []; function f(a:Array<Float>) {} f(l); l.push(1); list(l); });
		Say.that({ var l = []; function f(a) { a.push(0.5); } f(l); l.push(1); list(l); });
	}

	public static function inFields():Void {
		Say.that({ var o = new Rack(); o.there.push(0.5); list(o.there); });
		Say.that({ var o = new Rack(); o.look(); });
		Say.that({ kept.map(q -> q + 0.5); list(kept); });
		Say.that({ pushed.push(1); list(pushed); });
		Say.that({ var s = {own: []}; s.own.map(q -> q + 0.5); s.own.push(1); list(s.own); });
		Say.that({ var s = {own: []}; for (one in s.own) one + "a"; list(s.own); });
	}

	public static function inFieldsOfOthers():Void {
		Say.that({ var o = new Rack(); o.own.map(q -> q + 0.5); list(o.own); });
		Say.that({ var o = new Rack(); for (one in o.mine) one + 0.5; list(o.mine); });
		Say.that({ var o = new Rack(); o.texts.map(q -> q + "a"); list(o.texts); });
	}

	public static function inLists():Void {
		Say.that({ var l = [[]]; l[0].push(0.5); l[0].push(1); list(l[0]); });
		Say.that({ var l = []; l.push([]); l[0].push(0.5); l[0].push(1); list(l[0]); });
	}

	public static function inLiterals():Void {
		Say.that({ var l = [[]]; l[0].map(q -> q + 0.5); l[0].push(1); list(l[0]); });
	}

	public static function maps():Void {
		Say.that({ var m = new Map(); m["a"] = 1; map(m); });
		Say.that({ var m = new Map(); m["a"] = 1; for (v in m) v + 0.5; map(m); });
		Say.that({ var m = new Map(); m.set("a", 0.5); m["a"] = 1; map(m); });
		Say.that({ var m = new Map(); m["a"] = "b"; map(m); });
		Say.that({ var m = new Map(); m[1] = 1; map(m); });
		Say.that({ var m = new Map(); m[1] = 0.5; m[2] = 1; map(m); });
	}
}
