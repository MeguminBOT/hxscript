/*
 * Copyright (c) 2026 MeguminBOT (hxScript)
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
 * DEALINGS IN THE SOFTWARE.
 */

package hxscript.cppia;

import hxscript.compile.Report;
import hxscript.Environment;
import hxscript.Module;
import hxscript.error.Sink;
import hxscript.compile.Unit;
import hxscript.compile.Result;
import hxscript.compile.Skip;
import hxscript.syntax.Expr;
#if hxscript_cppia
import hxscript.compile.Assembly;
import hxscript.compile.Built;
import hxscript.compile.Step;
import hxscript.compile.World;
import hxscript.types.TypeTools;
#end

/**
 * Compiles hxscript modules to cppia bytecode, which hxcpp loads and JIT-compiles at runtime.
 */
class Backend {
	/** Names the helper compiled bodies call, so it is in the build. A name in bytecode is not a reference. */
	@:keep static var indexing:Class<Dynamic> = hxscript.runtime.Indexing;
	@:keep static var arrays:Class<Dynamic> = hxscript.cppia.Arrays;

	/** Names the host field reader and writer for the same reason. */
	@:keep static var fields:Class<Dynamic> = hxscript.runtime.Fields;

	/** Names the runtime raiser for the same reason. */
	@:keep static var raiser:Class<Dynamic> = hxscript.runtime.Raise;

	/** Names the host-bound name reader for the same reason. */
	@:keep static var globalReader:Class<Dynamic> = hxscript.runtime.Globals;

	/** Names everything else compiled code asks for the same reason. */
	@:keep static var helpers:Class<Dynamic> = hxscript.runtime.Compiled;

	/** Whether this build can compile at all. */
	public static var available(get, never):Bool;

	/** @return Whether this build carries the emitter, which `-D hxscript_cppia` decides. */
	static function get_available():Bool {
		#if hxscript_cppia
		return true;
		#else
		return false;
		#end
	}

	/**
	 * @return One sentence naming why this build cannot compile, or null when it can.
	 *
	 * Only ever a build-time answer here, where the emitter and everything it needs are in the
	 * binary or are not. A host asks rather than assuming, because another backend's answer may be a
	 * runtime one.
	 */
	public static function unavailable():Null<String> {
		#if hxscript_cppia
		return null;
		#else
		return 'this build carries no compiler; add -D hxscript_cppia, -D scriptable and -dce no';
		#end
	}

	#if hxscript_cppia
	/** `Class.method` to record readably while emitting, for inspecting what a hot method became. */
	public static var echoTarget:Null<String> = null;

	/** What `echoTarget` emitted, filled by the last `compile`. */
	public static var echoed:Null<String> = null;

	/**
	 * @param decls The declarations of a module.
	 * @return The paths of the types it declares.
	 */
	public static inline function declaredPaths(decls:Array<ModuleDecl>, ?name:String):Array<String> {
		return Assembly.declaredPaths(decls, name);
	}

	/**
	 * Members whose declared type is `Bool`, per class the module defines.
	 *
	 * @param decls The module's declarations.
	 * @return Class path to the set of its member names declared `Bool`, omitting classes with none.
	 */
	public static function booleans(decls:Array<ModuleDecl>, ?name:String):Map<String, Map<String, Bool>> {
		var pack:Array<String> = [];
		var found:Map<String, Map<String, Bool>> = [];

		for (decl in decls) {
			switch (decl.d) {
				case DPackage(path):
					pack = path;
				case DClass(c) | DInterface(c):
					var members:Map<String, Bool> = [];

					for (field in c.fields) {
						var declared:Null<CType> = switch (field.kind) {
							case KVar(v): v.type;
							case KFunction(fn): fn.ret;
						};

						if (isBool(declared))
							members.set(field.name, true);
					}

					if (members.keys().hasNext())
						found.set(TypeTools.pathToString(c.name, c.isPrivate && name != null ? pack.concat(['_' + name]) : pack), members);
				case _:
			}
		}

		return found;
	}

