import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.compile.Skip;
import hxscript.error.Diagnostic;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * Answers every question of the conformance list in one mode, and says nothing about whether that was
 * right.
 *
 * One program for every column: it is built once per target and mode, changing only the target and the
 * defines, so a difference between two columns cannot be a difference between two runners. Judging is
 * `Table`'s, in one place, because a runner that decided what counts as agreement would have to be
 * built into every column.
 *
 * Each row is one question, tab separated:
 *
 *     index  id  status  via  value  note
 *
 * `status` is `ok`, `threw`, or `refused` when a module given to the compiler has no compiled form.
 * `via` is what answered: `interp` for the interpreter, `class` for a compiled class standing in for the
 * scripted one, `method` for a compiled function bound onto the scripted class. `value` is always the
 * answer the script gave, for a refused module the interpreter's, and `note` the first thing the library
 * reported.
 *
 * A line `#ask` with the index and the id comes before each, so that a case that ends the process has a name. Which
 * of Haxe's own tests there are depends on the target, so lines `#list` name them first.
 *
 * **A refused module falls back to the interpreter without a word**, so a harness that only looks at the
 * answer compares the interpreter with itself and reports a compiled column that is entirely right.
 * That is what `status` and `via` are for.
 */
class ConformanceProbe {
	static final TARGET:String = haxe.macro.Compiler.getDefine('target.name');

	/** Which of two ways of building for it this is, see `Column.form`. */
	static final FORM:Null<String> = #if hlc 'hlc' #elseif hl 'hlvm' #else null #end;

	/** Whether to print tab separated rows rather than a readable listing. */
	static var rows:Bool = false;

	/** Whether nothing is compiled, which is what makes a column an interpreted one. */
	static var interpretOnly:Bool = !Compiler.available;

	/** Whether every world is started before it is compiled, as a host may do. */
	static var isStarting:Bool = false;

	/** The index to start at, so that a run can be resumed past a case that ended the process. */
	static var from:Int = 0;

	/** Run only the questions whose id starts with one of these, when given. */
	static var only:Null<Array<String>> = null;

	/** What the library reported while the current question ran. */
	static var said:Array<Diagnostic> = [];

	public static function main():Void {
		options(Shell.args());

		// The eval column is run by the compiler, which takes no arguments for the program it runs.
		var passed:Null<String> = Shell.env('HXS_CONFORMANCE');
		if (passed != null)
			options(passed.split(' '));

		Sink.listen(function(d:Diagnostic):Void said.push(d));

		var list:Array<Question> = Conformance.questions();

		if (rows && from == 0)
			for (i in 0...list.length)
				if (list[i].borrowed && Conformance.asks(list[i], TARGET, !interpretOnly, FORM))
					Shell.line('#list\t' + i + '\t' + list[i].id);

		for (i in from...list.length) {
			#if cpp
			if (i % 500 == 0)
				Sys.stderr().writeString('question $i: ${Math.round(cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_RESERVED) / 1048576)} MB reserved\n');
			#end
			if (Conformance.asks(list[i], TARGET, !interpretOnly, FORM) && (only == null || only.filter(start -> StringTools.startsWith(list[i].id, start)).length > 0))
				ask(i, list[i]);
		}

		Shell.line('#done\t' + list.length);
	}

	static function options(args:Array<String>):Void {
		var i:Int = 0;

		while (i < args.length) {
			switch (args[i]) {
				case '--rows':
					rows = true;
				case '--interp':
					interpretOnly = true;
				case '--started':
					isStarting = true;
				case '--nojit':
					#if (hxscript_cppia || hxscript_hl)
					Compiler.jit = false;
					#end
				case '--from':
					from = Std.parseInt(args[++i]);
				case '--only':
					only = args.slice(++i).join(' ').split(' ;; ');
					return;
				case _:
			}

			i++;
		}
	}

	static function ask(index:Int, question:Question):Void {
		if (rows)
			Shell.line('#ask\t' + index + '\t' + question.id);

		said = [];
		Fixtures.reset();

		if (question.entry == null)
			loose(index, question);
		else
			world(index, question);
	}

