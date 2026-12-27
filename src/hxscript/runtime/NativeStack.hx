package hxscript.runtime;

#if cpp
/**
 * How much of its stack the running thread has left on hxcpp.
 *
 * A script that calls itself without end runs out of it, which ends the process there: nothing raises an error a
 * script or its host could catch. So the interpreter asks here before each call, and raises one while there is room.
 *
 * A Windows program has a stack of 1 MB unless it is linked with another size, which is about 300 calls of a script.
 * Every other system hxcpp builds for gives the main thread 8 MB, and so does the flag below.
 */
@:buildXml('<target id="haxe">
	<flag value="/STACK:8388608" if="windows HXCPP_M64" unless="mingw || static_link || HXSCRIPT_KEEP_STACK"/>
</target>')
@:cppFileCode('
#if defined(HX_WINDOWS)
#include <windows.h>
#elif defined(__APPLE__) || defined(__linux__) || defined(__ANDROID__)
#include <pthread.h>
#endif

static thread_local char *hxscriptStackEnd = 0;

static char *hxscriptFindStackEnd(char *here) {
#if defined(HX_WINDOWS)
	MEMORY_BASIC_INFORMATION region;
	if (VirtualQuery(here, &region, sizeof(region)))
		return (char *)region.AllocationBase;
#elif defined(__APPLE__)
	return (char *)pthread_get_stackaddr_np(pthread_self()) - pthread_get_stacksize_np(pthread_self());
#elif defined(__linux__) || defined(__ANDROID__)
	pthread_attr_t about;
	if (pthread_getattr_np(pthread_self(), &about) == 0) {
		void *start = 0;
		size_t size = 0;
		pthread_attr_getstack(&about, &start, &size);
		pthread_attr_destroy(&about);
		if (start)
			return (char *)start;
	}
#endif
	return (char *)1;
}
')
class NativeStack {
	/** What is kept free for the host's own code, and for raising the error. */
	static inline var SPARE:Int = 131072;

	/** @return Whether there is room for another call, which is true where the system cannot say. */
	@:noinline public static function hasRoom():Bool {
		return untyped __cpp__('([] { char here; if (!hxscriptStackEnd) hxscriptStackEnd = hxscriptFindStackEnd(&here); return (size_t)(&here - hxscriptStackEnd) > (size_t){0}; })()',
			SPARE);
	}
}
#end
