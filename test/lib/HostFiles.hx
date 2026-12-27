#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
#end

/** What the test host keeps for scripts where the target has a system: files, and requests over the network. */
class HostFiles {
	#if macro
	static final TYPES:Array<String> = ['sys.FileSystem', 'sys.io.File', 'sys.io.FileInput', 'sys.io.FileOutput', 'sys.io.FileSeek', 'sys.Http', 'haxe.Http'];

	/** Adds these types to `hxscript_keep`, before `Keep.run` reads it. */
	public static function add():Void {
		if (Context.defined('sys'))
			Compiler.define('hxscript_keep', [Context.definedValue('hxscript_keep')].concat(TYPES).join(','));
	}
	#end
}
