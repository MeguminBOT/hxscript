/** A plain host class for scripts to hold in arrays and fields. */
class HostItem {
	public var n:Int;
	public var tag:String = 't';

	public function new(n:Int) {
		this.n = n;
	}

	public function twice():Int {
		return n * 2;
	}
}
