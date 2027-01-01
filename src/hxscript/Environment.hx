package hxscript;

import hxscript.syntax.Spot;
import hxscript.types.*;
import hxscript.types.TypeCollection;
#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Built;
#end
#if hxscript_cppia
import hxscript.cppia.Backend;
#end

/**
 * A world of modules that resolve against each other. It owns the module set, a combined
 * `TypeCollection` index of every type they declare, and the shared variables handed to each
 * interpreter, and it drives the staged startup (`init` -> `start` -> `startTypes`) across all
 * modules so cross-module references line up.
 */
class Environment {
	/** The modules in this world, keyed by their fully-qualified path. */
	public var modules:Map<String, Module> = [];

	/** The combined index of every type across all modules; rebuilt whenever the module set changes. */
	public var types:TypeCollection;

	/** Variables shared into every module's interpreter at `init`. */
	public var variables:Map<String, Dynamic> = [];

	/**
	 * Wildcard-import results for this world, keyed by package path, so each package resolves once
	 * rather than once per interpreter. Dropped whenever the type index is rebuilt.
	 */
	public var importCache:Map<String, Array<hxscript.runtime.ImportEntry>> = [];

	/** When each module was added, by its path. */
	var turns:Map<String, {module:Module, at:Int}> = [];

	/** The modules in the order they were added, worked out when it is asked for. */
	var ordered:Null<Array<Module>> = null;

	/** How many modules have been added so far. */
	var added:Int = 0;

	/** What gives the statics of its types their first values. */
	public var starter(default, null):Starter;

	/** How often the set of modules has changed. */
	public var revision(default, null):Int = 0;

	/** Whether a later use tells the type of anything in its scripts that got a value out of `Dynamic` before, see `Origin.isGivenAnything`. */
	@:allow(hxscript.runtime.Origin)
	var isGivenLater:Bool = false;

	/** The names of the functions whose answer some script compares with null, and the revision that was found out at. */
	var compared:Null<Map<String, Bool>> = null;

	var comparedAt:Int = -1;

	/** @return Whether a script compares with null what a function of that name answers. */
	public function isCompared(name:String):Bool {
		if (compared == null || comparedAt != revision) {
			compared = [];
			comparedAt = revision;
			for (module in modules)
				for (type in module.inOrder()) {
					var held:Null<ScriptedClass> = type is ScriptedClass ? cast type : type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : null;
					if (held != null)
						Spot.noteAsked(held.outline(), compared);
				}
		}
		return compared.exists(name);
	}

	/** The members scripts give the word `null` or compare with it, and the revision that was found out at. */
	var nulled:Null<hxscript.runtime.Nulled> = null;

	var nulledSince:Int = -1;

	/** @return Where the scripts of this world give something the word `null`, or compare it with that. */
	public function nothings():hxscript.runtime.Nulled {
		if (nulled == null || nulledSince != revision) {
			nulledSince = revision;
			nulled = new hxscript.runtime.Nulled(this);
		}
		return nulled;
	}

	/** What finds out the types in the classes of this world, and the revision that was made for. */
	var telling:Null<hxscript.runtime.Origins> = null;

	var tellingSince:Int = -1;

	/** @return What finds out the types in the classes of this world. */
	public function origins():hxscript.runtime.Origins {
		if (telling == null || tellingSince != revision) {
			tellingSince = revision;
			telling = new hxscript.runtime.Origins();
		}
		return telling;
	}

	/** What tells where the scripts take whole numbers alone, and the revision that was made for. */
	var wrapped:Null<hxscript.runtime.Wrapping> = null;

	var wrappedSince:Int = -1;

	/** @return What tells which calculations of this world wrap that Haxe makes a `Float` of. */
	public function wrapping():hxscript.runtime.Wrapping {
		if (wrapped == null || wrappedSince != revision) {
			wrappedSince = revision;
			wrapped = new hxscript.runtime.Wrapping(this);
		}
		return wrapped;
	}

	/** Callbacks run once `start` finishes; returning false removes the callback. */
	public var onInitialized:Array<Map<String, IScriptedType>->Bool> = [];

	#if (hxscript_cppia || hxscript_hl)
	/** Native classes the host compiled from this world's scripted ones, keyed by scripted path. */
	public var compiled:Map<String, Class<Dynamic>> = [];

	#if hxscript_hl
	/** The enums and interfaces compiled scripts use the way interpreted ones do, by path. HashLink gets no types for them. */
	public var shared:Map<String, Dynamic> = [];
	#end

	/** @return Whether a type a script of this world declares is one that compiled scripts use. */
	public function isCompiled(path:String):Bool {
		return compiled.exists(path) #if hxscript_hl || shared.exists(path) #end;
	}

	/**
	 * Whether a compiled class may stand in for the scripted one it was built from.
	 */
	public var substituting:Bool = false;

	/**
	 * @param t A class or an enum.
	 * @return What a script of this world declares it as, or itself when it is not compiled from one.
	 */
	public function declared(t:Dynamic):Dynamic {
		var path:Null<String> = Built.writtenAs(TypeTools.isClass(t) ? Type.getClassName(t) : t is Enum ? Type.getEnumName(t) : null);
		if (path == null || compiled.get(path) != t)
			return t;
		return (resolve(path) : Dynamic) ?? t;
	}

