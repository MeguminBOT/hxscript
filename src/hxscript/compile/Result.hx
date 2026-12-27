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

	/** The strings and types each compiled module writes, by its name, to tell which a loader's complaint names. */
	public var mentions:Map<String, Array<String>> = new Map();

	/** Finds `mentions` out, for a compile that does not note them on the way. */
	public var mentioning:Null<Void->Map<String, Array<String>>> = null;
}
