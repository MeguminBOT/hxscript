package twins.followed;

/** Has whole numbers in what is read of it, and one like itself. */
class Hull {
	public var n:Int = 1;
	public var own:Hull;
	public var many:Array<Int> = [1];

	public function new() {}

	public function count():Int return n;
}
