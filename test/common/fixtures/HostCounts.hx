/**
 * A host class that holds an array of a kind no script declares: one whose elements may be null.
 */
class HostCounts {
	/** The array as the host sees it. */
	public static var held:Array<Null<Int>> = [1, 2];

	/** @return The array, starting over at two elements. */
	public static function fresh():Array<Null<Int>> {
		held = [1, 2];
		return held;
	}
}
