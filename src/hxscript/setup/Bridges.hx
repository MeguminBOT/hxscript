package hxscript.setup;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;
import sys.FileSystem;

/**
 * Generates one bridge per base scripts may extend, which is `Autowire`'s bridging step.
 *
 * **A bridge is the only way a script can extend something the host compiled**, and the reason is
 * not a limitation of this library: a native base's methods can only be overridden by a subclass
 * that existed when the host was built, and a script does not exist then. The bridge is that
 * subclass, generated ahead of time, overriding what the base offers and forwarding into the
 * interpreter. So "any class can be extended" means "any class you bridged", and what follows is how
 * that set is chosen.
 *
 * - by default, the curated `bases` list of each active library, which is small and costs little;
 * - `-D hxscript_bridge_types=StringBuf,game.Actor`, exactly those classes;
 * - `-D hxscript_bridge_packages=flixel,openfl.display`, every eligible class under those roots;
 * - `-D hxscript_bridge_classpath=src,extra`, every eligible class under those `-cp` directories,
 *   walked with an empty package so a root-level `extra/Widget.hx` is `Widget` rather than `.Widget`;
 * - `-D hxscript_bridge_all`, every eligible class under every active library's roots;
 * - `-D hxscript_bridge_exclude=<paths>`, prefixes dropped from a package / classpath / all scan
 *   (not from `bridge_types` or a preset `bases` list).
 *
 * The scans are compile-time decisions about binary size, and they are not free: a bridge carries
 * one generated override per inherited non-`inline`, non-`final` method. `-D hxscript_verbose`
 * reports what was bridged and what was passed over, so the cost and the coverage are both visible
 * rather than guessed at.
 */
class Bridges {
	/** The package generated bridges are defined in. */
	static inline var PACK:String = 'hxscript.wired';

	/**
	 * Defines one bridge per base across every active library.
	 *
	 * A `final` class cannot be bridged at all, which is occasionally the right trade: keeping a
	 * hot-path class `final` lets hxcpp devirtualise calls to it.
	 *
	 * **Nothing is generated for a display request.** A bridge re-emits its base's constructor,
	 * which means reading that constructor back with `Context.getTypedExpr`, and a display
	 * compile does not type a function body it was not asked about: what comes back is not an
	 * expression and the request dies with `Invalid expression`. The editor shows a hover
	 * loading and then nothing, which reads as the library breaking completion rather than as
	 * one macro that cannot run in this mode. Skipping costs completion nothing, because a
	 * bridge is a generated class under `hxscript.wired` that scripts reach at runtime and no
	 * host writes against, and it takes the request from seventeen seconds to under two.
	 *
	 * @param libs The active libraries.
	 * @return Expressions referencing each generated bridge, for the manifest to hold.
	 */
	public static function generate(libs:Array<Library>):Array<Expr> {
		var refs:Array<Expr> = [];

		if (Context.defined('hxscript_no_bridges') || Context.defined('display') || Context.defined('display_details'))
			return refs;

		var pos:Position = Context.currentPos();
		var pack:Array<String> = PACK.split('.');
		var taken:Map<String, String> = [];
		var takenFolded:Map<String, String> = [];

		var every:Array<String> = [];
		var listed:Map<String, Bool> = [];

		/**
		 * Each base once, however many ways it arrived. A curated preset and a package scan name the
		 * same class routinely, and the second arrival matched a name already taken by itself, so
		 * every bridged base warned that it was being skipped for colliding with itself. Nothing was
		 * lost, since the bridge was made on the first arrival, but ten such lines per build read as
		 * ten bridges missing.
		 */
		function want(base:String):Void {
			if (listed.exists(base))
				return;

			listed.set(base, true);
			every.push(base);
		}

		for (lib in libs)
			for (base in lib.bases)
				want(base);

		for (base in scanned(libs))
			want(base);

		{
			for (base in every) {
				var parts:Array<String> = base.split('.');
				var given:Array<TypeParamDecl> = paramsOf(base);
				var isBeside:Bool = parts.length > 1 && ~/^_*[A-Z]/.match(parts[parts.length - 2]);
				var superPath:TypePath = {
					name: parts[parts.length - (isBeside ? 2 : 1)],
					sub: isBeside ? parts[parts.length - 1] : null,
					pack: parts.slice(0, parts.length - (isBeside ? 2 : 1)),
					params: [for (param in given) TPType(TPath({pack: [], name: param.name}))]
				};
				var name:String = 'Scripted' + parts[parts.length - 1];

				if (Autowire.resolve(base) == null) {
					if (!Autowire.declared(base))
						Context.warning('hxscript: no module found for bridged base $base; scripts cannot extend it',
							pos);

					continue;
				}

				/**
				 * Two bases with the same simple name are ordinary, not exotic. heaps has `h2d.Object`
				 * and `h3d.scene.Object`, and a bridge named after the last segment alone meant the
				 * second was dropped with a warning nobody reads, so a scripted 3D project could not
				 * exist. Whichever comes first keeps the short name, since bridges are indexed by the
				 * base they extend rather than by what they are called and only a person reads these.
				 *
				 * Names are compared ignoring case, because hxcpp writes each class to a file named
				 * after it and Windows and macOS do not tell `ScriptedWebSocketEvent.h` from
				 * `ScriptedWebsocketEvent.h`. With AIR's `openfl.events.WebSocketEvent` beside openfl's
				 * own `openfl.net._internal.websocket.WebsocketEvent`, one file overwrote the other and
				 * `__boot__.cpp` named a class no header declared.
				 */
				if (takenFolded.exists(name.toLowerCase()) && takenFolded.get(name.toLowerCase()) != base)
					name = 'Scripted' + flatten(base);

				var folded:String = name.toLowerCase();
				if (takenFolded.exists(folded)) {
					Context.warning('hxscript: bridge name $name already taken by ${takenFolded.get(folded)}; skipping $base',
						pos);
					continue;
				}
				taken.set(name, base);
				takenFolded.set(folded, base);

				Context.defineModule('$PACK.$name', [
					{
						pack: pack,
						name: name,
						pos: pos,
						meta: [{name: ':keep', pos: pos}],
						params: given,
						kind: TDClass(superPath, [{pack: ['hxscript'], name: 'IScripted'}], false, false, false),
						fields: []
					}
				]);

				/**
				 * `@:autoBuild` on `IScripted` runs when the compiler types the class. Defining
				 * every module first, then typing them together from `Manifest.bridges`, nests
				 * `Scripted.build` one frame per class and overflows around two hundred empty
				 * bases. `getType` alone does not build the class; `typeExpr` of a reference
				 * does, and doing it here, before the next `defineModule`, lets autoBuild
				 * finish and return.
				 *
				 * Off unless `-D hxscript_bridge_eager` is set. Typing a bridge this early also
				 * drops `@:generic` method instances that do not exist yet, which changes builds
				 * that do not overflow.
				 */
				if (Context.defined('hxscript_bridge_eager'))
					Context.typeExpr(macro $p{pack.concat([name])});

				refs.push(macro $p{pack.concat([name])});
			}
		}

		if (Context.defined('hxscript_verbose')) {
			Context.info('  ${refs.length} bridge(s)', pos);
			for (name => base in taken)
				Context.info('    $PACK.$name extends $base', pos);

			for (path => why in passed)
				Context.info('    not bridged: $path ($why)', pos);
		}

		return refs;
	}

