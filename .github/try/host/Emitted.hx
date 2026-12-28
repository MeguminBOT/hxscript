import haxe.Serializer;
import haxe.Unserializer;
import hxscript.compile.Result;
import hxscript.compile.Unit;
import sys.io.File;
import sys.io.FileOutput;

/**
 * Lets one program write the bytecode and another one load it: with `HXS_RECORD_TO` every compiled batch is written to a
 * file, with `HXS_REPLAY_FROM` a batch of the same modules is taken from there instead.
 */
class Emitted {
	/** Tells batches of modules with the same names apart. */
	public static var scope:String = '';

	static var numbers:Null<Map<String, Int>> = null;

	/** @return The number a question has in the program that loads what is written here, which `HXS_NUMBERS` lists. */
	public static function numbered(id:String, index:Int):Int {
		var from:Null<String> = Sys.getEnv("HXS_NUMBERS");
		if (from == null)
			return index;
		if (numbers == null) {
			numbers = [];
			for (line in File.getContent(from).split("\n")) {
				var parts:Array<String> = line.split("\t");
				if (parts.length > 1)
					numbers.set(parts[1], Std.parseInt(parts[0]));
			}
		}
		return numbers.get(id) ?? index;
	}

	static var kept:Null<Map<String, String>> = null;
	static var writing:Null<FileOutput> = null;

	/**
	 * @param inputs The modules of the batch.
	 * @param emit Compiles them. Called in any case, for what it notes on the side.
	 * @return What to load.
	 */
	public static function answer(inputs:Array<Unit>, emit:Void->Result):Result {
		var key:String = scope + '|' + [for (input in inputs) input.key ?? input.name].join(' ');
		var result:Result = emit();

		var to:Null<String> = Sys.getEnv('HXS_RECORD_TO');
		if (to != null) {
			writing ??= File.write(to);
			var mentioning:Null<Void->Map<String, Array<String>>> = result.mentioning;
			result.mentioning = null;
			writing.writeString(key + "\t" + (Sys.getEnv("HXS_OLD_HOST") == null ? Serializer.run(result) : StringTools.replace(Serializer.run(result), "y10:mentioningn", "")) + "\n");
			result.mentioning = mentioning;
			writing.flush();
		}

		var from:Null<String> = Sys.getEnv('HXS_REPLAY_FROM');
		if (from != null) {
			if (kept == null) {
				kept = [];
				for (line in File.getContent(from).split('\n')) {
					var at:Int = line.indexOf('\t');
					if (at > 0)
						kept.set(line.substr(0, at), StringTools.rtrim(line.substr(at + 1)));
				}
			}

			var found:Null<String> = kept.get(key);
			if (found != null)
				return Unserializer.run(found);
			Sys.stderr().writeString('nothing kept for ' + key + '\n');
		}

		if (Sys.getEnv('HXS_SHOW') != null && result.bytes != null)
			Sys.println(result.bytes.toString());

		return result;
	}
}
