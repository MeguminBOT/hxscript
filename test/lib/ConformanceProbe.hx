import Say.Heard;
import hxscript.Config;
import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.compile.Skip;
import hxscript.error.Diagnostic;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

using Lambda;
using StringTools;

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
 *     index  id  status  via  value  note  left
 *
 * `status` is `ok`, `threw`, or `refused` when a module given to the compiler has no compiled form.
 * `via` is what answered: `interp` for the interpreter, `class` for a compiled class standing in for the
 * scripted one, `jit` for one of which hxcpp makes machine code. `value` is always the answer the script gave, for a
 * refused module the interpreter's. `note` is the first thing the library reported, and `left` names each module it was
 * given to compile and did not, with the reason it gives.
 *
 * A line `#ask` with the index and the id comes before each, so that a case that ends the process has a name. Which
 * of Haxe's own tests there are depends on the target, so lines `#list` name them first.
 *
 * **A refused module falls back to the interpreter without a word**, so a harness that only looks at the
 * answer compares the interpreter with itself and reports a compiled column that is entirely right.
 * That is what `via` and `left` are for.
 */
class ConformanceProbe {
	static final TARGET:String = haxe.macro.Compiler.getDefine('target.name');

	/** Which of two ways of building for it this is, see `Column.form`. */
	static final FORM:Null<String> = #if hlc 'hlc' #elseif hl 'hlvm' #else null #end;

	/** What the library begins a report with that a module stays interpreted, which `left` says as well. */
	static final KEPT:Array<String> = ['left interpreted: ', 'the bytecode loader refused '];

	/** Whether to print tab separated rows rather than a readable listing. */
	static var rows:Bool = false;

	/** Whether nothing is compiled, which is what makes a column an interpreted one. */
	static var interpretOnly:Bool = !Compiler.available;

	/** Whether every world is started before it is compiled, as a host may do. */
	static var isStarting:Bool = false;

	/** Whether a question finds what those before it switched on in the library, as in a host with many scripts. */
	static var isAfterOthers:Bool = false;

	/** The switches of the library that are on when a question begins, see `Fresh`. */
	static var on:Array<String> = [];

	/** The index to start at, so that a run can be resumed past a case that ended the process. */
	static var from:Int = 0;

	/** The index to stop before, so that several runs can share the list, or null to go to its end. */
	static var to:Null<Int> = null;

	/** Run only the questions whose id starts with one of these, when given. */
	static var only:Null<Array<String>> = null;

	/** What `Inferred` wrote, when the program is to hold the library against that and to ask no questions. */
	static var types:Null<String> = null;

	/** Whether the program is to print what Haxe itself says to the twins, see `Disputed`, and to ask no questions. */
	static var isWitness:Bool = false;

	/** What the library reported while the current question ran. */
	static var said:Array<Diagnostic> = [];

	/** The modules the current question gave to the compiler that stayed interpreted, each as `path: reason`. */
	static var left:Array<String> = [];

