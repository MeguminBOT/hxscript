import sys.FileSystem;
import sys.io.File;

using Lambda;
using StringTools;

/**
 * Checks the answers written beside the cases against Haxe itself.
 *
 * A case says what a script has to answer, and somebody wrote that down. This writes every case out as
 * the ordinary Haxe program it also is, compiles all of them, runs them on eval and on hxcpp, and fails
 * when a written answer is neither's. A case that is meant to answer differently, or that Haxe does not
 * accept, is listed in `differences.txt` with the reason, and a line there that is no longer needed
 * fails the run as well.
 *
 * Every case has a package named after a number made from its name, so that a new case does not make hxcpp
 * compile all the others again.
 *
 * What Haxe compiled of the twins has to say the same each time it runs, or a script would be asked another
 * question than the program was.
 *
 * `HXS_JUDGE=eval` leaves the hxcpp half out, and `HXS_JUDGE_ONLY='maps/ ;; nulls/'` every case whose name starts otherwise.
 * What Haxe answered is left in `bin_test/judge/answers.tsv`.
 */
class Judge {
	static inline final DIR:String = 'bin_test/judge';

	static inline final LIST:String = 'test/lib/differences.txt';

	/** What Haxe says about a case it does not accept. */
	public static inline final REFUSED:String = 'does not compile';

	/** Every question, by the number its package is named after. */
	static var questions:Map<Int, Question> = [];

	/** The complaint for each case Haxe did not accept. */
	static var refused:Map<Int, String> = [];

	/** The cases this run did not ask Haxe about. */
	static var unasked:Array<String> = [];

	public static function main():Void {
		var both:Bool = Sys.getEnv('HXS_JUDGE') != 'eval';
		var only:Array<String> = (Sys.getEnv('HXS_JUDGE_ONLY') ?? '').split(' ;; ');
		var source:String = Results.source();
		var asked:Array<Int> = [];

		if (!FileSystem.exists('$DIR/src'))
			FileSystem.createDirectory('$DIR/src');

		for (question in Conformance.questions()) {
			if (question.haxe != null || question.borrowed)
				continue;

			if (!only.exists(start -> question.id.startsWith(start))
				|| question.asked != Everywhere
				|| (question.targets.length > 0 && !(both && question.targets.contains('cpp')))) {
				unasked.push(question.id);
				continue;
			}

			var number:Int = numbered(question.id);
			if (questions.exists(number))
				throw '${question.id} and ${questions.get(number).id} have the same number, rename one';

			questions.set(number, question);
			asked.push(number);

			for (module in question.modules)
				write(Conformance.named(module.path, number), Conformance.named(module.code, number));
		}

		var plain:Array<Int> = asked.filter(i -> questions[i].targets.length == 0);
		var eval:Map<Int, String> = plain.length == 0 ? [] : onEval(plain);
		var cpp:Map<Int, String> = both && asked.length > 0 ? onCpp(asked) : [];

		save(asked, eval, cpp);

		var wrong:Array<String> = compare(asked, eval, cpp, both).concat(restless(only));
		for (line in wrong)
			Sys.println('  $line');

		var summary:String = '${asked.length} cases, ${wrong.length} where Haxe and the lists do not agree';
		Sys.println('== $summary ==');

		if (both)
			Results.write({
				column: 'answers',
				source: source,
				passed: wrong.length == 0,
				listed: 0,
				summary: summary
			});

		Sys.exit(wrong.length == 0 ? 0 : 1);
	}

	/**
	 * Runs what Haxe compiled of every twin twice, the second time in the opposite order.
	 *
	 * @param only What the names of those to run start with.
	 * @return One line for every twin that does not say the same again.
	 */
	static function restless(only:Array<String>):Array<String> {
		var out:Array<String> = [];
		var said:Map<String, String> = [];
		var twins:Array<Question> = [
			for (question in Conformance.questions())
				if (question.haxe != null && question.asked == Everywhere && only.exists(start -> question.id.startsWith(start))) question
		];

		for (twin in twins)
			said.set(twin.id, spoken(twin.haxe));

		twins.reverse();
		for (twin in twins)
			if (spoken(twin.haxe) != said.get(twin.id))
				out.push('${twin.id}: keeps something from one run to the next');

		return out;
	}

