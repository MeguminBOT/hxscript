package hxscript.types;

import hxscript.runtime.Variable;
import hxscript.syntax.Expr;

/**
 * An instance on its way whose host class can only be constructed as the instance is made.
 *
 * There is no instance to call `super(...)` on, so every script constructor has run up to that call before one exists.
 * What it goes on with waits here until the host class is constructed.
 */
class Opening {
	/** The class being constructed. */
	public var base(default, null):ScriptedClass;

	/** What the host class is constructed with. */
	public var passed:Array<Dynamic>;

	/** What is left of each class's constructor, by the path of the class. */
	public var rest:Map<String, Expr> = new Map();

	/** The names each of them goes on with. */
	public var names:Map<String, Map<String, Variable>> = new Map();

	/** The functions that run them, the topmost class's first. */
	public var closing:Array<Dynamic> = [];

	/**
	 * @param base The class being constructed.
	 * @param passed What it is constructed with.
	 */
	public function new(base:ScriptedClass, passed:Array<Dynamic>) {
		this.base = base;
		this.passed = passed;
	}
}
