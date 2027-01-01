import sys.FileSystem;
import sys.io.File;

using Lambda;
using StringTools;

/**
 * Checks the answers written beside the cases against Haxe itself.
 *
 * A case says what a script has to answer, and somebody wrote that down. This writes every case out as
 * the ordinary Haxe program it also is, compiles all of them, runs them on hxcpp and on HashLink, and fails
 * when a written answer is not what Haxe says. Where the two are not of one mind that is what it says on HashLink, which
 * goes by the types, as it is for the twins: see `Disputed`. A case that is meant to answer differently or that Haxe does
 * not accept is listed in `differences.txt` with the reason, and a line there that is no longer needed fails the run as
 * well.
 *
 * Every case has a package named after a number made from its name, so that a new case does not make hxcpp
 * compile all the others again.
 *
 * The first of the `Decoys` are asked too, and have to be found wrong.
 *
 * `HXS_JUDGE=hl` asks HashLink alone, and `HXS_JUDGE_ONLY='maps/ ;; nulls/'` leaves out every case whose name starts
 * otherwise. What Haxe answered is left in `bin_test/judge/answers.tsv`.
 */
class Judge {
	static inline final DIR:String = 'bin_test/judge';

	static inline final LIST:String = 'test/lib/differences.txt';

	/** What Haxe says about a case it does not accept. */
	public static inline final REFUSED:String = 'does not compile';

	/** The platform whose answer counts where they give several. */
	static inline final SURE:String = 'hl';

	/** Every question, by the number its package is named after. */
	static final questions:Map<Int, Question> = [];

	/** The numbers, in the order of the list. */
	static final asked:Array<Int> = [];

	/** The cases this run did not ask Haxe about. */
	static final unasked:Array<String> = [];

	/** The platforms this run asks. */
	static var witnesses:Array<Witness>;

	/** How many cases are answered as written on HashLink alone. */
	static var disputed:Int = 0;

	public static function main():Void {
		var platforms:Array<String> = (Sys.getEnv('HXS_JUDGE') ?? 'cpp hl').split(' ');
		var only:Array<String> = (Sys.getEnv('HXS_JUDGE_ONLY') ?? '').split(' ;; ');
		var source:String = Results.source();

		if (!FileSystem.exists('$DIR/src'))
			FileSystem.createDirectory('$DIR/src');

		witnesses = [hxcpp(), hashlink()].filter(witness -> platforms.contains(witness.target));
		if (witnesses.length != platforms.length || !platforms.contains(SURE))
			throw 'HXS_JUDGE is ${platforms.join(' ')}, and may be hl alone';
		if (new sys.io.Process(machine(), ['--version']).exitCode() != 0)
			throw 'HashLink does not start as ${machine()}, set HLPATH to its folder';

		for (question in Conformance.questions())
			if (question.haxe == null && question.borrowed != true && question.isDecoy != true)
				add(question, only);
		for (question in Decoys.judged())
			add(question, ['']);

		for (witness in witnesses)
			witness.ask(questions);

		save();

		var wrong:Array<String> = compare();
		for (line in wrong)
			Sys.println('  $line');

		var summary:String = '${asked.length} cases, ${wrong.length} where Haxe and the lists do not agree, $disputed answered as written on HashLink alone';
		Sys.println('== $summary ==');

		if (witnesses.length == 2)
			Results.write({
				column: 'answers',
				source: source,
				passed: wrong.length == 0,
				listed: 0,
				summary: summary
			});

		Sys.exit(wrong.length == 0 ? 0 : 1);
	}

