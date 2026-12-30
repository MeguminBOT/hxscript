package hxscript.compile;

import haxe.io.Bytes;

/** What a compile produced. */
@:structInit
class Result {
	/** The module, or null when nothing could be compiled. */
	public var bytes:Null<Bytes>;

	/** Modules that compiled, by name. These may be loaded from the module. */
	public var compiled:Array<String>;

	/** Modules that did not, each with the reason and where it was. These must keep being interpreted. */
	public var skipped:Array<Skip>;

	/** Host-bound names the compiled modules reached, and how each was spelled. */
	public var globals:Array<GlobalUse> = [];

	/** The functions of the bytecode that give the statics their first values, or null when it does that itself as it is loaded. */
	public var steps:Null<Array<Placed>> = null;

	/** Finds out which texts and types each compiled module writes, by its name, to tell which a loader's complaint names. */
	public var mentioning:Null<Void->Map<String, Array<String>>> = null;
}

/** Where a step is in the bytecode. */
typedef Placed = {
	/** What the class of the static is called. */
	var path:String;

	/** The name of `Step`. */
	var name:String;

	/** The class that has the function. */
	var holder:String;

	/** The function. */
	var fn:String;
}
