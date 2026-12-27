/**
 * What a twin says while it runs: see `Twins`.
 *
 * Both of them, the one Haxe compiled and the script, call the same function here, so what they say differs only
 * where what they computed does.
 */
class Say {
	static var said:Array<String> = [];

	/**
	 * Notes one value.
	 *
	 * @param v The value.
	 */
	public static function that(v:Dynamic):Void {
		said.push(text(v));
	}

	/** @return What was said since the last time this was asked. */
	public static function all():Array<String> {
		var out:Array<String> = said;
		said = [];
		return out;
	}

	/**
	 * Writes a value the same way whoever made it: the fields of a structure by name, since their order is the
	 * platform's own.
	 *
	 * @param v The value.
	 * @return The value as text.
	 */
	public static function text(v:Dynamic):String {
		if (v is Array) {
			var list:Array<Dynamic> = v;
			return '[' + [for (item in list) text(item)].join(',') + ']';
		}

		if (v is String)
			return '"' + v + '"';

		if (Type.typeof(v).match(TObject) && !(v is Class) && !(v is Enum)) {
			var names:Array<String> = Reflect.fields(v);
			names.sort(Reflect.compare);
			return '{' + [for (name in names) name + ': ' + text(Reflect.field(v, name))].join(', ') + '}';
		}

		return Std.string(v);
	}

	/**
	 * Compares what the script said with what the compiled twin did.
	 *
	 * @param script What the script said.
	 * @param haxe What Haxe's own program said.
	 * @return `as Haxe`, or which of the lines differ and the first of them.
	 */
	public static function compare(script:Array<String>, haxe:Array<String>):String {
		var differing:Array<Int> = [];
		var longer:Int = script.length > haxe.length ? script.length : haxe.length;

		for (i in 0...longer)
			if (i >= script.length || i >= haxe.length || script[i] != haxe[i])
				differing.push(i + 1);

		if (differing.length == 0)
			return 'as Haxe';

		var first:Int = differing[0] - 1;
		return 'differs at ${ranges(differing)} of ${haxe.length}: ${script[first] ?? 'nothing'} for ${haxe[first] ?? 'nothing'}';
	}

	/** @return Ascending numbers as `1-4,7`. */
	public static function ranges(numbers:Array<Int>):String {
		var out:Array<String> = [];
		var i:Int = 0;

		while (i < numbers.length) {
			var last:Int = i;
			while (last + 1 < numbers.length && numbers[last + 1] == numbers[last] + 1)
				last++;

			out.push(last == i ? '${numbers[i]}' : '${numbers[i]}-${numbers[last]}');
			i = last + 1;
		}

		return out.join(',');
	}
}
