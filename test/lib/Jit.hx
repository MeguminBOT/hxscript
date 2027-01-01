#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import hxscript.macro.Runtime;
#end

/**
 * What the C++ runtime says about the JIT of cppia.
 *
 * Only libhxcpp tells. Which runtime a build links is asked of the library and not of a define: most builds
 * find libhxcpp under the name `hxcpp`, and no define says so there.
 */
#if hxscript_cppia
@:cppFileCode('#include <hx/Scriptable.h>')
#end
class Jit {
	/** @return Whether it can be asked. What needs the answer has to fail where it cannot. */
	public static function tells():Bool {
		return isTelling();
	}

	/** @return Whether machine code is made of what is loaded now: it is built in, switched on and possible on this platform. */
	public static function runs():Bool {
		return asked();
	}

	static macro function isTelling():Expr {
		return macro $v{isLinked()};
	}

	static macro function asked():Expr {
		return isLinked() ? macro (untyped __cpp__('::__scriptable_cppia_jit_active()') : Bool) : macro false;
	}

	#if macro
	/** @return Whether this is a build for compiled scripts that links libhxcpp. */
	@:access(hxscript.macro.Runtime)
	static function isLinked():Bool {
		if (!Context.defined('cpp') || !Context.defined('hxscript_cppia'))
			return false;

		Runtime.detect();
		return Runtime.library == 'libhxcpp';
	}
	#end
}