	public static function main():Void {
		options(Shell.args());

		// The eval column is run by the compiler, which takes no arguments for the program it runs.
		var passed:Null<String> = Shell.env('HXS_CONFORMANCE');
		if (passed != null)
			options(passed.split(' '));

		if (types != null)
			return new Inference(Shell.read(types)).run();

		Sink.listen(function(d:Diagnostic):Void said.push(d));
		Config.preprocessorValues.set(Grids.SCRIPT, '1');
		Fresh.start();

		var list:Array<Question> = Conformance.questions();
		if (isWitness)
			return witness(list);

		if (rows && from == 0)
			for (i in 0...list.length)
				if (list[i].borrowed && Conformance.asks(list[i], TARGET, !interpretOnly, FORM))
					Shell.line('#list\t' + i + '\t' + list[i].id);

		for (i in from...(to == null || to > list.length ? list.length : to)) {
			#if cpp
			if (i % 500 == 0)
				Sys.stderr().writeString('question $i: ${Math.round(cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_RESERVED) / 1048576)} MB reserved\n');
			#end
			if (Conformance.asks(list[i], TARGET, !interpretOnly, FORM) && (only == null || only.exists(start -> list[i].id.startsWith(start))))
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
				case '--after-others':
					isAfterOthers = true;
				case '--with':
					on = args[++i].split(',');
				case '--nojit':
					#if (hxscript_cppia || hxscript_hl)
					Compiler.jit = false;
					#end
				case '--types':
					types = args[++i];
				case '--haxe':
					isWitness = true;
				case '--from':
					from = Std.parseInt(args[++i]);
				case '--to':
					to = Std.parseInt(args[++i]);
				case '--only':
					only = args.slice(++i).join(' ').split(' ;; ');
					return;
				case _:
			}

			i++;
		}
	}

	/** Prints each line Haxe itself says in each function of a twin, after the name of that. */
	static function witness(list:Array<Question>):Void {
		var told:Map<String, Bool> = [];

		for (i in 0...list.length) {
			var id:String = functionOf(list[i]);
			if (list[i].haxe == null || list[i].isDecoy == true || told.exists(id))
				continue;

			told.set(id, true);
			for (line in heard(list[i].haxe, i).said)
				Shell.line('#said\t$id\t${Shell.flat(line)}');
		}

		Shell.line('#done\t' + list.length);
	}

	/** @return The function of a twin that a question asks, as `Disputed` names it. */
	static function functionOf(question:Question):String {
		return question.entry == null ? '' : question.entry.substr('world.'.length) + '.' + question.method;
	}

	/** Answers one question. One without a module gets no answer, which is what it is there for. */
	static function ask(index:Int, question:Question):Void {
		if (question.modules.length == 0)
			return;

		if (rows)
			Shell.line('#ask\t' + index + '\t' + question.id);

		said = [];
		left = [];
		if (!isAfterOthers)
			Fresh.start(on);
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
			say(index, question, 'threw', 'interp', 'threw ' + (message.startsWith(named) ? message.substr(named.length) : message));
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
			left = interpreted(env, offered, Compiler.compile(env, offered), isFirst);
			if (left.length > 0)
				status = 'refused';

			#if (hxscript_cppia || hxscript_hl)
			var native:Null<Dynamic> = Compiler.substitute(path);
			if (native != null)
				fn = Reflect.field(native, question.method);
			#end

			if (fn != null)
				via = Jit.runs() ? 'jit' : 'class';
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
			var haxe:Heard = heard(question.haxe, index);
			var again:Heard = heard(question.haxe, index);
			var disputed:Null<Map<Int, String>> = question.disputed ?? (FORM == 'hlvm' ? null : Disputed.of(functionOf(question)));
			say(index, question, status, via, Say.compare(heard(() -> Reflect.callMethod(null, fn, []), index), haxe, again, disputed));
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

	/**
	 * @param env The world.
	 * @param offered The modules of it the compiler was given.
	 * @param report What it says about them.
	 * @param isFirst Whether the world was started before. A module of which there are objects by then stays interpreted.
	 * @return The modules of them that are not compiled, each as `path: reason`.
	 */
	static function interpreted(env:Environment, offered:Array<Module>, report:Report, isFirst:Bool):Array<String> {
		var reasons:Array<Skip> = report.skipped.concat(report.failed);
		var out:Array<String> = [];

		for (module in offered) {
			var why:Null<Skip> = reasons.find(skip -> skip.path == module.path);

			if (why == null) {
				if (#if (hxscript_cppia || hxscript_hl) Lambda.exists(module.types, type -> type is ScriptedClass && !env.isCompiled(type.path)) #else true #end)
					out.push('${module.path}: nothing says why');
				continue;
			}

			reasons.remove(why);
			if (!isFirst || why.reason.indexOf(' was made before it could be compiled') < 0)
				out.push('${module.path}: ${why.reason}');
		}

		return out;
	}

	/** @return What a twin says when it runs, and the error it ends with. */
	static function heard(run:Void->Void, index:Int):Heard {
		var error:Null<String> = null;

		Fixtures.reset();
		Say.all();

		try {
			run();
		} catch (e:Dynamic) {
			error = unmoved(Std.string(e), index);
		}

		return {said: [for (line in Say.all()) unmoved(line, index)], error: error};
	}

	/** @return What one half of a twin said, with the same package whichever half it was. */
	static function unmoved(line:String, index:Int):String {
		return Conformance.plain(line, index).replace('twins.', 'world.');
	}

	static function say(index:Int, question:Question, status:String, via:String, value:String):Void {
		var reported:Null<Diagnostic> = said.find(d -> !KEPT.exists(start -> d.message.startsWith(start)));
		var note:String = reported == null ? '' : reported.message;
		var cells:Array<String> = [for (text in [value, note, left.join(' ;; ')]) Shell.flat(Conformance.plain(text, index))];

		if (rows)
			Shell.line([Std.string(index), question.id, status, via].concat(cells).join('\t'));
		else if (status == 'ok' && cells[0] == Shell.flat(question.want))
			Shell.line('  ok    ${question.id}');
		else
			Shell.line('  $status  ${question.id}\n        answers ${cells[0]}\n        wanted  ${question.want}'
				+ (cells[1] == '' ? '' : '\n        says    ${cells[1]}') + (cells[2] == '' ? '' : '\n        left    ${cells[2]}'));
	}
}
