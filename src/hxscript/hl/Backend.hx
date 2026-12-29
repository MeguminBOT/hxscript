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

package hxscript.hl;

import hxscript.compile.Report;
#if hxscript_hl
import hxscript.compile.Built;
#end
#if (hl && hxscript_hl)
import haxe.io.Bytes;
import hxscript.compile.Assembly;
import hxscript.compile.Layout.Plan;
import hxscript.compile.Result;
import hxscript.compile.Unit;
#end

/**
 * Compiles hxscript modules to HashLink bytecode, which the VM loads and JIT-compiles at runtime.
 *
 * A class of a script becomes a class of the VM, which stands in for it from then on: its variables are fields, its methods
 * are entries in the table a virtual call goes through, and its statics live in its own class value.
 */
class Backend {
	#if (hl && hxscript_hl)
	/** What compiled code asks for by name, which is no reference that would keep it in the build. */
	@:keep static var asked:Array<Class<Dynamic>> = [
		hxscript.runtime.Compiled,
		hxscript.runtime.Fields,
		hxscript.runtime.Globals,
		hxscript.runtime.Indexing,
		hxscript.runtime.Raise,
		hxscript.hl.Support
	];

	/**
	 * Every module loaded so far. A function of one has nothing that would keep the code alive it leads to, and nothing tells
	 * when the last of them is gone.
	 */
	static var retained:Array<Loader.Loaded> = [];
	#end

	/** Types a script may name without importing them, as full paths. */
	public static var ambient:Array<String> = [];

	/** Bare names the host answers with a static of its own, each written `name=owner.path::field`. */
	public static var statics:Array<String> = [];

	/** Whether a bare name the world holds is looked up when it is used, instead of refusing its module. */
	public static var globals:Bool = true;

	/** Bare names the host binds, each `name` or `name:Type`, where what they hold when their module is compiled does not tell. */
	public static var globalNames:Array<String> = [];

	/** Whether this build can compile at all. */
	public static var available(get, never):Bool;

	static function get_available():Bool {
		return #if (hl && hxscript_hl) Loader.available #else false #end;
	}

	/**
	 * @return One sentence naming why nothing can be compiled, or null when it can. The define puts the compiler into the
	 *         build, and whether it can be used is up to the extension that comes with it.
	 */
	public static function unavailable():Null<String> {
		#if (hl && hxscript_hl)
		return Loader.why();
		#elseif hl
		return 'this build carries no compiler; add -D hxscript_hl';
		#else
		return 'this is not a HashLink build';
		#end
	}

	/** HashLink jits everything it loads, so this reads true and setting it changes nothing. */
	public static var jit(get, set):Bool;

	static function get_jit():Bool {
		return true;
	}

	static function set_jit(v:Bool):Bool {
		return true;
	}

	/**
	 * Does this backend's share of compiling a world.
	 *
	 * @param env The world. Its `compiled` map is set here.
	 * @param modules The modules being offered, which can name each other's types when they are compiled together.
	 * @param report Filled with what happened.
	 */
	public static function run(env:Environment, modules:Array<Module>, report:Report):Void {
		#if (hl && hxscript_hl)
		var left:Array<Module> = Built.fresh(modules, env, report);
		while (left.length > 0)
			left = together(left, env, report);
		#end
	}

	/**
	 * @param env The world. Its `substituting` flag is set here.
	 * @param report Unused: a class bound by an earlier call still counts when this one compiled nothing.
	 * @return Whether the world now reaches its scripted classes through their compiled form.
	 */
	public static function substituting(env:Environment, report:Report):Bool {
		return #if hxscript_hl env.substituting = Built.isIn(env) #else false #end;
	}

	/**
	 * @param path A scripted class path.
	 * @return Whether it has a compiled form.
	 */
	public static function isCompiled(path:String):Bool {
		return substitute(path) != null;
	}

	/** @return The class standing in for a scripted one, which is where its statics are too, or null when it is interpreted. */
	public static function substitute(path:String):Dynamic {
		return #if hxscript_hl Built.of(path) #else null #end;
	}

	/**
	 * @param name A module name.
	 * @return Why it was left interpreted, or null when it compiled or was never offered.
	 */
	public static function reasonFor(name:String):Null<String> {
		return #if hxscript_hl Built.reasonFor(name) #else null #end;
	}

	/**
	 * Forgets every class compiled so far, so the next compile starts from source.
	 *
	 * For a host that re-reads its scripts into a new world. One that has the classes already keeps them.
	 */
	public static function reset():Void {
		#if hxscript_hl
		Built.reset();
		#end
	}

