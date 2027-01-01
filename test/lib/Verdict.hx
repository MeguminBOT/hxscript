/** What Haxe's own tests are answered by when scripts run them: see `HaxeTests`. */
class Verdict {
	/** How far apart two floats may be, as `utest` has it. */
	static inline final NEAR:Float = 1e-5;

	/** What the library says when it does not know something, which is no error any of these tests waits for. */
	static final LOST:Array<String> = [
		'Unknown identifier: ',
		'Type not found: ',
		'Unrecognized pattern: ',
		'Invalid operator: ',
		'Unexpected token: ',
		' has no field ',
		' does not define type ',
		'nothing at runtime answers to'
	];

	static var checks:Int = 0;

	static var wrong:Array<Int> = [];

	static var first:String = '';

	/** Checks that two values are equal the way `==` says, and of one kind: a truth value is no number and a number no text. */
	public static function same(v:Dynamic, want:Dynamic, ?pos:haxe.PosInfos):Void {
		var isKindred:Bool = (v is Bool) == (want is Bool) && (v is String) == (want is String);
		judge(isKindred && (v == want || (fraction(v) || fraction(want)) && close(v, want)), v, want, pos);
	}

	/** Checks that two floats are as good as equal. */
	public static function near(v:Float, want:Float, ?pos:haxe.PosInfos):Void {
		judge(close(v, want), v, want, pos);
	}

	/** Checks that two values hold the same, whatever they are. */
	public static function alike(v:Dynamic, want:Dynamic, ?pos:haxe.PosInfos):Void {
		judge(Say.text(v) == Say.text(want), v, want, pos);
	}

	/** Checks that a value is one of those listed. */
	public static function oneOf(v:Dynamic, values:Array<Dynamic>, ?pos:haxe.PosInfos):Void {
		judge(values.indexOf(v) >= 0, v, values, pos);
	}

	/** Checks that a function ends with an error, which is not that the library does not know something. */
	public static function raises(f:Void->Void, ?pos:haxe.PosInfos):Void {
		var said:Null<String> = null;

		try {
			f();
		} catch (e:Dynamic) {
			said = 'threw ' + Std.string(e);
		}

		judge(said != null && !Lambda.exists(LOST, sign -> said.indexOf(sign) >= 0), said ?? 'no error', 'an error', pos);
	}

	/** Notes a test that says itself that it failed. */
	public static function failed(?message:String, ?pos:haxe.PosInfos):Void {
		judge(false, message ?? 'reached', 'not reached', pos);
	}

	/** Notes the error a test ended with. */
	public static function threw(e:Dynamic, ?pos:haxe.PosInfos):Void {
		judge(false, 'threw ' + Std.string(e), 'an answer', pos);
	}

	/** @return `ok`, or the lines that failed and what the first of them gave, since the last time this was asked. */
	public static function all():String {
		var out:String = checks == 0 ? 'checked nothing' : wrong.length == 0 ? 'ok' : 'fails at ${Say.ranges(wrong)}: $first';
		checks = 0;
		wrong = [];
		first = '';
		return out;
	}

	static function judge(right:Bool, v:Dynamic, want:Dynamic, pos:Null<haxe.PosInfos>):Void {
		checks++;

		if (right)
			return;

		var line:Int = pos == null ? 0 : pos.lineNumber;

		if (wrong.length == 0)
			first = Say.text(v) + ' for ' + Say.text(want);

		if (wrong.indexOf(line) < 0) {
			wrong.push(line);
			wrong.sort((a, b) -> a - b);
		}
	}

	static function fraction(v:Dynamic):Bool {
		return v is Float && !(v is Int);
	}

	static function close(v:Dynamic, want:Dynamic):Bool {
		if (!(v is Float) || !(want is Float))
			return false;

		var a:Float = v;
		var b:Float = want;

		if (Math.isNaN(a) || Math.isNaN(b))
			return Math.isNaN(a) && Math.isNaN(b);

		if (!Math.isFinite(a) || !Math.isFinite(b))
			return a == b;

		return Math.abs(a - b) <= NEAR;
	}
}