	/**
	 * Whether a written type annotation is a boolean.
	 *
	 * `Null<Bool>` counts. It is emitted as `Dynamic`, which keeps the null apart from the false, but
	 * what fills it is still an integer slot, so a `true` returned from one arrives boxed as `1`.
	 * Restoring it is the same job and the null passes through untouched.
	 *
	 * @param t The annotation, or null when there was none.
	 * @return Whether it names `Bool` or a nullable one.
	 */
	public static function isBool(t:Null<CType>):Bool {
		if (t == null)
			return false;

		return switch (t) {
			case CTPath(['Bool'], _): true;
			case CTPath(['Null'], params): params != null && params.length == 1 && isBool(params[0]);
			case CTParent(inner) | CTOpt(inner) | CTNamed(_, inner): isBool(inner);
			case _: false;
		}
	}

	#end

	/**
	 * Compiles as many of the given modules as it can.
	 *
	 * One that is given by its declarations alone is set up in a world of its own first, with the others that are. The
	 * bytecode gives the statics their first values itself as the host loads it, in the order Haxe has for them.
	 *
	 * @param inputs The modules to compile.
	 * @param ambient Types the host makes available without an import.
	 * @param external Scripted classes the host has elsewhere but that are NOT in this batch. A
	 *        module naming one is left interpreted: cppia resolves a class either inside the module
	 *        being loaded or as a host class, and a scripted class in another module is neither, so
	 *        the reference would fail to link and take the batch down with it.
	 * @param statics Bare names the host answers with a static of its own, each written
	 *        `name=owner.path::field`. Compiled code has no interpreter to have them injected into,
	 *        so it reaches them where they really live.
	 * @return The compiled module, and which inputs were compiled or skipped.
	 */
	public static function compile(inputs:Array<Unit>, ?ambient:Array<String>, ?external:Array<String>,
			?statics:Array<String>):Result {
		#if hxscript_cppia
		var bare:Array<Unit> = [for (input in inputs) if (input.module == null) input];
		var home:Null<Environment> = bare.length == 0 ? null : new Environment();
		if (home != null) {
			var housed:Array<Unit> = house(bare, home, ambient ?? []);
			inputs = [for (input in inputs) input.module == null ? housed.shift() : input];
		}
		return assemble(inputs, external ?? [], statics ?? [], home, true);
		#else
		var skipped:Array<Skip> = [];
		for (input in inputs)
			skipped.push({name: input.name, reason: 'built without -D hxscript_cppia'});
		return {bytes: null, compiled: [], skipped: skipped};
		#end
	}

	#if hxscript_cppia
	/**
	 * Makes modules of declarations that come without one, and sets them up in a world.
	 *
	 * @param inputs The declarations.
	 * @param env The world.
	 * @param ambient Types they may name without an import.
	 * @return The same with their modules.
	 */
	static function house(inputs:Array<Unit>, env:Environment, ambient:Array<String>):Array<Unit> {
		var housed:Array<Unit> = [];
		for (input in inputs) {
			var pack:Array<String> = [];
			for (decl in input.decls)
				switch (decl.d) {
					case DPackage(path): pack = path;
					case _:
				}

			var module:Module = new Module('', input.name.substr(input.name.lastIndexOf('.') + 1), pack, input.name);
			module.load(input.decls);
			env.addModule(module);
			housed.push({name: input.name, decls: module.decls, scope: module.interp, key: input.key, module: module, skip: input.skip});
		}

		var offered:Array<String> = [for (path in ambient) if (!hxscript.Config.globalImports.exists(path) && hxscript.types.TypeCollection.main.fromPath(path) != null) path];
		for (path in offered)
			hxscript.Config.globalImports.set(path, INormal);
		env.starter.record(() -> env.start());
		for (path in offered)
			hxscript.Config.globalImports.remove(path);
		return housed;
	}