	/**
	 * @param path The path of a base.
	 * @return The type parameters its bridge has: the same ones.
	 */
	static function paramsOf(path:String):Array<TypeParamDecl> {
		return switch (Autowire.resolve(path)) {
			case TInst(_.get() => cls, _):
				[
					for (param in cls.params)
						{
							name: param.name,
							constraints: switch (param.t) {
								case TInst(_.get() => {kind: KTypeParameter(bounds)}, _): [for (bound in bounds) haxe.macro.TypeTools.toComplexType(bound)];
								case _: [];
							}
						}
				];
			case _: [];
		}
	}

	/**
	 * @param path A type path.
	 * @return It as one capitalised word, so `h3d.scene.Object` becomes `H3dSceneObject`.
	 */
	static function flatten(path:String):String {
		var out:String = '';

		for (part in path.split('.'))
			out += part.length == 0 ? '' : part.charAt(0).toUpperCase() + part.substr(1);

		return out;
	}

	/** Types a scan found and would not bridge, and why, for the verbose report. */
	static var passed:Map<String, String> = [];

	/**
	 * The extra bases the scanning defines turn up.
	 *
	 * Nothing is scanned unless a define asks for it, so a build that names neither does exactly what
	 * it did before and pays nothing for this existing.
	 *
	 * @param libs The active libraries, which is what `-D hxscript_bridge_all` covers.
	 * @return Fully-qualified paths, which `generate` treats exactly as it treats a curated one.
	 */
	static function scanned(libs:Array<Library>):Array<String> {
		var roots:Array<String> = [];
		var found:Array<String> = [];

		/**
		 * Types named one by one, which is the third way and the smallest. A package scan is the
		 * right tool for `flixel.*`; it is the wrong one for wanting scripts to be able to extend
		 * `StringBuf`, which is in the root package and would drag the standard library in with it.
		 */
		var listed:Null<String> = Context.definedValue('hxscript_bridge_types');

		if (listed != null) {
			for (raw in listed.split(',')) {
				var one:String = StringTools.trim(raw);
				if (one.length > 0 && eligible(one))
					found.push(one);
			}
		}

		/**
		 * The named packages are taken as written and are not matched against a library, because the
		 * packages most worth bridging are the host's own and no library declares those.
		 */
		var named:Null<String> = Context.definedValue('hxscript_bridge_packages');

		if (named != null) {
			for (raw in named.split(',')) {
				var one:String = StringTools.trim(raw);
				if (one.length > 0)
					roots.push(one);
			}
		}

		if (Context.defined('hxscript_bridge_all'))
			for (lib in libs)
				for (root in lib.roots)
					roots.push(root);

		/**
		 * Named classpath entries, walked with an empty package. A package scan of `src` looks for
		 * `src/src/` and emits `src.game.Actor`; walking every classpath root would include the
		 * standard library. These names are the `-cp` directories themselves (`src`, `extra`),
		 * matched from the working directory so a haxelib's own `src/` is not taken with them.
		 */
		var dirs:Array<String> = [];
		var classpath:Null<String> = Context.definedValue('hxscript_bridge_classpath');

		if (classpath != null) {
			for (raw in classpath.split(',')) {
				var one:String = StringTools.trim(raw);
				if (one.length == 0)
					continue;

				var hits:Array<String> = classPathDirsNamed(one);
				if (hits.length == 0) {
					Context.warning('hxscript: no classpath entry named $one; -D hxscript_bridge_classpath did not scan it',
						Context.currentPos());
					continue;
				}

				for (dir in hits)
					dirs.push(dir);
			}
		}

		if (roots.length == 0 && dirs.length == 0)
			return found;

		var exclude:Array<String> = [];
		var excluded:Null<String> = Context.definedValue('hxscript_bridge_exclude');
		if (excluded != null) {
			for (raw in excluded.split(',')) {
				var one:String = StringTools.trim(raw);
				if (one.length > 0)
					exclude.push(one);
			}
		}

		var seen:Map<String, Bool> = [];

		for (root in roots) {
			if (isExcluded(root, exclude)) {
				passed.set(root, 'excluded');
				continue;
			}

			for (path in modulesUnder(root, exclude)) {
				if (seen.exists(path))
					continue;

				seen.set(path, true);

				if (eligible(path))
					found.push(path);
			}
		}

		for (dir in dirs) {
			if (!FileSystem.exists(dir) || !FileSystem.isDirectory(dir))
				continue;

			var extra:Array<String> = [];
			walk(dir, '', extra, exclude);

			for (path in extra) {
				if (seen.exists(path))
					continue;

				seen.set(path, true);

				if (eligible(path))
					found.push(path);
			}
		}

		return found;
	}

