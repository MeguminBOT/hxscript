package hxscript.runtime;

import hxscript.types.AbstractTools;
import hxscript.types.ArgumentTools;
import hxscript.types.ScriptedAbstract;

/**
 * What `new` means when an instruction cannot say it.
 *
 * cppia builds an object with a `NEW` opcode naming a class and how many arguments there are. An abstract of the host has
 * no class. And an optional parameter in the middle a call leaves out is found by the types of the arguments, which only
 * show once they are in hand. The interpreter and the HashLink backend construct through the same helpers.
 */
@:keep
class Construct {
	/** Types by the path emitted for them, misses included, so a repeated `new` costs a map read. */
	static var types:Map<String, Dynamic> = new Map();

	/**
	 * Builds a host type from the arguments a call wrote.
	 *
	 * @param path The type's compile path, as the emitter resolved it.
	 * @param args The arguments as the call wrote them.
	 * @return The constructed value.
	 * @throws String If nothing at runtime answers to that path.
	 */
	public static function make(path:String, args:Array<Dynamic>):Dynamic {
		var type:Dynamic = resolve(path);

		if (type == null)
			throw 'Cannot construct $path, which nothing at runtime answers to';

		if (type is ScriptedAbstract)
			return (cast type : ScriptedAbstract).create(args);

		return hxscript.proxy.TypeProxy.createInstance(type, ArgumentTools.forConstructor(type, args));
	}

	/**
	 * The same construction, opened to the value compiled code holds, which for an abstract is what lies underneath.
	 *
	 * @param path The type's compile path, as the emitter resolved it.
	 * @param args The arguments as the call wrote them.
	 * @return The constructed value.
	 * @throws String If nothing at runtime answers to that path.
	 */
	public static function value(path:String, args:Array<Dynamic>):Dynamic {
		return AbstractTools.underlying(make(path, args));
	}

	/**
	 * @param path A type's compile path.
	 * @return The class or the abstract to construct, or null when there is none.
	 */
	static function resolve(path:String):Dynamic {
		if (types.exists(path))
			return types.get(path);

		var type:Dynamic = AbstractTools.resolve(path);

		if (type == null)
			type = Type.resolveClass(path);

		types.set(path, type);
		return type;
	}
}
