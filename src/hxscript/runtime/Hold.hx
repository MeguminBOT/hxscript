package hxscript.runtime;

/**
 * How firmly a module holds a name that something it imports, or is surrounded by, has given to it, the weakest first.
 *
 * Haxe looks for a name in one place after the other, in an order that has nothing to do with the one the `import`s are
 * written in: what the module declares comes before every import, and an import by name before a package that is imported
 * as a whole. The interpreter has one table of names, so what is put into it takes the place of what is there only when
 * it is held as firmly or more so.
 */
enum abstract Hold(Int) {
	/** Only where nothing else has the name, for what Haxe would not find there at all. */
	var HFree = 0;

	/** A type of the module's own package, or of one around it. */
	var HNear = 1;

	/** What an `ImportModule` of the host imports. */
	var HShared = 2;

	/** A type of a package that is imported as a whole. */
	var HPackage = 3;

	/** A static or a constructor that is imported by its own name, and what a module holds outside of its types. */
	var HValue = 4;

	/** A type that is imported, and the constructors that come with it. */
	var HType = 5;

	/** What the module declares itself. */
	var HOwn = 6;

	/** What comes last takes the name, as in a script that is no module. */
	var HLast = 7;

	@:op(A < B) static function isWeaker(a:Hold, b:Hold):Bool;
}
