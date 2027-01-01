package hxscript.types;

import hxscript.proxy.TypeProxy;

/**
 * A value of an enum the host declares, holding something its constructor would not take: a script's class, for one,
 * where `Type.ValueType` wants a class of the host's.
 */
class HostEnumValue implements ICustomEnumValueType {
	/** The enum. */
	var base:Enum<Dynamic>;

	/** The constructor index. */
	public var index:Int;

	/** The constructor name. */
	#if (js || lua) @:native("constructorName") #end public var constructor:String;

	/** The constructor arguments. */
	public var arguments:Array<Dynamic>;

	/**
	 * @param base The enum.
	 * @param constructor The constructor's name.
	 * @param arguments Its arguments.
	 */
	public function new(base:Enum<Dynamic>, constructor:String, arguments:Array<Dynamic>) {
		this.base = base;
		this.constructor = constructor;
		this.arguments = arguments;
		index = Type.getEnumConstructs(base).indexOf(constructor);
	}

	/** @return `Ctor(arg,arg)`. */
	@:keep public function toString():String {
		return '$constructor(${arguments.join(',')})';
	}

	/** @return The enum. */
	public function typeGetEnum():Dynamic {
		return base;
	}

	/**
	 * @param o Another value.
	 * @return Whether it was made by the same constructor from the same arguments.
	 */
	public function eq(o:ICustomEnumValueType):Bool {
		if (!(o is HostEnumValue))
			return false;

		var other:HostEnumValue = cast o;
		if (other.base != base || other.index != index || other.arguments.length != arguments.length)
			return false;

		for (i => argument in arguments)
			if (argument != other.arguments[i])
				return false;

		return true;
	}
}
