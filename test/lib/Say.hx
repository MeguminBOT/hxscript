/** What one half of a twin said while it ran. */
typedef Heard = {
	var said:Array<String>;

	/** The error it ended with, or null. */
	var error:Null<String>;
}

/**
 * What a twin says while it runs: see `Twins`.
 *
 * Both of them, the one Haxe compiled and the script, call the same function here, so what they say differs only
 * where what they computed does.
 */
class Say {
	static var said:Array<String> = [];

	static inline final IS_HASHLINK:Bool = #if hl true #else false #end;

	/**
	 * Notes one value.
	 *
	 * @param v The value.
	 */
	public static function that(v:Dynamic):Void {
		said.push(text(v));
	}

	/**
	 * Notes that a question raised an error in a script, where Haxe has an answer to it.
	 *
	 * @param name What the question is called.
	 * @param e The error.
	 */
	@:keep public static function threw(name:String, e:Dynamic):Void {
		that('$name: threw ' + Std.string(e).split('\n')[0]);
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
	 * Compares what the script said with what the compiled twin did, which has to have said something and to have come
	 * to its end, and to say the same whenever it runs.
	 *
	 * @param script What the script said.
	 * @param haxe What Haxe's own program said.
	 * @param again What that said when it ran once more.
	 * @param disputed What it says on HashLink in the lines in which it says something else on hxcpp, see `Disputed`.
	 * @return `as Haxe`, or which of the lines differ and the first of them, or why nothing can be compared.
	 */
	public static function compare(script:Heard, haxe:Heard, again:Heard, ?disputed:Map<Int, String>):String {
		if (haxe.error != null)
			return 'cannot be compared: Haxe ends with ${haxe.error}';
		if (haxe.said.length == 0)
			return 'cannot be compared: Haxe says nothing';
		if (again.error != null || again.said.join('\n') != haxe.said.join('\n'))
			return 'cannot be compared: Haxe says something else the second time';

		var lines:Array<String> = script.error == null ? script.said : script.said.concat(['threw ' + script.error]);
		var wanted:Array<String> = haxe.said.copy();
		var differing:Array<Int> = [];
		var settled:Array<Int> = [];

		if (disputed != null)
			for (at => line in disputed) {
				if (at > wanted.length || Disputed.isSame(line, Shell.flat(wanted[at - 1])) != IS_HASHLINK)
					return 'cannot be compared: Haxe says ${wanted[at - 1]} in line $at, and disputed.txt has $line there for HashLink alone';
				if (IS_HASHLINK)
					continue;
				wanted[at - 1] = line;
				settled.push(at);
			}

		for (i in 0...(lines.length > wanted.length ? lines.length : wanted.length))
			if (i >= lines.length || i >= wanted.length || lines[i] != wanted[i] && !(settled.contains(i + 1) && Disputed.isSame(Shell.flat(lines[i]), wanted[i])))
				differing.push(i + 1);

		if (differing.length == 0) {
			settled.sort(Reflect.compare);
			return settled.length == 0 ? 'as Haxe' : Disputed.SETTLED + ranges(settled);
		}

		var first:Int = differing[0] - 1;
		return 'differs at ${ranges(differing)} of ${wanted.length}: ${lines[first] ?? 'nothing'} for ${wanted[first] ?? 'nothing'}';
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
