package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.types.ScriptedClass;

/**
 * The classes of a world over a class of the host there is no bridge for. The interpreter makes no objects of them and does
 * not start them, but compiled code extends any class of the host, so they are started for the compiler alone.
 */
@:access(hxscript.types.ScriptedClass)
class Unbridged {
	/** The world. */
	var world:Environment;

	/** Those that were started, and what they failed with before. */
	var started:Array<{type:ScriptedClass, failure:Null<String>}> = [];

	/**
	 * Starts them.
	 *
	 * @param world The world.
	 * @param modules The modules that are about to be compiled.
	 */
	public function new(world:Environment, modules:Array<Module>) {
		this.world = world;
		for (module in modules)
			if (module != null && module.started)
				for (type in module.types)
					if (type is ScriptedClass && type.failed && (cast type : ScriptedClass).isUnbridged())
						started.push({type: cast type, failure: type.failure});

		for (entry in started) {
			entry.type.failed = false;
			entry.type.isForCompiler = true;
		}
		for (entry in started)
			entry.type.module.startType(world, entry.type);
	}

	/** Leaves those that were not compiled the way the interpreter had them. */
	public function finish():Void {
		for (entry in started)
			if (!world.compiled.exists(entry.type.path)) {
				entry.type.starter.drop(entry.type);
				entry.type.isForCompiler = false;
				entry.type.initializing = false;
				entry.type.initialized = false;
				entry.type.failed = true;
				entry.type.failure = entry.failure;
			}
	}
}
#end
