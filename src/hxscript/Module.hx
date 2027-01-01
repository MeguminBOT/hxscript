package hxscript;

import hxscript.runtime.ImportModule;
import hxscript.types.*;
import hxscript.syntax.Parser;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.runtime.Reference;
import hxscript.syntax.ExprTools;
import hxscript.types.TypeTools;

/**
 * A single parsed source unit: one script string compiled into a set of scripted types (classes, interfaces,
 * enums, typedefs) plus its module-level fields, all sharing one `Interp`.
 */
class Module {
	/** Per-type-path saved statics, keyed by type path, used to restore `@:snapshot` fields on reload. */
	public static var snapshots:Map<String, Map<String, Dynamic>> = [];

	/** The module's short type name. */
	public var name:String;

	/** Source origin used for error positions (usually the file path). */
	public var origin:String;

	/** The package segments this module lives in. */
	public var pack:Array<String>;

	/** Fully-qualified module path (`pack.name`). */
	public var path(get, never):String;

	/** The parser that produced this module's declarations. */
	public var parser:Parser = new Parser();

	/** The interpreter that runs this module's program and hosts its variables/imports. */
	public var interp:Interp = null;

	/** The parsed declarations, in source order. */
	public var decls:Array<ModuleDecl> = [];

	/** The source it was parsed from, or null when it was handed its declarations. */
	public var text(default, null):Null<String> = null;

	/** Whether this is an `import.hx`, which imports for every module of its package and of those below it. */
	public var isShared(get, never):Bool;

	/** The `import.hx` files that import for this module, the outermost first. */
	var shared:Array<Module> = [];

	/** How many of the declarations are those of `shared`. */
	var lent:Int = 0;

	/**
	 * Types declared by this module, keyed by their fully-qualified path. The one the module is named after has the path of
	 * the module as well when it is `private`.
	 */
	public var types:Map<String, IScriptedType> = [];

	/** The same types in source order, which is the order they start in. */
	var declared:Array<IScriptedType> = [];

	/** What gives the statics of its types their first values when it belongs to no world. */
	public var starter(default, null):Starter;

	/** Synthetic host class holding the module's top-level fields, or null if it declares none. */
	public var moduleFields:ScriptedClass = null;

	/** Callbacks run once `startTypes` completes; returning false removes the callback. */
	public var onInitialized:Array<Map<String, IScriptedType>->Bool> = [];

	/** Other modules merged into this one at `start` (imports, and cross-file dependencies). */
	public var subModules:Array<Module> = [];

	/** True while `start` is running the module-level program (guards against re-entrant starts). */
	public var starting:Bool = false;

	/** True once the module-level program has finished running. */
	public var started:Bool = false;

	/** What stopped the module-level program, or null. */
	public var failure(default, null):Null<String> = null;

	/** Whether the typedefs and the module-level fields have been initialized since the program last ran. */
	var namesStarted:Bool = false;

	/** The interpreter's variable table (module-level values). */
	public var variables(get, never):hxscript.runtime.Bindings;

	/** @return Whether this is an `import.hx`. */
	inline function get_isShared():Bool {
		return name == 'import' && !(this is ImportModule);
	}

	/** @return The interpreter's variable table. */
	inline function get_variables():hxscript.runtime.Bindings {
		return interp.variables;
	}

	/**
	 * Creates a module and immediately parses its source.
	 *
	 * @param string The script source to parse.
	 * @param name The module's short type name.
	 * @param pack The package segments the module lives in.
	 * @param origin Source origin used for error positions (usually the file path).
	 */
	public function new(string:String, name:String = 'Module', pack:Array<String>, origin:String = 'hscript'):Void {
		hxscript.setup.Boot.ensure();

		starter = new Starter(null, this);
		parser.allowTypes = parser.allowJSON = true;
		interp = Type.createInstance(Config.interpClass, [null, this]);

		this.origin = origin;
		this.name = name;
		this.pack = cleanPack(pack);

		parse(string);
	}

	/**
	 * Drops the segments of a package that name nothing.
	 *
	 * A host that derives a package from a directory path reaches the source root with
	 * `''.split('/')`, which is `['']` and not `[]`. Both name the root package, but every compile
	 * path built from the first one gains a leading dot, so the environment indexed the module's
	 * types under `.Name` while every lookup asked for `Name` and a sibling in the root package
	 * could not be found at all.
	 *
	 * @param pack The package segments; null is kept, because a module with no package at all is a
	 *             different thing from one in the root package and the interpreter reads them apart.
	 * @return The segments that name something.
	 */
	static function cleanPack(pack:Array<String>):Array<String> {
		if (pack == null)
			return null;

		for (segment in pack)
			if (segment == null || segment.length == 0)
				return pack.filter(s -> s != null && s.length > 0);

		return pack;
	}

