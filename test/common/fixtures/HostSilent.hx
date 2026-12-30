/** A base for scripts to extend that has no constructor, though its variables begin with values. */
class HostSilent {
	public var x:Int = 5;
	public var seen:Array<String> = [];

	public dynamic function told(n:Int):String {
		return 'host' + n;
	}

	public dynamic function heard():Void {
		seen.push('heard');
	}

	/** Calls the function above, whatever it is by then. */
	public function ask():String {
		heard();
		return told(1) + ',' + told(2);
	}

	/** Calls itself, which a script may override. */
	public function down(n:Int):Int {
		seen.push('d' + n);
		return n <= 0 ? 0 : down(n - 1) + 1;
	}

	public function even(n:Int):Bool {
		seen.push('e' + n);
		return n == 0 || odd(n - 1);
	}

	public function odd(n:Int):Bool {
		seen.push('o' + n);
		return n != 0 && even(n - 1);
	}

	/** Has another one call a function on this. */
	public function visit(n:Int):String {
		return 'v' + n;
	}

	public static function visitAgain(one:HostSilent, n:Int):String {
		return '(' + one.visit(n) + ')';
	}

	public function trail():String {
		var all:String = seen.join(' ');
		seen = [];
		return all;
	}
}

/** One over it that has none either. */
class HostStill extends HostSilent {
	public var below:Int = 8;

	override public function visit(n:Int):String {
		return 'b' + super.visit(n + x);
	}
}

/** One over it with a constructor that says where it was called. */
class HostPlacing extends HostSilent {
	public var at:String;

	public function new(name:String, ?by:String, ?pos:haxe.PosInfos) {
		at = name + ':' + by + ':' + (pos == null ? 'nowhere' : pos.className + '.' + pos.methodName);
		seen.push(told(0));
	}

	public function told2(n:Int, ?pos:haxe.PosInfos):String {
		return n + (pos == null ? 'nowhere' : pos.methodName);
	}
}
