package hxscript.syntax;

import hxscript.runtime.Gaps.Gap;
import hxscript.syntax.Expr.CType;

/**
 * What was worked out about the types at one place of a script.
 *
 * It is taken again as long as it would come from the very same: the declared type or the class it was worked out from,
 * and the tables the names of types are looked up in.
 */
class Site {
	/** Whether a script has written the type of a structure with a part that may be a number or a truth value, see `note`. */
	public static var parts(default, null):Bool = false;

	/** Whether one of them is a truth value. */
	public static var truths(default, null):Bool = false;

	/**
	 * Takes note of a part of a structure whose type a script writes. What is read there may be something else than that says,
	 * as nobody looked at it where the structure came out of `Dynamic`.
	 *
	 * @param t The type of the part.
	 */
	public static function note(t:CType):Void {
		switch (t) {
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner) | CTNamed(_, inner):
				note(inner);
			case CTPath(['Bool'], _):
				parts = truths = true;
			case CTPath(['String' | 'Dynamic' | 'Any'], _):
			case CTPath(_, null | []):
				parts = true;
			case _:
		}
	}

	/** The type or the class it was worked out from. */
	public var from:Dynamic;

	/** The names of the module the place is in. */
	public var names:Dynamic;

	/** The interpreter whose names stand behind these, or null. */
	public var outer:Dynamic;

	/** How often the names had changed. */
	public var stamp:Int;

	/** How often the types of the world had changed. */
	public var revision:Int;

	/** Whether `called` is known. */
	public var isAsked:Bool = false;

	/** The type of what is called there, or null when nothing tells it. */
	public var called:Null<CType> = null;

	/** The same with full paths. */
	public var full:Null<CType> = null;

	/** The type of a literal that does not say what it will hold, which its first use tells. */
	public var open:Null<CType> = null;

	/** Whether `put` is known. */
	public var isPut:Bool = false;

	/** What null becomes that is put somewhere from there. */
	public var put:Dynamic = null;

	/** The type that tells that. */
	public var putAs:Null<CType> = null;

	/** Whether null stays that is put among others from there, or null when that is not known yet. */
	public var isLeft:Null<Bool> = null;

	/** Whether what is written there comes out of `Dynamic`, or null when that is not known yet. */
	public var isReleased:Null<Bool> = null;

	/** Whether `takes` is known. */
	public var isHeldAsked:Bool = false;

	/**
	 * What a function that is called there takes of a value out of `Dynamic`, where the type of that is written where it is held, or null.
	 * For a function that is written there, what it takes where the script hands it on, see `Origin.passedOn`.
	 */
	public var takes:Null<Array<Null<CType>>> = null;

	/** Whether `gives` is known. */
	public var isRead:Bool = false;

	/** What null is that is read there from something declared with nothing but a type parameter, see `Origin.firmRead`. */
	public var gives:Null<CType> = null;

	/** Whether `gives` is what is in the list that is read there, see `Origin.firmList`. */
	public var isListed:Bool = false;

	/** Whether what is written there stays what it is where it goes, see `Origin.isLeftThere` and `Origin.isPartBare`. Null while nobody asked. */
	public var isLeftThere:Null<Bool> = null;

	/** Whether null from there was taken for what is wanted of the whole that this is a branch of. */
	public var isSettled:Bool = false;

	/** What an index reads outside of its list. */
	public var read:Gap = GUnasked;

	/** What fills a list up to an index behind its end that is written to. */
	public var fill:Gap = GUnasked;

	/** Makes one nothing is worked out for. */
	public function new(from:Dynamic, names:Dynamic, outer:Dynamic, stamp:Int, revision:Int) {
		this.from = from;
		this.names = names;
		this.outer = outer;
		this.stamp = stamp;
		this.revision = revision;
	}
}
