package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.error.Sink;
import hxscript.error.Sources;
import hxscript.types.Needs;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;

/** The classes compiled so far, which live as long as the process, and what stayed interpreted. */
@:access(hxscript.types.ScriptedClass)
class Built {
	/** The classes, by the path of the type a script declares. */
	static var classes:Map<String, Class<Dynamic>> = [];

	#if hxscript_hl
	/** The enums and interfaces that compiled scripts use the way interpreted ones do, by path. */
	static var shared:Map<String, Dynamic> = [];
	#end

	/** Why modules stayed interpreted, by the name and by the path of each. */
	static var refused:Map<String, String> = [];

	/** What each module was compiled from, by its path. */
	static var texts:Map<String, Null<String>> = [];

	/** What gives the statics of each module their first values, by its path, in the order they were worked out or are to be. */
	static var steps:Map<String, Array<Step>> = [];

	/** @return The class compiled from a type of a script, or null when that is interpreted. */
	public static inline function of(path:String):Null<Class<Dynamic>> {
		return classes.get(path);
	}

	#if hxscript_cppia
	/** What the bytecode puts in front of the path of a type of a script that the host has a type under as well, which the loader would take for it. */
	static inline final APART:String = 'hxscript.own.';

	/** What the bytecode calls the types of scripts, by their paths, which is settled before the first of a path is loaded. */
	static final called:Map<String, String> = [];

	/** @return What the bytecode calls a type of a script. */
	public static function loadedAs(path:String):String {
		var name:Null<String> = called.get(path);
		if (name == null) {
			name = Type.resolveClass(path) == null && Type.resolveEnum(path) == null ? path : APART + path;
			called.set(path, name);
		}
		return name;
	}
	#end

	/** @return The path of a type of a script by what it is called at runtime, or any other name as it is. */
	public static inline function writtenAs(name:Null<String>):Null<String> {
		return #if hxscript_cppia name != null && StringTools.startsWith(name, APART) ? name.substr(APART.length) : #end name;
	}

	/** @return Whether compiled scripts use a type of a script. */
	static function isMade(path:String):Bool {
		return classes.exists(path) #if hxscript_hl || shared.exists(path) #end;
	}

	/** @return Why a module stayed interpreted, or null when it is compiled or was never offered. */
	public static inline function reasonFor(name:String):Null<String> {
		return refused.get(name);
	}

	/** Forgets all of that, so that everything is compiled again. A world that has classes already keeps them. */
	public static function reset():Void {
		classes = [];
		#if hxscript_hl
		shared = [];
		#end
		refused = [];
		texts = [];
		steps = [];
	}

	/**
	 * @return Whether one of some modules was compiled before in a way that cannot serve them: from another source, or
	 *         without a way for its statics to go on with what they hold by now.
	 */
	public static function isOutdated(modules:Array<Module>):Bool {
		return Lambda.exists(modules, module -> module != null && texts.exists(module.path) && (texts.get(module.path) != module.wholeText() || isStranded(module)));
	}

	/** @return Whether a module was started in a world that has no classes for it, and those compiled before cannot take over what its statics hold. */
	static function isStranded(module:Module):Bool {
		for (type in owners(module))
			if (type.standIn() == null)
				for (name in type.carried())
					if (!Lambda.exists(steps.get(module.path) ?? [], step -> step.name == name + Step.KEPT))
						return true;
		return false;
	}

	/** @return The classes of a module that have statics, those that hold the functions of its abstracts included, by what they are called in the bytecode. */
	static function owners(module:Module):Map<String, ScriptedClass> {
		var found:Map<String, ScriptedClass> = [];
		for (type in module.types) {
			var of:Null<ScriptedClass> = Needs.classOf(type);
			if (of != null)
				found.set(World.pathOf(of), of);
		}
		return found;
	}

