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

package hxscript.compile;

import hxscript.Environment;
import hxscript.Module;
#if hxscript_cppia
import hxscript.cppia.Backend;
#elseif hxscript_hl
import hxscript.hl.Backend;
#end

/**
 * Compiles a whole world, and makes the result the thing that runs.
 *
 * Which backend does it is decided by what the build carries, and `Backend` above names whichever it
 * is, so everything here is written once rather than once per target.
 *
 * The shape of compiling a world lives here: refuse when there is no backend, offer every module
 * unless told otherwise, time the work, and report. What differs per target is one call in the
 * middle.
 */
class Compiler {
	/** Whether this build can compile at all. */
	public static var available(get, never):Bool;

	/** @return Whether a backend for this target is in this build. */
	static function get_available():Bool {
		#if (hxscript_cppia || hxscript_hl)
		return Backend.available;
		#else
		return false;
		#end
	}

	/**
	 * Why nothing can be compiled, for a host that wants to say so rather than only act on it.
	 *
	 * Everything here is knowable from `available` plus which target this is; the point is that a
	 * host should not have to know which target this is.
	 *
	 * @return One sentence naming what is wrong and what would fix it, or null when nothing is.
	 */
	public static function unavailable():Null<String> {
		#if (hxscript_cppia || hxscript_hl)
		return Backend.unavailable();
		#elseif hl
		return 'this build carries no compiler; add -D hxscript_hl on HashLink';
		#else
		return 'this build carries no compiler; add -D hxscript_cppia on hxcpp';
		#end
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * Types a script may name without importing them, as full paths.
	 *
	 * Configuration lives here rather than on a backend so a host sets it the same way whichever
	 * one it was built with.
	 */
	public static var ambient(get, set):Array<String>;

	static function get_ambient():Array<String> {
		return Backend.ambient;
	}

	static function set_ambient(v:Array<String>):Array<String> {
		return Backend.ambient = v;
	}

	/** Bare names the host answers with a static of its own, written `name=owner.path::field`. */
	public static var statics(get, set):Array<String>;

	static function get_statics():Array<String> {
		return Backend.statics;
	}

	static function set_statics(v:Array<String>):Array<String> {
		return Backend.statics = v;
	}

	/**
	 * Whether a bare name the world holds compiles to a lookup rather than refusing its module.
	 *
	 * On. A host binds values into scripts through `Environment.variables`, `Module.variables`,
	 * `Config.globalVariables`, `Config.globalStatics`, or an `Interp` of its own overriding
	 * `resolve`; all five reach compiled code, and the fastest spelling each one can have is the one
	 * it gets. Nothing has to be registered twice for that to happen.
	 *
	 * Turn it off to have such a name reported as an unresolved identifier and its module left
	 * interpreted, which is what happened before and what a host tuning for speed may prefer to be
	 * told about.
	 */
	public static var globals(get, set):Bool;

	static function get_globals():Bool {
		return Backend.globals;
	}

	static function set_globals(v:Bool):Bool {
		return Backend.globals = v;
	}

	#if hxscript_cppia
	/**
	 * Bare names the host binds, each written `name` or `name:Type`.
	 *
	 * A name bound before the compile needs no entry: what it holds then is what decides how it is
	 * read. This is for the three cases that cannot decide themselves: a name bound afterwards, one
	 * holding null, and one whose type the host means to change. It is also how `name:Dynamic` keeps a
	 * name untyped on purpose. A pin here beats whatever the value says.
	 *
	 * hxcpp only for now. HashLink reads a bound name as the value it held when the module loaded,
	 * which is decided by the value rather than by a type, so there is nothing here for it to honour
	 * until it resolves them the same way.
	 */
	public static var globalNames(get, set):Array<String>;

	static function get_globalNames():Array<String> {
		return Backend.globalNames;
	}

	static function set_globalNames(v:Array<String>):Array<String> {
		return Backend.globalNames = v;
	}
	#end

	/**
	 * Whether to turn the target's JIT on before the first module loads.
	 *
	 * HashLink jits everything it loads, so this reads true there and setting it changes nothing.
	 */
	public static var jit(get, set):Bool;

	static function get_jit():Bool {
		return Backend.jit;
	}

	static function set_jit(v:Bool):Bool {
		return Backend.jit = v;
	}

	/**
	 * @param path A scripted class path.
	 * @return Whether it has a compiled form.
	 */
	public static function isCompiled(path:String):Bool {
		return Backend.isCompiled(path);
	}

	/**
	 * @param path A scripted class path.
	 * @return The class that stands in for it, or null when the scripted one is what runs.
	 *
	 * Both backends replace a class outright, so what a host must reach afterwards is the
	 * replacement. Asking is still what a host should do rather than assuming: a class the emitter
	 * refused is one the interpreter still runs, and that answers null.
	 */
	public static function substitute(path:String):Dynamic {
		return Backend.substitute(path);
	}

	/**
	 * Forgets every class compiled so far, so the next compile starts from source.
	 *
	 * A backend remembers what it has built, by scripted path, for as long as the process lives, and
	 * that is right for a host that keeps one world: a module offered twice need not be compiled
	 * twice. It is wrong the moment a host builds a NEW world from files it has re-read, which is what
	 * every reload and every project switch is. The paths are the same, so the old classes are bound
	 * into the new world and the modules that were not compiled last time are refused against them
	 * with `compiled elsewhere`, each refusal taking its dependents with it. A project that compiled
	 * whole on the first run compiles less of itself on every run after.
	 *
	 * So a host that re-reads its scripts calls this first. Anything already running keeps the classes
	 * it holds; this only decides what the next compile is offered.
	 */
	public static function reset():Void {
		Backend.reset();
		hxscript.runtime.Border.reset();
	}

	/** Lets the scripts of a world name a type without importing it, which the host has told the compiler and not the interpreters. */
	static function offer(env:Environment, path:String):Void {
		for (module in env.modules) {
			if (module.interp == null)
				continue;

			module.interp.offer(path);
			for (type in module.types)
				if (type is hxscript.types.ScriptedClass)
					@:privateAccess (cast type : hxscript.types.ScriptedClass).interp.offer(path);
		}
	}

	/**
	 * Compiles what it can of a world and binds the results into it.
	 *
	 * @param env The world. Its `compiled` map and `substituting` flag are set by the backend.
	 * @param modules Which of its modules to offer, or null for all of them. Offering them together
	 *        matters: they are declared before any is emitted, so they may refer to each other.
	 * @return What compiled, what did not and why, and how long it took.
	 */
	public static function compile(env:Environment, ?modules:Array<Module>):Report {
		var report:Report = Report.empty();

		if (env == null || !Backend.available)
			return report;

		if (!Lambda.exists(env.modules, module -> module.started || module.starting))
			env.start();

		if (modules == null) {
			modules = [];
			for (module in env.modules)
				modules.push(module);
		}

		for (path in ambient)
			if (!hxscript.Config.globalImports.exists(path))
				offer(env, path);

		var started:Float = haxe.Timer.stamp();
		#if hxscript_cppia
		var unbridged:Unbridged = new Unbridged(env, modules);
		#end
		Backend.run(env, modules, report);
		#if hxscript_cppia
		unbridged.finish();
		#end
		report.ms = (haxe.Timer.stamp() - started) * 1000;

		report.substituting = Backend.substituting(env, report);
		if (report.compiled.length > 0)
			hxscript.types.Renewal.run(env);
		return report;
	}
	#else

	/**
	 * Does nothing: this build has no compiler. Present so a host need not guard its own call.
	 *
	 * @param env Unused.
	 * @param modules Unused.
	 * @return An empty report.
	 */
	public static function compile(env:Environment, ?modules:Array<Module>):Report {
		return Report.empty();
	}

	/** Does nothing: this build has no compiler, so nothing has been built to forget. */
	public static function reset():Void {}
	#end
}