	/**
	 * Compiles modules that have started, by what `compile.Lower` makes of them.
	 *
	 * @param inputs The modules.
	 * @param external The script types they may name that are not among them.
	 * @param statics Bare names the host answers with a static of its own.
	 * @param home The world of the modules that were given by their declarations, which gets their classes once the host
	 *        has loaded the bytecode, or null when there are none.
	 * @param isApart Whether the bytecode gives the statics their first values itself as it is loaded.
	 * @return The bytecode, and which modules are in it.
	 */
	static function assemble(inputs:Array<Unit>, external:Array<String>, statics:Array<String>, home:Null<Environment>, isApart:Bool):Result {
		var layout:Layout = null;
		var emitter:Emitter = null;
		var missing:Map<String, Null<String>> = [];
		var settled:Settled = Assembly.settle(inputs, external, {statics: statics, names: globalNames, isAsked: globals, isApart: isApart}, (ready, apart, left) -> {
			missing = left;
			layout = new Layout([for (input in ready) input.decls], apart);
			emitter = new Emitter(layout, missing, globalNames);
			emitter.echoTarget = echoTarget;
			emitter.isApart = isApart;
			return input -> emitter.emit(input.decls, Assembly.idOf(input), input.scope);
		});

		var ready:Array<Unit> = settled.ready;
		if (ready.length == 0)
			return {bytes: null, compiled: [], skipped: settled.skipped};

		if (emitter.echoed != null)
			echoed = emitter.echoed;
		if (home != null)
			emitter.awaited = expect([for (input in ready) if (!Assembly.isLibrary(input) && input.module.interp.environment == home) input.module], home);
		var bytes:haxe.io.Bytes = emitter.finish();
		return {
			bytes: bytes,
			compiled: [for (input in ready) Assembly.idOf(input)],
			skipped: settled.skipped,
			globals: emitter.globalUses,
			steps: isApart ? null : emitter.steps,
			mentioning: () -> [for (input in ready) Assembly.idOf(input) => mentioned(new Emitter(layout, missing, globalNames), input)]
		};
	}

	/** @return The strings and types a module writes. */
	static function mentioned(emitter:Emitter, input:Unit):Array<String> {
		Assembly.attempt(input, one -> emitter.emit(one.decls, Assembly.idOf(one), one.scope));
		return emitter.mentions();
	}

	/**
	 * Lets a world wait for the classes of its modules, whose bytecode the host loads.
	 *
	 * @param modules The modules.
	 * @param env The world.
	 * @return The number by which the bytecode says that they are there.
	 */
	static function expect(modules:Array<Module>, env:Environment):Int {
		var paths:Map<String, String> = [];
		for (module in modules) {
			for (path in Assembly.pathsOf(module))
				paths.set(path, Built.loadedAs(path));
			if (module.moduleFields != null)
				paths.set(module.moduleFields.path, Built.loadedAs(World.pathOf(module.moduleFields)));
			Assembly.bindGlobals(module, env);
		}
		return hxscript.runtime.Compiled.await(env, paths);
	}

	#end

	/**
	 * Whether to turn hxcpp's JIT on before the first module loads.
	 */
	public static var jit:Bool = true;

	/**
	 * Whether to split a batch the loader rejected, instead of giving up on all of it.
	 *
	 * On by default. The cost is extra compiles on a path that is already failing; the benefit is
	 * that one bad class costs one class rather than the whole world's speedup.
	 */
	public static var narrowOnFailure:Bool = true;

	/** Types a script may name without importing them, as full paths. */
	public static var ambient:Array<String> = [];

	/**
	 * Whether a bare name the world holds compiles to a lookup rather than refusing its module.
	 *
	 * On, because a host that binds a name the documented way should not have to bind it a second way
	 * to keep its module compiled. Off restores the older behaviour, where such a name is reported as
	 * an unresolved identifier and the module is left interpreted, for a host that would rather be
	 * told than quietly take the slower spelling.
	 */
	public static var globals:Bool = true;

