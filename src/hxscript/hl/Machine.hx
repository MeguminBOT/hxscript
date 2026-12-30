package hxscript.hl;

#if (hl && hxscript_hl)
/** What HashLink does for its own code and offers Haxe no way to, reached through the native module. */
class Machine {
	/** What is kept free of the stack for the host's own code, and for raising the error. */
	static inline var SPARE:Int = 131072;

	/** Whether the module is here to ask how much of the stack is left. */
	public static var measures(default, null):Bool = hl.Api.isPrimLoaded(left);

	/** Whether the module can tell a function that was cast from any other. */
	static var tells:Bool = hl.Api.isPrimLoaded(isCast);

	/** Whether the module calls a function with more arguments than HashLink does. */
	public static var isWide(default, null):Bool = hl.Api.isPrimLoaded(widen) && widen();

	/** The function types made so far, by signature. */
	static var made:Map<String, hl.Type> = new Map();

	/** @return Whether the running thread has room for another call, which is true where nothing can say. */
	public static inline function hasRoom():Bool {
		return !measures || left() > SPARE;
	}

	/**
	 * Casts a value as HashLink does for a type written in the code: a function comes out as one that can be called by
	 * that type.
	 *
	 * @param v The value.
	 * @param type The type, which is not one of a plain number.
	 * @return It as that type, or null without the module.
	 * @throws String When it is not one, as HashLink says it.
	 */
	public static function castTo(v:Dynamic, type:hl.Type):Dynamic {
		return measures ? turned(v, type) : null;
	}

	/**
	 * @param signature The signature of a function type, as `macro.Closures` writes it.
	 * @return The type, or null when the signature leaves something open.
	 */
	public static function functionType(signature:String):Null<hl.Type> {
		if (!measures)
			return null;

		if (!made.exists(signature))
			made.set(signature, built(@:privateAccess signature.bytes, hl.Type.get('')));

		return made.get(signature);
	}

	/**
	 * HashLink casts a function by wrapping it, and calls one without knowing its type by what is wrapped, where it does
	 * not hand over the value that is bound to that.
	 *
	 * @param f A function.
	 * @return Whether it may be one that was cast and has a value bound to it.
	 */
	public static inline function isTurned(f:Dynamic):Bool {
		return tells ? isCast(f) : hl.Api.getClosureValue(f) != null;
	}

	@:hlNative("?hxscript", "is_cast") static function isCast(f:Dynamic):Bool {
		return false;
	}

	@:hlNative("?hxscript", "stack_room") static function left():Int {
		return 0;
	}

	/**
	 * A program made through C ends where it is asked for a call by value of more than nine arguments, or for a function
	 * by a type that has more. The module makes those calls in its place, and has the second raise an error.
	 *
	 * @return Whether the module hands on more arguments than HashLink on this machine.
	 */
	@:hlNative("?hxscript", "widen") static function widen():Bool {
		return false;
	}

	/**
	 * @param f A function.
	 * @param args Its arguments, null for those that are missing at the end.
	 * @return What it gives.
	 */
	@:hlNative("?hxscript", "call_wide") public static function callWide(f:haxe.Constraints.Function, args:hl.NativeArray<Dynamic>):Dynamic {
		return null;
	}

	@:hlNative("?hxscript", "cast_to") static function turned(v:Dynamic, type:hl.Type):Dynamic {
		return null;
	}

	@:hlNative("?hxscript", "function_type") static function built(signature:hl.Bytes, text:hl.Type):hl.Type {
		return null;
	}
}
#end
