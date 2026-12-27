package hxscript.proxy;

/** Stands in for `haxe.EnumTools.EnumValueTools`, of which a compiled program keeps nothing. */
@:keep
class EnumValueToolsProxy {
	/**
	 * @param a A value of an enum.
	 * @param b Another.
	 * @return Whether they have the same constructor and equal arguments.
	 */
	public static function equals(a:Dynamic, b:Dynamic):Bool {
		return TypeProxy.enumEq(a, b);
	}

	/**
	 * @param e A value of an enum.
	 * @return The name of its constructor.
	 */
	public static function getName(e:Dynamic):String {
		return TypeProxy.enumConstructor(e);
	}

	/**
	 * @param e A value of an enum.
	 * @return Its arguments.
	 */
	public static function getParameters(e:Dynamic):Array<Dynamic> {
		return TypeProxy.enumParameters(e);
	}

	/**
	 * @param e A value of an enum.
	 * @return The place of its constructor.
	 */
	public static function getIndex(e:Dynamic):Int {
		return TypeProxy.enumIndex(e);
	}
}
