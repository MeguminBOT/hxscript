package hxscript.types;

#if (!macro)
import hxscript.macro.Index;
import hxscript.Environment;
#end

/** Compile-time metadata about one type, used to resolve imports and names without runtime reflection. */
typedef TypeInfo = {
	/** The type kind (`class`, `enum`, `abstract`, `typedef`). */
	var kind:String;

	/** The type's short name. */
	var name:String;

	/** The module the type lives in. */
	var module:String;

	/** The package segments. */
	var pack:Array<String>;

	/** For an abstract, the info of its `_Impl_` class. */
	var ?abstractImpl:TypeInfo;

	/** For a typedef, the info of its aliased type. */
	var ?typedefType:TypeInfo;

	/** Whether the type is an interface. */
	var ?isInterface:Bool;

	/** Whether the type is a structural (anonymous-shape) typedef that erases to `Dynamic`. */
	var ?structural:Bool;

	/** Whether a script declares it `private`. */
	var ?isPrivate:Bool;

	/**
	 * How many arguments the constructor declares, and how many of those are required.
	 */
	var ?ctorArgs:Int;

	var ?ctorRequired:Int;

	/** Whether nobody wrote the constructor: Haxe adds one to a class whose variables begin with values. */
	var ?isCtorAdded:Bool;

	/** The `dynamic` functions of a class, which its objects hold as values that can be replaced. */
	var ?replaceable:Array<String>;

	/**
	 * The constructor's parameters, for a constructor a call may leave a middle one out of.
	 *
	 * `?` for an optional parameter and then a type to test a value against, one per parameter,
	 * separated by `|`. An empty type accepts anything, which is what a parameter is given when
	 * nothing at runtime can answer whether a value is one. `()` stands for any function, `{a,?b}`
	 * for a structure with those fields, `Class`, `Enum`, `EnumValue` and `Map` for any of these, and
	 * several types with `/` between them for a value of one of them.
	 *
	 * Only written when the constructor has an optional parameter with another parameter after it,
	 * because that is the only shape a call can be short of in the middle rather than at the end, or
	 * one for the position of the call, written `@`, or takes a rest argument, written `...` with what
	 * each value of it is. Everything else pads on the right, which every target already does.
	 */
	var ?ctorSkip:String;

	/** The parameters of the class's own methods and static functions of the same kind, by name, written the same. */
	var ?methodSkip:Map<String, String>;

	/**
	 * What static functions take first, by name, for those another class of the build has one of the same name as: only
	 * that tells which of them a `using` means. Types are written as in `ctorSkip`.
	 */
	var ?taken:Map<String, String>;

	/**
	 * The `static inline` constants of a class, by name, in an hxcpp build.
	 *
	 * hxcpp keeps each as a static and lists it among the class's fields, but a read by name answers
	 * null for it, where every other target answers the value.
	 */
	var ?constants:Map<String, Dynamic>;

	/**
	 * How hxcpp calls the methods of a class a script can extend and of an interface, by name, in a build that compiles
	 * scripts to cppia, and the static functions of this library that compiled scripts call.
	 *
	 * One letter for the result and one for each argument: `i` for an `Int`, `f` for a `Float`, `b` for a `Bool`, `s` for
	 * a `String`, `v` for nothing and `o` for an object, a capital for an argument that may be left out. A method that
	 * overrides another is not among them.
	 */
	var ?signatures:Map<String, String>;

	/**
	 * The static variables and properties of a class that hold a function or may hold one, in a build that compiles scripts:
	 * calling one reads it first, as another function may be there each time.
	 */
	var ?callables:Array<String>;

	/**
	 * The fields of a class holding an array of functions, by name, in a HashLink build, each with the signature of the
	 * functions as `macro.Closures` writes it. An argument that takes one goes by the name of the function, `(` and its
	 * place, and one of the constructor by `new(` and that. `?` stands for a single function that is handed an optional
	 * number, which comes by reference.
	 *
	 * The array keeps its functions by that type until it grows, and then nothing at runtime says what it was.
	 */
	var ?functionLists:Map<String, String>;
}

