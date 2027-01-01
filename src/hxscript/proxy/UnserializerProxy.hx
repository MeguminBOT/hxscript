package hxscript.proxy;

import haxe.Unserializer;
import hxscript.Config;
import hxscript.runtime.ScriptedEnumMap;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;

/** Stands in for `haxe.Unserializer`, so that what `SerializerProxy` wrote down becomes objects of scripts again. */
@:keep
class UnserializerProxy extends Unserializer {
	/** `haxe.Unserializer.DEFAULT_RESOLVER`. */
	public static var DEFAULT_RESOLVER(get, set):TypeResolver;

	/** The name of the class of Haxe's own resolver, which finds every type of the host. */
	static inline final PLAIN:String = 'haxe._Unserializer.DefaultResolver';

	/** Haxe's own resolver, once a script was given another one for it. */
	static var plain:Null<TypeResolver> = null;

	/** What a script is given in its place, made for the first one: it finds what a script may reach. */
	static var reaching:Null<TypeResolver> = null;

	static function get_DEFAULT_RESOLVER():TypeResolver {
		return shown(Unserializer.DEFAULT_RESOLVER);
	}

	static function set_DEFAULT_RESOLVER(v:TypeResolver):TypeResolver {
		Unserializer.DEFAULT_RESOLVER = v != null && v == reaching ? plain : v;
		return v;
	}

	/** @return The resolver a script is told of: another one for Haxe's own. */
	static function shown(resolver:Null<TypeResolver>):Null<TypeResolver> {
		var type:Null<Class<Dynamic>> = Type.getClass(resolver);
		if (type == null || Type.getClassName(type) != PLAIN)
			return resolver;

		plain = resolver;
		return reaching ??= cast {
			resolveClass: (name:String) -> (TypeProxy.resolveClass(name) : Dynamic),
			resolveEnum: (name:String) -> (TypeProxy.resolveEnum(name) : Dynamic)
		};
	}

	/** @return What finds the types of this text. */
	override public function getResolver():TypeResolver {
		return shown(super.getResolver());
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
				var type:Dynamic = name == 'haxe.ds.EnumValueMap' ? ScriptedEnumMap : ask('resolveClass', name);

				if (type == null || ConfigUtil.typeIsBlacklisted(type))
					throw 'Class not found $name';
				if (type is ScriptedClass || type != Type.resolveClass(name))
					return kind == 'A'.code ? type : object(type, kind == 'C'.code);

				pos = from;
				scache.resize(texts);

			case 'B'.code | 'w'.code | 'j'.code:
				var from:Int = pos++;
				var texts:Int = scache.length;
				var name:String = unserialize();
				var type:Dynamic = ask('resolveEnum', name);

				if (type == null || ConfigUtil.typeIsBlacklisted(type))
					throw 'Enum not found $name';
				if (type is ScriptedEnum || type != Type.resolveEnum(name))
					return kind == 'B'.code ? type : enumValue(type, kind == 'j'.code);

				pos = from;
				scache.resize(texts);

			case _:
		}

		return super.unserialize();
	}

	/** @return The type the resolver has for a name, where a type of a script comes before one of the host, or null. */
	function ask(method:String, name:String):Dynamic {
		var from:Dynamic = getResolver();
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

	function enumValue(type:Dynamic, byIndex:Bool):Dynamic {
		var name:Null<String> = null;

		if (byIndex) {
			pos++;
			var index:Int = readDigits();
			name = TypeProxy.getEnumConstructs(type)[index];
			if (name == null)
				throw 'Unknown enum index ${TypeProxy.getEnumName(type)}@$index';
		} else {
			name = unserialize();
		}

		if (get(pos++) != ':'.code)
			throw 'Invalid enum format';

		var held:Array<Dynamic> = [for (_ in 0...readDigits()) unserialize()];
		var v:Dynamic = TypeProxy.createEnum(type, name, held);
		cache.push(v);
		return v;
	}
}
