#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import sys.FileSystem;

using StringTools;
#end

/** What the test host keeps for scripts where the target has a system: files, and requests over the network. */
class HostFiles {
	#if macro
	static final TYPES:Array<String> = ['sys.FileSystem', 'sys.io.File', 'sys.io.FileInput', 'sys.io.FileOutput', 'sys.io.FileSeek', 'sys.Http', 'haxe.Http'];

	/** Where the classes of the test host are. */
	static inline final FIXTURES:String = 'test/common/fixtures';

	/** Adds these types to `hxscript_keep`, before `Keep.run` reads it. */
	public static function add():Void {
		if (Context.defined('sys'))
			Compiler.define('hxscript_keep', [Context.definedValue('hxscript_keep')].concat(TYPES).join(','));

		if (Context.definedValue('dce') == 'full')
			keep(FIXTURES, '');
	}

	/**
	 * Keeps the host's own classes with full dead code elimination, which takes out what only scripts use of them.
	 *
	 * @param dir The directory they are in.
	 * @param pack The package it is, ending in a dot, or nothing.
	 */
	static function keep(dir:String, pack:String):Void {
		for (name in FileSystem.readDirectory(dir)) {
			if (FileSystem.isDirectory('$dir/$name'))
				keep('$dir/$name', '$pack$name.');
			else if (name.endsWith('.hx'))
				Compiler.addGlobalMetadata(pack + name.substr(0, name.length - 3), '@:keep', true, true, true);
		}
	}
	#end
}
