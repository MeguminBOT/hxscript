package hxscript.macro;

#if macro
import haxe.Json;
import haxe.macro.Context;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;

/**
 * Which C++ runtime a build links, libhxcpp or hxcpp, and what is said when it is not libhxcpp.
 *
 * hxScript is built and tested against [libhxcpp](https://github.com/openfl/libhxcpp), the
 * continuation of hxcpp. It carries the fixes scripts rely on (those of `HXCPP-ISSUES.md`), so it is
 * what this library asks for on hxcpp builds.
 *
 * **hxcpp is still allowed.** A build against one with the same fixes put in goes on without a word.
 * Against any other it is not stopped either: it gets one warning naming what is missing and how to
 * get it. `-D hxscript_allow_hxcpp` says that is meant and silences the warning;
 * `-D hxscript_require_libhxcpp` turns it into an error, for a CI that must not ship against hxcpp by
 * accident. A build whose toolchain pins its own hxcpp, which ceramic's does, is not warned either,
 * since the project cannot follow the advice.
 *
 * It is a check rather than a haxelib dependency because a dependency cannot fall back: haxelib
 * refuses `-lib hxscript` outright when a dependency is not installed, and it would put libhxcpp's
 * class path and defines into HashLink, JavaScript and every other build that never links a C++
 * runtime at all.
 *
 * Wired in from `extraParams.hxml`. Builds for any other target are not looked at.
 */
class Runtime {
	/** Whether the warning has been given, so a macro context that runs twice gives it once. */
	static var checked:Bool = false;

	/** Whether `detect` has run. */
	static var detected:Bool = false;

	/** The haxelib the build links as its C++ runtime, `libhxcpp` or `hxcpp`, null when unknown. */
	static var library:Null<String> = null;

	/** That library's version, null when unknown. */
	static var version:Null<String> = null;

	/**
	 * Checks the runtime of an hxcpp build and warns, or with `-D hxscript_require_libhxcpp` stops,
	 * when it is not libhxcpp.
	 */
	public static function check():Void {
		if (checked || !Context.defined('cpp'))
			return;

		checked = true;
		detect();

		if (library == 'libhxcpp')
			return;

		var required:Bool = Context.defined('hxscript_require_libhxcpp');
		if (!required && (Context.defined('hxscript_allow_hxcpp') || toolchain() != null || isPatched()))
			return;

		var linked:String = library == null ? 'a C++ runtime haxelib could not name' : (version == null ? library : '$library $version');
		var message:String = 'hxscript: this build links $linked, not libhxcpp. hxScript is built and tested against '
			+ 'libhxcpp, which carries fixes scripts rely on; without them one can end the process, and a compiled one can '
			+ 'disagree with the same script interpreted. Install it with `haxelib install libhxcpp` then '
			+ '`haxelib run libhxcpp setup`. $ISSUES tells how to put the fixes into hxcpp instead. ';

		if (required) {
			Context.error(message + '-D hxscript_require_libhxcpp is set, so the build stops here.', Context.currentPos());
			return;
		}

		Context.warning(message + 'Falling back to hxcpp; -D hxscript_allow_hxcpp says that is intended and silences this.',
			Context.currentPos());
	}

	/**
	 * @return The runtime for the banner, such as `libhxcpp 6.0.0` or `hxcpp 4.3.0, fallback`, or
	 *         null for a build that is not hxcpp.
	 */
	public static function describe():Null<String> {
		if (!Context.defined('cpp'))
			return null;

		detect();

		if (library == null)
			return 'C++ runtime unknown';

		var named:String = version == null ? library : '$library $version';
		if (library == 'libhxcpp')
			return named;

		var pinnedBy:Null<String> = toolchain();
		if (pinnedBy != null)
			return '$named, $pinnedBy\'s own';

		return isPatched() ? '$named with the fixes' : '$named, fallback (libhxcpp is what hxScript is tested against)';
	}

	/** Where the faults of hxcpp and their fixes are described. */
	static inline final ISSUES:String = 'https://github.com/MeguminBOT/hxScript/blob/main/HXCPP-ISSUES.md';

