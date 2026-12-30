import Columns.Column;
import sys.FileSystem;
import sys.io.File;

using Lambda;

/** What one column answered to one question. */
typedef Row = {
	var status:String;
	var via:String;
	var value:String;
	var note:String;
}

/** One line of `known-failing.txt`. */
typedef Known = {
	var columns:Array<String>;
	var id:String;
	var reason:String;
}

/**
 * Reads the collected columns and says which answers are wrong.
 *
 * Everything that is a judgement is here, once. A question has to give the answer written beside it, and in
 * a compiled column it also has to have been compiled: a module the compiler refuses is interpreted, which
 * answers right and is not what the column is about. It may refuse what Haxe refuses, and a world the
 * question itself leaves partly interpreted.
 *
 * `test/known-failing.txt` lists what is known to be wrong. A wrong answer it does not name fails the run,
 * and so does a line whose question answers right, so that the list only ever gets shorter. What stays the way
 * it is in some columns is in `test/lib/limits.txt` instead, which is read the same way.
 *
 *     haxe test/lib/table.hxml
 *     HXS_RECORD=1 haxe test/lib/table.hxml    write the failures of the collected columns into the list
 */
class Table {
	static inline final DIR:String = 'bin_test/conformance';

	static inline final PAGE:String = 'docs/support-table.md';

	static inline final LIST:String = 'test/known-failing.txt';

	static inline final DIFFERENCES:String = 'test/lib/differences.txt';

	static inline final LIMITS:String = 'test/lib/limits.txt';

	/** The name a failure of a whole column goes by. */
	static inline final WHOLE:String = '*';

	/** Every question, those of Haxe's own that the columns were asked last: which there are depends on the target. */
	static var questions:Array<Question> = Conformance.questions().filter(question -> !question.borrowed);

	/** The questions of Haxe's own by id, once a column names them. */
	static var borrowed:Map<String, Question> = [];

	/** The columns that were asked any. */
	static var borrowing:Array<String> = [];

	/** The cases Haxe does not accept, as `differences.txt` names them. */
	static var foreign:Array<String> = [
		for (fields in Listing.read(DIFFERENCES))
			if (fields[2] == Judge.REFUSED) fields[0]
	];

	/** What stays the way it is in some columns. */
	static var limits:Array<Known> = list(LIMITS);

	static var rows:Map<String, Map<String, Row>> = [];

	/** What is wrong per column, by question id. */
	static var wrong:Map<String, Map<String, String>> = [];

	public static function main():Void {
		var source:String = Results.source();
		var columns:Array<Column> = [];
		var missing:Array<String> = [];

		for (column in Columns.ALL) {
			if (!FileSystem.exists('$DIR/${column.name}.tsv')) {
				if (!column.named)
					missing.push(column.name + ' was not collected');
				continue;
			}

			rows.set(column.name, read(column.name));
			borrow(column);
			columns.push(column);

			if (madeFrom(column.name) != source)
				missing.push(column.name + ' was collected from other source than is here now');
		}

		for (column in columns)
			wrong.set(column.name, judge(column));

		grid(columns);

		var known:Array<Known> = list(LIST);

		if (Sys.getEnv('HXS_RECORD') == '1') {
			known = record(columns, known);
			save(known);
		}

		var failures:Int = 0;

		for (column in columns)
			failures += verdict(column, known, source);

		for (line in missing)
			Sys.println('  $line');

		if (missing.length == 0)
			page(columns, known);
		else
			Sys.println('  $PAGE is left as it is');

		Sys.println(failures == 0 ? 'nothing is wrong that the list does not name' : '$failures to look at');
		Sys.exit(failures == 0 ? 0 : 1);
	}

	/** Adds the tests of Haxe's own one column names. Which these are can differ from HashLink's virtual machine to C. */
	static function borrow(column:Column):Void {
		var path:String = '$DIR/${column.name}.list';
		var target:String = column.form ?? column.haxe;
		if (!FileSystem.exists(path))
			return;

		for (line in File.getContent(path).split('\n')) {
			var id:Null<String> = StringTools.rtrim(line).split('\t')[1];
			if (id == null)
				continue;

			if (!borrowing.contains(column.name))
				borrowing.push(column.name);

			if (!borrowed.exists(id)) {
				borrowed.set(id, {
					id: id,
					part: id.split('/')[0],
					want: 'ok',
					modules: [],
					entry: null,
					method: '',
					interpreted: [],
					asked: Everywhere,
					targets: [],
					borrowed: true
				});
				questions.push(borrowed.get(id));
			}

			if (!borrowed.get(id).targets.contains(target))
				borrowed.get(id).targets.push(target);
		}
	}