	/**
	 * Parses `string` into `decls` and `types`, replacing any previous parse. Parse errors are routed
	 * to `onParsingError` and leave the declarations collected so far in place.
	 *
	 * @param string The script source to parse.
	 * @return The parsed declarations (also stored in `decls`).
	 */
	public function parse(string:String):Array<ModuleDecl> {
		load([]);
		hxscript.error.Sources.remember(origin, string);

		try {
			load(parser.parseModule(string, origin, pack, isShared));
		} catch (e:haxe.Exception) {
			hxscript.error.Sink.caught(e, PParse);
			onParsingError(e);
		}

		text = string;
		return decls;
	}

	/**
	 * Builds the types of declarations that are parsed already, in place of whatever the module held before.
	 *
	 * @param list The declarations.
	 */
	public function load(list:Array<ModuleDecl>):Void {
		text = null;
		lent = 0;
		decls.resize(0);
		types.clear();
		declared.resize(0);

		for (decl in list) {
			decls.push(decl);

			var type:IScriptedType = loadType(decl);

			if (type != null) {
				types.set(type.path, type);
				if (type.name == name)
					types.set(TypeTools.pathToString(name, pack), type);
				declared.push(type);
			}
		}
	}

	/** @return The types it declares in the order they are written in, the class that holds its fields behind them. */
	public function inOrder():Array<IScriptedType> {
		return moduleFields == null ? declared : declared.concat([moduleFields]);
	}

	/**
	 * Takes over what the `import.hx` files around this module import, in front of what it imports itself.
	 *
	 * @param modules Those, the outermost first.
	 */
	function share(modules:Array<Module>):Void {
		var at:Int = decls.length > 0 && decls[0].d.match(DPackage(_)) ? 1 : 0;
		decls.splice(at, lent);
		shared = modules;
		lent = 0;
		for (module in modules)
			for (decl in module.decls)
				if (!decl.d.match(DPackage(_)))
					decls.insert(at + lent++, decl);
	}

	/** @return Everything it was parsed from, what `import.hx` files give it included, or null when it was handed its declarations. */
	public function wholeText():Null<String> {
		return text == null || shared.length == 0 ? text : [for (module in shared) module.text ?? ''].concat([text]).join('\n');
	}

	/**
	 * Builds the runtime type for one declaration. Top-level `DField`s have no type of their own;
	 * they are collected onto a synthetic `<name>_Fields_` host class (created on first field).
	 *
	 * @param decl The module declaration to realize.
	 * @return The created type, or null for declarations that produce no standalone type (e.g. fields).
	 */
	public function loadType(decl):IScriptedType {
		return switch (decl.d) {
			default:
				null;
			case DClass(m):
				new ScriptedClass(m, this);
			case DInterface(m):
				new ScriptedInterface(m, this);
			case DEnum(m):
				new ScriptedEnum(m, this);
			case DTypedef(m):
				new ScriptedTypedef(m, this);
			case DAbstract(m):
				new ScriptedAbstract(m, this);
			case DField(m):
				var fieldsPath:String = TypeTools.pathToString('_$name.${name}_Fields_', pack);
				var t:ScriptedClass = cast types.get(fieldsPath);

				var d:FieldDecl = {
					name: m.name,
					meta: m.meta,
					kind: m.kind,
					access: (m.isPrivate ? [AStatic, APrivate] : [AStatic, APublic])
				};

				if (t == null) {
					var fieldsModule:ClassDecl = {
						name: '${name}_Fields_',
						params: [],
						meta: [],
						fields: [d],
						isExtern: false,
						isPrivate: false,
						implement: null,
						extend: null,
					};

					var cl = new ScriptedClass(fieldsModule, this);
					cl.pack = cl.pack.copy();
					cl.pack.push('_$name');
					cl.path = TypeTools.pathToString(cl.name, cl.pack);

					moduleFields = cl;

					types.set(fieldsPath, cl);
				} else {
					@:privateAccess t.decl.fields.push(d);
				}

				null;
		}
	}

	/**
	 * Seeds the interpreter from `environment` and imports every declared type by name. Enum
	 * constructors (and enum-abstract constants) are additionally imported unqualified, so
	 * same-module code refers to `Foo` rather than `MyEnum.Foo`, matching Haxe.
	 *
	 * @param environment The world whose variables are copied in and against which types resolve; may be null for a standalone module.
	 */
	public function init(?environment:Environment):Void {
		hxscript.proxy.TypeProxy.environment = environment;
		interp.environment = environment;
		if (environment != null && !isShared)
			share(environment.sharedBy(this));
		setDefaults();

		if (environment != null) {
			for (k => v in environment.variables)
				if (!variables.exists(k))
					variables.set(k, v);
		}

		interp.hold(moduleFields == null ? declared : declared.concat([moduleFields]));
	}

