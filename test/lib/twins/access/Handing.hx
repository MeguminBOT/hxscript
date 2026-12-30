package twins.access;

/** Gives out what only this module can name. */
class Handing {
	public static function alone(n:Int) {
		return new Alone(n);
	}
}

/** What nobody else can name, but use all the same. */
private class Alone {
	private var n:Int;

	public function new(n:Int) {
		this.n = n;
	}

	private function hidden():String {
		return 'alone $n';
	}
}