	/**
	 * Hands the classes of some modules what gives their statics their first values. Where that is up to nobody's turn, it
	 * runs at once: the constants, those behind the ones they are made of, and what is no static of the script. A class
	 * whose turn was before it was compiled goes on with what its statics hold.
	 *
	 * @param list The steps.
	 * @param modules The modules.
	 */
	static function hand(list:Array<Step>, modules:Array<Module>):Void {
		var types:Map<String, ScriptedClass> = [];
		var taken:Map<String, Map<String, Void->Void>> = [];
		for (module in modules)
			for (path => type in owners(module)) {
				types.set(path, type);
				taken.set(path, []);
			}

		for (step in list) {
			var type:Null<ScriptedClass> = types.get(step.path);
			if (type != null && type.awaits(step.name))
				taken.get(step.path).set(step.name, step.run);
			else if (type != null)
				type.attempt(step.name, null, step.run, true);
			else
				step.run();
		}
		for (path => type in types)
			type.take(taken.get(path));
	}

	/**
	 * Gives a world the classes of the modules that were compiled for an earlier one.
	 *
	 * @param modules The modules that are offered.
	 * @param env Their world.
	 * @param report Gets the paths of the types that are compiled with that.
	 * @return The modules that are still to be compiled.
	 */
	public static function fresh(modules:Array<Module>, env:Environment, report:Report):Array<Module> {
		var left:Array<Module> = [];
		for (module in modules)
			if (module != null && module.decls != null) {
				if (bind(module, env))
					Lambda.iter(Assembly.pathsOf(module), path -> report.compiled.push(path));
				else {
					Lambda.iter(owners(module), type -> type.recall());
					left.push(module);
				}
			}
		return left;
	}

	/** @return Whether every type a module declares was compiled already, in which case the world has the classes now. */
	static function bind(module:Module, env:Environment):Bool {
		var paths:Array<String> = Assembly.pathsOf(module);
		if (paths.length == 0 || Lambda.exists(paths, path -> !isMade(path)))
			return false;

		if (module.moduleFields != null && classes.exists(module.moduleFields.path))
			paths.push(module.moduleFields.path);

		Assembly.bindGlobals(module, env);
		if (Lambda.foreach(paths, path -> !classes.exists(path) || env.compiled.get(path) == classes.get(path)))
			return true;

		for (path in paths)
			if (classes.exists(path))
				env.compiled.set(path, classes.get(path));
			#if hxscript_hl
			else
				env.shared.set(path, shared.get(path));
			#end

		env.substituting = true;
		for (type in owners(module))
			type.clear();
		hand(steps.get(module.path) ?? [], [module]);
		return true;
	}

	/**
	 * @param modules Modules that are compiled together.
	 * @param env Their world.
	 * @return The paths of the script types that they cannot name, because those are interpreted or were compiled before.
	 */
	public static function outside(modules:Array<Module>, env:Environment):Array<String> {
		var own:Map<String, Bool> = [];
		for (module in modules)
			for (path in Assembly.namesOf(module))
				own.set(path, true);

		var out:Array<String> = [for (path in classes.keys()) path];
		#if hxscript_hl
		for (path in shared.keys())
			out.push(path);
		#end
		for (module in env.modules)
			if (module != null && module.decls != null)
				for (path in Assembly.namesOf(module))
					if (!own.exists(path) && !isMade(path))
						out.push(path);
		return out;
	}