	/** The classes of scripts found by `sourceOf` so far, by path. */
	var sources:Map<String, {type:Class<Dynamic>, of:ScriptedClass}> = [];

	/**
	 * @param o A compiled class or an object of one, or anything else.
	 * @return The class of this world it is compiled from, or null when it is not.
	 */
	public function sourceOf(o:Dynamic):Null<ScriptedClass> {
		var type:Null<Class<Dynamic>> = TypeTools.isClass(o) ? o : o is IScriptedInstance ? null : Type.getClass(o);
		var path:Null<String> = type == null ? null : Built.writtenAs(Type.getClassName(type));
		if (path == null)
			return null;
		if (compiled.get(path) != type)
			return StringTools.endsWith(path, '_Fields_') ? fieldsOf(type) : null;

		var known:Null<{type:Class<Dynamic>, of:ScriptedClass}> = sources.get(path);
		if (known == null || known.type != type) {
			var of:IScriptedType = resolve(path);
			if (!(of is ScriptedClass))
				return null;
			known = {type: type, of: cast of};
			sources.set(path, known);
		}
		return known.of;
	}

	/** @return The class that holds the functions and variables of a module of this world that a class is compiled from, or null. */
	function fieldsOf(type:Class<Dynamic>):Null<ScriptedClass> {
		for (module in modules)
			if (module.moduleFields != null && compiled.get(module.moduleFields.path) == type)
				return module.moduleFields;
		return null;
	}

	/**
	 * @param v A value of an enum.
	 * @return The enum of this world the one it is of is compiled from, or null when it is not.
	 */
	public function enumOf(v:Dynamic):Null<ScriptedEnum> {
		var type:Null<Enum<Dynamic>> = Type.getEnum(v);
		var path:Null<String> = type == null ? null : Built.writtenAs(Type.getEnumName(type));
		if (path == null || !compiled.exists(path))
			return null;
		var of:IScriptedType = resolve(path);
		return of is ScriptedEnum ? cast of : null;
	}
	#end

	#if hxscript_cppia
	/** What `booleansOf` has answered so far, including the empty answers. */
	var booleans:Map<String, Map<String, Bool>> = [];

	/**
	 * Which members of a class this world declares were written `Bool`.
	 *
	 * @param path The class path, as the runtime names it.
	 * @return Its `Bool` members, empty when this world does not declare that class.
	 */
	public function booleansOf(path:String):Map<String, Bool> {
		var known:Map<String, Bool> = booleans.get(path);
		if (known != null)
			return known;

		for (module in modules) {
			if (!module.types.exists(path))
				continue;

			for (declared => members in Backend.booleans(module.decls, module.name))
				booleans.set(declared, members);

			break;
		}

		if (!booleans.exists(path))
			booleans.set(path, new Map());

		return booleans.get(path);
	}
	#end

	/**
	 * Creates a world, optionally seeded with modules, and builds the initial type index.
	 *
	 * @param modules Modules to add up front; may be null for an empty world.
	 */
	public function new(?modules:Array<Module>) {
		hxscript.setup.Boot.ensure();
		starter = new Starter(this);

		if (modules != null) {
			for (module in modules) {
				this.modules.set(module.path, module);
				turns.set(module.path, {module: module, at: ++added});
			}
		}

		rebuildTypes();
	}

	/**
	 * Adds a module and rebuilds the type index.
	 *
	 * @param module The module to add (replaces any existing one at the same path).
	 * @return The added module.
	 */
	public function addModule(module:Module):Module {
		modules.set(module.path, module);
		rebuildTypes();
		return module;
	}

	/**
	 * Removes a module and rebuilds the type index.
	 *
	 * @param module The module to remove.
	 * @return The removed module.
	 */
	public function removeModule(module:Module):Module {
		modules.remove(module.path);
		rebuildTypes();
		return module;
	}

	/**
	 * Looks up a type by its fully-qualified path across all modules. A `private` one is also found by the path it would
	 * have without that, when nothing else has it.
	 *
	 * @param path The type path to resolve.
	 * @return The matching type, or null if no module declares it.
	 */
	public function resolve(path:String):IScriptedType {
		var found:Null<IScriptedType> = typeAt(path);
		if (found != null)
			return found;

		var infos:Null<Array<TypeInfo>> = types?.fromCompilePath(path);
		var own:String = infos == null ? path : TypeCollection.compilePath(infos[0]);
		return own == path ? null : typeAt(own);
	}

	/**
	 * @param path A path.
	 * @return The type of a script that has exactly that path, or null.
	 */
	public function typeAt(path:String):Null<IScriptedType> {
		var home:Null<Module> = modules.get(path);
		if (home != null && home.types.exists(path))
			return home.types.get(path);

		for (module in modules)
			if (module.types.exists(path))
				return module.types.get(path);
		return null;
	}

