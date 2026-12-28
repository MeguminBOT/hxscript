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
import hxscript.compile.Unsupported;
import hxscript.Environment;
import hxscript.Module;
import hxscript.error.Sink;
import haxe.ds.StringMap;
import hxscript.compile.Unit;
import hxscript.compile.Result;
import hxscript.compile.Skip;
import hxscript.syntax.Expr;
#if hxscript_cppia
import hxscript.compile.Batch;
import hxscript.compile.World;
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
	 * Dotted paths of every type a module declares.
	 *
	 * @param decls The module's declarations.
	 * @return The class, interface and enum paths it defines.
	 */
	public static function declaredPaths(decls:Array<ModuleDecl>):Array<String> {
		var pack:String = '';
		var paths:Array<String> = [];

		for (decl in decls) {
			switch (decl.d) {
				case DPackage(path):
					pack = path.join('.');
				case DClass(c) | DInterface(c):
					paths.push(pack.length > 0 ? pack + '.' + c.name : c.name);
				case DAbstract(a):
					paths.push(pack.length > 0 ? pack + '.' + a.name : a.name);
				case DEnum(en):
					paths.push(pack.length > 0 ? pack + '.' + en.name : en.name);
				case _:
			}
		}

		return paths;
	}

	/**
	 * Members whose declared type is `Bool`, per class the module defines.
	 *
	 * @param decls The module's declarations.
	 * @return Class path to the set of its member names declared `Bool`, omitting classes with none.
	 */
	public static function booleans(decls:Array<ModuleDecl>):Map<String, Map<String, Bool>> {
		var pack:String = '';
		var found:Map<String, Map<String, Bool>> = [];

		for (decl in decls) {
			switch (decl.d) {
				case DPackage(path):
					pack = path.join('.');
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
						found.set(pack.length > 0 ? pack + '.' + c.name : c.name, members);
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

	/**
	 * What tells a module apart inside a batch: its path when the host gave one, since two packages
	 * may each have a `Main`, and its name otherwise. The name is still what a report shows.
	 *
	 * @param input The module.
	 * @return Its identity in the batch.
	 */
	static inline function moduleId(input:Unit):String {
		return input.key != null ? input.key : input.name;
	}

	#end

	/**
	 * Compiles as many of the given modules as it can.
	 *
	 * One that is given by its declarations alone starts in a world of its own first, with the others that are, which
	 * works out the first values of its statics once before its bytecode does.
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
		return assemble(inputs, external ?? [], statics ?? [], home);
		#else
		var skipped:Array<Skip> = [];
		for (input in inputs)
			skipped.push({name: input.name, reason: 'built without -D hxscript_cppia'});
		return {bytes: null, compiled: [], skipped: skipped};
		#end
	}

	#if hxscript_cppia
	/**
	 * Makes modules of declarations that come without one, and starts them in a world.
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
		env.start();
		for (path in offered)
			hxscript.Config.globalImports.remove(path);

		for (unit in housed)
			unit.skip ??= startFailure(unit.module);
		return housed;
	}

	/** @return Whether a unit is an abstract of the standard library that others use. */
	static inline function isLibrary(input:Unit):Bool {
		return input.module == null;
	}

	/**
	 * Compiles modules that have started, by what `compile.Lower` makes of them.
	 *
	 * What one module is written like depends on the others, and one that cannot be written takes along those that name
	 * its types, so this starts over without them until everything that is left can be written.
	 *
	 * @param inputs The modules.
	 * @param external The script types they may name that are not among them.
	 * @param statics Bare names the host answers with a static of its own.
	 * @param home The world of the modules that were given by their declarations, which gets their classes once the host
	 *        has loaded the bytecode, or null when there are none.
	 * @return The bytecode, and which modules are in it.
	 */
	static function assemble(inputs:Array<Unit>, external:Array<String>, statics:Array<String>, home:Null<Environment>):Result {
		var skipped:Array<Skip> = [];
		var ready:Array<Unit> = [];
		var missing:Map<String, String> = [for (path in external) path => null];
		var world:Null<Environment> = inputs.length == 0 ? null : inputs[0].module.interp.environment;

		function leave(name:String, decls:Array<ModuleDecl>, why:Skip, isShown:Bool):Void {
			for (path in declaredPaths(decls))
				missing.set(path, why.reason);
			if (isShown)
				skipped.push(why);
		}

		var batch:Batch = new Batch([for (input in inputs) input.skip == null ? input.module : null],
			{statics: statics, names: globalNames, isAsked: globals});
		for (i => input in inputs) {
			var made:Ready = batch.ready[i];
			if (made.decls != null)
				ready.push({name: input.name, decls: made.decls, scope: input.scope, key: input.key, module: input.module});
			else
				leave(input.name, input.decls, made.reason == null ? {name: input.name, reason: input.skip} : Skip.from(input.name, made.reason), true);
		}

		for (path => made in batch.library) {
			var name:String = World.LIBRARY.join('.') + '.' + path;
			if (made.decls != null)
				ready.push({name: name, decls: made.decls, key: name});
			else
				missing.set(name, made.reason.reason);
		}

		while (Lambda.exists(ready, input -> !isLibrary(input))) {
			var apart:Array<Module> = interpreted(world, ready);
			var extended:Map<String, String> = extendedBy(apart);
			var layout:Layout = new Layout([for (input in ready) input.decls], [for (module in apart) module.decls]);
			var assembler:Assembler = new Assembler(layout, missing, globalNames);
			assembler.echoTarget = echoTarget;

			var kept:Array<Unit> = [];
			for (input in ready) {
				var failure:Null<Skip> = null;
				for (path in declaredPaths(input.decls))
					if (extended.exists(path))
						failure = {name: input.name, reason: '${extended.get(path)}, which is interpreted, extends $path'};

				if (failure == null)
					failure = written(assembler, input);
				if (failure == null)
					kept.push(input);
				else
					leave(input.name, input.decls, failure, !isLibrary(input));
			}

			if (kept.length < ready.length) {
				ready = kept;
				continue;
			}

			if (assembler.echoed != null)
				echoed = assembler.echoed;
			if (home != null)
				assembler.awaited = expect([for (input in ready) if (!isLibrary(input) && input.module.interp.environment == home) input.module], home);
			return {
				bytes: assembler.finish(),
				compiled: [for (input in ready) moduleId(input)],
				skipped: skipped,
				globals: assembler.globalUses,
				mentioning: () -> [for (input in ready) moduleId(input) => mentioned(new Assembler(layout, missing, globalNames), input)]
			};
		}

		return {bytes: null, compiled: [], skipped: skipped};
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
			for (path in declaredPaths(module.decls))
				paths.set(path, path);
			if (module.moduleFields != null)
				paths.set(module.moduleFields.path, World.pathOf(module.moduleFields));
			bindGlobals(module, env);
		}
		return hxscript.runtime.Compiled.await(env, paths);
	}

	/** @return Why a module cannot be written, or null once it is. */
	static function written(assembler:Assembler, input:Unit):Null<Skip> {
		try {
			assembler.emit(input.decls, moduleId(input), input.scope);
			return null;
		} catch (e:Unsupported) {
			return Skip.from(input.name, e);
		} catch (e:Dynamic) {
			return {name: input.name, reason: 'the compiler failed on it: ' + Std.string(e)};
		}
	}

	/** @return The strings and types a module writes. */
	static function mentioned(assembler:Assembler, input:Unit):Array<String> {
		written(assembler, input);
		return assembler.mentions();
	}

	/**
	 * @param world A world.
	 * @param ready What is about to be compiled.
	 * @return The modules of the world that are neither among that nor compiled already.
	 */
	static function interpreted(world:Null<Environment>, ready:Array<Unit>):Array<Module> {
		if (world == null)
			return [];
		return [
			for (module in world.modules)
				if (module.decls != null && !Lambda.exists(ready, input -> input.module == module)
					&& !Lambda.exists(declaredPaths(module.decls), path -> world.compiled.exists(path)))
					module
		];
	}

	/** @return The script classes that classes of these modules extend, each with the path of one that does. */
	static function extendedBy(modules:Array<Module>):Map<String, String> {
		var found:Map<String, String> = [];
		for (module in modules)
			for (type in module.types)
				if (type is hxscript.types.ScriptedClass && !type.failed) {
					var above:Dynamic = (cast type : hxscript.types.ScriptedClass).extending;
					if (above is hxscript.types.ScriptedClass)
						found.set((cast above : hxscript.types.ScriptedClass).path, type.path);
				}
		return found;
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

	/** Every class compiled so far, by scripted path, across every world. */
	static var built:StringMap<Class<Dynamic>> = new StringMap();

	/** Why each module was left interpreted, by module name. */
	static var refused:StringMap<String> = new StringMap();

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
		var fresh:Array<Module> = [];

		for (module in modules) {
			if (module == null || module.decls == null)
				continue;

			if (bind(module, env)) {
				for (path in declaredPaths(module.decls))
					report.compiled.push(path);

				continue;
			}

			fresh.push(module);
		}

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
		env.substituting = anyBound(env);
		return env.substituting;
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

		var inputs:Array<Unit> = [
			for (module in group)
				{
					name: module.name,
					decls: module.decls,
					scope: module.interp,
					key: module.path,
					module: module,
					skip: startFailure(module)
				}
		];

		var result:Result = compile(inputs, ambient, outside(group, env), statics);

		if (result.bytes == null) {
			collect(result, report);
			return;
		}

		var fault:String = load(result, group, env, report);

		if (fault == null) {
			report.bytes += result.bytes.length;
			collect(result, report);
			return;
		}

		if (whole && retryWithoutJit(result, group, env, report))
			return;

		if (group.length > 1 && narrowOnFailure && leaveOut(group, result, fault, env, report))
			return;

		if (group.length == 1 || !narrowOnFailure) {
			for (module in group)
				rejected(module.name, fault, group.length > 1);

			for (module in group)
				report.failed.push({name: module.name, reason: fault});

			return;
		}

		var mid:Int = group.length >> 1;
		batch(group.slice(0, mid), env, report, false);
		batch(group.slice(mid), env, report, false);
	}

	/**
	 * Why a module is not worth writing: one of its statics threw when it started. Compiled, it would
	 * run that initialiser again as it boots, and the throw would be the loader refusing its whole
	 * batch, which is then split until the module is alone, leaving the halves unable to name each
	 * other's classes.
	 *
	 * @param module The module.
	 * @return The reason, or null.
	 */
	static function startFailure(module:Module):Null<String> {
		for (type in module.types) {
			if (!(type is hxscript.types.ScriptedClass))
				continue;

			var failure:Null<String> = (cast type : hxscript.types.ScriptedClass).staticFailure;
			if (failure != null)
				return 'a static initialiser threw when the module started (' + failure + ')';
		}

		return null;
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
			var inputs:Array<Unit> = [
				for (module in rest)
					{
						name: module.name,
						decls: module.decls,
						scope: module.interp,
						key: module.path,
						module: module,
						skip: startFailure(module)
					}
			];

			var attempt:Result = compile(inputs, ambient, outside(rest, env), statics);
			if (attempt.bytes == null || load(attempt, rest, env, report) != null)
				continue;

			report.bytes += attempt.bytes.length;
			collect(attempt, report);
			rejected(culprit.name, fault, false);
			report.failed.push({name: culprit.name, reason: fault});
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
		collect(result, report);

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

		/**
		 * Before the boot, not after. Booting is what runs a static's initialiser, and one reading a
		 * host-bound name asks for it right then: bound afterwards, that read went to whichever world
		 * held the module last, which for a reloaded module is the previous one.
		 */
		for (module in offered) {
			if (result.compiled.indexOf(module.path) >= 0)
				bindGlobals(module, env);
		}

		/** The first values of its statics are worked out in a world that has these classes already. */
		var were:Map<String, Class<Dynamic>> = env.compiled.copy();
		var stood:Bool = env.substituting;
		var made:Map<String, Class<Dynamic>> = [];
		var named:Array<String> = [];
		for (module in offered) {
			if (result.compiled.indexOf(module.path) < 0)
				continue;

			for (path in declaredPaths(module.decls)) {
				var cls:Class<Dynamic> = loaded.resolveClass(path);
				if (cls == null)
					continue;

				made.set(path, cls);
				named.push(path);
			}

			var fields:Null<hxscript.types.ScriptedClass> = module.moduleFields;
			var cls:Null<Class<Dynamic>> = fields == null ? null : loaded.resolveClass(World.pathOf(fields));
			if (cls != null)
				made.set(fields.path, cls);
		}

		for (path => cls in made)
			env.compiled.set(path, cls);
		env.substituting = true;

		var fault:Null<String> = null;
		try {
			loaded.boot();
		} catch (e:haxe.Exception) {
			fault = e.message;
		} catch (e:Dynamic) {
			fault = Std.string(e);
		}

		if (fault != null) {
			env.compiled = were;
			env.substituting = stood;
			return fault;
		}

		for (path => cls in made)
			built.set(path, cls);
		for (path in named)
			report.compiled.push(path);
		return null;
	}

	/**
	 * Records why the loader would not take a module, and says so.
	 *
	 * @param name The module's name.
	 * @param fault The loader's complaint.
	 * @param shared Whether the fault was still shared by several modules when it was given up on,
	 *        in which case it names a group rather than a culprit.
	 */
	static function rejected(name:String, fault:String, shared:Bool):Void {
		refused.set(name, fault);

		Sink.report({phase: PLoad,
			message: 'the bytecode loader refused $name: $fault',
			hint: shared ? 'Reported against every module in the batch, because narrowing was off. Set\n' +
			'Compiler.narrowOnFailure to true to find which one it is.' : 'The module is left interpreted and everything else still runs. The loader names the fault\n'
			+ 'and nothing inside the module, so the construct has to be found by elimination: an\n'
			+ 'assignment or increment through a chain of fields is the usual cause of a Set or\n'
			+ 'increment complaint, and a link complaint means a class this module names is neither in\n'
			+ 'the batch nor a host class.',
			fatal: false
		});
	}

	/**
	 * Moves an attempt's emitter refusals into the report and reports them once.
	 *
	 * Only called for an attempt that got as far as loading, or that produced nothing at all. A batch
	 * that was split has its refusals recounted by its halves, and keeping the parent's would report
	 * each of them twice.
	 *
	 * @param result The attempt.
	 * @param report The report being filled.
	 */
	static function collect(result:Result, report:Report):Void {
		for (entry in result.skipped) {
			refused.set(entry.name, entry.reason);
			report.skipped.push(entry);

			Sink.report({
				phase: PEmit,
				message: 'left interpreted: ' + entry.reason,
				origin: entry.origin,
				line: entry.line,
				excerpt: entry.origin == null
				|| entry.line <= 0 ? null : hxscript.error.Sources.line(entry.origin, entry.line),
				hint: 'A construct with no bytecode spelling is a normal outcome, not a failure: the module\n' +
				'keeps running interpreted and everything else still compiles.',
				fatal: false
			});
		}

		for (use in result.globals) {
			report.globals.push(use);

			#if hxscript_verbose
			if (use.spelling != 'Dynamic')
				continue;

			Sink.report({phase: PEmit,
				message: use.module + ' reads ' + use.name + ' as Dynamic, because nothing said what it holds',
				hint: 'The name compiles and answers what an interpreted read answers; this is only about\n'
				+ 'speed. A value with a real home is read from it instead: mark the static @:scriptStatic\n'
				+ 'and call Expose.apply(), or add it to Compiler.statics. Where it has no home, naming its\n'
				+ 'type in Compiler.globalNames as `'
				+ use.name
				+ ':Type` reads it into a register of that type.',
				fatal: false
			});
			#end
		}
	}

	/**
	 * The scripted classes a batch must not link directly to.
	 *
	 * @param group The modules being offered.
	 * @param env The world they belong to.
	 * @return The paths to treat as external.
	 */
	static function outside(group:Array<Module>, env:Environment):Array<String> {
		var out:Array<String> = [];
		for (path in built.keys())
			out.push(path);

		var mine:Map<String, Bool> = new Map();
		for (module in group)
			for (path in declaredPaths(module.decls))
				mine.set(path, true);

		for (module in env.modules) {
			if (module == null || module.decls == null)
				continue;

			for (path in declaredPaths(module.decls)) {
				if (!mine.exists(path) && out.indexOf(path) < 0)
					out.push(path);
			}
		}

		return out;
	}

	/**
	 * Hands a world the classes of a module that was compiled for an earlier one.
	 *
	 * @param module The module to check.
	 * @param env The world to bind into.
	 * @return Whether every class it declares was already compiled, and so needs no second pass.
	 */
	static function bind(module:Module, env:Environment):Bool {
		var paths:Array<String> = declaredPaths(module.decls);
		if (paths.length == 0)
			return false;

		for (path in paths) {
			if (!built.exists(path))
				return false;
		}

		for (path in paths)
			env.compiled.set(path, built.get(path));
		if (module.moduleFields != null && built.exists(module.moduleFields.path))
			env.compiled.set(module.moduleFields.path, built.get(module.moduleFields.path));

		/**
		 * Pointed at THIS world's interpreters, not the ones it was compiled for. A compiled class
		 * lives as long as the process and is handed to every world that asks for it, so the globals
		 * it reads have to follow the world now holding it rather than the one that built it.
		 */
		bindGlobals(module, env);

		return true;
	}

	/**
	 * Points a module's compiled classes at the interpreters their host-bound names live in.
	 *
	 * One per class rather than one per module, because a scripted class runs on an interpreter of its
	 * own: it is seeded with a copy of the module's names rather than sharing them, so resolving a
	 * compiled class's globals against the module would answer with a value that a write through the
	 * class never reached.
	 *
	 * @param module The module.
	 * @param env The world holding its types.
	 */
	static function bindGlobals(module:Module, env:Environment):Void {
		for (path in declaredPaths(module.decls)) {
			var declared:hxscript.types.IScriptedType = env.resolve(path);

			if (declared is hxscript.types.ScriptedAbstract)
				declared = (cast declared : hxscript.types.ScriptedAbstract).impl;
			if (declared is hxscript.types.ScriptedClass)
				hxscript.runtime.Globals.bind(path, @:privateAccess cast(declared, hxscript.types.ScriptedClass)
					.interp);
		}

		if (module.moduleFields != null)
			hxscript.runtime.Globals.bind(World.pathOf(module.moduleFields), @:privateAccess module.moduleFields.interp);
	}

	/**
	 * Whether anything in a world has a compiled form, which is when substitution has to be on.
	 *
	 * @param env The world to weigh.
	 * @return Whether any of its classes has a compiled form.
	 */
	static function anyBound(env:Environment):Bool {
		for (module in env.modules) {
			if (module.decls == null)
				continue;

			for (path in declaredPaths(module.decls)) {
				if (env.compiled.exists(path))
					return true;
			}
		}

		return false;
	}

	/**
	 * @param path A scripted class path.
	 * @return Whether it has a compiled form.
	 */
	public static function isCompiled(path:String):Bool {
		return built.exists(path);
	}

	/**
	 * @param path A scripted class path.
	 * @return Its compiled class, or null when it is interpreted.
	 */
	/** @return The class standing in for a scripted one, which on cppia is the compiled class. */
	public static function substitute(path:String):Dynamic {
		return isCompiled(path) ? resolve(path) : null;
	}

	public static function resolve(path:String):Class<Dynamic> {
		return built.get(path);
	}

	/**
	 * @param name A module name.
	 * @return Why it was left interpreted, or null when it compiled or was never offered.
	 */
	public static function reasonFor(name:String):Null<String> {
		return refused.get(name);
	}

	/**
	 * Forgets every class compiled so far, so the next call compiles from source again.
	 *
	 * For a host that reloads scripts from changed files. A world already holding these classes keeps
	 * them; this only decides what the next compile is offered.
	 */
	public static function reset():Void {
		built = new StringMap();
		refused = new StringMap();
	}
}