	/** What `isPatched` answered, or null as long as it was not asked. */
	static var patched:Null<Bool> = null;

	/** @return Whether the hxcpp of this build has the fixes put in: those for issues 11, 12 and 13 are there last. */
	static function isPatched():Bool {
		if (patched == null) {
			var root:Null<String> = library == 'hxcpp' ? haxelibPath('hxcpp') : null;
			patched = root != null
				&& holds('$root/include/hx/Macros.h', '_hx_isEnumValueOf')
				&& holds('$root/src/hx/cppia/Cppia.cpp', 'MemReference<hx::Object *,locObj>')
				&& holds('$root/src/hx/cppia/Cppia.h', 'CPPIA_CHECKS_NULL')
				&& holds('$root/include/hx/StdLibs.h', 'DoubleToInt');
		}
		return patched;
	}

	/** @return Whether there is such a file, with that text in it. */
	static function holds(path:String, text:String):Bool {
		return FileSystem.exists(path) && File.getContent(path).indexOf(text) >= 0;
	}

	/**
	 * The toolchain that chose this build's C++ runtime, when the project cannot choose another.
	 *
	 * ceramic is one. Its tool writes a project-local haxelib repository whose `hxcpp` points at the
	 * fork ceramic ships, and writes it again on every setup, so advice to install libhxcpp is advice
	 * the project cannot take. Such a build is treated as `-D hxscript_allow_hxcpp` would treat it,
	 * and `-D hxscript_require_libhxcpp` still stops it.
	 *
	 * @return The toolchain's name, or null when the runtime is the project's own choice.
	 */
	static function toolchain():Null<String> {
		return Context.defined('ceramic') ? 'ceramic' : null;
	}

	/**
	 * Works out which haxelib the build links as its C++ runtime.
	 *
	 * A build with `-lib hxcpp` or `-lib libhxcpp` says so in its defines: libhxcpp sets both `hxcpp`
	 * and `libhxcpp`, hxcpp only the first. A build without either, which is most of them since the
	 * compiler adds neither, finds its build tool the way the compiler does, as the haxelib called
	 * `hxcpp`, and libhxcpp's setup points that name at itself. So haxelib is asked where `hxcpp` is,
	 * from the directory the compiler runs in so a project's local repository counts, and the
	 * library found there says what it is in its `haxelib.json`.
	 */
	static function detect():Void {
		if (detected)
			return;

		detected = true;

		if (Context.defined('libhxcpp')) {
			library = 'libhxcpp';
			version = Context.definedValue('libhxcpp');
			return;
		}

		if (Context.defined('hxcpp')) {
			library = 'hxcpp';
			version = Context.definedValue('hxcpp');
			return;
		}

		var root:Null<String> = haxelibPath('hxcpp');
		if (root == null)
			return;

		var info:Dynamic = readJson(root + '/haxelib.json');
		if (info == null)
			return;

		library = Std.string(info.name) == 'libhxcpp' ? 'libhxcpp' : 'hxcpp';
		version = info.version == null ? null : Std.string(info.version);
	}

	/**
	 * @param name A haxelib.
	 * @return The folder `haxelib libpath` gives for it, or null when haxelib cannot say.
	 */
	static function haxelibPath(name:String):Null<String> {
		try {
			var process:Process = new Process('haxelib', ['libpath', name]);
			var out:String = process.stdout.readAll().toString();
			var code:Int = process.exitCode();
			process.close();

			if (code != 0)
				return null;

			for (line in out.split('\n')) {
				var path:String = StringTools.trim(line);
				if (path.length > 0 && FileSystem.exists(path) && FileSystem.isDirectory(path))
					return path;
			}
		} catch (e:Dynamic) {}

		return null;
	}

	/** @return The parsed file, or null when it is missing or not JSON. */
	static function readJson(path:String):Dynamic {
		try {
			return FileSystem.exists(path) ? Json.parse(File.getContent(path)) : null;
		} catch (e:Dynamic) {
			return null;
		}
	}
}
#end
