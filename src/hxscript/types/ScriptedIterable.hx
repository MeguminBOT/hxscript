package hxscript.types;

import hxscript.runtime.Variable;

/**
 * What the instances of a script's class are allocated from when it can be walked and extends nothing of the host's.
 *
 * A loop of the host's calls these by name on the object itself, and knows nothing of the methods a script gave it.
 */
class ScriptedIterable implements IScriptedInstance {
	/** The methods declared here. A script's class with one of them is allocated from this class. */
	public static final METHODS:Array<String> = ['iterator', 'keyValueIterator', 'hasNext', 'next'];

	/** Creates the placeholder host instance. */
	public function new() {}

	/** @return What the script's `iterator` answers. */
	public function iterator():Dynamic {
		return walk('iterator');
	}

	/** @return What the script's `keyValueIterator` answers. */
	public function keyValueIterator():Dynamic {
		return walk('keyValueIterator');
	}

	/** @return What the script's `hasNext` answers. */
	public function hasNext():Bool {
		return walk('hasNext') == true;
	}

	/** @return What the script's `next` answers. */
	public function next():Dynamic {
		return walk('next');
	}

	/**
	 * @param name One of the methods.
	 * @return What the script's answered.
	 */
	function walk(name:String):Dynamic {
		var method:Null<Variable> = __vars == null ? null : __vars.get(name);
		if (method == null || method.r == null)
			throw '${__base?.path} has no method $name';

		return Construction.callOverride(this, this, name, []);
	}
}