	/**
	 * Bare names the host binds, each `name` or `name:Type`.
	 *
	 * Only needed where reading the bound value cannot answer: a name bound after this compile, one
	 * holding null, and one whose type the host means to change. `name:Dynamic` keeps a name untyped
	 * on purpose.
	 */
	public static var globalNames:Array<String> = [];

	/**
	 * Bare names the host answers with a static of its own, each written `name=owner.path::field`.
	 *
	 * The direct replacement for a preset variable. Anything handed to scripts through `Config` is
	 * injected into an interpreter, and compiled code does not have one, so a name that resolved
	 * fine interpreted has to be told where it really lives.
	 */
	public static var statics:Array<String> = [];

	/** Whether the JIT has been switched on. It is process-wide, so this happens at most once. */
	static var jitStarted:Bool = false;

	/** Whether the JIT has already been given up on, so the retry is attempted at most once. */
	static var jitDropped:Bool = false;

	/**
	 * Does this backend's share of compiling a world.
	 *
	 * `Compiler` owns the shape every backend follows, and calls this for the part only cppia knows
	 * how to do.
	 *
	 * Offering the modules together matters: they are declared before any is emitted, so they may
	 * refer to each other, and a class split into its own batch can no longer see the ones it was
	 * written beside.
	 *
	 * @param env The world. Its `compiled` map is set here.
	 * @param modules The modules being offered.
	 * @param report Filled with what happened.
	 */
	public static function run(env:Environment, modules:Array<Module>, report:Report):Void {
		var fresh:Array<Module> = Built.fresh(modules, env, report);
		if (fresh.length == 0)
			return;

		if (jit && !jitStarted) {
			jitStarted = true;
			cpp.cppia.Host.enableJit(true);
		}

		batch(fresh, env, report, true);
	}

	/**
	 * @param env The world. Its `substituting` flag is set here.
	 * @param report Unused: cppia answers from the world, because a class bound by an earlier call
	 *        still counts even when this one compiled nothing.
	 * @return Whether the world now reaches its scripted classes through their compiled form.
	 */
	public static function substituting(env:Environment, report:Report):Bool {
		return env.substituting = Built.isIn(env);
	}

	/**
	 * Compiles one group of modules together, splitting it if the loader will not take the result.
	 *
	 * @param group The modules to offer together.
	 * @param env The world to bind into.
	 * @param report The report being filled.
	 * @param whole Whether this is the original batch, which is the only place the JIT is worth
	 *        blaming: a fault that survives to a single module is the module's.
	 */
	static function batch(group:Array<Module>, env:Environment, report:Report, whole:Bool):Void {
		if (group.length == 0)
			return;

		var result:Result = assemble(Assembly.units(group), Built.outside(group, env), statics, null, false);

		if (result.bytes == null) {
			Built.collect(result, report);
			return;
		}

		var fault:String = load(result, group, env, report);

		if (fault == null) {
			report.bytes += result.bytes.length;
			Built.collect(result, report);
			return;
		}

		if (whole && retryWithoutJit(result, group, env, report))
			return;

		if (group.length > 1 && narrowOnFailure && leaveOut(group, result, fault, env, report))
			return;

		if (group.length == 1 || !narrowOnFailure) {
			for (module in group)
				rejected(module, fault, group.length > 1, report);

			return;
		}

		var mid:Int = group.length >> 1;
		batch(group.slice(0, mid), env, report, false);
		batch(group.slice(mid), env, report, false);
	}

	/** How many modules of a refused batch `leaveOut` tries at most before the batch is split. */
	static inline var leaveOutTries:Int = 3;