	/**
	 * Finds what a bare name means in another module of this world, for one that names it without importing it.
	 *
	 * Haxe refuses that. The compiled back ends have always taken it, so every mode does: the module added last answers
	 * first.
	 *
	 * @param name The name.
	 * @return What it stands for there, or null when no module knows it.
	 */
	public function borrow(name:String):Dynamic {
		var modules:Array<Module> = inOrder();
		var at:Int = modules.length;

		while (--at >= 0) {
			var module:Module = modules[at];
			if (!module.started && !module.starting && module.interp.environment == this)
				module.start(this);

			var found:Dynamic = module.interp.imports.kept(name);
			if (found != null)
				return found;
		}

		return null;
	}

	/** @return The `import.hx` files of this world that import for a module, the outermost first. */
	@:allow(hxscript.Module)
	function sharedBy(module:Module):Array<Module> {
		var found:Array<Module> = [];
		var pack:Array<String> = module.pack ?? [];
		for (at in 0...pack.length + 1) {
			var one:Null<Module> = modules.get(TypeTools.pathToString('import', pack.slice(0, at)));
			if (one != null && one.isShared)
				found.push(one);
		}
		return found;
	}

	/** @return The modules in the order they were added, the same on every platform. */
	function inOrder():Array<Module> {
		if (ordered == null) {
			ordered = [for (module in modules) module];
			ordered.sort((a, b) -> turns.get(a.path).at - turns.get(b.path).at);
		}

		return ordered;
	}

	/**
	 * Runs the full startup across every module in phases (`init` all, then `start` all, then
	 * `startTypes` all) so a module can reference another before either has finished. Then the statics of all types get
	 * their first values, see `Starter`, and finally the `onInitialized` callbacks fire with the combined type table.
	 */
	public function start():Void {
		var allTypes:Map<String, IScriptedType> = [];
		var modules:Array<Module> = inOrder();

		starter.begin();

		for (module in modules)
			module.init(this);

		for (module in modules)
			module.start(this);

		for (module in modules) {
			module.startTypes(this);

			for (n => t in module.types)
				allTypes.set(n, t);
		}

		starter.then(function():Void {
			var i:Int = onInitialized.length;
			while (--i >= 0) {
				if (!onInitialized[i](allTypes))
					onInitialized.remove(onInitialized[i]);
			}
		});
		starter.end();
	}

	/** Snapshots every module's `@:snapshot` statics so a later reload can restore them. */
	public function snapshot():Void {
		for (module in modules)
			module.snapshot();
	}

	/**
	 * Rebuilds the combined `TypeCollection` from every module's declared types, indexing each by
	 * package, module, path, and compile path.
	 *
	 * @return The freshly built collection (also stored in `types`).
	 */
	public function rebuildTypes():TypeCollection {
		importCache.clear();
		ordered = null;
		revision++;

		for (module in modules) {
			var turn:Null<{module:Module, at:Int}> = turns.get(module.path);
			if (turn == null || turn.module != module)
				turns.set(module.path, {module: module, at: ++added});
		}

		var map:TypeMap = {
			byPackage: [],
			byModule: [],
			byPath: [],
			byCompilePath: [],
			all: []
		};

		/** Gives a path to a type, unless the one that has it comes first: the one its module is named after, then others that are not private. */
		function put(path:String, info:TypeInfo):Void {
			var there:Null<Array<TypeInfo>> = map.byCompilePath[path];
			if (there == null || standing(info) >= standing(there[0]))
				map.byCompilePath[path] = [info];
		}

		/**
		 * Records every type a module declares, so other modules in this environment can name them.
		 *
		 * @param module The module to index.
		 */
		function makeTypeInfo(module:Module) {
			var pack:String = module.pack.join('.');

			for (type in module.inOrder()) {
				if (module.types.get(type.path) != type)
					continue;

				var k:String = 'class';
				var isInterface:Bool = false;
				var structural:Bool = false;

				if (type is ScriptedEnum)
					k = 'enum';
				else if (type is ScriptedInterface)
					isInterface = true;
				else if (type is ScriptedTypedef) {
					k = 'typedef';
					structural = cast(type, ScriptedTypedef).structural;
				}

				var info:TypeInfo = {
					kind: k,
					module: module.path,
					pack: type.pack,
					name: type.name,
					isInterface: isInterface,
					structural: structural,
					isPrivate: type.pack.length > module.pack.length && type != module.moduleFields
				};

				map.all.push(info);

				put(TypeTools.pathToString(info.name, info.pack), info);
				if (info.isPrivate)
					put(TypeTools.pathToString(info.name, module.pack), info);
				map.byPath[info.module + (info.module.length == 0 ? '' : '.') + info.name] = [info];

				map.byModule[info.module] ??= [];
				map.byModule[info.module].push(info);

				map.byPackage[pack] ??= [];
				map.byPackage[pack].push(info);
			}
		}

		for (module in inOrder())
			makeTypeInfo(module);

		return types = new TypeCollection(map);
	}

	/** @return Which of two types with one path it is that has it, the higher one. */
	static function standing(info:TypeInfo):Int {
		return info.isPrivate ? 0 : StringTools.endsWith('.' + info.module, '.' + info.name) ? 2 : 1;
	}
}
