package hxscript.types;

import hxscript.Environment;
import hxscript.lib.stdlib.Abstracts;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;

using hxscript.types.TypeCollection;

/** Path and type-resolution helpers shared by the parser, interpreter and emitter. */
class TypeTools {
	/** The members of a text, which reflection does not list. */
	static final OF_TEXT:Array<String> = [
		'length', 'charAt', 'charCodeAt', 'indexOf', 'lastIndexOf', 'split', 'substr', 'substring', 'toLowerCase', 'toUpperCase', 'toString'
	];

	/**
	 * @param v A value.
	 * @param name A name.
	 * @return Whether it has no member of that name itself, or null for null and for a structure without such a field: these
	 *         do not tell whether their type has one.
	 */
	public static function isWithout(v:Dynamic, name:String):Null<Bool> {
		if (v is ScriptedAbstractValue) {
			var box:ScriptedAbstractValue = cast v;
			if (box.owner.impl.declares(name))
				return false;
			return box.owner.forwards(name) ? isWithout(box.under(), name) : true;
		}
		if (v is ScriptedEnumValue || v is ScriptedEnum)
			return true;
		if (v is ScriptedClass)
			return !(cast v : ScriptedClass).declares(name);
		if (v != null && !AbstractTools.isStructure(v))
			return lacks(v, name);
		return v != null && ReflectProxy.hasField(v, name) ? false : null;
	}

	/** The members of an array, which reflection does not list. */
	static final OF_ARRAY:Array<String> = [
		'length', 'concat', 'join', 'pop', 'push', 'reverse', 'shift', 'slice', 'sort', 'splice', 'toString', 'unshift', 'insert', 'remove', 'contains',
		'indexOf', 'lastIndexOf', 'copy', 'iterator', 'keyValueIterator', 'map', 'filter', 'resize'
	];

	/** @return Whether nothing says that a value has a member of a name. */
	public static function lacks(v:Dynamic, name:String):Bool {
		if (v is IScriptedInstance) {
			var kind:Dynamic = TypeProxy.getClass(v);
			return kind is ScriptedClass && !(cast kind : ScriptedClass).hasMember(name);
		}
		if (v is String || v is Array || v is Float || v is Bool || ReflectProxy.hasField(v, name))
			return !answers(v, name);

		var kind:Null<Class<Dynamic>> = Type.getClass(v);
		if (kind == null)
			return true;

		var members:Array<String> = Type.getInstanceFields(kind);
		return members.indexOf(name) < 0 && members.indexOf('get_$name') < 0;
	}

	/** @return Whether what a value has shows in its fields: a structure, or an object of a script's class. */
	public static function isPlain(v:Dynamic):Bool {
		return !(v is String || v is Array) && (v is IScriptedInstance || Type.getClass(v) == null);
	}

	/**
	 * @param v A value.
	 * @param name A name.
	 * @return Whether it has a field or a method called that. An object of a compiled class is taken to have it, since
	 *         the build may have left out what says so.
	 */
	public static function answers(v:Dynamic, name:String):Bool {
		if (v is Float || v is Bool)
			return false;
		if (v is String)
			return OF_TEXT.contains(name);
		if (v is Array)
			return OF_ARRAY.contains(name);
		if (ReflectProxy.hasField(v, name))
			return true;

		return v is IScriptedInstance || Type.getClass(v) != null;
	}

	/**
	 * Whether a value is a class, portably.
	 *
	 * `v is Class` is false for python's builtins, so dispatch leaning on it skips every branch meant
	 * for a class there. Only python widens the test: on neko `Type.getClassName` answers for
	 * instances too, and widening it there breaks every call that goes through this.
	 *
	 * @param v The value to test.
	 * @return True if it is a class.
	 */
	public static inline function isClass(v:Dynamic):Bool {
		#if python
		return v != null && ((v is Class) || Type.getClassName(cast v) != null);
		#else
		return v is Class;
		#end
	}

