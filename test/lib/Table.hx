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
 * and so does a line whose question answers right, so that the list only ever gets shorter.
 *
 *     haxe test/lib/table.hxml
 *     HXS_RECORD=1 haxe test/lib/table.hxml    write the failures of the collected columns into the list
 */
class Table {
	static inline final DIR:String = 'bin_test/conformance';

	static inline final PAGE:String = 'docs/support-table.md';

	static inline final LIST:String = 'test/known-failing.txt';

	static inline final DIFFERENCES:String = 'test/lib/differences.txt';

	/** The name a failure of a whole column goes by. */
	static inline final WHOLE:String = '*';

	static var questions:Array<Question> = Conformance.questions();

	/** The cases Haxe does not accept, as `differences.txt` names them. */
	static var foreign:Array<String> = [
		for (fields in Listing.read(DIFFERENCES))
			if (fields[2] == Judge.REFUSED) fields[0]
	];

	static var rows:Map<String, Map<Int, Row>> = [];

	/** What is wrong per column, by question id. */
	static var wrong:Map<String, Map<String, String>> = [];

	public static function main():Void {
		var source:String = Results.source();
		var columns:Array<Column> = [];
		var missing:Array<String> = [];

		for (column in Columns.ALL) {
			if (!FileSystem.exists('$DIR/${column.name}.tsv')) {
				if (!column.hosted)
					missing.push(column.name + ' was not collected');
				continue;
			}

			rows.set(column.name, read(column.name));
			columns.push(column);

			if (madeFrom(column.name) != source)
				missing.push(column.name + ' was collected from other source than is here now');
		}

		for (column in columns)
			wrong.set(column.name, judge(column));

		grid(columns);

		var known:Array<Known> = list();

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

	/** Reads the rows of one column. */
	static function read(name:String):Map<Int, Row> {
		var out:Map<Int, Row> = [];

		for (line in File.getContent('$DIR/$name.tsv').split('\n')) {
			var parts:Array<String> = StringTools.rtrim(line).split('\t');
			var index:Null<Int> = Std.parseInt(parts[0]);
			if (index != null && parts.length > 2)
				out.set(index, {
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
		var own:Map<Int, Row> = rows.get(column.name);

		if (own.exists(-1)) {
			out.set(WHOLE, own.get(-1).value);
			return out;
		}

		for (i in 0...questions.length) {
			if (!Conformance.asks(questions[i], column.haxe, column.compiled))
				continue;

			var fault:Null<String> = fault(questions[i], own.get(i));
			if (fault != null)
				out.set(questions[i].id, fault);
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

	/** @return The list as it is on disk. */
	static function list():Array<Known> {
		return [
			for (fields in Listing.read(LIST))
				{columns: fields[0].split(','), id: fields[1], reason: fields[2]}
		];
	}

	/** Says what is wrong in one column beyond the list, and keeps the outcome. */
	static function verdict(column:Column, known:Array<Known>, source:String):Int {
		var own:Map<String, String> = wrong.get(column.name);
		var lines:Array<Known> = known.filter(line -> line.columns.contains(column.name));
		var fresh:Array<String> = [];
		var listed:Int = 0;

		for (id => what in own) {
			if (lines.exists(line -> Listing.names(line.id, id)))
				listed++;
			else
				fresh.push('  ${column.name}: $id: $what');
		}

		for (line in lines) {
			var held:Bool = false;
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
			if (Conformance.asks(question, column.haxe, column.compiled))
				total++;

		if (made == source)
			Results.write({
				column: column.name,
				source: made,
				passed: fresh.length == 0,
				listed: listed,
				summary: '$total cases, ${total - listed - fresh.length} right, $listed known to fail, ${fresh.length} to look at'
			});

		return fresh.length;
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
						if (question.part != part || !Conformance.asks(question, column.haxe, column.compiled))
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
			var others:Array<String> = line.columns.filter(name -> !names.contains(name));
			if (others.length > 0)
				out.push({columns: others, id: line.id, reason: line.reason});
		}

		for (id in [WHOLE].concat([for (question in questions) question.id])) {
			var told:Array<Known> = [];

			for (name in names) {
				var what:Null<String> = wrong.get(name).get(id);
				if (what == null)
					continue;

				var before:Null<Known> = known.find(line -> line.columns.contains(name) && Listing.names(line.id, id));
				var generated:Bool = before == null
					|| ~/^(answers|is not compiled|ends the process|gives no answer|does not build|does not start)/.match(before.reason);
				var reason:String = generated ? cut(what, 200) : before.reason;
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
		var open:Array<Known> = known.filter(line -> line.columns.exists(name -> names.contains(name)));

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
