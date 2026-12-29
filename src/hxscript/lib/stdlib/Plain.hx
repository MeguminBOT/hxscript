package hxscript.lib.stdlib;

import haxe.Constraints.IMap;
import haxe.ds.StringMap;
import hxscript.proxy.ReflectProxy;
import hxscript.runtime.AnyMap;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedEnumValue;

/** Makes what a script made readable for compiled code that writes down everything a value holds. */
class Plain {
	/** How many values inside each other are followed. One that holds itself has no end. */
	static inline var DEEPEST:Int = 400;

	/**
	 * Has an object of a script's class written as a structure of its variables, and a value of its enums as the number
	 * of the constructor, which is what `haxe.format.JsonPrinter` makes of compiled ones.
	 *
	 * @param v A value.
	 * @param depth How many values it is in.
	 * @return The value itself when there is nothing of a script in it.
	 */
	public static function of(v:Dynamic, depth:Int = 0):Dynamic {
		if (v == null || v is String || v is Float || v is Bool)
			return v;
		if (depth > DEEPEST)
			throw 'A value that holds itself cannot be written down';
		if (v is AbstractValue)
			return of(AbstractTools.underlying(v), depth);
		if (v is ScriptedEnumValue)
			return (cast v : ScriptedEnumValue).index;
		if (v is AnyMap)
			return of((cast v : AnyMap).made(), depth);

		if (v is Array) {
			var list:Array<Dynamic> = v;
			var changed:Null<Array<Dynamic>> = null;
			for (i in 0...list.length) {
				var held:Dynamic = of(list[i], depth + 1);
				if (held != list[i])
					changed ??= list.slice(0, i);
				changed?.push(held);
			}
			return (changed : Dynamic) ?? v;
		}

		if (v is StringMap) {
			var map:IMap<String, Dynamic> = v;
			var made:StringMap<Dynamic> = new StringMap();
			for (key => held in map)
				made.set(key, of(held, depth + 1));
			return made;
		}

		if (!(v is IScriptedInstance) && !AbstractTools.isStructure(v))
			return v;

		var made:Dynamic = {};
		var changed:Bool = v is IScriptedInstance;
		for (name in ReflectProxy.fields(v)) {
			var held:Dynamic = ReflectProxy.field(v, name);
			var written:Dynamic = ReflectProxy.isFunction(held) ? held : of(held, depth + 1);
			changed = changed || written != held;
			if (!(v is IScriptedInstance && ReflectProxy.isFunction(held)))
				Reflect.setField(made, name, written);
		}
		return changed ? made : v;
	}
}
