package hxscript.runtime;

import haxe.ds.ObjectMap;
import hxscript.types.ScriptedClass;

/**
 * What finds out the types in the classes of a world. What was found out for one of them holds for all, so that nothing has to
 * be found out twice.
 */
@:access(hxscript.types.ScriptedClass)
class Origins {
	var origins:ObjectMap<ScriptedClass, Origin> = new ObjectMap();

	/** One of these, or null while there is none. */
	var first:Null<Origin> = null;

	/** Makes it with nothing found out. */
	public function new() {}

	/**
	 * @param type A class.
	 * @return What finds out the types in it. To look for a type may run a script that asks as well, which then begins with
	 *         nothing, since what is at work knows things by halves.
	 */
	public function of(type:ScriptedClass):Origin {
		if (first != null && first.isBusy()) {
			first = null;
			origins = new ObjectMap();
		}

		var origin:Null<Origin> = origins.get(type);
		if (origin == null) {
			origin = new Origin(type.interp, type, first);
			origins.set(type, origin);
			first ??= origin;
		}
		return origin;
	}
}
