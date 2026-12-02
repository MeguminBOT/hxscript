package hxscript.setup;

import hxscript.Config;

/** Registers real closures for members that have no runtime form. Run from `Boot`, at startup. */
class Shims {
	/** What was registered, for the setup report. */
	public static var registered:Array<String> = [];

	/** Registers every shim the libraries in this build need. Safe to call more than once. */
	public static function register():Void {
		if (registered.length > 0)
			return;

		hxscript.lib.stdlib.Shims.register();

		#if python
		hxscript.python.Shims.register();
		#end

		#if flixel
		hxscript.lib.flixel.Shims.register();
		#end

		#if ceramic
		hxscript.lib.ceramic.Shims.register();
		#end
	}

	/**
	 * Registers one shim and remembers it.
	 *
	 * @param key `<fully.qualified.Owner>.<method>`.
	 * @param shim Receives the receiver and the call arguments.
	 */
	public static function set(key:String, shim:(o:Dynamic, args:Array<Dynamic>) -> Dynamic):Void {
		Config.callShims.set(key, shim);
		registered.push(key);
	}
}
