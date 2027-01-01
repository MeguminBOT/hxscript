/** What the C++ runtime says about the JIT of cppia. */
#if (hxscript_cppia && libhxcpp)
@:cppFileCode('#include <hx/Scriptable.h>')
#end
class Jit {
	/** Whether it can be asked: hxcpp itself does not tell. */
	public static inline final CAN_TELL:Bool = #if (hxscript_cppia && libhxcpp) true #else false #end;

	/** @return Whether machine code is made of what is loaded now: it is built in, switched on and possible on this platform. */
	public static function runs():Bool {
		#if (hxscript_cppia && libhxcpp)
		return untyped __cpp__('::__scriptable_cppia_jit_active()');
		#else
		return false;
		#end
	}
}
