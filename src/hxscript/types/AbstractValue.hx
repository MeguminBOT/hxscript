package hxscript.types;

/** A value of an abstract, which holds the one underneath and says what it is of, see `ScriptedAbstractValue`. */
class AbstractValue {
	/** The wrapped underlying value. */
	var value(get, set):Dynamic;

	/** The boxed underlying value. */
	var __a(default, null):Dynamic;

	/**
	 * Wraps an underlying value.
	 *
	 * @param v The value to box.
	 */
	public function new(v:Dynamic) {
		value = v;
	}

	/** @return The boxed value. */
	function get_value():Dynamic {
		return __a;
	}

	/**
	 * @param v The value to box.
	 * @return The boxed value.
	 */
	function set_value(v:Dynamic):Dynamic {
		return __a = v;
	}

	/**
	 * Converts this abstract to one of its `to` target types.
	 *
	 * @param t The target type name.
	 * @return The converted value, or null in the base implementation.
	 */
	public function resolveTo(t:String):Dynamic {
		return null;
	}
}
