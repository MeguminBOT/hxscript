import Columns.Column;
import sys.FileSystem;
import sys.io.File;

using Lambda;

/** What one column answered to one question. */
typedef Row = {
	var status:String;
	var via:String;
	var value:String;

	/** What the library reported meanwhile, or nothing. */
	var note:String;

	/** The modules it was given to compile and left interpreted. */
	var left:Array<Left>;
}

/** A module that was not compiled. */
typedef Left = {
	var path:String;
	var reason:String;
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
 * Everything that is a judgement is here, once. A question has to give the answer written beside it, and the
 * library may report nothing meanwhile that the question does not name. In a compiled column it also has to have been
 * compiled: a module the compiler refuses is interpreted, which answers right and is not what the column is about. It
 * may refuse what Haxe refuses. Where the question leaves some modules interpreted, those that name their types stay so
 * as well, and no others.
 *
 * `Decoys` are questions that are wrong on purpose. A column in which one of them comes out right fails.
 *
 * `test/known-failing.txt` lists what is known to be wrong. A wrong answer it does not name fails the run,
 * and so does a line whose question answers right, so that the list only ever gets shorter. What stays the way
 * it is in some columns is in `test/lib/limits.txt` instead, which is read the same way.
 *
 * Every column that `conformance.sh` collects by itself has to be there, made from the source that is here now and
 * asked Haxe's own tests, or those that `HXS_COLUMNS` names instead. What was not collected was not checked.
 *
 * Every question was asked once more after those before it, and has to answer the same then. No list excuses one that does
 * not.
 *
 * What each column takes the variables of the twins for has to be what Haxe takes them for, see `Inference`.
 * `test/lib/inferred.txt` names what is another way and may stay so. What is wrong is in `test/known-failing.txt`, as
 * `<columns>|types of <where>|<type here> for <type in Haxe>: <why>`. Each line of both has to be found.
 *
 *     haxe test/lib/table.hxml
 *     HXS_COLUMNS="hl-interp hl-bytecode" haxe test/lib/table.hxml    these columns and no others
 *     HXS_RECORD=1 haxe test/lib/table.hxml                           write the failures of the columns into the list
 */
class Table {
	static inline final DIR:String = 'bin_test/conformance';

	static inline final PAGE:String = 'docs/support-table.md';

	static inline final LIST:String = 'test/known-failing.txt';

	static inline final DIFFERENCES:String = 'test/lib/differences.txt';

	static inline final LIMITS:String = 'test/lib/limits.txt';

	static inline final INFERRED:String = 'test/lib/inferred.txt';

	/** How many of a hundred variables the library has to know the type of. */
	static inline final KNOWN:Int = 95;

	/** How many written cases have to be looked through at least for values of several sorts in one place. */
	static inline final WRITTEN:Int = 2000;

	/** The name a failure of a whole column goes by. */
	static inline final WHOLE:String = '*';

	/** What a line of the known failures begins with that is about the type of a variable. */
	static inline final TYPES:String = 'types of ';

	/** What the name of a column ends with where its rows are kept that were asked after others. */
	static inline final AGAIN:String = '.again';

	/** What is wrong with a question that a column says nothing about. */
	static inline final SILENT:String = 'gives no answer';

	/** What the names of a question that leaves modules interpreted ends with, before those are named. */
	static inline final MIX:String = ' (interpreted: ';

	/** Every question, those of Haxe's own that the columns were asked last: which there are depends on the target. */
	static var questions:Array<Question> = Conformance.questions().filter(question -> !question.borrowed && question.isDecoy != true);

	/** The questions that are wrong on purpose. */
	static final decoys:Array<Question> = Conformance.questions().filter(question -> question.isDecoy == true);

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

	/** What the columns answered when they were asked everything once more, each question after all those before it. */
	static var later:Map<String, Map<String, Row>> = [];

	/** What is wrong per column, by question id. */
	static var wrong:Map<String, Map<String, String>> = [];

	public static function main():Void {
		var source:String = Results.source();
		var columns:Array<Column> = [];
		var missing:Array<String> = [];
		var named:Array<String> = [for (name in (Sys.getEnv('HXS_COLUMNS') ?? '').split(' ')) if (name != '') name];

		for (name in named)
			if (!Columns.ALL.exists(column -> column.name == name))
				missing.push('there is no column called $name');

		for (column in Columns.ALL) {
			if (named.length == 0 ? column.named == true : !named.contains(column.name))
				continue;

			if (!FileSystem.exists('$DIR/${column.name}.tsv')) {
				missing.push(column.name + ' was not collected');
				continue;
			}

			rows.set(column.name, read(column.name));
			if (FileSystem.exists('$DIR/${column.name}$AGAIN.tsv'))
				later.set(column.name, read(column.name + AGAIN));
			else if (!rows.get(column.name).exists(WHOLE))
				missing.push(column.name + ' was not asked everything once more after other scripts');
			borrow(column);
			columns.push(column);

			if (madeFrom(column.name) != source)
				missing.push(column.name + ' was collected from other source than is here now');
			if (Twins.JUDGES.contains(column.haxe) && !borrowing.contains(column.name) && !rows.get(column.name).exists(WHOLE))
				missing.push(column.name + ' was not asked the tests of Haxe itself: sh test/lib/haxe-tests.sh fetches them');
		}

		for (column in columns)
			wrong.set(column.name, judge(column));

		grid(columns);

		var known:Array<Known> = list(LIST);

		if (Sys.getEnv('HXS_RECORD') == '1') {
			known = record(columns, known);
			save(known);
		}

		var failures:Int = missing.length;

		for (column in columns)
			failures += verdict(column, known, source);

		for (line in missing)
			Sys.println('  $line');

		if (missing.length == 0 && named.length == 0)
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
					note: parts[5] ?? '',
					left: [
						for (module in (parts[6] ?? '').split(' ;; '))
							if (module != '') {path: module.substr(0, module.indexOf(': ')), reason: module.substr(module.indexOf(': ') + 2)}
					]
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

			var fault:Null<String> = fault(question, own, column);
			if (fault != null)
				out.set(question.id, fault);
		}

		return out;
	}

	/**
	 * @param question A question.
	 * @param own The rows of a column.
	 * @param column The column.
	 * @return What is wrong with its answer there, or null when it is right.
	 */
	static function fault(question:Question, own:Map<String, Row>, column:Column):Null<String> {
		var row:Null<Row> = own.get(question.id);

		if (row == null)
			return SILENT;

		if (row.status == 'killed')
			return 'ends the process';

		var want:String = Shell.flat(question.want);
		if (row.value != want && !isSettled(question, row))
			return 'answers ' + row.value + (row.note == '' ? '' : ' [${row.note}]');

		if (row.note != Shell.flat(question.said ?? '') && !StringTools.startsWith(want, 'threw '))
			return 'reports ' + (row.note == '' ? 'nothing, and not ${question.said}' : row.note);

		if (!column.compiled)
			return row.via == 'interp' ? null : 'is not answered by the interpreter';

		var via:String = column.jitted == true ? 'jit' : 'class';
		return row.via == 'interp' || row.via == via ? interpreted(question, row, own) : 'runs as ${row.via} and not as $via';
	}

	/** @return Whether a twin answers what Haxe does on HashLink, where that is not what it does on hxcpp. */
	static function isSettled(question:Question, row:Row):Bool {
		return question.haxe != null && StringTools.startsWith(row.value, Disputed.SETTLED);
	}

	/**
	 * @param alone What a question answered in a library no other script had used.
	 * @param after What it answered after all those before it.
	 * @return What is another way there, or null when nothing is.
	 */
	static function changed(alone:Null<Row>, after:Null<Row>):Null<String> {
		if (alone == null || after == null)
			return alone == after ? null : after == null ? SILENT : 'answers, and not alone';
		if (after.value != alone.value)
			return 'answers ${after.value} and not ${alone.value}';
		if (after.note != alone.note)
			return 'reports ${after.note} and not ${alone.note}';
		if (after.status != alone.status || after.via != alone.via)
			return 'is ${after.status} by ${after.via} and not ${alone.status} by ${alone.via}';
		return null;
	}

	/** @return Why an answer of a compiled column is not one of what was compiled, or null when it is. */
	static function interpreted(question:Question, row:Row, own:Map<String, Row>):Null<String> {
		var at:Int = question.id.indexOf(MIX);
		var id:String = at < 0 ? question.id : question.id.substr(0, at);

		if (foreign.exists(name -> Listing.names(name, id)))
			return null;

		var alone:Array<Left> = at < 0 ? [] : own.get(id)?.left ?? [];
		var rest:Array<Left> = row.left.copy();
		var apart:Array<String> = question.interpreted.copy();
		var explained:Null<Left> = null;

		do {
			explained = rest.find(module -> names(module.reason, question, apart) || alone.exists(one -> one.path == module.path && one.reason == module.reason));
			if (explained != null) {
				rest.remove(explained);
				apart.push(explained.path);
			}
		} while (explained != null);

		if (rest.length > 0)
			return 'is not compiled: ' + [for (module in rest) '${module.path}: ${module.reason}'].join(', ');

		return row.via != 'interp' || question.isStarted == true || apart.contains(question.entry) ? null : 'is not answered by what was compiled';
	}

	/**
	 * @param reason Why a module stayed interpreted.
	 * @param question The question it is of.
	 * @param apart The modules that are known to be interpreted.
	 * @return Whether it says so because of a type that one of those declares.
	 */
	static function names(reason:String, question:Question, apart:Array<String>):Bool {
		var used:EReg = ~/^(?:uses )?([\w.]+), which is interpreted(?:$| \(|, extends )/;
		if (!used.match(reason))
			return false;

		var type:String = lastOf(used.matched(1));
		var declared:EReg = new EReg('\\b(class|interface|enum|abstract|typedef)\\s+$type\\b', '');
		return question.modules.exists(module -> apart.contains(module.path) && (declared.match(module.code) || type == '${lastOf(module.path)}_Fields_'));
	}

	/** @return The last part of a path. */
	static inline function lastOf(path:String):String {
		return path.substr(path.lastIndexOf('.') + 1);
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
			var known:Array<Int> = Listing.places(line.reason);
			var more:Array<Int> = Listing.places(what).filter(at -> !known.contains(at));
			if (known.length > 0 && more.length > 0)
				fresh.push('  ${column.name}: $id: also at ${more.join(', ')}, which the list does not name: $what');
		}

		var open:Array<Known> = lines.filter(line -> StringTools.startsWith(line.id, TYPES));
		for (line in lines) {
			var held:Bool = open.contains(line) || unasked(line.id, column.name);
			for (id in own.keys())
				held = held || Listing.names(line.id, id);

			if (!held)
				fresh.push('  ${column.name}: ${line.id}: is listed as failing and answers right');
		}

		var found:Int = 0;
		for (question in decoys)
			if (Conformance.asks(question, column.haxe, column.compiled, column.form)) {
				var what:Null<String> = fault(question, rows.get(column.name), column);
				if (what == null || (what == SILENT) != (question.modules.length == 0))
					fresh.push('  ${column.name}: ${question.id}: ' + (what ?? 'was not found out'));
				else if (what != SILENT)
					found++;
			}
		if (found == 0)
			fresh.push('  ${column.name}: nothing that is wrong on purpose was found out');

		if (later.exists(column.name))
			for (question in questions)
				if (Conformance.asks(question, column.haxe, column.compiled, column.form)) {
					var changed:Null<String> = changed(rows.get(column.name).get(question.id), later.get(column.name).get(question.id));
					if (changed != null)
						fresh.push('  ${column.name}: ${question.id}: after other scripts it $changed');
				}

		listed += open.length;
		for (what in inferred(column, open))
			fresh.push('  ${column.name}: $what');

		fresh.sort(Reflect.compare);
		for (line in fresh)
			Sys.println(line);

		var made:String = madeFrom(column.name);
		var total:Int = 0;
		var settled:Int = 0;
		for (question in questions)
			if (Conformance.asks(question, column.haxe, column.compiled, column.form)) {
				total++;
				var row:Null<Row> = rows.get(column.name).get(question.id);
				if (row != null && isSettled(question, row))
					settled++;
			}
		if (total == 0) {
			fresh.push('was asked nothing');
			Sys.println('  ${column.name}: was asked nothing');
		}

		if (made == source)
			Results.write({
				column: column.name,
				source: made,
				passed: fresh.length == 0,
				listed: listed,
				summary: '$total cases, ${total - listed - kept - fresh.length} right, $listed known to fail, $kept that stay so, ${fresh.length} to look at'
					+ (settled == 0 ? '' : '; $settled answer as Haxe does on HashLink and not as it does here')
			});

		return fresh.length;
	}

	/**
	 * @param column The column.
	 * @param open The types that are known to be wrong in it.
	 * @return What it takes for another type than Haxe does beyond those and the list, and what these name that it does not.
	 */
	static function inferred(column:Column, open:Array<Known>):Array<String> {
		var path:String = '$DIR/${column.name}.types';
		if (!FileSystem.exists(path))
			return ['was not asked what it takes the variables of the twins for'];

		var list:Array<Known> = [for (fields in Listing.read(INFERRED)) {columns: [], id: TYPES + fields[0], reason: fields[1]}].concat(open);
		var found:Array<Known> = [];
		var out:Array<String> = [];
		var isWhole:Bool = false;
		for (raw in File.getContent(path).split('\n'))
			switch (StringTools.rtrim(raw).split('\t')) {
				case ['#types', _, _, _, _] if (isWhole):
					out.push('says twice what it takes the variables of the twins for');
				case ['#types', asked, unknown, unmatched, written]:
					isWhole = true;
					var all:Int = Std.parseInt(asked) + Std.parseInt(unmatched);
					var known:Int = Std.parseInt(asked) - Std.parseInt(unknown);
					if (all == 0 || known * 100 < all * KNOWN)
						out.push('knows the types of $known of $all variables of the twins, fewer than $KNOWN of 100');
					if (Std.parseInt(written) < WRITTEN)
						out.push('looked for values of several sorts in $written written cases, fewer than $WRITTEN');
				case ['#mixed', id]:
					if (!foreign.exists(name -> Listing.names(name, id)))
						out.push('takes $id for a program Haxe refuses for the sorts of its values');
				case ['#blind', one, other]:
					out.push('takes $one for the same type as $other, so that a wrong one is not found out');
				case ['#unseen', members]:
					out.push('does not find out that Haxe refuses a class for the sorts of its values: $members');
				case [where, ours, theirs]:
					var line:Null<Known> = list.find(line -> StringTools.startsWith('${line.reason}: ', '$ours for $theirs: ') && Listing.names(line.id, TYPES + where));
					if (line == null)
						out.push('$where is $ours and in Haxe $theirs');
					else if (!found.contains(line))
						found.push(line);
				case _:
			}

		if (!isWhole)
			out.push('does not get to the end of the variables of the twins');
		for (line in list)
			if (isWhole && !found.contains(line))
				out.push('${line.id} is listed as ${line.reason} and is what it is in Haxe');
		return out;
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
			var others:Array<String> = StringTools.startsWith(line.id, TYPES) ? line.columns : line.columns.filter(name -> !names.contains(name) || unasked(line.id, name));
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
