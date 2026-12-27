package hxscript.runtime;

/** The slot of a method a script's class has from its compiled base, for a call of it by its bare name. */
class HostMethod extends Variable {
	/** The object it is a method of. */
	public var owner(default, null):Dynamic;

	/**
	 * @param method The method, bound to its object where the target does that.
	 * @param owner The object.
	 */
	public function new(method:Dynamic, owner:Dynamic) {
		super(method);
		this.owner = owner;
	}
}
