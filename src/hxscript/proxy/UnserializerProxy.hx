package hxscript.proxy;

import haxe.Unserializer;
import hxscript.runtime.ScriptedEnumMap;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;

/** Stands in for `haxe.Unserializer`, so that what `SerializerProxy` wrote down becomes objects of scripts again. */
@:keep
class UnserializerProxy extends Unserializer {
	/** `haxe.Unserializer.DEFAULT_RESOLVER`. */
	public static var DEFAULT_RESOLVER(get, set):TypeResolver;

	static function get_DEFAULT_RESOLVER():TypeResolver {
		return Unserializer.DEFAULT_RESOLVER;
	}

	static function set_DEFAULT_RESOLVER(v:TypeResolver):TypeResolver {
		return Unserializer.DEFAULT_RESOLVER = v;
	}

	/**
	 * @param v What `haxe.Serializer` made of a value.
	 * @return The value.
	 */
	public static function run(v:String):Dynamic {
		return new UnserializerProxy(v).unserialize();
	}

	/** @return The next value of the text. */
	override public function unserialize():Dynamic {
		var kind:Int = get(pos);

		switch (kind) {
			case 'c'.code | 'C'.code | 'A'.code:
				var from:Int = pos++;
				var texts:Int = scache.length;
				var name:String = unserialize();
				var type:Dynamic = name == 'haxe.ds.EnumValueMap' ? ScriptedEnumMap : ask('resolveClass', name) ?? TypeProxy.resolveClass(name);

				if (kind == 'A'.code && type is ScriptedClass)
					return type;
				if (kind != 'A'.code && (type is ScriptedClass || type == ScriptedEnumMap))
					return object(type, kind == 'C'.code);

				pos = from;
				scache.resize(texts);

			case 'B'.code | 'w'.code | 'j'.code:
				var from:Int = pos++;
				var texts:Int = scache.length;
				var name:String = unserialize();
				var type:Dynamic = ask('resolveEnum', name) ?? TypeProxy.resolveEnum(name);

				if (type is ScriptedEnum)
					return kind == 'B'.code ? type : enumValue(type, kind == 'j'.code);

				pos = from;
				scache.resize(texts);

			case _:
		}

		return super.unserialize();
	}

	/** @return The type the resolver has for a name, or null. */
	function ask(method:String, name:String):Dynamic {
		var from:Dynamic = resolver;
		var resolve:Dynamic = Reflect.field(from, method);
		return resolve == null ? null : ReflectProxy.callMethod(from, resolve, [name]);
	}

	function object(type:Dynamic, custom:Bool):Dynamic {
		var o:Dynamic = TypeProxy.createEmptyInstance(type);
		cache.push(o);

		if (custom) {
			ReflectProxy.callMethod(o, ReflectProxy.field(o, 'hxUnserialize'), [this]);
			if (get(pos++) != 'g'.code)
				throw 'Invalid custom data';
			return o;
		}

		while (get(pos) != 'g'.code) {
			if (pos >= length)
				throw 'Invalid object';

			var name:Dynamic = unserialize();
			if (!(name is String))
				throw 'Invalid object key';
			ReflectProxy.setField(o, name, unserialize());
		}
		pos++;
		return o;
	}

	function enumValue(type:ScriptedEnum, byIndex:Bool):Dynamic {
		var name:Null<String> = null;

		if (byIndex) {
			pos++;
			var index:Int = readDigits();
			name = type.typeGetEnumConstructs()[index];
			if (name == null)
				throw 'Unknown enum index ${type.path}@$index';
		} else {
			name = unserialize();
		}

		if (get(pos++) != ':'.code)
			throw 'Invalid enum format';

		var held:Array<Dynamic> = [for (_ in 0...readDigits()) unserialize()];
		var v:Dynamic = type.typeCreateEnum(name, held);
		cache.push(v);
		return v;
	}
}