	/** Has a case asked, when its name starts with one of those given and one of the platforms can be asked it. */
	static function add(question:Question, only:Array<String>):Void {
		if (!only.exists(start -> question.id.startsWith(start))
			|| question.asked != Everywhere
			|| (question.targets.length > 0 && !witnesses.exists(witness -> question.targets.contains(witness.target)))) {
			unasked.push(question.id);
			return;
		}

		var number:Int = numbered(question.id);
		if (questions.exists(number))
			throw '${question.id} and ${questions.get(number).id} have the same number, rename one';

		questions.set(number, question);
		asked.push(number);

		for (module in question.modules)
			write(Conformance.named(module.path, number), Conformance.named(module.code, number));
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

	static function hxcpp():Witness {
		var made:Array<String> = ['$DIR/cpp/Oracle.exe', '$DIR/cpp/Oracle'];
		return new Witness('hxcpp', 'cpp', DIR, '-cpp $DIR/cpp', made, () -> {
			var path:Null<String> = made.find(FileSystem.exists);
			path == null ? null : FileSystem.absolutePath(path);
		});
	}

	static function hashlink():Witness {
		var file:String = '$DIR/oracle.hl';
		return new Witness('HashLink', 'hl', DIR, '-hl $file', [file], () -> FileSystem.exists(file) ? '${machine()} $file' : null);
	}

	/** @return HashLink's virtual machine: that of `HLPATH`, or the one that is installed. */
	static function machine():String {
		var folder:Null<String> = Sys.getEnv('HLPATH');
		for (name in ['hl.exe', 'hl'])
			if (folder != null && FileSystem.exists('$folder/$name') && !FileSystem.isDirectory('$folder/$name'))
				return '$folder/$name';
		return 'hl';
	}

	static function save():Void {
		var out:Array<String> = [
			for (i in asked)
				[questions[i].id].concat([
					for (witness in witnesses)
						witness.refused.exists(i) ? '$REFUSED: ${witness.refused.get(i)}' : witness.answers.get(i) ?? ''
				]).join('\t')
		];

		File.saveContent('$DIR/answers.tsv', out.join('\n') + '\n');
	}

	/** @return One line for every case whose written answer Haxe does not give and no list explains. */
	static function compare():Array<String> {
		var listed:Array<Array<String>> = Listing.read(LIST);
		var used:Array<Bool> = [for (entry in listed) false];
		var out:Array<String> = [];

		for (i in asked) {
			var question:Question = questions[i];
			var want:String = Shell.flat(question.want);
			var says:String = heard(i);
			var line:Int = -1;

			var isRight:Bool = (witnesses.find(witness -> witness.target == SURE && isFor(question, witness))?.answer(i) ?? says) == want;

			if (question.isDecoy == true) {
				if (isRight)
					out.push('${question.id}: was not found out');
				continue;
			}

			for (n in 0...listed.length)
				if (Listing.names(listed[n][0], question.id) && (line < 0 || listed[n][0] == question.id))
					line = n;

			if (line >= 0)
				used[line] = true;

			if (isRight) {
				if (line >= 0)
					out.push('${question.id}: listed as different, and Haxe answers it as written: $want');
				else if (says != want)
					disputed++;
				continue;
			}

			if (line < 0)
				out.push('${question.id}: written $want, Haxe says $says' + complaint(i));
			else if (!isListed(listed[line][2], says))
				out.push('${question.id}: listed with ${listed[line][2]}, Haxe says $says');
		}

		for (n in 0...listed.length)
			if (!used[n] && !unasked.exists(id -> Listing.names(listed[n][0], id)))
				out.push('${listed[n][0]}: listed as different, and there is no such case');

		return out;
	}

	/** @return Whether a platform can be asked a case. */
	static inline function isFor(question:Question, witness:Witness):Bool {
		return question.targets.length == 0 || question.targets.contains(witness.target);
	}

	/** @return What Haxe answers to a case, and where its platforms differ what each of them does. */
	static function heard(number:Int):String {
		var said:Array<{name:String, answer:String}> = [
			for (witness in witnesses)
				if (isFor(questions[number], witness))
					{name: witness.name, answer: witness.answer(number) ?? 'nothing'}
		];

		return said.length == 1
			|| said[0].answer == said[1].answer ? said[0].answer : [for (each in said) '${each.answer} on ${each.name}'].join(', ');
	}

	static function complaint(number:Int):String {
		var refusing:Null<Witness> = witnesses.find(witness -> witness.refused.exists(number));
		return refusing == null ? '' : ': ' + refusing.refused.get(number);
	}

	/**
	 * @param line What a line of the list has for Haxe's answer. `anything` in front of a platform stands for one that is another each time.
	 * @param says What Haxe says.
	 * @return Whether that is the same, as far as this run asked.
	 */
	static function isListed(line:String, says:String):Bool {
		var both:EReg = ~/^(.*) on hxcpp, (.*) on HashLink$/;
		if (!both.match(line))
			return line == says;

		var isOpen:Bool = both.matched(2) == 'anything';
		if (witnesses.length == 1)
			return isOpen || both.matched(2) == says;
		return isOpen ? says.startsWith('${both.matched(1)} on hxcpp, ') : line == says;
	}
}