	/**
	 * Compiles a refused batch again without one module at a time, and keeps the first the loader takes.
	 *
	 * Split in halves instead, the batch loses its references across the cut: a half cannot name the
	 * other's classes, so its modules that use them are left interpreted as `compiled elsewhere`, though
	 * nothing is wrong with them. Without the culprit, the rest compiles as the one batch it was. A
	 * module that used the culprit is left interpreted with it, as it has to be.
	 *
	 * Only the modules that write a name the loader's complaint holds are tried, the most such names
	 * first and at most `leaveOutTries` of them, so a link failure, which names what did not link, is
	 * found by the first attempt, and a refusal that names no module costs no attempt at all. An
	 * attempt refused for a link fails before anything in it has started. When none of them loads, the
	 * batch is split as before.
	 *
	 * @param group The refused batch.
	 * @param result What it compiled to.
	 * @param fault The loader's complaint.
	 * @param env The world to bind into.
	 * @param report The report being filled.
	 * @return Whether a batch without one module loaded.
	 */
	static function leaveOut(group:Array<Module>, result:Result, fault:String, env:Environment, report:Report):Bool {
		for (culprit in suspects(group, result, fault)) {
			var rest:Array<Module> = [for (module in group) if (module != culprit) module];
			var attempt:Result = assemble(Assembly.units(rest), Built.outside(rest, env), statics, null, false);
			if (attempt.bytes == null || load(attempt, rest, env, report) != null)
				continue;

			report.bytes += attempt.bytes.length;
			Built.collect(attempt, report);
			rejected(culprit, fault, false, report);
			return true;
		}

		return false;
	}

	/**
	 * The modules of a refused batch that write a name the loader's complaint holds, those that write
	 * the most such names first, at most `leaveOutTries` of them.
	 *
	 * A name counts when the complaint has it whole, between characters no name has, so a short string
	 * a module happens to write does not count for being part of a longer word.
	 *
	 * @param group The refused batch.
	 * @param result What it compiled to, with what each module writes.
	 * @param fault The loader's complaint.
	 * @return The modules to leave out, in the order to try them.
	 */
	static function suspects(group:Array<Module>, result:Result, fault:String):Array<Module> {
		var scored:Array<{module:Module, score:Int, at:Int}> = [];
		var mentions:Map<String, Array<String>> = result.mentioning();

		for (i in 0...group.length) {
			var module:Module = group[i];
			if (result.compiled.indexOf(module.path) < 0)
				continue;

			var score:Int = 0;
			var names:Null<Array<String>> = mentions.get(module.path);
			if (names != null)
				for (name in names)
					if (named(fault, name))
						score++;

			if (score > 0)
				scored.push({module: module, score: score, at: i});
		}

		scored.sort(function(a, b) return a.score != b.score ? b.score - a.score : a.at - b.at);
		return [for (i in 0...(scored.length < leaveOutTries ? scored.length : leaveOutTries)) scored[i].module];
	}

	/** Whether a complaint holds a name whole, between characters that are no part of a name. */
	static function named(fault:String, name:String):Bool {
		if (name.length < 3)
			return false;

		var at:Int = fault.indexOf(name);
		while (at >= 0) {
			var before:String = at == 0 ? '' : fault.charAt(at - 1);
			var after:String = fault.charAt(at + name.length);
			if (!nameChar(before) && !nameChar(after))
				return true;
			at = fault.indexOf(name, at + 1);
		}

		return false;
	}

	/** Whether a character can be part of an identifier. A dot separates names, so it is not one. */
	static function nameChar(c:String):Bool {
		if (c == '')
			return false;
		var code:Int = c.charCodeAt(0);
		return (code >= 'a'.code && code <= 'z'.code) || (code >= 'A'.code && code <= 'Z'.code)
			|| (code >= '0'.code && code <= '9'.code) || code == '_'.code;
	}

