package twins.constructed;

import twins.constructed.Boxes;
import twins.constructed.Till;

/** Objects made without saying what is given for their type parameters, beside functions that ask for theirs. */
class Learned {
	public static function called():Void {
		Say.that({ var f:Foo = Till.none(); f.toString(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.get().show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.v.show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.all()[0].show(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.get().show(); });
		Say.that({ var b = new Bin(); b.l.push(new Cents(6)); b.all()[0].show(); });
		Say.that({ var b = new Bin(); Boxes.putIn(b, new Cents(6)); b.get().show(); });
	}

	public static function filled():Void {
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.put(2.5); b.v.show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); b.v = 2.5; b.get().show(); });
		Say.that({ var b = new Bin(); b.v = new Cents(6); b.l.push(2.5); b.all()[0].show(); });
		Say.that({ var b = new Bin(); Boxes.putIn(b, new Cents(6)); b.put(2.5); b.v.show(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); "" + b.get(); });
		Say.that({ var b = new Bin(); b.put(new Cents(6)); [for (c in b.all()) c.show()].join("+"); });
	}

	public static function partly():Void {
		Say.that({ var p = new Both("k"); p.put(new Cents(6)); p.value().show() + p.key(); });
		Say.that({ var p = new Both("k"); p.v = new Cents(6); p.value().show() + p.key().length; });
		Say.that({ var p = new Both(new Cents(1)); p.v = new Cents(6); p.v.show() + p.k.show(); });
		Say.that({ var p = new Both(new Cents(1)); p.put(new Cents(6)); p.v = 2.5; p.k = 3.5; p.v.show() + p.k.show(); });
		Say.that({ var p = new Both(new Cents(1)); p.many["a"] = new Cents(6); p.many["b"] = 2.5; p.many["b"].show(); });
		Say.that({ var p = new Both(new Cents(1)); Boxes.second(p, new Cents(6)); p.v = 2.5; p.value().show(); });
		Say.that({ var p = new Both(new Cents(1)); Boxes.second(p, new Cents(6)); (p.k + p.v).show(); });
	}

	public static function told():Void {
		Say.that({ var p = new Both<Cents, Cents>(1.5); p.put(2.5); p.v.show() + p.k.show(); });
		Say.that({ var p:Both<Cents, Cents> = new Both(new Cents(150)); p.put(2.5); p.v.show() + p.k.show(); });
		Say.that({ var b:Bin<Cents> = new Bin(); b.put(2.5); b.v.show(); });
		Say.that({ var b = new Bin<Cents>(); b.put(2.5); b.v.show(); });
		Say.that({ var b:Bin<Cents> = Boxes.made(); b.put(2.5); b.v.show(); });
	}

	public static function derived():Void {
		Say.that({ var p = new Kept(); p.put(new Cents(6)); p.value().show() + p.key(); });
		Say.that({ var p = new Kept(); p.v = new Cents(6); p.v = 2.5; p.value().show() + p.key(); });
		Say.that({ var p = new Kept<Cents>(); p.put(2.5); p.value().show() + p.key(); });
	}
}
