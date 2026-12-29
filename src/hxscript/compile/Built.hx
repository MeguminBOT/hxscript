package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.error.Sink;
import hxscript.error.Sources;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;

/** The classes compiled so far, which live as long as the process, and what stayed interpreted. */
class Built {
	/** The classes, by the path of the type a script declares. */
	static var classes:Map<String, Class<Dynamic>> = [];

	#if hxscript_hl
	/** The enums and interfaces that compiled scripts use the way interpreted ones do, by path. */
	static var shared:Map<String, Dynamic> = [];
	#end

	/** Why modules stayed interpreted, by the name of each. */
	static var refused:Map<String, String> = [];

	/** What each module was compiled from, by its path. */
	static var texts:Map<String, Null<String>> = [];

	/** @return The class compiled from a type of a script, or null when that is interpreted. */
	public static inline function of(path:String):Null<Class<Dynamic>> {
		return classes.get(path);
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
	}

	/** @return Whether one of some modules was compiled from another source before, so that no class of that time can serve them. */
	public static function isOutdated(modules:Array<Module>):Bool {
		return Lambda.exists(modules, module -> module != null && texts.exists(module.path) && texts.get(module.path) != module.text);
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
					Lambda.iter(Assembly.declaredPaths(module.decls), path -> report.compiled.push(path));
				else
					left.push(module);
			}
		return left;
	}

	/** @return Whether every type a module declares was compiled already, in which case the world has the classes now. */
	static function bind(module:Module, env:Environment):Bool {
		var paths:Array<String> = Assembly.declaredPaths(module.decls);
		if (paths.length == 0 || Lambda.exists(paths, path -> !isMade(path)))
			return false;

		if (module.moduleFields != null && classes.exists(module.moduleFields.path))
			paths.push(module.moduleFields.path);
		for (path in paths)
			if (classes.exists(path))
				env.compiled.set(path, classes.get(path));
			#if hxscript_hl
			else
				env.shared.set(path, shared.get(path));
			#end

		Assembly.bindGlobals(module, env);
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
			for (path in Assembly.declaredPaths(module.decls))
				own.set(path, true);

		var out:Array<String> = [for (path in classes.keys()) path];
		#if hxscript_hl
		for (path in shared.keys())
			out.push(path);
		#end
		for (module in env.modules)
			if (module != null && module.decls != null)
				for (path in Assembly.declaredPaths(module.decls))
					if (!own.exists(path) && !isMade(path))
						out.push(path);
		return out;
	}

	/**
	 * Gives a world the classes made for its modules, and has the first values of their statics worked out, for which the
	 * world has to have the classes already.
	 *
	 * @param modules The modules.
	 * @param env Their world.
	 * @param find Finds a class by the path the bytecode has for it.
	 * @param start Works out the first values.
	 * @param report Gets the paths of the types.
	 * @return Null, or what was thrown, in which case the world is what it was before.
	 */
	public static function install(modules:Array<Module>, env:Environment, find:String->Null<Class<Dynamic>>, start:Void->Void,
			report:Report):Null<String> {
		var made:Map<String, Class<Dynamic>> = [];
		var named:Array<String> = [];
		#if hxscript_hl
		var used:Map<String, Dynamic> = [];
		#end
		for (module in modules) {
			Assembly.bindGlobals(module, env);
			for (path in Assembly.declaredPaths(module.decls)) {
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
		try {
			start();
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
			texts.set(module.path, module.text);
		for (path => type in made)
			classes.set(path, type);
		#if hxscript_hl
		for (path => type in used)
			shared.set(path, type);
		#end
		for (path in named)
			report.compiled.push(path);
		return null;
	}

	/** @return Whether any type of a world has a class it was compiled to. */
	public static function isIn(env:Environment):Bool {
		for (module in env.modules)
			if (module.decls != null && Lambda.exists(Assembly.declaredPaths(module.decls), env.isCompiled))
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
			refused.set(entry.name, entry.reason);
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
	 * @param name The module's name.
	 * @param fault What was wrong with it.
	 * @param hint What to do about it.
	 * @param report The report.
	 */
	public static function reject(name:String, fault:String, hint:String, report:Report):Void {
		refused.set(name, fault);
		report.failed.push({name: name, reason: fault});
		Sink.report({phase: PLoad, message: 'the bytecode loader refused $name: $fault', hint: hint, fatal: false});
	}
}
#end