	/** @return Whether a line of the list is about a column, on every system or on this one: `hxcpp-cppia@Windows`. */
	static function covers(line:Known, column:String):Bool {
		return line.columns.contains(column) || line.columns.contains(here(column));
	}

	/** @return How the list names a column on this system alone. */
	static function here(column:String):String {
		return column + '@' + Sys.systemName();
	}

	/** @return Whether a line of the list is about a test of Haxe's own that this column was not asked at all. */
	static function unasked(id:String, column:String):Bool {
		return StringTools.startsWith(id, 'haxe ') && !borrowing.contains(column);
	}

	/** Reads the rows of one column, by the id of their question. */
	static function read(name:String):Map<String, Row> {
		var out:Map<String, Row> = [];

		for (line in File.getContent('$DIR/$name.tsv').split('\n')) {
			var parts:Array<String> = StringTools.rtrim(line).split('\t');
			if (Std.parseInt(parts[0]) != null && parts.length > 2)
				out.set(parts[1], {
					status: parts[2],
					via: parts[3] ?? '',
					value: parts[4] ?? '',
					note: parts[5] ?? ''
				});
		}

		return out;
	}

	/** @return The source a column was built from. */
	static function madeFrom(name:String):String {
		var path:String = '$DIR/$name.source';
		return FileSystem.exists(path) ? StringTools.trim(File.getContent(path)) : 'unknown';
	}

	/** @return What is wrong in a column, by question id. */
	static function judge(column:Column):Map<String, String> {
		var out:Map<String, String> = [];
		var own:Map<String, Row> = rows.get(column.name);

		if (own.exists(WHOLE)) {
			out.set(WHOLE, own.get(WHOLE).value);
			return out;
		}

		for (question in questions) {
			if (!Conformance.asks(question, column.haxe, column.compiled, column.form))
				continue;

			var fault:Null<String> = fault(question, own.get(question.id));
			if (fault != null)
				out.set(question.id, fault);
		}

		return out;
	}

	/** @return What is wrong with one answer, or null when it is right. */
	static function fault(question:Question, row:Null<Row>):Null<String> {
		if (row == null)
			return 'gives no answer';

		if (row.status == 'killed')
			return 'ends the process';

		if (row.value != Conformance.flat(question.want))
			return 'answers ' + row.value + (row.note == '' ? '' : ' [${row.note}]');

		if (row.status == 'refused' && question.interpreted.length == 0
			&& !foreign.exists(name -> Listing.names(name, question.id)))
			return 'is not compiled: ' + row.note;

		return null;
	}

	/** @return A list as it is on disk. */
	static function list(path:String):Array<Known> {
		return [
			for (fields in Listing.read(path))
				{columns: fields[0].split(','), id: fields[1], reason: fields[2]}
		];
	}

	/** Says what is wrong in one column beyond the list, and keeps the outcome. */
	static function verdict(column:Column, known:Array<Known>, source:String):Int {
		var own:Map<String, String> = wrong.get(column.name);
		if (own.exists(WHOLE))
			return unanswered(column, own.get(WHOLE), known, source);

		var lines:Array<Known> = known.concat(limits).filter(line -> covers(line, column.name));
		var fresh:Array<String> = [];
		var listed:Int = 0;
		var kept:Int = 0;

		for (id => what in own) {
			var line:Null<Known> = lines.find(line -> Listing.names(line.id, id));

			if (line == null) {
				fresh.push('  ${column.name}: $id: $what');
				continue;
			}

			limits.contains(line) ? kept++ : listed++;
			var known:Array<Int> = places(line.reason);
			var more:Array<Int> = places(what).filter(at -> !known.contains(at));
			if (known.length > 0 && more.length > 0)
				fresh.push('  ${column.name}: $id: also at ${more.join(', ')}, which the list does not name: $what');
		}

		for (line in lines) {
			var held:Bool = unasked(line.id, column.name);
			for (id in own.keys())
				held = held || Listing.names(line.id, id);

			if (!held)
				fresh.push('  ${column.name}: ${line.id}: is listed as failing and answers right');
		}

		fresh.sort(Reflect.compare);
		for (line in fresh)
			Sys.println(line);

		var made:String = madeFrom(column.name);
		var total:Int = 0;
		for (question in questions)
			if (Conformance.asks(question, column.haxe, column.compiled, column.form))
				total++;

		if (made == source)
			Results.write({
				column: column.name,
				source: made,
				passed: fresh.length == 0,
				listed: listed,
				summary: '$total cases, ${total - listed - kept - fresh.length} right, $listed known to fail, $kept that stay so, ${fresh.length} to look at'
			});

		return fresh.length;
	}

