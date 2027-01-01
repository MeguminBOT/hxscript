import sys.FileSystem;
import sys.io.File;

/** Reads the hand-kept lists beside the tests: one entry per line, three fields between bars. */
class Listing {
	/**
	 * @param path The file. A missing one is an empty list.
	 * @return The fields of each entry. The third takes the rest of the line, bars included. Lines that are
	 *         empty or start with `#` are left out.
	 */
	public static function read(path:String):Array<Array<String>> {
		if (!FileSystem.exists(path))
			return [];

		var out:Array<Array<String>> = [];

		for (raw in File.getContent(path).split('\n')) {
			var line:String = StringTools.rtrim(raw);
			if (line == '' || line.charAt(0) == '#')
				continue;

			var fields:Array<String> = line.split('|');
			if (fields.length < 3)
				throw '$path: not three fields: $line';

			out.push([fields[0], fields[1], fields.slice(2).join('|')]);
		}

		return out;
	}

	/**
	 * @param pattern An id, or the start of one followed by `*`.
	 * @param id A question's id.
	 * @return Whether the pattern names it.
	 */
	public static function names(pattern:String, id:String):Bool {
		return StringTools.endsWith(pattern,
			'*') ? StringTools.startsWith(id, pattern.substr(0, pattern.length - 1)) : pattern == id;
	}

	/** @return The lines an answer such as `answers fails at 3-5,7: ...` names. */
	public static function places(what:String):Array<Int> {
		var named:EReg = ~/^answers (?:fails|differs) at ([0-9,-]+)/;
		var out:Array<Int> = [];

		if (named.match(what))
			for (range in named.matched(1).split(',')) {
				var ends:Array<Int> = [for (end in range.split('-')) Std.parseInt(end)];
				for (at in ends[0]...ends[ends.length - 1] + 1)
					out.push(at);
			}

		return out;
	}
}
