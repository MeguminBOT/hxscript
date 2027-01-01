import sys.FileSystem;
import sys.io.File;

using StringTools;

/**
 * Haxe itself on one platform, asked what the cases answer there.
 *
 * All of them are one program. What Haxe does not accept is left out of it until it accepts the rest, a case that
 * ends the program before it has asked anything is left out as well, and one that ends the process is resumed past.
 */
class Witness {
	/** What Haxe says about a case where setting a static raises an error, which has to name the case. */
	static inline final UNSTARTED:String = 'ends the program as it starts';

	/** What `differences.txt` calls the platform. */
	public final name:String;

	/** The platform, as `target.name` spells it. */
	public final target:String;

	/** The complaint for each case Haxe does not accept, by number. */
	public final refused:Map<Int, String> = [];

	/** What each of the others answered, by number. */
	public final answers:Map<Int, String> = [];

	/** Where the program and everything it says is kept. */
	final dir:String;

	/** What Haxe is asked to make. */
	final output:String;

	/** @return The command that runs what it made, or null when that is not there. */
	final start:Void->Null<String>;

	/** The files Haxe leaves, which have to be new. */
	final made:Array<String>;

	public function new(name:String, target:String, dir:String, output:String, made:Array<String>, start:Void->Null<String>) {
		this.name = name;
		this.target = target;
		this.dir = dir;
		this.output = output;
		this.made = made;
		this.start = start;
	}

	/**
	 * Asks it everything it can be asked.
	 *
	 * @param questions The cases by number, whose sources are written already.
	 */
	public function ask(questions:Map<Int, Question>):Void {
		var numbers:Array<Int> = [for (number => question in questions) if (question.targets.length == 0 || question.targets.contains(target)) number];
		if (numbers.length == 0)
			return;

		numbers.sort((a, b) -> a - b);
		build(questions, numbers);

		var from:Int = 0;
		while (true) {
			var said:String = run('${start()} $from', '$target-run.log');
			read(said);

			if (said.indexOf('#done') >= 0)
				return;

			var begun:Array<Int> = [
				for (line in said.split('\n'))
					if (line.startsWith('#ask\t')) Std.parseInt(line.substr(5))
			];
			if (begun.length == 0) {
				answers.set(blamed(said, questions), UNSTARTED);
				build(questions, numbers);
				continue;
			}

			answers.set(begun[begun.length - 1], 'ended the process');
			from += begun.length;
		}
	}

	/** @return The case that what a program said instead of starting names first. */
	function blamed(said:String, questions:Map<Int, Question>):Int {
		var named:EReg = ~/\b[wW]([0-9]+)\b/;
		var number:Null<Int> = named.match(said) ? Std.parseInt(named.matched(1)) : null;
		if (number == null || !questions.exists(number) || answer(number) != null)
			throw 'the program does not start on $name, see $dir/$target-run.log';
		return number;
	}

	/** @return What a case answers, or null when it was not asked. */
	public function answer(number:Int):Null<String> {
		return refused.exists(number) ? Judge.REFUSED : answers.get(number);
	}

	/** Compiles the cases, leaving out what Haxe complains about until it accepts the rest. */
	function build(questions:Map<Int, Question>, numbers:Array<Int>):Void {
		var place:EReg = ~/[\\\/][wW]([0-9]+)[\\\/_][^:]*:([0-9]+): (.*)/;
		var twice:EReg = ~/^Type name [wW]([0-9]+)\./;

		for (path in made)
			if (FileSystem.exists(path))
				FileSystem.deleteFile(path);

		while (true) {
			program(questions, numbers);

			var said:String = run('haxe $dir/modules.hxml -cp $dir/src -cp src -cp test/common/fixtures -cp test/lib -main Oracle'
				+ ' -dce no -D message.reporting=classic $output', '$target.log');
			if (start() != null)
				return;

			var found:Int = 0;

			for (line in said.split('\n')) {
				var isPlaced:Bool = place.match(line);
				if (line.indexOf('Warning') >= 0 || !(isPlaced || twice.match(line)))
					continue;

				var number:Int = Std.parseInt((isPlaced ? place : twice).matched(1));
				if (questions.exists(number) && !refused.exists(number)) {
					refused.set(number, (isPlaced ? place.matched(3) : line).trim());
					found++;
				}
			}

			if (found == 0) {
				Sys.println(said.trim().split('\n').slice(-20).join('\n'));
				throw 'Haxe stopped on something that is not a case, see $dir/$target.log';
			}
		}
	}

	/** Writes the program that calls every case nothing is known of yet. */
	function program(questions:Map<Int, Question>, numbers:Array<Int>):Void {
		var out:StringBuf = new StringBuf();
		out.add('class Oracle {\n\tstatic var from:Int = 0;\n\n\tstatic var at:Int = 0;\n\n');
		out.add('\tstatic function one(index:Int, run:Void->Dynamic):Void {\n\t\tif (at++ < from)\n\t\t\treturn;\n\n');
		out.add('\t\tSys.println("#ask\\t" + index);\n\t\tSys.stdout().flush();\n\t\tFixtures.reset();\n\t\tvar answer:String;\n\n');
		out.add('\t\ttry {\n\t\t\tanswer = Std.string(run());\n\t\t} catch (e:Dynamic) {\n\t\t\tanswer = "threw " + Std.string(e);\n\t\t}\n\n');
		out.add('\t\tSys.println("#row\\t" + index + "\\t" + Shell.flat(answer));\n\t\tSys.stdout().flush();\n\t}\n');

		var live:Array<Int> = [for (i in numbers) if (answer(i) == null) i];
		var calls:StringBuf = new StringBuf();
		var at:Int = 0;

		while (at < live.length) {
			out.add('\n\tstatic function part$at():Void {\n');
			for (i in live.slice(at, at + 50))
				out.add('\t\tone($i, ${Conformance.named(questions[i].entry, i)}.${questions[i].method});\n');
			out.add('\t}\n');
			calls.add('\t\tpart$at();\n');
			at += 50;
		}

		out.add('\n\tstatic function main():Void {\n\t\tif (Sys.args().length > 0)\n\t\t\tfrom = Std.parseInt(Sys.args()[0]);\n\n');
		out.add(calls.toString());
		out.add('\t\tSys.println("#done");\n\t}\n}\n');
		File.saveContent('$dir/src/Oracle.hx', out.toString());

		// Every module by name, since a world may reach one of its classes by its name alone. Haxe takes a
		// lower-case name for a package.
		var modules:Array<String> = [
			for (i in live)
				for (module in questions[i].modules)
					if (~/(^|\.)[A-Z]\w*$/.match(module.path))
						Conformance.named(module.path, i)
		];
		File.saveContent('$dir/modules.hxml', modules.join('\n') + '\n');
	}

	function run(command:String, log:String):String {
		Sys.command('$command > $dir/$log 2>&1');
		return File.getContent('$dir/$log');
	}

	function read(said:String):Void {
		for (line in said.split('\n')) {
			var parts:Array<String> = line.rtrim().split('\t');
			if (parts[0] != '#row' || parts.length < 3)
				continue;

			var index:Int = Std.parseInt(parts[1]);
			answers.set(index, Conformance.plain(parts.slice(2).join('\t'), index));
		}
	}
}