/** The type index, keyed several ways so lookups by path, module, package, or compile path are direct. */
typedef TypeMap = {
	/** Types keyed by compile path (`pack.Name`). */
	var byCompilePath:Map<String, Array<TypeInfo>>;

	/** Types keyed by package. */
	var byPackage:Map<String, Array<TypeInfo>>;

	/** Types keyed by module path. */
	var byModule:Map<String, Array<TypeInfo>>;

	/** Types keyed by full path (`module.Name`). */
	var byPath:Map<String, Array<TypeInfo>>;

	/** Every type, flat. */
	var all:Array<TypeInfo>;
}

/**
 * An index of known types. The compile-time-built `main` collection covers every type in the host
 * build (so scripts can name them without extra reflection cost); an `Environment` builds additional
 * collections for its scripted types.
 */
class TypeCollection {
	#if (!macro)
	/** The collection of every type in the host build, generated at compile time. */
	public static var main(default, never):TypeCollection = new TypeCollection(Index.build());

	/** The backing index. */
	public var types:TypeMap;

	/**
	 * Wraps a prebuilt type map.
	 *
	 * @param map The index to wrap; may be null.
	 */
	public function new(?map:TypeMap) {
		this.types = map;
	}

	/**
	 * Looks up a type by full path (`module.Name`), optionally retrying as a same-named type inside a
	 * module of that path.
	 *
	 * @param path The full path.
	 * @param moduleCheck Whether to retry treating `path` as a module holding a same-named type.
	 * @return The matching infos, or null.
	 */
	public inline function fromPath(path:String, moduleCheck:Bool = true):Array<TypeInfo> {
		var t = types.byPath.get(path);

		if (t == null && moduleCheck) {
			var at:Int = path.lastIndexOf('.');
			var name:String = at < 0 ? '.$path' : path.substring(at);

			return fromPath(path + name, false);
		}

		return t;
	}

	/**
	 * Looks up every type in a module.
	 *
	 * @param path The module path.
	 * @return The module's types, or null.
	 */
	public inline function fromModule(path:String):Array<TypeInfo> {
		return types.byModule.get(path);
	}

	/**
	 * Looks up every type in a package.
	 *
	 * @param path The package.
	 * @return The package's types, or null.
	 */
	public inline function fromPackage(path:String):Array<TypeInfo> {
		return types.byPackage.get(path);
	}

	/**
	 * Looks up a type by compile path (`pack.Name`).
	 *
	 * @param path The compile path.
	 * @return The matching infos, or null.
	 */
	public inline function fromCompilePath(path:String):Array<TypeInfo> {
		return types.byCompilePath.get(path);
	}

	/**
	 * The value of a `static inline` constant of a host class, which hxcpp does not read by name.
	 *
	 * @param owner The class.
	 * @param name The static.
	 * @return Its value, or null when it is not such a constant.
	 */
	public static function constant(owner:Class<Dynamic>, name:String):Dynamic {
		var infos:Array<TypeInfo> = main.fromCompilePath(Type.getClassName(owner));
		var constants:Map<String, Dynamic> = (infos == null ? null : infos[0].constants);
		return constants == null ? null : constants.get(name);
	}

	/**
	 * Gives a `static inline` constant another value for scripts, which is all an assignment to one can do: the host's
	 * own code holds the value it was compiled with.
	 *
	 * @param owner The class.
	 * @param name The static.
	 * @param value The value.
	 */
	public static function keepConstant(owner:Class<Dynamic>, name:String, value:Dynamic):Void {
		var infos:Array<TypeInfo> = main.fromCompilePath(Type.getClassName(owner));
		var constants:Map<String, Dynamic> = (infos == null ? null : infos[0].constants);
		if (constants != null && constants.exists(name))
			constants.set(name, value);
	}

