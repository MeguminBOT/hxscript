package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Batch.Offered;
import hxscript.compile.Batch.Ready;
import hxscript.runtime.Globals;
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeTools;

/** What is left of a batch once everything in it can be written. */
typedef Settled = {
	/** The modules, and the abstracts of the standard library they use. Empty when no module is left. */
	var ready:Array<Unit>;

	/** The modules that stay interpreted, with the reason. */
	var skipped:Array<Skip>;
}

/** Finds out which modules of a batch can be compiled together. */
@:access(hxscript.Environment)
@:access(hxscript.Module)
class Assembly {
	/**
	 * What one module is written like depends on the others, and one that cannot be written takes along those that name
	 * its types, so this starts over without them until everything that is left can be written.
	 *
	 * @param inputs The modules, which have started.
	 * @param external The script types they may name that are not among them.
	 * @param offered What the host has told about names.
	 * @param begin Starts a round. It is given what is to be written, the modules that stay interpreted and the paths of
	 *        the script types nothing may name, with the reason where one is known, and answers what writes one module.
	 * @return What the last round has written.
	 */
	public static function settle(inputs:Array<Unit>, external:Array<String>, offered:Offered,
			begin:(Array<Unit>, Array<Module>, Map<String, Null<String>>) -> (Unit -> Void)):Settled {
		var skipped:Array<Skip> = [];
		var ready:Array<Unit> = [];
		var missing:Map<String, Null<String>> = [for (path in external) path => null];
		var world:Null<Environment> = inputs.length == 0 ? null : inputs[0].module.interp.environment;

		function leave(name:String, paths:Array<String>, why:Skip, isShown:Bool):Void {
			for (path in paths)
				missing.set(path, why.reason);
			if (isShown)
				skipped.push(why);
		}

		var batch:Batch = new Batch([for (input in inputs) input.skip == null ? input.module : null], offered);
		for (i => input in inputs) {
			var made:Ready = batch.ready[i];
			if (made.decls != null)
				ready.push({name: input.name, decls: made.decls, scope: input.scope, key: input.key, module: input.module});
			else
				leave(input.name, namesOf(input.module),
					made.reason == null ? {name: input.name, path: input.key, reason: input.skip} : Skip.from(input, made.reason), true);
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
			var write:Unit->Void = begin(ready, apart, missing);

			var kept:Array<Unit> = [];
			for (input in ready) {
				var failure:Null<Skip> = null;
				for (path in declaredPaths(input.decls))
					if (extended.exists(path))
						failure = {name: input.name, path: input.key, reason: '${extended.get(path)}, which is interpreted, extends $path'};

				failure ??= attempt(input, write);
				if (failure == null)
					kept.push(input);
				else
					leave(input.name, declaredPaths(input.decls), failure, !isLibrary(input));
			}

			if (kept.length == ready.length)
				return {ready: ready, skipped: skipped};
			ready = kept;
		}

		return {ready: [], skipped: skipped};
	}

	/** @return Why a module cannot be written, or null once it is. */
	public static function attempt(input:Unit, write:Unit->Void):Null<Skip> {
		try {
			write(input);
			return null;
		} catch (e:Unsupported) {
			return Skip.from(input, e);
		} catch (e:Dynamic) {
			return {name: input.name, path: input.key, reason: 'the compiler failed on it: ' + Std.string(e)};
		}
	}

	/** @return Modules the way they are handed to a compiler. */
	public static function units(modules:Array<Module>):Array<Unit> {
		var doubled:Map<String, String> = modules.length == 0 ? [] : doubledIn(modules[0].interp.environment);
		return [
			for (module in modules)
				{
					name: module.name,
					decls: module.decls,
					scope: module.interp,
					key: module.path,
					module: module,
					skip: stranger(module) ?? doubled.get(module.path)
				}
		];
	}

	/** @return What tells a module apart from the others it is compiled with: its path where it has one, as two packages may each have a `Main`. */
	public static inline function idOf(input:Unit):String {
		return input.key ?? input.name;
	}