	#if (hl && hxscript_hl)
	/**
	 * Compiles modules together.
	 *
	 * @param modules The modules.
	 * @param env Their world.
	 * @param report The report being filled.
	 * @return Those that are to be compiled again, without one that has failed while the first values were worked out.
	 */
	static function together(modules:Array<Module>, env:Environment, report:Report):Array<Module> {
		var layout:Layout = null;
		var assembler:Assembler = null;
		var settled:Settled = Assembly.settle(Assembly.units(modules), Built.outside(modules, env),
			{statics: statics, names: globalNames, isAsked: globals}, (ready, apart, missing) -> {
				layout = new Layout([for (input in ready) input.decls], [for (module in apart) module.decls]);
				assembler = new Assembler(layout, ready, missing, globalNames, env);
				return input -> assembler.emit(input.decls, Assembly.idOf(input), input.scope);
			});

		if (settled.ready.length == 0) {
			Built.collect({bytes: null, compiled: [], skipped: settled.skipped}, report);
			return [];
		}

		var written:Array<Module> = [for (input in settled.ready) if (!Assembly.isLibrary(input)) input.module];
		var bytes:Bytes = assembler.finish();
		var loaded:Null<Loader.Loaded> = Loader.load(bytes, [for (link in assembler.links) link.at], [for (link in assembler.links) link.type]);
		if (loaded == null) {
			var fault:String = Loader.error() ?? 'the loader gave no reason';
			for (module in written)
				Built.reject(module.name, fault, 'The modules are left interpreted and everything else still runs.', report);
			return [];
		}

		retained.push(loaded);
		for (fill in assembler.fills)
			Loader.set(loaded, fill.at, fill.value);
		var types:Map<String, Class<Dynamic>> = [for (form in assembler.order) form.plan.path => cast typeOf(form, layout, loaded)];

		var running:Null<Assembler.First> = null;
		var firsts:Array<Assembler.First> = assembler.firsts;
		firsts.sort((a, b) -> a.rank != b.rank ? a.rank - b.rank : a.at - b.at);
		var fault:Null<String> = Built.install(written, env, path -> types.get(path), () -> {
			for (first in firsts) {
				running = first;
				Loader.bind(loaded, first.findex)();
			}
		}, report);

		if (fault == null) {
			report.bytes += bytes.length;
			Built.collect({
				bytes: bytes,
				compiled: [for (input in settled.ready) Assembly.idOf(input)],
				skipped: settled.skipped,
				globals: assembler.globalUses
			}, report);
			return [];
		}

		var culprit:Null<Module> = Lambda.find(written, module -> running != null && module.path == running.module);
		for (module in (culprit == null ? written : [culprit]))
			Built.reject(module.name, running == null ? fault : '${running.name} failed to start: $fault',
				'The module is left interpreted with those that name its types, and everything else still runs.', report);
		return culprit == null ? [] : [for (module in modules) if (module != culprit) module];
	}

	/**
	 * Makes the class of the VM for a class of a script, with its functions in it and its variables still empty.
	 *
	 * @param form The class as it was written.
	 * @param layout What the types of the batch look like.
	 * @param loaded The bytecode it was written to.
	 * @return The class.
	 */
	@:access(Type)
	static function typeOf(form:Form, layout:Layout, loaded:Loader.Loaded):hl.BaseType.Class {
		var type:hl.Type = Loader.typeAt(loaded, form.type);
		var made:hl.BaseType.Class = Type.initClass(Loader.typeAt(loaded, form.holder), type, @:privateAccess form.plan.path.bytes);

		var maker:Null<Form> = form.constructing();
		var host:Null<String> = layout.hostOf(form.plan);
		if (maker != null)
			made.__constructor__ = Loader.bind(loaded, maker.functions.get('new'));
		else if (host != null)
			made.__constructor__ = (cast Type.resolveClass(host) : hl.BaseType.Class).__constructor__;

		for (name => findex in form.functions)
			if (name != 'new')
				Reflect.setField(made, name, Loader.bind(loaded, findex));

		var interfaces:Array<String> = [];
		gather(form.plan, layout, interfaces);
		for (path in interfaces)
			implement(type, cast Type.resolveClass(path));
		return made;
	}

	/** Finds the interfaces of the host that a type of a script answers to. */
	static function gather(plan:Plan, layout:Layout, into:Array<String>):Void {
		for (path in plan.interfaces) {
			var own:Null<Plan> = layout.of(path);
			if (own != null)
				gather(own, layout, into);
			else if (!into.contains(path))
				into.push(path);
		}
	}

	/** Lets an interface of the host know a type that answers to it, which is how the VM tells whether an object does. */
	static function implement(type:hl.Type, face:Null<hl.BaseType.Class>):Void {
		if (face == null)
			return;

		var before:hl.NativeArray<hl.Type> = face.__implementedBy__;
		var count:Int = before == null ? 0 : before.length;
		var types:hl.NativeArray<hl.Type> = new hl.NativeArray<hl.Type>(count + 1);
		if (before != null)
			types.blit(0, before, 0, count);
		types[count] = type;
		face.__implementedBy__ = types;
	}
	#end
}
