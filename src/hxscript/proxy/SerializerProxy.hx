package hxscript.proxy;

import haxe.Serializer;
import hxscript.runtime.AnyMap;
import hxscript.runtime.ScriptedEnumMap;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedEnumValue;

/**
 * Stands in for `haxe.Serializer`, which looks at what an object is made of in the host. Here objects, enum values and
 * types of scripts are written down the way compiled ones are.
 */
@:keep
class SerializerProxy extends Serializer {
	/** `haxe.Serializer.USE_CACHE`. */
	public static var USE_CACHE(get, set):Bool;

	static function get_USE_CACHE():Bool {
		return Serializer.USE_CACHE;
	}

	static function set_USE_CACHE(v:Bool):Bool {
		return Serializer.USE_CACHE = v;
	}

	/** `haxe.Serializer.USE_ENUM_INDEX`. */
	public static var USE_ENUM_INDEX(get, set):Bool;

	static function get_USE_ENUM_INDEX():Bool {
		return Serializer.USE_ENUM_INDEX;
	}

	static function set_USE_ENUM_INDEX(v:Bool):Bool {
		return Serializer.USE_ENUM_INDEX = v;
	}

	/**
	 * @param v A value.
	 * @return It as a text.
	 */
	public static function run(v:Dynamic):String {
		var s:SerializerProxy = new SerializerProxy();
		s.serialize(v);
		return s.toString();
	}

	/**
	 * Adds a value to the text.
	 *
	 * @param v The value.
	 */
	override public function serialize(v:Dynamic):Void {
		if (v is AbstractValue)
			serialize(AbstractTools.underlying(v));
		else if (v is AnyMap)
			serialize((cast v : AnyMap).made() ?? new haxe.ds.StringMap<Dynamic>());
		else if (v is ScriptedClass)
			typeOf('A', (cast v : ScriptedClass).path);
		else if (v is ScriptedEnum)
			typeOf('B', (cast v : ScriptedEnum).path);
		else if (v is ScriptedEnumValue)
			enumValue(cast v);
		else if (v is IScriptedInstance)
			object(v, TypeProxy.getClassName(TypeProxy.getClass(v)));
		else if (v is ScriptedEnumMap)
			object(v, 'haxe.ds.EnumValueMap');
		else
			super.serialize(v);
	}

	function typeOf(kind:String, path:String):Void {
		buf.add(kind);
		serializeString(path);
	}

	function enumValue(v:ScriptedEnumValue):Void {
		if (useCache) {
			if (serializeRef(v))
				return;
			cache.pop();
		}

		buf.add(useEnumIndex ? 'j' : 'w');
		serializeString(TypeProxy.getEnumName(v.typeGetEnum()));

		if (useEnumIndex) {
			buf.add(':');
			buf.add(v.index);
		} else {
			serializeString(v.constructor);
		}

		var held:Array<Dynamic> = v.arguments ?? [];
		buf.add(':');
		buf.add(held.length);
		for (argument in held)
			serialize(argument);

		if (useCache)
			cache.push(v);
	}

	function object(v:Dynamic, path:String):Void {
		if (useCache && serializeRef(v))
			return;

		var custom:Dynamic = ReflectProxy.field(v, 'hxSerialize');
		buf.add(custom == null ? 'c' : 'C');

		/** The name comes before the object where one refers back to it by number. */
		if (useCache)
			cache.pop();
		serializeString(path);
		if (useCache)
			cache.push(v);

		if (custom != null) {
			ReflectProxy.callMethod(v, custom, [this]);
			buf.add('g');
			return;
		}

		for (name in ReflectProxy.fields(v)) {
			serializeString(name);
			serialize(ReflectProxy.field(v, name));
		}
		buf.add('g');
	}
}
