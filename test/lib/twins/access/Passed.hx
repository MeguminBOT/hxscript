package twins.access;

import twins.access.Passing;
import twins.access.Told;

/** What functions are told that hand an argument without a type on as the place they are called from. */
class Passed {
	public static function leftOut():Void {
		Say.that(Passing.once());
		Say.that(Passing.twice());
		Say.that(Passing.behind(1));
		Say.that(Passing.checked());
		Say.that(Passing.made());
		Say.that(Passing.on(new Told()));
		Say.that(Passing.inside());
		Say.that(new Passing().ofObject());
	}

	public static function givenNull():Void {
		Say.that(Passing.once(null));
		Say.that(Passing.twice(null));
		Say.that(Passing.behind(1, null));
		Say.that(Passing.checked(null));
		Say.that(Passing.made(null));
		Say.that(Passing.on(new Told(), null));
		Say.that(Passing.inside(null));
		Say.that(new Passing().ofObject(null));
	}

	public static function functionsInside():Void {
		var f = function(?q) return Told.alone(q);
		Say.that(f());
		Say.that(f(null));
		function g(?q) {
			return f(q);
		}
		Say.that(g());
		Say.that(g(null));
	}

	static function here(?pos) {
		return Told.alone(pos);
	}

	static function hereToo(?pos) {
		return here(pos);
	}

	public static function ofTheClass():Void {
		Say.that(here());
		Say.that(here(null));
		Say.that(hereToo());
		Say.that(hereToo(null));
	}
}