	/**
	 * Loads the same bytecode again with the JIT off, once per process.
	 *
	 * @param result The bytecode that was refused.
	 * @param group The modules it holds.
	 * @param env The world to bind into.
	 * @param report The report being filled.
	 * @return Whether the retry loaded.
	 */
	static function retryWithoutJit(result:Result, group:Array<Module>, env:Environment, report:Report):Bool {
		if (!jit || !jitStarted || jitDropped)
			return false;

		jitDropped = true;

		try {
			cpp.cppia.Host.enableJit(false);
		} catch (e:haxe.Exception) {
			return false;
		}

		if (load(result, group, env, report) != null) {
			/**
			 * Refused without the JIT too, so the JIT is not what the loader objected to, and it goes
			 * back on. Left off, every later batch of the process lost its speed over a fault that was
			 * a module's: a static initialiser that throws while the module boots is enough.
			 */
			try {
				cpp.cppia.Host.enableJit(true);
				jitDropped = false;
			} catch (e:haxe.Exception) {
				jit = false;
			}
			return false;
		}

		jit = false;
		Built.collect(result, report);

		Sink.report({
			phase: PJit,
			message: 'this batch loads without the hxcpp JIT and is refused with it on; the JIT is off for the rest of this process',
			hint: 'A JIT fault is cumulative rather than caused by one construct, so there is no module to\n' +
			'blame and nothing to fix in a script. Compiled code without the JIT is still much faster\n' +
			'than interpreted. Set Compiler.jit to false at startup to skip this retry entirely.',
			fatal: false
		});

		return true;
	}

	/**
	 * Loads a compiled batch and records every class it produced.
	 *
	 * @param result The compiled bytecode and what went into it.
	 * @param offered The modules that went into it.
	 * @param env The world to bind them into.
	 * @param report The report being filled.
	 * @return Null when it loaded, or the loader's complaint.
	 */
	static function load(result:Result, offered:Array<Module>, env:Environment, report:Report):Null<String> {
		var loaded:cpp.cppia.Module;

		try {
			loaded = cpp.cppia.Module.fromData(result.bytes.getData());
		} catch (e:haxe.Exception) {
			return e.message;
		} catch (e:Dynamic) {
			return Std.string(e);
		}

		return Built.install([for (module in offered) if (result.compiled.contains(module.path)) module], env, path -> loaded.resolveClass(Built.loadedAs(path)),
			function():Array<Step> {
				loaded.boot();
				return [
					for (step in result.steps)
						{path: step.path, name: step.name, run: Reflect.field(loaded.resolveClass(step.holder), step.fn)}
				];
			}, report);
	}

	/**
	 * Records why the loader would not take a module, and says so.
	 *
	 * @param module The module.
	 * @param fault The loader's complaint.
	 * @param shared Whether the fault was still shared by several modules when it was given up on,
	 *        in which case it names a group rather than a culprit.
	 * @param report The report being filled.
	 */
	static function rejected(module:Module, fault:String, shared:Bool, report:Report):Void {
		Built.reject(module, fault, shared ? 'Reported against every module in the batch, because narrowing was off. Set\n' +
			'Compiler.narrowOnFailure to true to find which one it is.' : 'The module is left interpreted and everything else still runs. The loader names the fault\n'
			+ 'and nothing inside the module, so the construct has to be found by elimination: an\n'
			+ 'assignment or increment through a chain of fields is the usual cause of a Set or\n'
			+ 'increment complaint, and a link complaint means a class this module names is neither in\n'
			+ 'the batch nor a host class.', report);
	}

	/**
	 * @param path A scripted class path.
	 * @return Whether it has a compiled form.
	 */
	public static function isCompiled(path:String):Bool {
		return Built.of(path) != null;
	}

	/** @return The class standing in for a scripted one, which on cppia is the compiled class. */
	public static inline function substitute(path:String):Dynamic {
		return Built.of(path);
	}

	/**
	 * @param path A scripted class path.
	 * @return Its compiled class, or null when it is interpreted.
	 */
	public static inline function resolve(path:String):Null<Class<Dynamic>> {
		return Built.of(path);
	}

	/**
	 * @param name A module's name or its path.
	 * @return Why it was left interpreted, or null when it compiled or was never offered.
	 */
	public static function reasonFor(name:String):Null<String> {
		return Built.reasonFor(name);
	}

	/**
	 * Forgets every class compiled so far, so the next call compiles from source again.
	 *
	 * For a host that reloads scripts from changed files. A world already holding these classes keeps
	 * them; this only decides what the next compile is offered.
	 */
	public static function reset():Void {
		Built.reset();
	}
}
