package twins.grids;

import twins.grids.Kinds;

/** What the last function said that has to answer something else. */
class Last {
	public static var said:String = '';

	/** @return It, once whatever is given has been worked out. */
	public static function after(v:Dynamic):String {
		var was:String = said;
		said = '';
		return was;
	}
}

/** Has several functions for each operator, and each says what it takes. */
abstract Sum(String) {
	public function new(said:String) this = said;

	@:op(A + B) static function addWhole(a:Sum, b:Int):String return 'Int';

	@:op(A + B) static function addPart(a:Sum, b:Float):String return 'Float';

	@:op(A + B) static function addText(a:Sum, b:String):String return 'String';

	@:op(A + B) static function addTruth(a:Sum, b:Bool):String return 'Bool';

	@:op(A << B) static function shiftPart(a:Sum, b:Float):String return 'Float';

	@:op(A << B) static function shiftWhole(a:Sum, b:Int):String return 'Int';

	@:op(A << B) static function shiftTruth(a:Sum, b:Bool):String return 'Bool';

	@:op(A << B) static function shiftText(a:Sum, b:String):String return 'String';

	@:op(A - B) public function subWhole(b:Int):String return 'Int';

	@:op(A - B) public function subPart(b:Float):String return 'Float';

	@:op(A - B) public function subText(b:String):String return 'String';

	@:op(A - B) public function subTruth(b:Bool):String return 'Bool';

	@:op(A * B) @:commutative static function mulWhole(a:Sum, b:Int):String return 'Int';

	@:op(A * B) @:commutative static function mulPart(a:Sum, b:Float):String return 'Float';

	@:op(A * B) @:commutative static function mulTruth(a:Sum, b:Bool):String return 'Bool';

	@:op(A / B) @:commutative public function divTruth(b:Bool):String return 'Bool';

	@:op(A / B) @:commutative public function divPart(b:Float):String return 'Float';

	@:op(A / B) @:commutative public function divWhole(b:Int):String return 'Int';

	@:op(A == B) static function sameWhole(a:Sum, b:Int):Bool {
		Last.said = 'Int';
		return true;
	}

	@:op(A == B) static function samePart(a:Sum, b:Float):Bool {
		Last.said = 'Float';
		return true;
	}

	@:op(A == B) static function sameText(a:Sum, b:String):Bool {
		Last.said = 'String';
		return true;
	}

	@:op(A == B) static function sameTruth(a:Sum, b:Bool):Bool {
		Last.said = 'Bool';
		return true;
	}

	@:op(A < B) static function lessWhole(a:Sum, b:Int):Bool {
		Last.said = 'Int';
		return true;
	}

	@:op(A < B) static function lessPart(a:Sum, b:Float):Bool {
		Last.said = 'Float';
		return true;
	}

	@:op(A < B) static function lessText(a:Sum, b:String):Bool {
		Last.said = 'String';
		return true;
	}

	@:op(A < B) static function lessTruth(a:Sum, b:Bool):Bool {
		Last.said = 'Bool';
		return true;
	}

	@:op(A += B) static function growWhole(a:Sum, b:Int):Sum return new Sum('Int');

	@:op(A += B) static function growPart(a:Sum, b:Float):Sum return new Sum('Float');

	@:op(A += B) static function growText(a:Sum, b:String):Sum return new Sum('String');

	@:op(A += B) static function growTruth(a:Sum, b:Bool):Sum return new Sum('Bool');

	@:arrayAccess function atWhole(i:Int):String return 'Int';

	@:arrayAccess function atPart(i:Float):String return 'Float';

	@:arrayAccess function atText(i:String):String return 'String';

	@:arrayAccess function atTruth(i:Bool):String return 'Bool';

	@:arrayAccess function putWhole(i:Int, v:Int):Int {
		Last.said = 'Int';
		return v;
	}

	@:arrayAccess function putPart(i:Int, v:Float):Float {
		Last.said = 'Float';
		return v;
	}

	@:arrayAccess function putText(i:Int, v:String):String {
		Last.said = 'String';
		return v;
	}

	@:arrayAccess function putTruth(i:Int, v:Bool):Bool {
		Last.said = 'Bool';
		return v;
	}

	public function said():String return this;
}

/** The same on the right side. */
abstract Turned(String) {
	public function new(said:String) this = said;

	@:op(A + B) static function addWhole(a:Int, b:Turned):String return 'Int';

	@:op(A + B) static function addPart(a:Float, b:Turned):String return 'Float';

	@:op(A + B) static function addText(a:String, b:Turned):String return 'String';

	@:op(A + B) static function addTruth(a:Bool, b:Turned):String return 'Bool';

	@:op(A in B) static function inWhole(a:Int, b:Turned):String return 'Int';

	@:op(A in B) static function inPart(a:Float, b:Turned):String return 'Float';

	@:op(A in B) static function inText(a:String, b:Turned):String return 'String';

	@:op(A in B) static function inTruth(a:Bool, b:Turned):String return 'Bool';
}

/** Takes a name for whatever is written into it. */
abstract Open(One) {
	public function new(k:One) this = k;

	@:op(a.b) function read(name:String):String return name + this.said();

	@:op(a.b) function write(name:String, k:One):One {
		Last.said = k.said();
		return k;
	}
}

/** Has one function for each operator, which takes what itself has several ways. */
abstract Bare(One) from One {
	public function new(k:One) this = k;

	@:op(A + B) static function add(a:Bare, b:One):Bare return new Bare(a.held().said() + ' and ' + b.said());

	@:op(A * B) @:commutative static function mul(a:Bare, b:One):String return b.said();

	@:op(A - B) function sub(b:One):String return b.said();

	@:op(A == B) static function same(a:Bare, b:One):Bool {
		Last.said = b.said();
		return true;
	}

	@:op(A > B) static function more(a:Bare, b:One):Bool {
		Last.said = b.said();
		return true;
	}

	@:op(A += B) static function grow(a:Bare, b:One):Bare return new Bare(b);

	public function held():One return this;
}
