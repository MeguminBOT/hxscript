package hxscript.cppia;

/**
 * The array a compiled body reads where a script declares a typed one.
 *
 * A compiled body reads `Array<Int>` and the other typed arrays in place, so a `Dynamic` array has to
 * become the declared one first. It is converted where it is, and everything holding it still shares
 * it, which is why it is only converted when nothing in it is lost: a script that declares `Array<Int>`
 * and hands over `[1.5, "b"]` would find `[1, 0]` in its own array afterwards. That one is handed back
 * as it is, and so is an array of any other kind, since converting it means copying it, and what the
 * script then added to the copy would never reach the array it came from.
 */
@:keep
@:cppFileCode('
static bool arrayFits(::hx::Object *inValue, ::hx::ArrayStore inWanted)
{
	::cpp::VirtualArray_obj *held = dynamic_cast< ::cpp::VirtualArray_obj * >(inValue);
	if (!held)
		return false;

	::hx::ArrayStore store = held->store==::hx::arrayFixed && held->base ? held->base->getStoreType() : held->store;
	if (store==inWanted || store==::hx::arrayEmpty || inWanted==::hx::arrayObject)
		return true;
	if (store==::hx::arrayInt)
		return inWanted==::hx::arrayFloat;
	if (store!=::hx::arrayObject)
		return false;

	for (int i=0; i<held->get_length(); i++)
	{
		::Dynamic item = held->__get(i);
		int type = item.mPtr ? item->__GetType() : (int)vtNull;
		if (type==(int)vtInt ? inWanted!=::hx::arrayInt && inWanted!=::hx::arrayFloat
			: type==(int)vtFloat ? inWanted!=::hx::arrayFloat
			: type==(int)vtBool ? inWanted!=::hx::arrayBool
			: type==(int)vtString || type==(int)vtNull ? inWanted!=::hx::arrayString
			: true)
			return false;
	}
	return true;
}
')
class Arrays {
	/**
	 * @param value An array, or null.
	 * @return The same array, converted to `Array<Int>` when it was a `Dynamic` one holding only `Int`.
	 */
	public static function ints(value:Dynamic):Dynamic {
		return untyped __cpp__('arrayFits({0}.mPtr, ::hx::arrayInt)', value) ? (value : Array<Int>) : value;
	}

	/**
	 * @param value An array, or null.
	 * @return The same array, converted to `Array<Float>` when it was a `Dynamic` one holding only numbers.
	 */
	public static function floats(value:Dynamic):Dynamic {
		return untyped __cpp__('arrayFits({0}.mPtr, ::hx::arrayFloat)', value) ? (value : Array<Float>) : value;
	}

	/**
	 * @param value An array, or null.
	 * @return The same array, converted to `Array<Bool>` when it was a `Dynamic` one holding only `Bool`.
	 */
	public static function bools(value:Dynamic):Dynamic {
		return untyped __cpp__('arrayFits({0}.mPtr, ::hx::arrayBool)', value) ? (value : Array<Bool>) : value;
	}

	/**
	 * @param value An array, or null.
	 * @return The same array, converted to `Array<String>` when it was a `Dynamic` one holding only `String` and null.
	 */
	public static function strings(value:Dynamic):Dynamic {
		return untyped __cpp__('arrayFits({0}.mPtr, ::hx::arrayString)', value) ? (value : Array<String>) : value;
	}

	/**
	 * @param value An array, or null.
	 * @return The same array, converted to `Array<Dynamic>` when it was a `Dynamic` one whatever it holds.
	 */
	public static function objects(value:Dynamic):Dynamic {
		return untyped __cpp__('arrayFits({0}.mPtr, ::hx::arrayObject)', value) ? (value : Array<{}>) : value;
	}
}