	/** Runs a loose script, whose answer is the value of the script itself. */
	static function loose(index:Int, question:Question):Void {
		var script:Script = new Script(question.modules[0].code, 'loose' + index);
		var value:Dynamic = script.start();

		if (script.program == null || script.failed) {
			var message:String = said.length > 0 ? said[said.length - 1].message : 'and nothing said why';
			var named:String = 'script loose$index: ';
			say(index, question, 'threw', 'interp', 'threw ' + (StringTools.startsWith(message, named) ? message.substr(named.length) : message));
		} else
			say(index, question, 'ok', 'interp', Std.string(value));
	}

	/** Loads a world, compiles what the question gives to the compiler, and calls the entry. */
	static function world(index:Int, question:Question):Void {
		var env:Environment = new Environment();
		env.variables.set('hostBound', 'bound');

		var offered:Array<Module> = [];

		for (source in question.modules) {
			var pack:Array<String> = Conformance.named(source.path, index).split('.');
			var name:String = pack.pop();
			var module:Module = new Module(Conformance.named(source.code, index), name, pack, source.path);

			env.addModule(module);

			if (question.interpreted.indexOf(source.path) < 0)
				offered.push(module);
		}

		var isFirst:Bool = isStarting || question.isStarted == true;
		if (interpretOnly || isFirst)
			env.start();

		var path:String = Conformance.named(question.entry, index);
		var status:String = 'ok';
		var via:String = 'interp';
		var fn:Null<Dynamic> = null;

		if (!interpretOnly) {
			var report:Report = Compiler.compile(env, offered);
			var left:Array<Skip> = report.skipped.concat(report.failed);
			var isLeft:Bool = isFirst && left.length > 0 && !Lambda.exists(left, skip -> skip.reason.indexOf(' was made before it could be compiled') < 0);

			if (left.length > 0 && !isLeft) {
				status = 'refused';
				said.insert(0, {phase: PEmit, message: left[0].reason, fatal: false});
			}

			#if (hxscript_cppia || hxscript_hl)
			var native:Null<Dynamic> = Compiler.substitute(path);
			if (native != null)
				fn = Reflect.field(native, question.method);
			#end

			if (fn != null)
				via = 'class';
			else if (report.compiled.indexOf(path + '.' + question.method) >= 0)
				via = 'method';
			else if (status == 'ok' && !isLeft && question.interpreted.indexOf(question.entry) < 0)
				status = 'refused';
		}

		if (fn == null) {
			var owner:Dynamic = env.resolve(path);
			if (owner is ScriptedClass)
				fn = (cast owner : ScriptedClass).reflectGetField(question.method);
		}

		if (fn == null) {
			say(index, question, 'threw', via, 'no ' + question.method + '()');
			return;
		}

		if (question.haxe != null) {
			var haxe:Array<String> = heard(question.haxe, index);
			say(index, question, status, via, Say.compare(heard(() -> Reflect.callMethod(null, fn, []), index), haxe));
			return;
		}

		var value:String;

		try {
			value = Std.string(Reflect.callMethod(null, fn, []));
		} catch (e:Dynamic) {
			value = 'threw ' + Std.string(e);

			if (status == 'ok')
				status = 'threw';
		}

		say(index, question, status, via, value);
	}

	/** @return What a twin says when it runs, the error that ends it included. */
	static function heard(run:Void->Void, index:Int):Array<String> {
		Say.all();

		try {
			run();
		} catch (e:Dynamic) {
			Say.that('threw ' + Std.string(e));
		}

		return [for (line in Say.all()) StringTools.replace(Conformance.plain(line, index), 'twins.', 'world.')];
	}

	static function say(index:Int, question:Question, status:String, via:String, value:String):Void {
		var answer:String = Conformance.flat(Conformance.plain(value, index));
		var note:String = said.length == 0 ? '' : Conformance.flat(Conformance.plain(said[0].message, index));

		if (rows)
			Shell.line([Std.string(index), question.id, status, via, answer, note].join('\t'));
		else if (status == 'ok' && answer == Conformance.flat(question.want))
			Shell.line('  ok    ${question.id}');
		else
			Shell.line('  $status  ${question.id}\n        answers $answer\n        wanted  ${question.want}' + (note == '' ? '' : '\n        says    $note'));
	}
}
