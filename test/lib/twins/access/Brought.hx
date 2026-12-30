package twins.access;

using twins.access.Several;

/** Which function it is when a `using` brings a module with several types that have one of the same name. */
class Brought {
	public static function theLastOne():Void {
		Say.that("a".said());
		Say.that("a".shown());
		Say.that(1.counted());
		Say.that(1.said());
		Say.that("a".only());
		Say.that("a".told());
	}
}
