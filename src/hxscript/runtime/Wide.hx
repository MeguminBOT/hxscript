package hxscript.runtime;

import haxe.Constraints.Function;
#if hxscript_hl
import hl.NativeArray;
import hxscript.hl.Machine;
#end

/**
 * Calls of functions that are values, with as many arguments as they take.
 *
 * HashLink itself hands on nine to such a function, and its native module is what hands on more.
 */
class Wide {
	/**
	 * @param o The receiver, which HashLink has in the function already.
	 * @param f A function.
	 * @param args Its arguments.
	 * @return What it gives.
	 */
	public static inline function run(o:Dynamic, f:Function, args:Array<Dynamic>):Dynamic {
		#if hxscript_hl
		if (isNeeded(f, args))
			return call(f, args);
		#end

		return Reflect.callMethod(o, f, args);
	}

	/**
	 * @param type A class of the host or a compiled one.
	 * @param args What its constructor is given.
	 * @return A new object.
	 */
	public static #if !hxscript_hl inline #end function create(type:Class<Dynamic>, args:Array<Dynamic>):Dynamic {
		#if hxscript_hl
		var held:hl.BaseType.Class = cast type;
		if (held != null && held.__constructor__ != null && isNeeded(held.__constructor__, args)) {
			var made:Dynamic = held.__type__.allocObject();
			call(hl.Api.noClosure(held.__constructor__), [made].concat(args));
			return made;
		}
		#end

		return Type.createInstance(type, args);
	}

	#if hxscript_hl
	/** How many arguments HashLink takes, one less for what is bound to a function. */
	static inline var MOST:Int = 8;

	/**
	 * @param f A function.
	 * @param args Its arguments.
	 * @return Whether there may be too many for HashLink.
	 */
	public static inline function isNeeded(f:Function, args:Array<Dynamic>):Bool {
		return args.length > MOST || hl.Type.getDynamic(f).getArgsCount() > MOST;
	}

	/**
	 * @param f A function.
	 * @param args Its arguments.
	 * @return What it gives.
	 */
	public static function call(f:Function, args:Array<Dynamic>):Dynamic {
		if (!Machine.isWide || hl.Type.getDynamic(f).kind != HFun)
			return Reflect.callMethod(null, f, args);

		var given:NativeArray<Dynamic> = new NativeArray<Dynamic>(args.length);
		for (i => arg in args)
			given[i] = arg;
		return Machine.callWide(f, given);
	}
	#end
}