	/**
	 * Says that a column has no answers at all, which counts for nothing: what the list names in it was not asked.
	 *
	 * @return 1, or 0 when the list says that the column does not run.
	 */
	static function unanswered(column:Column, what:String, known:Array<Known>, source:String):Int {
		var isListed:Bool = known.exists(line -> covers(line, column.name) && line.id == WHOLE);
		if (!isListed)
			Sys.println('  ${column.name}: $what');

		if (madeFrom(column.name) == source)
			Results.write({
				column: column.name,
				source: source,
				passed: false,
				listed: 0,
				summary: 'not asked: $what'
			});

		return isListed ? 0 : 1;
	}

	/** @return The lines an answer such as `answers fails at 3-5,7: ...` names. */
	static function places(what:String):Array<Int> {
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

	/** Prints how much of each part every column gets right. */
	static function grid(columns:Array<Column>):Void {
		Sys.println(pad('part', 16) + [for (c in columns) pad(c.name, 17)].join(''));

		for (line in counts(columns))
			Sys.println(pad(line[0], 16) + [for (i in 1...line.length) pad(line[i], 17)].join(''));

		Sys.println('');
	}

	/** @return One line per part: its name, then right/asked for each column. */
	static function counts(columns:Array<Column>):Array<Array<String>> {
		var parts:Array<String> = [];

		for (question in questions)
			if (!parts.contains(question.part))
				parts.push(question.part);

		return [
			for (part in parts) [part].concat([
				for (column in columns) {
					var asked:Int = 0;
					var right:Int = 0;
					var own:Map<String, String> = wrong.get(column.name);

					for (question in questions) {
						if (question.part != part || !Conformance.asks(question, column.haxe, column.compiled, column.form))
							continue;

						asked++;
						if (!own.exists(question.id) && !own.exists(WHOLE))
							right++;
					}

					asked == 0 ? '-' : '$right/$asked';
				}
			])
		];
	}

	/**
	 * Puts the failures of the collected columns in place of what the list said about them. A reason
	 * somebody wrote stays, as long as the case still fails in that column.
	 */
	static function record(columns:Array<Column>, known:Array<Known>):Array<Known> {
		var names:Array<String> = [for (column in columns) column.name];
		var out:Array<Known> = [];

		for (line in known) {
			var others:Array<String> = line.columns.filter(name -> !names.contains(name) || unasked(line.id, name));
			if (others.length > 0)
				out.push({columns: others, id: line.id, reason: line.reason});
		}

		for (id in [WHOLE].concat([for (question in questions) question.id])) {
			var told:Array<Known> = [];

			for (name in names) {
				var what:Null<String> = wrong.get(name).get(id);
				if (what == null || limits.exists(line -> covers(line, name) && Listing.names(line.id, id))
					|| known.exists(line -> line.columns.contains(here(name)) && Listing.names(line.id, id)))
					continue;

				var before:Null<Known> = known.find(line -> line.columns.contains(name) && Listing.names(line.id, id));
				var generated:Bool = before == null
					|| ~/^(answers|is not compiled|ends the process|gives no answer|does not build|does not start)/.match(before.reason);
				var reason:String = generated ? shortened(what) : before.reason;
				var same:Null<Known> = told.find(line -> line.reason == reason);

				if (same != null)
					same.columns.push(name);
				else
					told.push({columns: [name], id: id, reason: reason});
			}

			out = out.concat(told);
		}

		return out;
	}

	/** @return What is wrong, cut to a length that fits a list, but for the lines it names. */
	static function shortened(what:String):String {
		var named:EReg = ~/^answers (?:fails|differs) at [0-9,-]+/;
		return named.match(what) ? named.matched(0) + cut(named.matchedRight(), 120) : cut(what, 200);
	}

	/** Writes the list, keeping the comment it starts with. */
	static function save(known:Array<Known>):Void {
		var head:Array<String> = [];

		for (line in File.getContent(LIST).split('\n')) {
			if (line.charAt(0) != '#')
				break;
			head.push(StringTools.rtrim(line));
		}

		var order:Map<String, Int> = [for (i in 0...questions.length) questions[i].id => i];
		var lines:Array<{at:Int, text:String}> = [
			for (line in known)
				{at: order.get(line.id) ?? -1, text: line.columns.join(',') + '|' + line.id + '|' + line.reason}
		];

		haxe.ds.ArraySort.sort(lines, (a, b) -> a.at - b.at);
		File.saveContent(LIST, head.join('\n') + '\n\n' + [for (line in lines) line.text + '\n'].join(''));
		Sys.println('  $LIST now names ${lines.length}');
	}

	/** Writes the page: how much works per part and column, and what does not. */
	static function page(columns:Array<Column>, known:Array<Known>):Void {
		var out:StringBuf = new StringBuf();

		out.add('# Support table\n\n');
		out.add('Generated by `sh test/lib/conformance.sh` and `haxe test/lib/table.hxml`. Do not edit.\n\n');
		out.add('Every column is one way of running a script, and every one is asked the same questions. The answers were\n');
		out.add('checked against Haxe itself, see [`test/lib/Judge.hx`](../test/lib/Judge.hx).\n\n');
		out.add('| column | target | how the script runs |\n| --- | --- | --- |\n');

		for (column in columns)
			out.add('| `${column.name}` | ${column.target} | ${column.how} |\n');

		out.add('\n`n/m`: of `m` cases, `n` answer right. A compiled column is also asked every world of several modules with\n');
		out.add('some of them left interpreted, and an interpreted one is asked loose scripts. **Bold** marks a part with\n');
		out.add('something wrong in it.\n\n');
		out.add('| part | ' + [for (column in columns) column.name].join(' | ') + ' |\n');
		out.add('| --- | ' + [for (column in columns) '---'].join(' | ') + ' |\n');

		for (line in counts(columns)) {
			var cells:Array<String> = [
				for (i in 1...line.length) {
					var parts:Array<String> = line[i].split('/');
					var short:Bool = parts.length == 2 && parts[0] != parts[1];
					short ? '**${line[i]}**' : line[i];
				}
			];
			out.add('| ' + line[0] + ' | ' + cells.join(' | ') + ' |\n');
		}

		out.add('\n## Known to be wrong\n\n');

		var names:Array<String> = [for (column in columns) column.name];
		var open:Array<Known> = known.filter(line -> line.columns.exists(name -> names.contains(name.split('@')[0])));

		if (open.length == 0) {
			out.add('Nothing.\n');
		} else {
			out.add('| case | columns | what happens |\n| --- | --- | --- |\n');
			for (line in open)
				out.add('| ${cell(line.id)} | ${line.columns.join(', ')} | ${cell(cut(line.reason, 120))} |\n');
		}

		var kept:Array<Array<String>> = Listing.read(DIFFERENCES);
		out.add('\n## Where a script is not what Haxe is, on purpose\n\n');
		out.add('The same in every column. Haxe\'s own answer is on the right.\n\n');
		out.add('| case | why | Haxe |\n| --- | --- | --- |\n');

		for (fields in kept)
			out.add('| ${cell(fields[0])} | ${cell(fields[1])} | ${cell(cut(fields[2], 120))} |\n');

		out.add('\n## What stays another way than in Haxe in some columns\n\n');
		out.add('| case | columns | why |\n| --- | --- | --- |\n');

		for (line in limits)
			out.add('| ${cell(line.id)} | ${line.columns.join(', ')} | ${cell(line.reason)} |\n');

		File.saveContent(PAGE, out.toString());
		Sys.println('  wrote $PAGE');
	}

	/** @return Text that cannot end a cell of a table or start markup in it. */
	static function cell(text:String):String {
		return '`' + StringTools.replace(StringTools.replace(text, '`', "'"), '|', '\\|') + '`';
	}

	/** @return The start of the text. A character a script answered half of is a question mark. */
	static function cut(text:String, length:Int):String {
		var whole:String = UnicodeString.validate(haxe.io.Bytes.ofString(text),
			UTF8) ? text : ~/[^ -~]/g.replace(text, '?');
		return whole.length > length ? whole.substr(0, length - 3) + '...' : whole;
	}

	static function pad(text:String, width:Int):String {
		return StringTools.rpad(text, ' ', width) + ' ';
	}
}
