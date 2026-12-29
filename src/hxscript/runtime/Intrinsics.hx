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

	/** The methods of a list that look for a value in it. */
	static final SEARCHING:Array<String> = ['indexOf', 'lastIndexOf', 'contains', 'remove'];

	/**
	 * @param f A method of a list.
	 * @param v What it is given first.
	 * @return Whether it looks for a value of an enum on hxcpp, whose library may end the process when it compares two.
	 */
	public static inline function searches(f:String, v:Dynamic):Bool {
		return #if cpp v != null && HaxeReflect.isEnumValue(v) && SEARCHING.contains(f) #else false #end;
	}

	/**
	 * Looks for a value in a list the way a method of it does.
	 *
	 * @param list The list.
	 * @param f The method.
	 * @param args What it is given.
	 * @return What the method answers.
	 */
	public static function search(list:Array<Dynamic>, f:String, args:Array<Dynamic>):Dynamic {
		var isBackwards:Bool = f == 'lastIndexOf';
		var from:Null<Int> = args.length > 1 ? args[1] : null;
		var at:Int = from ?? (isBackwards ? list.length - 1 : 0);
		if (at < 0)
			at += list.length;
		if (at < 0 && !isBackwards)
			at = 0;
		if (at >= list.length && isBackwards)
			at = list.length - 1;

		while (at >= 0 && at < list.length && !TypeProxy.isSame(list[at], args[0]))
			at += isBackwards ? -1 : 1;
		var isFound:Bool = at >= 0 && at < list.length;

		switch (f) {
			case 'contains':
				return isFound;
			case 'remove':
				if (isFound)
					list.splice(at, 1);
				return isFound;
			case _:
				return isFound ? at : -1;
		}
	}

	static function isEnumValue(o:Dynamic):Bool {
		return o is ICustomEnumValueType || HaxeReflect.isEnumValue(o);
	}

	static function isEnum(o:Dynamic):Bool {
		return o is ICustomEnumType || TypeTools.isEnumType(o);
	}
}
