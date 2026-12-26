package hxscript.runtime;

import Reflect as HaxeReflect;
import hxscript.proxy.TypeProxy;
import hxscript.proxy.TypeProxy.ICustomEnumType;
import hxscript.proxy.TypeProxy.ICustomEnumValueType;

/**
 * Methods Haxe's compiler gives a value that has none of the name when it runs: those of every enum and enum value,
 * and those of the arguments a `...rest` parameter collects.
 */
class Intrinsics {
	/**
	 * @param o The receiver.
	 * @param f The method's name.
	 * @return Whether it is one of them.
	 */
	public static function has(o:Dynamic, f:String):Bool {
		return switch (f) {
			case 'getIndex' | 'getParameters' | 'equals': isEnumValue(o);
			case 'getName': isEnumValue(o) || isEnum(o);
			case 'getConstructors' | 'createByName' | 'createByIndex' | 'createAll': isEnum(o);
			case 'toArray' | 'append' | 'prepend': o is Array;
			case _: false;
		}
	}

	/**
	 * Calls one of them.
	 *
	 * @param o The receiver, one `has` answered true for.
	 * @param f The method's name.
	 * @param args The arguments.
	 * @return What it answers.
	 */
	public static function call(o:Dynamic, f:String, args:Array<Dynamic>):Dynamic {
		switch (f) {
			case 'getIndex':
				return TypeProxy.enumIndex(o);
			case 'getParameters':
				return TypeProxy.enumParameters(o);
			case 'equals':
				return TypeProxy.enumEq(o, args[0]);
			case 'getName':
				return isEnumValue(o) ? TypeProxy.enumConstructor(o) : TypeProxy.getEnumName(o);
			case 'getConstructors':
				return TypeProxy.getEnumConstructs(o);
			case 'createByName':
				return TypeProxy.createEnum(o, args[0], args[1]);
			case 'createByIndex':
				return TypeProxy.createEnumIndex(o, args[0], args[1]);
			case 'createAll':
				return TypeProxy.allEnums(o);
			case 'append':
				return (o : Array<Dynamic>).concat([args[0]]);
			case 'prepend':
				return [args[0]].concat(o);
			case _:
				return (o : Array<Dynamic>).copy();
		}
	}

	static function isEnumValue(o:Dynamic):Bool {
		return o is ICustomEnumValueType || HaxeReflect.isEnumValue(o);
	}

	static function isEnum(o:Dynamic):Bool {
		return o is ICustomEnumType || TypeTools.isEnumType(o);
	}
}
