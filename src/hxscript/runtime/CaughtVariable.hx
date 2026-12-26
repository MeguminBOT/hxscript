package hxscript.runtime;

/**
 * The variable of a `catch (e)` that names no type.
 *
 * It holds the value that was thrown, and also answers what Haxe's own exception around it does: `e.message`,
 * `e.stack`, `e.details()` and the rest.
 */
class CaughtVariable extends Variable {
	/** The exception around the value. */
	public var raised(default, null):haxe.Exception;

	/**
	 * @param thrown The value that was thrown.
	 * @param raised The exception around it.
	 */
	public function new(thrown:Dynamic, raised:haxe.Exception) {
		super(thrown);
		this.raised = raised;
	}

	/**
	 * @param f A field asked of the variable.
	 * @return Whether Haxe's exception has it.
	 */
	public static function answers(f:String):Bool {
		return switch (f) {
			case 'message' | 'stack' | 'previous' | 'native' | 'details' | 'unwrap' | 'toString': true;
			case _: false;
		}
	}
}
