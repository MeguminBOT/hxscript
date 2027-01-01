package twins.converted;

/** Says what Haxe takes a value for. */
abstract Seen(String) {
	public function new(said:String) this = said;

	@:from static function ofWhole(v:Int):Seen return new Seen('Int');

	@:from static function ofPart(v:Float):Seen return new Seen('Float');

	@:from static function ofText(v:String):Seen return new Seen('String');

	public function said():String return this;
}

/** Is compared with anything the other one takes. */
abstract Bare(Seen) from Seen {
	public function new(k:Seen) this = k;

	@:op(A == B) static function same(a:Bare, b:Seen):Bool {
		Comparing.said = b.said();
		return true;
	}

	@:op(A != B) static function other(a:Bare, b:Seen):Bool {
		Comparing.said = 'not ' + b.said();
		return true;
	}

	@:op(A > B) static function more(a:Bare, b:Seen):Bool {
		Comparing.said = b.said();
		return true;
	}
}

/** Is compared with whole numbers only. */
abstract Texts(String) from String {
	@:op(A == B) static function same(a:Texts, b:Int):Bool {
		Comparing.said = 'Int $b';
		return true;
	}
}

/** The same for one that is a text to Haxe as well. */
abstract Both(String) from String to String {
	@:op(A == B) static function same(a:Both, b:Int):Bool {
		Comparing.said = 'Int $b';
		return true;
	}
}

/** Becomes a number and a text. */
abstract Num(String) {
	public function new(v:String) this = v;

	@:to function toWhole():Int return this == null ? 7 : 100 + this.length;

	@:to function toText():String return 'text of $this';
}

/** Has another operator of every sort. */
abstract Sub(String) {
	public function new(v:String) this = v;

	@:op(A - B) function less(b:Sub):String return this + '-' + b.said();

	@:op(A * B) static function times(a:Sub, b:Int):String return a.said() + '*' + b;

	@:op(A / B) static function over(a:Float, b:Sub):String return a + '/' + b.said();

	@:commutative @:op(A % B) function rest(b:Int):String return this + '%' + b;

	@:op(A + B) function first(b:Int):String return this + '+int ' + b;

	@:op(A + B) function second(b:Sub):String return this + '+sub ' + b.said();

	@:to function toWhole():Int return 5000;

	@:to function toPart():Float return 0.5;

	public function said():String return this;
}

class Comparing {
	/** Which function was asked. */
	public static var said:String = '';

	/** @return That, and what it answered. */
	public static function after(v:Dynamic):String {
		var was:String = said;
		said = '';
		return was + ' ' + v;
	}

	public static function whole(k:Int):String return 'Int $k';

	public static function wholes(k:Array<Int>):String return '$k';
}