	/** @return What a twin says when it runs, the error that ends it included. */
	static function spoken(run:Void->Void):String {
		Say.all();

		try {
			run();
		} catch (e:Dynamic) {
			Say.that('threw ' + Std.string(e));
		}

		return Say.all().join('\n');
	}

	/** @return A number for a name, the same one in every run. */
	static function numbered(id:String):Int {
		var out:Int = 0;
		for (i in 0...id.length)
			out = (out * 31 + StringTools.fastCodeAt(id, i)) & 0x3FFFFFFF;
		return out;
	}

	/** Writes one module where Haxe looks for it. */
	static function write(path:String, code:String):Void {
		var parts:Array<String> = path.split('.');
		var file:String = '$DIR/src/' + parts.join('/') + '.hx';
		var folder:String = file.substring(0, file.lastIndexOf('/'));

		if (!FileSystem.exists(folder))
			FileSystem.createDirectory(folder);

		if (!FileSystem.exists(file) || File.getContent(file) != code)
			File.saveContent(file, code);
	}

	/** Writes the program that calls every case Haxe accepted. */
	static function program(asked:Array<Int>):Void {
		var out:StringBuf = new StringBuf();
		out.add('class Oracle {\n\tstatic var from:Int = 0;\n\n\tstatic var at:Int = 0;\n\n');
		out.add('\tstatic function one(index:Int, run:Void->Dynamic):Void {\n\t\tif (at++ < from)\n\t\t\treturn;\n\n');
		out.add('\t\tSys.println("#ask\\t" + index);\n\t\tSys.stdout().flush();\n\t\tFixtures.reset();\n\t\tvar answer:String;\n\n');
		out.add('\t\ttry {\n\t\t\tanswer = Std.string(run());\n\t\t} catch (e:Dynamic) {\n\t\t\tanswer = "threw " + Std.string(e);\n\t\t}\n\n');
		out.add('\t\tSys.println("#row\\t" + index + "\\t" + Conformance.flat(answer));\n\t\tSys.stdout().flush();\n\t}\n');

		var live:Array<Int> = [for (i in asked) if (!refused.exists(i)) i];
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
		File.saveContent('$DIR/src/Oracle.hx', out.toString());

		// Every module by name, since a world may reach one of its classes by its name alone. Haxe takes a
		// lower-case name for a package.
		var modules:Array<String> = [
			for (i in live)
				for (module in questions[i].modules)
					if (~/(^|\.)[A-Z]\w*$/.match(module.path))
						Conformance.named(module.path, i)
		];
		File.saveContent('$DIR/modules.hxml', modules.join('\n') + '\n');
	}

	/** @return What eval answers, leaving out what Haxe does not accept. */
	static function onEval(asked:Array<Int>):Map<Int, String> {
		return rows(build(asked, '--interp', 'eval.log', said -> said.indexOf('#done') >= 0));
	}

	/** @return What hxcpp answers, resuming past a case that ends the process. */
	static function onCpp(asked:Array<Int>):Map<Int, String> {
		if (binary() != null)
			FileSystem.deleteFile(binary());

		build(asked, '-cpp $DIR/cpp', 'cpp.log', said -> binary() != null);

		var out:Map<Int, String> = [];
		var from:Int = 0;

		while (true) {
			var said:String = run(binary() + ' $from', 'cpp-run.log');

			for (number => answer in rows(said))
				out.set(number, answer);

			if (said.indexOf('#done') >= 0)
				return out;

			var begun:Array<Int> = [
				for (line in said.split('\n'))
					if (line.startsWith('#ask\t')) Std.parseInt(line.substr(5))
			];
			if (begun.length == 0)
				throw 'the hxcpp half does not start, see $DIR/cpp-run.log';

			out.set(begun[begun.length - 1], 'ended the process');
			from += begun.length;
		}
	}

	/** @return The program hxcpp made, or null. */
	static function binary():Null<String> {
		for (path in ['$DIR/cpp/Oracle.exe', '$DIR/cpp/Oracle'])
			if (FileSystem.exists(path))
				return FileSystem.absolutePath(path);

		return null;
	}

