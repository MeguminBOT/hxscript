package twins.bounds;

using twins.bounds.Extended;

/** Extensions of what a function gives of which only the constraint of its type parameter tells the type. */
class Extended {
	static function merge<A:{}, B:{}, C:A & B>(a:A, b:B, c:Dynamic):C return c;

	static function picked<C:{foo:Int}>(isThere:Bool):C return isThere ? cast {foo: 7} : null;

	static function both(a:{foo:Int, bar:String}):String return a == null ? "none" : a.foo + a.bar;

	static function one(a:{foo:Int}):Int return a == null ? 0 : a.foo;

	public static function joined():Void {
		var made = merge({foo: 12}, {bar: "bar"}, {foo: 3, bar: "x"});
		var none = merge({foo: 12}, {bar: "bar"}, null);
		Say.that([made.both(), none.both()]);
		Say.that([made.one(), none.one()]);
		Say.that(made.foo + made.bar.length);
	}

	public static function alone():Void {
		var made = picked(true);
		var none = picked(false);
		Say.that([made.one(), none.one()]);
		Say.that(made.foo);
	}
}
