package twins.constructed;

import twins.constructed.Till;
import twins.constructed.Till.*;

/** Functions that make values of what is given for their type parameters, told by an argument or by where the result goes. */
class Functions {
	static function sub():Sub return new Sub();
	static function foo():Foo return new Sub();

	public static function byArgument():Void {
		Say.that(of(new Bar("x")));
		Say.that(Till.of(new Bar("x")));
		Say.that(of(new Baz("x")));
		Say.that({ var b:Bar = new Baz("x"); of(b); });
		Say.that(of("text"));
		Say.that(pushed(new Bar("x"), [])[0]);
		Say.that(pushed(new Bar("x"), [new Bar("y")]).length);
		Say.that(chain("s", new Two(1, "q")));
		Say.that(chain(12, new Two(1, "q")));
		Say.that(twoOf(new Foo(), new Bar("x")));
		Say.that(nullable(new Foo()));
	}

	public static function byResult():Void {
		Say.that({ var f:Foo = none(); f; });
		Say.that({ var f:Array<Foo> = listed(2); f; });
		Say.that({ var f:Array<Foo> = Till.listed(2); f[1].n; });
		Say.that({ var f:Foo = nullable(); f; });
		Say.that({ var f:Sub = nullable(null); f; });
	}

	public static function insideOthers():Void {
		Say.that(inner([new Baz("y")]));
		Say.that({ var l:Array<Baz> = []; inner(l); });
		Say.that({ var l:Array<Bar> = [new Baz("y")]; inner(l); });
		Say.that(answered(() -> new Bar("f")));
		Say.that(nested([[new Sub()]]));
		Say.that(mapped(["a" => new Sub()], 4));
		Say.that(shaped({a: new Foo()}));
		Say.that(rest(new Foo(), new Foo()));
		Say.that(rest(new Sub()));
		Say.that(each([new Sub(), new Sub()]));
		Say.that(each([sub()]));
		Say.that(each([foo()]));
		Say.that({ var l:Array<Foo> = [new Sub()]; each(l); });
	}

	/** Haxe's own programs for HashLink and eval look for a class with the name of the type parameter there. */
	@:judges(cpp)
	public static function handedOn():Void {
		#if cpp
		Say.that(handOn(new Foo()));
		Say.that(handOn(new Sub()));
		#end
	}

	public static function later():Void {
		Say.that(inLocal(new Foo()));
		Say.that(late(new Sub())());
		Say.that({ var f = late(new Item()); f() + "" + f(); });
	}

	public static function ofObjects():Void {
		Say.that(new Till().member(new Bar("q")));
		Say.that({ var t = new Till(); t.n = 8; t.member(new Bar("q"), 5); });
		Say.that({ var t = new Till(); t.n = 9; t.member(new Baz("x")); });
	}
}
