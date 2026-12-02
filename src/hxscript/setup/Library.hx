package hxscript.setup;

/**
 * Everything one library needs before a script can use it, as data.
 */
typedef Library = {
	/**
	 * The compiler define that turns this library on.
	 *
	 * Adding `-lib flixel` to a build defines `flixel`, so a library switches itself on by being
	 * present and no flag of its own is needed. Haxelib defines both spellings of a hyphenated name,
	 * and this is matched as a string, so either works.
	 */
	var define:String;

	/**
	 * The define that turns this one on, when it is not its own.
	 *
	 * A record whose subject is half of another library's rather than a library of its own sets this:
	 * heaps' 3D half arrives with `-lib heaps` like the rest of it, so nothing would ever define
	 * `heaps3d`, and giving it that define anyway is what lets `hxscript_setup_skip` address the half
	 * rather than the whole. So `define` is the name, `requires` is the switch, and they are the same
	 * for every library that is one.
	 *
	 * **Several defines may be named, separated by commas, and then all of them must be set.** That is
	 * for a library that is only compilable on one platform: `extension-androidtools` answers
	 * `#error 'not supported on your current platform'` off Android, so a desktop build that merely has
	 * the library must not have its packages force-compiled in. Requiring `extension-androidtools` and
	 * `android` together is what keeps the record off that build, and asking for the library alone
	 * would turn a working desktop build into one that does not compile.
	 *
	 * **A define written after a `!` must be unset instead.** That is for a library another one passes
	 * itself off as: NME's build tool defines `openfl` and remaps every `openfl` name onto `nme`, so the
	 * OpenFL record asks for `openfl,!nme` and stands aside rather than wire NME a second time.
	 */
	var ?requires:String;

	/** What to call it in the setup report. */
	var title:String;

	/**
	 * Package roots force-compiled into the build, recursively.
	 */
	var roots:Array<String>;

	/**
	 * Modules under some root that cannot be compiled as ordinary runtime code, and would fail the build.
	 * Macro-only classes, integrations for libraries this project does not ship, and deprecation stubs.
	 */
	var ignore:Array<String>;

	/**
	 * Individual modules force-compiled by **referencing** them instead of including their package.
	 */
	var types:Array<String>;

	/**
	 * Classes scripts may extend, fully qualified.
	 *
	 * Costs one generated override per inherited non-`inline`, non-`final` method, so this is the
	 * list that decides how large the binary gets. Keep it to what scripts actually subclass.
	 */
	var bases:Array<String>;

	/**
	 * Classes typed in full before any bridge exists, for a library whose own typing would otherwise
	 * build a bridge part-way through one of its classes.
	 *
	 * A bridge reads back the methods of every class above it, which types their bodies, and that is
	 * harmless unless the class being read is the one the compiler is in the middle of typing.
	 * ceramic's `Entity` is that class: resolving the constraint of `component<C:Component>` builds
	 * `Component`, whose `@:autoBuild` lets the pending bridges build, and the bridge then types
	 * `component` while its `C` has no constraint yet. The build stops with
	 * `Null<component.C> should be ceramic.Component` inside ceramic's own source, which reads as
	 * ceramic being broken. Typing the class first, while no bridge is pending, leaves nothing for the
	 * bridge to interrupt.
	 *
	 * Optional, and named per record rather than done for every base, because typing a class earlier
	 * than it would have been is a change of order, and no build that works today should see one.
	 */
	@:optional var typeFirst:Array<String>;

	/** Packages scanned for abstracts to wrap. Worth it for a library sized like flixel, not for one sized like openfl. */
	var abstractPackages:Array<String>;

	/** Abstracts wrapped by name, for libraries with too many to scan. */
	var abstracts:Array<String>;

	/** Abstracts under `abstractPackages` the wrapper cannot generate for. */
	var abstractExclude:Array<String>;

	/**
	 * Packages under `abstractPackages` the scan leaves out with what they hold, matched as `ignore` is.
	 *
	 * Not `ignore` itself: a preset's `ignore` keeps packages away from the bridges, and a library such
	 * as flixel has abstracts scripts use in packages it does not bridge (`flixel.system.debug.log.LogStyle`).
	 */
	@:optional var abstractIgnore:Array<String>;

	/**
	 * Types scripts may name without importing them, which every shipped preset leaves empty.
	 *
	 * A preset says what a script *can* import. What is already imported into every script is a
	 * different question and not a library's to answer: the names occupy the global scope of every
	 * script in the process, they shadow anything the host binds under the same name, and a script
	 * reading `FlxG` gives no clue where it came from. So this is here for a host's own record in
	 * `Presets.custom`, and the shipped ones offer nothing.
	 */
	var globals:Array<String>;
}