	/**
	 * Whether a resolved type is an enum, portably.
	 *
	 * **`v is Enum` decides nothing on hxcpp.** A class and an enum are the same runtime object
	 * there, so both tests answer true of both kinds, and a chain that asks `is Class` first takes
	 * every enum down the class branch. That is what left `import haxe.ds.Option;` binding the type
	 * and none of its constructors: `None` kept whatever meaning something else had given it, and the
	 * script read a constant of an unrelated enum abstract where every other target read `None`.
	 *
	 * The name is what separates them, since only an enum answers `Type.resolveEnum`. Asked of the
	 * type rather than of a value, which is the safe half of reflection here: `Type.getEnumName` ends
	 * the hxcpp process for something that is not an enum, and `getClassName` answers for both.
	 *
	 * @param v The resolved type.
	 * @return True if it is an enum.
	 */
	public static function isEnumType(v:Dynamic):Bool {
		if (v == null)
			return false;

		#if cpp
		var name:Null<String> = Type.getClassName(v);
		return name != null && Type.resolveEnum(name) != null;
		#else
		return v is Enum;
		#end
	}

	/**
	 * @param t A type of a script or of the host.
	 * @return Its full path, or null.
	 */
	public static function pathOf(t:Dynamic):Null<String> {
		if (t is IScriptedType)
			return (cast t : IScriptedType).path;
		if (isEnumType(t))
			return Type.getEnumName(t);

		return isClass(t) ? Type.getClassName(t) : null;
	}

	/** @return The text of a class, an enum or an interface with a path, as the platform writes that of its own. */
	public static function textOf(path:String):String {
		#if hl
		var at:Int = path.lastIndexOf('.') + 1;
		return path.substr(0, at) + '$' + path.substr(at);
		#else
		return path;
		#end
	}

	/**
	 * Joins a package and name into a dotted path.
	 *
	 * @param name The type or field name.
	 * @param pack The package segments; may be null or empty.
	 * @return `pack.name`, or just `name` when the package is empty.
	 */
	public static inline function pathToString(name:String, ?pack:Array<String>):String {
		var pack:String = (pack?.join('.') ?? '');
		return (pack.length > 0 ? '$pack.$name' : name);
	}

	/**
	 * @param module The module that declares a type, if any.
	 * @param isPrivate Whether the type is `private`.
	 * @return The package the type is in. The private types of a module have one of their own, as in Haxe, so that those
	 *         of two modules may be called the same.
	 */
	public static function packOf(module:Null<Module>, isPrivate:Bool):Array<String> {
		var pack:Array<String> = module?.pack ?? [];
		return module == null || !isPrivate ? pack : pack.concat(['_' + module.name]);
	}

	/**
	 * Heuristic for whether an identifier names a type (starts with an upper-case letter).
	 *
	 * @param id The identifier.
	 * @return True if it looks like a type name.
	 */
	public static inline function isTypeIdentifier(id:String):Bool {
		var first:Int = StringTools.fastCodeAt(id, 0);
		return !(first >= 'a'.code && first <= 'z'.code);
	}

	/**
	 * Resolves a dotted path to a runtime type, trying (in order) a scripted type in the environment,
	 * an abstract, a class, then an enum. Rewrites the path to its compile path first if the
	 * collection knows it.
	 *
	 * @param path The type path to resolve.
	 * @param env An optional world to consult for scripted types.
	 * @return The resolved type, or null if unknown.
	 */
	public static function resolve(path:String, ?env:Environment):Dynamic {
		var hops:Int = 0;
		var isAbstract:Bool = false;

		while (hops < TYPEDEF_DEPTH) {
			var info = (TypeCollection.main.fromPath(path) ?? TypeCollection.main.fromCompilePath(path) ?? env?.types.fromPath(path));
			if (info == null)
				break;

			var found:TypeInfo = info[0];
			isAbstract = found.kind == 'abstract' && found.module != 'StdTypes';
			var next:String = TypeCollection.compilePath(found.typedefType ?? found);
			if (found.typedefType == null || next == path) {
				path = next;
				break;
			}

			path = next;
			hops++;
		}

		var type:Dynamic = env?.typeAt(path);
		type ??= Abstracts.resolve(path);

		if (type != null)
			return type;

		#if eval
		/** eval has an empty class for each abstract, which nothing is a value of but for `Int`, `Float` and `Bool`. */
		if (isAbstract)
			return null;
		#end

		/**
		 * The class table is asked first and its answer is only taken when it really is a class.
		 *
		 * `resolveClass` does not answer null for an enum on every target: on HashLink it hands back
		 * an object that is neither a class nor the enum, and taking it meant `haxe.ds.Option.Some`
		 * was a field of something with no fields. Asking the enum table second, and falling back to
		 * whatever the class table said only when nothing better exists, keeps every target answering
		 * with the type the script named.
		 */
		var asClass:Dynamic = TypeProxy.resolveClass(path);

		if (asClass != null && isClass(asClass))
			return asClass;

		var asEnum:Dynamic = TypeProxy.resolveEnum(path);
		if (asEnum == null)
			return asClass;

		TypeParams.meet(asEnum);
		return asEnum;
	}

