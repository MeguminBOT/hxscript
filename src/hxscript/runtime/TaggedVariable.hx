package hxscript.runtime;

import hxscript.types.ScriptedClass;

/**
 * A variable that names no type and was given a constant of an enum abstract.
 *
 * The constant is kept as the number or the text it is, so what it came from is remembered here, for the methods and
 * properties the enum abstract declares.
 */
class TaggedVariable extends Variable {
	/** The enum abstract. */
	public var kind(default, null):ScriptedClass;

	/**
	 * @param constant The value.
	 * @param kind The enum abstract it is a constant of.
	 */
	public function new(constant:Dynamic, kind:ScriptedClass) {
		super(constant);
		this.kind = kind;
	}
}
