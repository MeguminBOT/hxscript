package twins.access;

import twins.access.Open;

/** Members of another class used by those its `@:allow` names. */
class Guests {
	public static function members():Void {
		var o:Open = new Open();
		Say.that(o.byClass);
		Say.that(o.byMember);
		Say.that(o.byPackage);
		o.byClass += 4;
		Say.that(o.byClass++);
		Say.that(o.byClass);
		o.readable = 5;
		o.readable += 1;
		Say.that(o.readable);
		Open.kept += 1;
		Say.that(Open.kept);
		Open.kept = 9;
		Open.keptReadable = 4;
		Say.that(Open.keptReadable);
		Open.keptReadable = 10;
		Say.that(o.call(3));
		Say.that(Open.callStatic(4));
		o.shown = 5;
		Say.that(o.shown);
	}

	public static function inherited():Void {
		var o:OpenToo = new OpenToo();
		Say.that(o.byClass);
		o.readable = 7;
		Say.that(o.readable);
		Say.that(o.call(3));
		var base:Open = o;
		Say.that(base.call(4));
	}

	public static function ofTheWholeClass():Void {
		var o:AllOpen = new AllOpen(2);
		Say.that(o.hidden());
		o.n = 3;
		o.r = 4;
		Say.that(o.hidden());
		Say.that(AllOpen.kept());
	}

	public static function ofAbstracts():Void {
		var s:OpenSum = new OpenSum(5);
		Say.that(s.hidden());
		Say.that(OpenSum.kept(2));
	}

	public static function inFunctionsInside():Void {
		var o:Open = new Open();
		var f = () -> o.byClass + o.byPackage;
		Say.that(f());
		Say.that([1, 2].map(n -> o.call(n)));
	}

	public static function byName():Void {
		var o:Open = new Open();
		Say.that(new Visitor().ask(o));
		Say.that(Hidden.ask(o));
		Say.that(new Implementing().ask(o));
		Say.that(new Extending().ask(o));
		Say.that(new ExtendingFurther().ask(o));
	}
}

/** One of the module named. */
class Visitor {
	public function new() {}

	public function ask(o:Open):Int {
		return o.byOtherName + o.byPackage + o.byClass;
	}
}

/** One only this module knows. */
private class Hidden {
	public static function ask(o:Open):Int {
		return o.byPrivate;
	}
}

/** One that is let in for what it implements. */
class Implementing implements Younger {
	public function new() {}

	public function ask(o:Open):Int {
		return o.byInterface;
	}
}

/** One that is let in for what it extends. */
class Extending extends Family {
	public function ask(o:Open):Int {
		return o.byBase;
	}
}

class ExtendingFurther extends Extending {
	override public function ask(o:Open):Int {
		return o.byBase * 2;
	}
}
