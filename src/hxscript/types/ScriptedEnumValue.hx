package hxscript.types;

import hxscript.proxy.TypeProxy;

using StringTools;
using hxscript.types.TypeCollection;

/** One value of a script-declared enum: its enum, constructor index/name, and any arguments. */
@:keep
class ScriptedEnumValue implements ICustomEnumValueType {
	/** The enum this value belongs to. */
	var base:ScriptedEnum;

	/** The constructor index. */
	public var index:Int;

	/** The constructor name. */
	#if (js || lua) @:native("constructorName") #end public var constructor:String;

	/** The constructor arguments, or null for a parameterless constructor. */
	public var arguments:Array<Dynamic>;

	/**
	 * Creates an enum value.
	 *
	 * @param base The enum it belongs to.
	 * @param index The constructor index.
	 * @param arguments The constructor arguments, if any.
	 */
	public function new(base:ScriptedEnum, index:Int, ?arguments:Array<Dynamic>) {
		this.base = base;
		this.arguments = arguments;

		this.index = index;
		this.constructor = (base != null
			&& base.values != null
			&& index >= 0
			&& index < base.values.length) ? base.values[index] : null;
	}

	/** How many values inside each other are being made a text of. */
	static var depth:Int = 0;

	/** @return `Ctor` or `Ctor(arg,arg)` source-like text, where one that holds itself ends in dots after a few times. */
	public function toString():String {
		if (arguments == null)
			return constructor;
		if (depth > 5)
			return '...';

		depth++;
		var text:String = '';
		try {
			text = arguments.join(',');
		} catch (e:haxe.Exception) {
			depth--;
			throw e;
		}
		depth--;
		return '$constructor($text)';
	}

	/** @return The enum this value belongs to. */
	public function typeGetEnum():Dynamic {
		return base;
	}

	/**
	 * Structural equality: same constructor and equal arguments, enum values among them compared the
	 * same way, matching values of the same enum even across a reload (compared by enum path).
	 *
	 * @param o The value to compare with.
	 * @return True if equal.
	 */
	public function eq(o:ICustomEnumValueType):Bool {
		if (!(o is ScriptedEnumValue))
			return false;

		var o:ScriptedEnumValue = cast o;
		if (o.base == base || (o.base != null && base != null && o.base.path == base.path)) {
			if (index != o.index)
				return false;
			if (o.arguments == null || arguments == null)
				return (o.arguments == arguments);

			if (arguments.length != o.arguments.length)
				return false;
			for (i => argument in arguments) {
				if (!same(argument, o.arguments[i]))
					return false;
			}

			return true;
		}

		return false;
	}

	/**
	 * @param v A value of the enum compiled from the one of this value, or anything else.
	 * @return Whether it was made with the same constructor and equal arguments.
	 */
	public function isLike(v:Dynamic):Bool {
		if (base == null || !Reflect.isEnumValue(v) || TypeProxy.enumConstructor(v) != constructor
			|| TypeProxy.getEnumName(Type.getEnum(v)) != base.path)
			return false;

		var held:Array<Dynamic> = TypeProxy.enumParameters(v);
		for (i => argument in arguments ?? [])
			if (!same(argument, held[i]))
				return false;
		return true;
	}

	/**
	 * @param a An argument.
	 * @param b Another.
	 * @return Whether they are equal, values of an abstract by what lies underneath and those of an enum by what they hold.
	 */
	static function same(a:Dynamic, b:Dynamic):Bool {
		if (a is AbstractValue || b is AbstractValue)
			return same(AbstractTools.underlying(a), AbstractTools.underlying(b));
		return a == b || isOne(a) && isOne(b) && TypeProxy.enumEq(a, b);
	}

	static function isOne(v:Dynamic):Bool {
		return v is ICustomEnumValueType || Reflect.isEnumValue(v);
	}
}