	/**
	 * Gives a world the classes made for its modules, and their statics what works out their first values.
	 *
	 * @param modules The modules.
	 * @param env Their world.
	 * @param find Finds a class by the path the bytecode has for it.
	 * @param start Makes the classes ready, for which the world has to have them already, and gives those steps.
	 * @param report Gets the paths of the types.
	 * @return Null, or what was thrown, in which case the world is what it was before.
	 */
	public static function install(modules:Array<Module>, env:Environment, find:String->Null<Class<Dynamic>>, start:Void->Array<Step>,
			report:Report):Null<String> {
		var made:Map<String, Class<Dynamic>> = [];
		var named:Array<String> = [];
		#if hxscript_hl
		var used:Map<String, Dynamic> = [];
		#end
		for (module in modules) {
			Assembly.bindGlobals(module, env);
			for (path in Assembly.pathsOf(module)) {
				var type:Null<Class<Dynamic>> = find(path);
				if (type != null) {
					made.set(path, type);
					named.push(path);
				}
				#if hxscript_hl
				else {
					var own:Dynamic = env.resolve(path);
					if (own is ScriptedEnum || own is ScriptedInterface) {
						used.set(path, own);
						named.push(path);
					}
				}
				#end
			}

			var fields:Null<ScriptedClass> = module.moduleFields;
			var type:Null<Class<Dynamic>> = fields == null ? null : find(World.pathOf(fields));
			if (type != null)
				made.set(fields.path, type);
		}

		var were:Map<String, Class<Dynamic>> = env.compiled.copy();
		var stood:Bool = env.substituting;
		for (path => type in made)
			env.compiled.set(path, type);
		#if hxscript_hl
		var had:Map<String, Dynamic> = env.shared.copy();
		for (path => type in used)
			env.shared.set(path, type);
		#end
		env.substituting = true;

		var fault:Null<String> = null;
		var list:Array<Step> = [];
		try {
			list = start();
		} catch (e:haxe.Exception) {
			fault = e.message;
		}
		if (fault != null) {
			env.compiled = were;
			#if hxscript_hl
			env.shared = had;
			#end
			env.substituting = stood;
			return fault;
		}

		for (module in modules)
			texts.set(module.path, module.wholeText());
		for (path => type in made) {
			classes.set(path, type);
			var from:Dynamic = env.resolve(path);
			if (from is ScriptedClass)
				hxscript.types.Lending.mark(type, from);
		}
		#if hxscript_hl
		for (path => type in used)
			shared.set(path, type);
		#end
		for (path in named)
			report.compiled.push(path);

		for (module in modules) {
			var own:Map<String, ScriptedClass> = owners(module);
			steps.set(module.path, [for (step in list) if (own.exists(step.path)) step]);
		}
		hand(list, modules);
		return null;
	}

	/** @return Whether any type of a world has a class it was compiled to. */
	public static function isIn(env:Environment):Bool {
		for (module in env.modules)
			if (module.decls != null && Lambda.exists(Assembly.pathsOf(module), env.isCompiled))
				return true;
		return false;
	}

	/**
	 * Puts what came of an attempt into the report, and tells the host which modules stay interpreted.
	 *
	 * @param result The attempt, which is the last one for its modules.
	 * @param report The report.
	 */
	public static function collect(result:Result, report:Report):Void {
		for (entry in result.skipped) {
			refuse(entry);
			report.skipped.push(entry);
			Sink.report({
				phase: PEmit,
				message: 'left interpreted: ' + entry.reason,
				origin: entry.origin,
				line: entry.line,
				excerpt: entry.origin == null || entry.line <= 0 ? null : Sources.line(entry.origin, entry.line),
				hint: 'A construct with no bytecode spelling is a normal outcome, not a failure: the module\n'
				+ 'keeps running interpreted and everything else still compiles.',
				fatal: false
			});
		}

		for (use in result.globals) {
			report.globals.push(use);

			#if hxscript_verbose
			if (use.spelling == 'Dynamic')
				Sink.report({
					phase: PEmit,
					message: use.module + ' reads ' + use.name + ' as Dynamic, because nothing said what it holds',
					hint: 'The name compiles and answers what an interpreted read answers; this is only about\n'
					+ 'speed. A value with a real home is read from it instead: mark the static @:scriptStatic\n'
					+ 'and call Expose.apply(), or add it to Compiler.statics. Where it has no home, naming its\n'
					+ 'type in Compiler.globalNames as `${use.name}:Type` reads it into a register of that type.',
					fatal: false
				});
			#end
		}
	}

	/**
	 * Puts a module into the report that the host could not load, and tells the host.
	 *
	 * @param module The module.
	 * @param fault What was wrong with it.
	 * @param hint What to do about it.
	 * @param report The report.
	 */
	public static function reject(module:Module, fault:String, hint:String, report:Report):Void {
		var entry:Skip = {name: module.name, path: module.path, reason: fault};
		refuse(entry);
		report.failed.push(entry);
		Sink.report({phase: PLoad, message: 'the bytecode loader refused ${module.name}: $fault', hint: hint, fatal: false});
	}

	/** Remembers why a module stayed interpreted. */
	static function refuse(entry:Skip):Void {
		refused.set(entry.name, entry.reason);
		if (entry.path != null)
			refused.set(entry.path, entry.reason);
	}
}
#end