	/**
	 * @param path A classpath directory as `Context.getClassPath` returned it.
	 * @return The same path with backslashes folded and a trailing slash stripped.
	 */
	static function slash(path:String):String {
		var out:String = path.split('\\').join('/');

		while (out.length > 1 && StringTools.endsWith(out, '/'))
			out = out.substr(0, out.length - 1);

		if (StringTools.startsWith(out, './'))
			out = out.substr(2);

		return out;
	}

	/**
	 * Classpath directories whose path is `name` or `$cwd/name`.
	 *
	 * Matching the last path segment alone would take every haxelib's `src/` with `-D
	 * hxscript_bridge_classpath=src`. The working directory is what `-cp src` meant.
	 *
	 * @param name A classpath entry as written in the define (`src`, `extra`).
	 * @return Matching directories, each once.
	 */
	static function classPathDirsNamed(name:String):Array<String> {
		var want:String = slash(name);
		if (want.length == 0)
			return [];

		var cwd:String = slash(Sys.getCwd());
		var hits:Array<String> = [];
		var seen:Map<String, Bool> = [];

		for (dir in Context.getClassPath()) {
			var n:String = slash(dir);
			if (n.length == 0 || seen.exists(n))
				continue;

			if (n != want && n != cwd + '/' + want)
				continue;

			seen.set(n, true);
			hits.push(dir);
		}

		return hits;
	}

	/**
	 * Every module path under a package root, recursively.
	 *
	 * The classpath is walked rather than the type table, because the table holds what the build has
	 * already typed and a class nobody referenced is exactly the kind a script wants to extend.
	 *
	 * @param root The package.
	 * @param exclude Prefixes not to walk.
	 * @return Fully-qualified module paths.
	 */
	static function modulesUnder(root:String, exclude:Array<String>):Array<String> {
		var found:Array<String> = [];
		var relative:String = root.split('.').join('/');

		for (dir in Context.getClassPath()) {
			var at:String = dir + relative;
			if (!FileSystem.exists(at) || !FileSystem.isDirectory(at))
				continue;

			walk(at, root, found, exclude);
		}

		return found;
	}

	/**
	 * @param pack A package, which is empty when walking a classpath entry from its root.
	 * @param name The next segment, a directory or a type.
	 * @return `name` in the root package, otherwise `pack.name`. A leading dot does not resolve.
	 */
	static function qualify(pack:String, name:String):String {
		return pack.length == 0 ? name : pack + '.' + name;
	}