	/** @return Whether a unit is an abstract of the standard library that others use. */
	public static inline function isLibrary(input:Unit):Bool {
		return input.module == null;
	}

	/**
	 * Dotted paths of every type a module declares.
	 *
	 * @param decls The module's declarations.
	 * @param name What the module is called, for its `private` types, or null for declarations that are ready, which have that in their names.
	 * @return The class, interface and enum paths it defines.
	 */
	public static function declaredPaths(decls:Array<ModuleDecl>, ?name:String):Array<String> {
		var pack:Array<String> = [];
		var paths:Array<String> = [];

		for (decl in decls) {
			switch (decl.d) {
				case DPackage(path):
					pack = path;
				case DClass({name: called, isPrivate: isPrivate}) | DInterface({name: called, isPrivate: isPrivate}) | DAbstract({name: called, isPrivate: isPrivate})
					| DEnum({name: called, isPrivate: isPrivate}):
					paths.push(TypeTools.pathToString(called, isPrivate && name != null ? pack.concat(['_' + name]) : pack));
				case _:
			}
		}

		return paths;
	}

	/** @return The paths of every class, interface, enum and abstract a module declares. */
	public static inline function pathsOf(module:Module):Array<String> {
		return declaredPaths(module.decls, module.name);
	}

	/** @return What the types a module declares are called in the bytecode, the class that has its fields included. */
	public static function namesOf(module:Module):Array<String> {
		return module.moduleFields == null ? pathsOf(module) : pathsOf(module).concat([World.pathOf(module.moduleFields)]);
	}

	/**
	 * Why a module has to stay interpreted: there is an object of one of its classes already, which would be a stranger to
	 * the class compiled from it.
	 *
	 * @param module The module.
	 * @return The reason, or null.
	 */
	static function stranger(module:Module):Null<String> {
		for (type in module.types)
			if (type is ScriptedClass && (cast type : ScriptedClass).hasObjects)
				return 'an object of ${type.path} was made before it could be compiled. Compiler.compile starts a world by itself, and compiles it before anything in it runs';

		return null;
	}

	/** @return The modules of a world with a type whose path one of another module has too, which Haxe refuses, each with the reason why it has to stay interpreted. */
	static function doubledIn(world:Null<Environment>):Map<String, String> {
		var owners:Map<String, Module> = [];
		var found:Map<String, String> = [];
		if (world != null)
			for (module in world.inOrder())
				for (type in module.declared) {
					var owner:Null<Module> = owners.get(type.path);
					if (owner == null)
						owners.set(type.path, module);
					else {
						found.set(module.path, '${type.path} is declared in the module ${owner.path} as well');
						if (!found.exists(owner.path))
							found.set(owner.path, '${type.path} is declared in the module ${module.path} as well');
					}
				}
		return found;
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
					&& !Lambda.exists(pathsOf(module), world.isCompiled))
					module
		];
	}

	/** @return The script classes that classes of these modules extend, each with the path of one that does. */
	static function extendedBy(modules:Array<Module>):Map<String, String> {
		var found:Map<String, String> = [];
		for (module in modules)
			for (type in module.types)
				if (type is ScriptedClass && !type.failed) {
					var above:Dynamic = (cast type : ScriptedClass).extending;
					if (above is ScriptedClass)
						found.set((cast above : ScriptedClass).path, type.path);
				}
		return found;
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
	public static function bindGlobals(module:Module, env:Environment):Void {
		for (path in pathsOf(module)) {
			var declared:IScriptedType = env.resolve(path);

			if (declared is ScriptedAbstract)
				declared = (cast declared : ScriptedAbstract).impl;
			if (declared is ScriptedClass)
				Globals.bind(path, @:privateAccess (cast declared : ScriptedClass).interp);
		}

		if (module.moduleFields != null)
			Globals.bind(World.pathOf(module.moduleFields), @:privateAccess module.moduleFields.interp);
	}
}
#end
