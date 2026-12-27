package hxscript.proxy;

/** Stands in for `haxe.EnumTools`, of which a compiled program keeps nothing. */
@:keep
class EnumToolsProxy {
	/**
	 * @param e An enum.
	 * @return Its name, with its package.
	 */
	public static function getName(e:Dynamic):String {
		return TypeProxy.getEnumName(e);
	}

	/**
	 * @param e An enum.
	 * @param constr The name of a constructor.
	 * @param params What it is called with.
	 * @return The value.
	 */
	public static function createByName(e:Dynamic, constr:String, ?params:Array<Dynamic>):Dynamic {
		return TypeProxy.createEnum(e, constr, params);
	}

	/**
	 * @param e An enum.
	 * @param index The place of a constructor.
	 * @param params What it is called with.
	 * @return The value.
	 */
	public static function createByIndex(e:Dynamic, index:Int, ?params:Array<Dynamic>):Dynamic {
		return TypeProxy.createEnumIndex(e, index, params);
	}

	/**
	 * @param e An enum.
	 * @return Every value that takes no arguments.
	 */
	public static function createAll(e:Dynamic):Array<Dynamic> {
		return TypeProxy.allEnums(e);
	}

	/**
	 * @param e An enum.
	 * @return The names of its constructors.
	 */
	public static function getConstructors(e:Dynamic):Array<String> {
		return TypeProxy.getEnumConstructs(e);
	}
}
