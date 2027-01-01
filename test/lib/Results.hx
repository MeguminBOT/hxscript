import haxe.Json;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;

/** What one run found. */
typedef Result = {
	var column:String;

	/** The source it was made from, as `Results.source` names it. */
	var source:String;

	/** Whether nothing failed beyond what `known-failing.txt` lists. */
	var passed:Bool;

	/** How many failures that list excused. */
	var listed:Int;

	/** One line for a person to read. */
	var summary:String;
}

/**
 * Keeps the outcome of every suite and column in `bin_test/results`, each with the exact source it was
 * made from, so that a release can tell whether what it is about to publish has been tested.
 *
 *     haxe -cp test/lib --run Results source
 *     haxe -cp test/lib --run Results write <column> <source> <passed|failed> <listed> <summary>
 */
class Results {
	static inline final DIR:String = 'bin_test/results';

	/** What a result depends on. Documentation and the sample apps are not part of it. */
	static final PATHS:Array<String> = ['src', 'test', 'extraParams.hxml'];

	/** What lies in those and changes no answer. */
	static final WITHOUT:Array<String> = ['test/README.md', 'test/known-failing.txt', 'test/lib/limits.txt', 'test/lib/inferred.txt'];

	public static function main():Void {
		var args:Array<String> = Sys.args();

		switch (args[0]) {
			case 'source':
				Sys.println(source());
			case 'write':
				write({
					column: args[1],
					source: args[2],
					passed: args[3] == 'passed',
					listed: Std.parseInt(args[4]),
					summary: args.slice(5).join(' ')
				});
			case _:
				Sys.println('Results: source, or write <column> <source> <passed|failed> <listed> <summary>');
				Sys.exit(2);
		}
	}

	/**
	 * Names the library and its tests as they are on disk, committed or not, by the ids git would give
	 * them. The same files have the same name after they are committed.
	 *
	 * @return The ids, or `unknown` outside a git checkout.
	 */
	public static function source():String {
		return named(['add', '-A', '--'].concat(PATHS));
	}

	/** @return The same for the last commit. */
	public static function committed():String {
		return named(['read-tree', 'HEAD']);
	}

	/**
	 * @param fill The git command that puts the files in question into an index of its own.
	 * @return The ids of the paths a result depends on.
	 */
	static function named(fill:Array<String>):String {
		var index:String = FileSystem.absolutePath('bin_test/source.index');

		if (!FileSystem.exists('bin_test'))
			FileSystem.createDirectory('bin_test');

		if (FileSystem.exists(index))
			FileSystem.deleteFile(index);

		var before:Null<String> = Sys.getEnv('GIT_INDEX_FILE');
		Sys.putEnv('GIT_INDEX_FILE', index);

		git(fill);
		git(['update-index', '--force-remove', '--'].concat(WITHOUT));
		var tree:Null<String> = git(['write-tree']);

		Sys.putEnv('GIT_INDEX_FILE', before);

		if (FileSystem.exists(index))
			FileSystem.deleteFile(index);

		var ids:Null<String> = tree == null ? null : git(['rev-parse'].concat([for (path in PATHS) '$tree:$path']));
		return ids == null ? 'unknown' : [for (id in ids.split('\n')) StringTools.trim(id).substr(0, 12)].join('-');
	}

	/** Runs git, without a warning for each file that has other line ends. @return What it printed, or null when it failed. */
	public static function git(args:Array<String>):Null<String> {
		var process:Process = new Process('git', ['-c', 'core.safecrlf=false'].concat(args));
		var out:String = process.stdout.readAll().toString();
		var code:Int = process.exitCode();
		process.close();
		return code == 0 ? StringTools.trim(out) : null;
	}

	/** @param result What to keep, in place of what the same column left before. */
	public static function write(result:Result):Void {
		if (!FileSystem.exists(DIR))
			FileSystem.createDirectory(DIR);

		File.saveContent('$DIR/${result.column}.json', Json.stringify(result, null, '\t') + '\n');
	}

	/** @return What a column left, or null when it never ran. */
	public static function read(column:String):Null<Result> {
		var path:String = '$DIR/$column.json';
		return FileSystem.exists(path) ? Json.parse(File.getContent(path)) : null;
	}
}