	/** How many typedef hops `resolve` follows before giving up, so a cycle cannot spin. */
	static inline var TYPEDEF_DEPTH:Int = 8;

	/**
	 * Lists the importable types at a path (a package's types, or a single module/type). Classes,
	 * enums, and abstracts pass through; typedefs naming a type and those of scripts are included, while
	 * others warn when the path is theirs (unless suppressed).
	 *
	 * @param path The package, module, or type path.
	 * @param fromPack Whether `path` names a package (list all its types) rather than a single module/type.
	 * @param canIgnoreWarnings Suppress the "unsupported import" warnings.
	 * @param collection The collection to search; defaults to the global one.
	 * @return The importable type infos, or null if the path is unknown.
	 */
	public static inline function listTypes(path:String, fromPack:Bool = false, canIgnoreWarnings:Bool = false,
			?collection:TypeCollection):Array<TypeInfo> {
		var typeInfos:Array<TypeInfo> = [];

		collection ??= TypeCollection.main;
		if (fromPack) {
			typeInfos = collection.fromPackage(path);
		} else {
			typeInfos = (collection.fromModule(path) ?? collection.fromPath(path) ?? collection.fromCompilePath(path));
		}

		if (typeInfos == null)
			return null;

		var mainAttraction:Dynamic = (collection.fromPath(path) ?? collection.fromCompilePath(path));
		var types:Dynamic = [];
		for (type in typeInfos) {
			if (type.kind == 'class' || type.kind == 'enum' || type.kind == 'abstract') {
				types.push(type);
			} else if (type.kind == 'typedef' && (type.typedefType != null || collection != TypeCollection.main)) {
				types.push(type);
			} else if (mainAttraction != null && type == mainAttraction[0] && !canIgnoreWarnings) {
				if (type.kind == 'typedef') {
					if (!(type.structural == true)) {
						trace('(${type.fullPath()}) this typedef\'s target type is unsupported');
					}
					continue;
				}

				trace('(${type.fullPath()}) ${type.kind} import is currently unsupported');
			}
		}

		return types;
	}

	/**
	 * Like `listTypes`, but searches several collections and concatenates the results.
	 *
	 * @param path The package, module, or type path.
	 * @param fromPack Whether `path` names a package rather than a single module/type.
	 * @param canIgnoreWarnings Suppress the "unsupported import" warnings.
	 * @param collections The collections to search (nulls are skipped).
	 * @return The combined type infos, or null if none matched.
	 */
	public static inline function listTypesEx(path:String, fromPack:Bool = false, canIgnoreWarnings:Bool = false,
			collections:Array<TypeCollection>):Array<TypeInfo> {
		var types:Array<TypeInfo> = null;

		for (collection in collections) {
			if (collection == null)
				continue;

			var newTypes:Array<TypeInfo> = listTypes(path, fromPack, canIgnoreWarnings, collection);
			if (newTypes == null)
				continue;

			types = (types == null ? newTypes : types.concat(newTypes));
		}

		return types;
	}
}
