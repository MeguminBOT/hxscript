package twins.access;

import twins.access.Told;

/** Functions that hand an argument without a type on as the place they are called from. */
class Passing {
	public function new() {}

	public static function once(?pos) {
		return Told.alone(pos);
	}

	public static function twice(?pos) {
		return once(pos);
	}

	public static function behind(n:Int, ?pos) {
		return Told.last(n, pos);
	}

	public static function checked(?pos) {
		var isLeft = pos == null;
		return isLeft + ' ' + Told.alone(pos);
	}

	public static function made(?pos) {
		return new Told(pos).made;
	}

	public static function on(t:Told, ?pos) {
		return t.ofObject(pos);
	}

	public static function inside(?pos) {
		var f = () -> Told.alone(pos);
		return f();
	}

	public function ofObject(?pos) {
		return own(pos);
	}

	function own(?pos:haxe.PosInfos):String {
		return Told.named(pos);
	}
}
