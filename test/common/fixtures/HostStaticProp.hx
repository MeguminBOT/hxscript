/**
 * A host class whose statics include properties with no storage, the shape of `openfl.Lib.current`.
 *
 * hxcpp lists only their accessors among the class's statics, so a read of one by name finds nothing.
 */
class HostStaticProp {
	/** Read only, through its getter. */
	public static var answer(get, never):Int;

	/** Read and written through its accessors. The setter doubles what it is given. */
	public static var scaled(get, set):Int;

	/** A `Bool` through its accessors, which a call of them hands back as a number without the JIT. */
	public static var on(get, set):Bool;

	/** An ordinary static, which keeps its direct read. */
	public static var plain:Int = 5;

	static var realScaled:Int = 0;

	static var realOn:Bool = false;

	static function get_on():Bool {
		return realOn;
	}

	static function set_on(v:Bool):Bool {
		return realOn = v;
	}

	static function get_answer():Int {
		return 42;
	}

	static function get_scaled():Int {
		return realScaled;
	}

	static function set_scaled(v:Int):Int {
		realScaled = v * 2;
		return realScaled;
	}
}
