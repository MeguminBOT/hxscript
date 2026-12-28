package hxscript.types;

/** How a value of one type is taken for one of another. */
class Way {
	/** The abstract that says so. */
	public final owner:ScriptedAbstract;

	/** Its function that does it, or null where the value is taken as it is. */
	public final by:Null<String>;

	/**
	 * @param owner The abstract that says so.
	 * @param by Its function that does it, or null.
	 */
	public inline function new(owner:ScriptedAbstract, by:Null<String>) {
		this.owner = owner;
		this.by = by;
	}
}
