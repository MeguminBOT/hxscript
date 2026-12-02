/**
 * A compiled class whose methods have no runtime form, for call shims to stand in for.
 *
 * `extern inline` is what leaves them without one: every call site in compiled code inlines the body,
 * so reflection finds nothing under the name. ceramic writes much of its API this way, and a script
 * reaches those members only through `Config.callShims`.
 */
class HostShimmed {
	/** What `bump` adds to, so a call can be seen to have run. */
	public var total:Int = 0;

	public function new() {}

	/** An instance member with no runtime form. */
	public extern inline function bump(by:Int):Void {
		total += by;
	}

	/** A static member with no runtime form. */
	public static extern inline function twice(n:Int):Int {
		return n * 2;
	}
}