	/**
	 * @param dir The directory to read.
	 * @param pack The package it holds, empty at a classpath root.
	 * @param into Filled with what is found.
	 * @param exclude Prefixes not to walk.
	 */
	static function walk(dir:String, pack:String, into:Array<String>, exclude:Array<String>):Void {
		for (entry in FileSystem.readDirectory(dir)) {
			var at:String = dir + '/' + entry;

			if (FileSystem.isDirectory(at)) {
				var child:String = qualify(pack, entry);
				if (isExcluded(child, exclude)) {
					passed.set(child, 'excluded');
					continue;
				}
				walk(at, child, into, exclude);
				continue;
			}

			/** `import.hx` is a package's own import list rather than a type, and resolves to nothing. */
			if (entry == 'import.hx')
				continue;

			/** `Foo.macro.hx` is a companion module; stripping `.hx` yields `Foo.macro`, which resolves to nothing. */
			if (StringTools.endsWith(entry, '.macro.hx'))
				continue;

			if (StringTools.endsWith(entry, '.hx')) {
				var path:String = qualify(pack, entry.substr(0, entry.length - 3));
				if (isExcluded(path, exclude)) {
					passed.set(path, 'excluded');
					continue;
				}
				into.push(path);
			}
		}
	}

	/** @return Whether `path` is `one` or under `one`. */
	static function isExcluded(path:String, exclude:Array<String>):Bool {
		for (one in exclude)
			if (path == one || StringTools.startsWith(path, one + '.'))
				return true;
		return false;
	}

	/**
	 * Whether a scanned type is one a bridge can be generated for.
	 *
	 * Everything rejected here would either fail the build or produce a bridge that cannot work, and
	 * each is recorded so `-D hxscript_verbose` can say which. A curated base skips this: naming one
	 * is a decision already made, and a warning is more useful there than a silent omission.
	 *
	 * @param path The module path.
	 * @return Whether to bridge it.
	 */
	static function eligible(path:String):Bool {
		/**
		 * A `@:generic` class is another one for each type it is given, and read from the module
		 * so we never call `getType`. On such a class (`lime.app.Promise`) that call is a
		 * compiler error ("Could not determine type for parameter T"), not a thrown
		 * miss `resolve` can catch, and the rest of the package is not scanned.
		 *
		 * Only the module's own type counts. Another generic declaration in the file, or a
		 * docstring that mentions one, is not this class, and a type named in
		 * `-D hxscript_bridge_types` has to keep its bridge. `getModule` on a sub-type path
		 * (`Holder.Inner`) is itself an uncatchable error, so it is asked only of a module file.
		 */
		var main:String = path.substr(path.lastIndexOf('.') + 1);
		if (isModuleFile(path)) try {
			for (t in Context.getModule(path))
				switch (t) {
					case TInst(ref, _) if (ref.get().name == main && ref.get().meta.has(':generic')):
						passed.set(path, 'is a class of its own for every type it is given');
						return false;
					default:
				}
		} catch (e:Dynamic) {}

		var found:Null<Type> = Autowire.resolve(path);

		if (found == null) {
			passed.set(path, 'nothing resolved');
			return false;
		}

		switch (found) {
			case TInst(ref, _):
				var cls:ClassType = ref.get();

				if (cls.isExtern) {
					passed.set(path, 'extern');
					return false;
				}

				if (cls.isFinal) {
					passed.set(path, 'final');
					return false;
				}

				if (cls.isInterface) {
					passed.set(path, 'an interface');
					return false;
				}

				if (cls.isPrivate) {
					passed.set(path, 'private');
					return false;
				}

				if (cls.meta.has(':generic')) {
					passed.set(path, 'is a class of its own for every type it is given');
					return false;
				}

				if (cls.constructor == null) {
					passed.set(path, 'has no constructor of its own to reconstruct');
					return false;
				}

				return true;

			case _:
				passed.set(path, 'not a class');
				return false;
		}
	}

	/**
	 * Whether `path` names a module file on the classpath, rather than a type nested in one.
	 *
	 * `Holder.Inner` is a type path whose file is `Holder.hx`. `Context.getModule` on that path is an
	 * uncatchable error, so the parameter check asks only when this is true.
	 *
	 * @param path The module path.
	 * @return Whether `path` with dots folded to slashes and `.hx` appended exists on the classpath.
	 */
	static function isModuleFile(path:String):Bool {
		var relative:String = path.split('.').join('/') + '.hx';

		for (dir in Context.getClassPath()) {
			var at:String = dir + relative;
			if (FileSystem.exists(at) && !FileSystem.isDirectory(at))
				return true;
		}

		return false;
	}
}
#end
