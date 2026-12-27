package hxscript.macro;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;

/** How deep the functions of a script may call each other where the compiler decides that. */
class Stack {
	/**
	 * Lets a program run by Haxe itself go deeper.
	 *
	 * eval refuses the 1000th call that has not returned, and one call of a script is ten or more of the
	 * interpreter's. Only a program is told so, not a build's macros. A limit the build names itself is kept.
	 */
	public static function deepen():Void {
		if (Context.definedValue('target.name') == 'eval' && !Context.defined('eval-call-stack-depth'))
			Compiler.define('eval-call-stack-depth', '30000');
	}
}
#end