	/**
	 * Merges each submodule (imports contribute their usings/imports; other dependencies contribute
	 * their main type) and runs the module-level program. Runtime errors are routed to `onProgramError`.
	 *
	 * @param environment The world used to start imported submodules; may be null.
	 */
	public function start(?environment:Environment):Void {
		hxscript.proxy.TypeProxy.environment = environment;
		try {
			if (decls.length == 0) {
				started = true;
				return;
			}

			starting = true;
			failure = null;

			for (module in subModules) {
				if (module is ImportModule) {
					module.start(environment);

					var before:Array<Dynamic> = interp.usings.splice(0, interp.usings.length);
					for (u in module.interp.usings.concat(before))
						if (!interp.usings.contains(u))
							interp.usings.push(u);
					interp.share(module.interp);
				} else {
					var mainType:IScriptedType = module.types.get(module.path);

					if (mainType != null)
						module.interp.imports.set(mainType.name, mainType);
				}
			}

			interp.canInit = true;
			interp.executeModule(decls, path);

			starting = false;
			started = true;
		} catch (e:haxe.Exception) {
			failure = e.message;
			hxscript.error.Sink.caught(e, PRun, 'module $path');
			onProgramError(e);
		}
	}

	/**
	 * Initializes one type, starting the module first if needed. Re-entrant and idempotent: a type
	 * already initializing, initialized, or failed is returned untouched, and errors mark it failed
	 * (routed to `onTypeError`) rather than propagating. Its statics get their first values when no other start is
	 * going on around this one.
	 *
	 * @param environment The world the type initializes against; may be null.
	 * @param type The type to initialize.
	 * @return The same `type`, for chaining.
	 */
	public function startType(?environment:Environment, type:IScriptedType):IScriptedType {
		if (type.initializing || type.initialized || type.failed || starting)
			return type;

		hxscript.proxy.TypeProxy.environment = environment;
		if (!started)
			start(environment);

		startNames(environment);
		if (type.initializing || type.initialized || type.failed)
			return type;

		var starter:Starter = environment == null ? this.starter : environment.starter;
		starter.begin();

		try {
			type.initializing = true;
			type.failure = null;

			type.init(environment, interp);

			if (!(type is ScriptedClass || type is ScriptedAbstract)) {
				type.initializing = false;
				type.initialized = true;
			}
		} catch (e:haxe.Exception) {
			type.failed = true;
			type.failure = e.message;
			type.initialized = false;
			type.initializing = false;

			hxscript.error.Sink.caught(e, PType, 'type ${type.name} of module $path');
			onTypeError(e, type);
		}

		starter.end();
		return type;
	}

	/**
	 * Initializes the typedefs and the module-level fields and exposes these unqualified. Every type of the module sees
	 * them, so this comes before the first of the others, whichever module asks for it.
	 *
	 * @param environment The world they initialize against; may be null.
	 */
	function startNames(?environment:Environment):Void {
		if (namesStarted)
			return;

		namesStarted = true;
		var isBringing:Bool = false;
		for (type in declared)
			if (type is ScriptedTypedef) {
				startType(environment, type);
				interp.adopt(cast type);
				isBringing = true;
			}
		if (isBringing)
			for (type in declared)
				interp.bindBrought(type);

		if (moduleFields == null)
			return;
		for (field in @:privateAccess moduleFields.decl.fields)
			interp.bindValue(field.name, RProperty(moduleFields, field.name));
		startType(environment, moduleFields);
	}

	/**
	 * Initializes the module-level fields (exposing them unqualified) and every declared type, and fires the
	 * `onInitialized` callbacks when their statics have their first values.
	 *
	 * @param environment The world the types initialize against; may be null.
	 * @return The module's type table.
	 */
	public function startTypes(?environment:Environment):Map<String, IScriptedType> {
		var starter:Starter = environment == null ? this.starter : environment.starter;
		starter.begin();

		namesStarted = false;
		startNames(environment);

		for (type in declared)
			startType(environment, type);
		for (type in types)
			startType(environment, type);

		starter.then(function():Void {
			var i:Int = onInitialized.length;
			while (--i >= 0) {
				if (!onInitialized[i](types))
					onInitialized.remove(onInitialized[i]);
			}
		});
		starter.end();

		return types;
	}

	/** Saves each type's `@:snapshot` statics into `Module.snapshots` so a later reload can restore them. */
	public function snapshot():Void {
		for (type in types)
			type.snapshot();
		moduleFields?.snapshot();
	}

	/** Resets the interpreter to its default variables/imports and re-binds `module` to this instance. */
	public function setDefaults():Void {
		interp.setDefaults();

		variables.set('module', this);
	}

	/**
	 * Overridable hook invoked when parsing fails.
	 *
	 * @param e The parse exception.
	 */
	public dynamic function onParsingError(e:haxe.Exception):Void {}

	/**
	 * Overridable hook invoked when the module-level program throws. See `onParsingError` for why it
	 * is empty.
	 *
	 * @param e The runtime exception.
	 */
	public dynamic function onProgramError(e:haxe.Exception):Void {}

	/**
	 * Overridable hook invoked when a type fails to initialize. See `onParsingError` for why it is
	 * empty.
	 *
	 * @param e The exception thrown during initialization.
	 * @param type The type that failed.
	 */
	public dynamic function onTypeError(e:haxe.Exception, type:IScriptedType):Void {}

	/** @return The fully-qualified module path (`pack.name`), or just `name` when the package is empty. */
	function get_path():String {
		var path:String = pack.join('.');

		if (path.length > 0) {
			return ('$path.$name');
		} else {
			return name;
		}
	}
}