	/**
	 * @param path The compile path of a class or an interface.
	 * @param name A method, or a static function of this library.
	 * @return How hxcpp calls it, as `TypeInfo.signatures` writes it, or null when that is not known.
	 */
	public static function signature(path:String, name:String):Null<String> {
		var at:Null<String> = path;
		while (at != null) {
			var infos:Null<Array<TypeInfo>> = main.fromCompilePath(at);
			var signatures:Null<Map<String, String>> = infos == null || infos.length == 0 ? null : infos[0].signatures;
			var letters:Null<String> = signatures == null ? null : signatures.get(name);
			if (letters != null)
				return letters;

			var type:Null<Class<Dynamic>> = Type.resolveClass(at);
			var above:Null<Class<Dynamic>> = type == null ? null : Type.getSuperClass(type);
			at = above == null ? null : Type.getClassName(above);
		}
		return null;
	}

	/** @return Whether the objects of a class of the host hold a function as a value that can be replaced, which a `dynamic` one is. */
	public static function isReplaceable(type:Class<Dynamic>, name:String):Bool {
		return Lambda.exists(lineage(type), info -> info?.replaceable != null && info.replaceable.contains(name));
	}

	/** @return Whether neither a class of the host nor one above it declares a constructor, so that nothing calls `super()`. */
	public static function isBare(type:Class<Dynamic>):Bool {
		return !Lambda.exists(lineage(type), info -> info == null || info.ctorArgs != null && info.isCtorAdded != true);
	}

	/**
	 * @param type A class of the host.
	 * @return How many arguments the constructor takes that its objects are made with: -1 when they are made without one, and
	 *         null when that is not known.
	 */
	public static function constructorArgs(type:Class<Dynamic>):Null<Int> {
		for (info in lineage(type))
			if (info == null || info.ctorArgs != null)
				return info?.ctorArgs;
		return -1;
	}

	/** @return What is noted about a class of the host and those above it, from it upwards, with null for one nothing is noted about. */
	static function lineage(type:Class<Dynamic>):Array<Null<TypeInfo>> {
		var all:Array<Null<TypeInfo>> = [];
		var at:Null<Class<Dynamic>> = type;
		while (at != null) {
			var infos:Null<Array<TypeInfo>> = main.fromCompilePath(Type.getClassName(at));
			all.push(infos == null || infos.length == 0 ? null : infos[0]);
			at = Type.getSuperClass(at);
		}
		return all;
	}

	/** @return Whether a static of a class of the host is a variable or a property that may hold a function. */
	public static function isCallable(path:String, name:String):Bool {
		var infos:Null<Array<TypeInfo>> = main.fromCompilePath(path);
		return infos != null && infos.length > 0 && infos[0].callables != null && infos[0].callables.contains(name);
	}

	/**
	 * Builds a type's compile path.
	 *
	 * @param info The type info.
	 * @return The `pack.Name` compile path.
	 */
	public static function compilePath(info:TypeInfo):String {
		var typePath:Array<String> = info.pack.copy();
		typePath.push(info.name);
		return typePath.join('.');
	}

	/**
	 * Builds a type's full path.
	 *
	 * @param info The type info.
	 * @return The `module.Name` full path.
	 */
	public static function fullPath(info:TypeInfo):String {
		return (info.module + (info.module.length > 0 ? '.' : '') + info.name);
	}

	/**
	 * Resolves a type info to its runtime type, following a typedef to its target.
	 *
	 * @param info The type info to resolve.
	 * @param env An optional world to consult for scripted types.
	 * @return The runtime type, or null.
	 */
	public static function resolve(info:TypeInfo, ?env:Environment):Dynamic {
		if (info.typedefType != null)
			return TypeTools.resolve(compilePath(info.typedefType), env);

		/**
		 * An enum is asked for as an enum, because the index knows it is one and the runtime does not
		 * answer consistently: on HashLink `Type.resolveClass` hands back something for an enum path
		 * that is neither null nor the enum, so `haxe.ds.Option.Some` became a field of an object with
		 * no fields. Nothing else can tell the two apart at that point; this can, and it is free.
		 */
		if (info.kind == 'enum') {
			var found:Dynamic = hxscript.proxy.TypeProxy.resolveEnum(compilePath(info));
			if (found != null)
				return found;
		}

		return TypeTools.resolve(compilePath(info), env);
	}
	#end
}