	/**
	 * Compiles the cases, leaving out what Haxe complains about until it accepts the rest.
	 *
	 * @param asked The cases.
	 * @param target What Haxe is asked to make of them.
	 * @param log Where to keep what it said.
	 * @param done Whether what it said means it finished.
	 * @return What it said the last time.
	 */
	static function build(asked:Array<Int>, target:String, log:String, done:String->Bool):String {
		var place:EReg = ~/[\\\/][wW]([0-9]+)[\\\/_][^:]*:([0-9]+): (.*)/;
		var twice:EReg = ~/^Type name [wW]([0-9]+)\./;

		while (true) {
			program(asked);

			var said:String = run('haxe ${flags()} $target', log);
			if (done(said))
				return said;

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
				throw 'Haxe stopped on something that is not a case, see $DIR/$log';
			}
		}
	}

	static function flags():String {
		return
			'$DIR/modules.hxml -cp $DIR/src -cp src -cp test/common/fixtures -cp test/lib -main Oracle -dce no -D message.reporting=classic';
	}

	static function run(command:String, log:String):String {
		Sys.command('$command > $DIR/$log 2>&1');
		return File.getContent('$DIR/$log');
	}

	static function rows(said:String):Map<Int, String> {
		var out:Map<Int, String> = [];

		for (line in said.split('\n')) {
			var parts:Array<String> = line.rtrim().split('\t');
			if (parts[0] != '#row' || parts.length < 3)
				continue;

			var index:Int = Std.parseInt(parts[1]);
			out.set(index, Conformance.plain(parts.slice(2).join('\t'), index));
		}

		return out;
	}

	static function save(asked:Array<Int>, eval:Map<Int, String>, cpp:Map<Int, String>):Void {
		var out:Array<String> = [];

		for (i in asked)
			out.push([
				questions[i].id,
				refused.exists(i) ? REFUSED : (eval.get(i) ?? ''),
				refused.exists(i) ? refused.get(i) : (cpp.get(i) ?? '')
			].join('\t'));

		File.saveContent('$DIR/answers.tsv', out.join('\n') + '\n');
	}

	/** @return One line for every case whose written answer Haxe does not give and no list explains. */
	static function compare(asked:Array<Int>, eval:Map<Int, String>, cpp:Map<Int, String>, both:Bool):Array<String> {
		var listed:Array<Array<String>> = Listing.read(LIST);
		var used:Array<Bool> = [for (entry in listed) false];
		var out:Array<String> = [];

		for (i in asked) {
			var question:Question = questions[i];
			var one:Null<String> = refused.exists(i) ? REFUSED : eval.get(i);
			var other:Null<String> = refused.exists(i) ? REFUSED : (cpp.get(i) ?? one);
			var says:String = one == other ? one : '$one on eval, $other on hxcpp';
			var want:String = Conformance.flat(question.want);
			var right:Bool = !refused.exists(i) && (want == one || want == other);

			var line:Int = -1;
			for (n in 0...listed.length)
				if (Listing.names(listed[n][0], question.id) && (line < 0 || listed[n][0] == question.id))
					line = n;

			if (line >= 0)
				used[line] = true;

			if (right) {
				if (line >= 0)
					out.push('${question.id}: listed as different, and Haxe answers it as written: $want');
				continue;
			}

			if (line < 0)
				out.push('${question.id}: written $want, Haxe says $says'
					+ (refused.exists(i) ? ': ' + refused.get(i) : ''));
			else if (heard(listed[line][2], both) != says)
				out.push('${question.id}: listed with ${listed[line][2]}, Haxe says $says');
		}

		for (n in 0...listed.length)
			if (!used[n] && !Lambda.exists(unasked, id -> Listing.names(listed[n][0], id)))
				out.push('${listed[n][0]}: listed as different, and there is no such case');

		return out;
	}

	/** @return What a line of the list says, as far as this run asked. */
	static function heard(says:String, both:Bool):String {
		var at:Int = both ? -1 : says.indexOf(' on eval, ');
		return at < 0 ? says : says.substring(0, at);
	}
}
