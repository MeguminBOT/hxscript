package twins.brought;

import twins.followed.Bags;
import twins.followed.Holders;

/** What a `using` brings for objects and enum values with type parameters. */
class ForHolders {
	public static function poured<T>(a:Holder<T>, l:Array<T>):Void for (q in l) a.put(q);

	public static function kept<T>(a:Holder<T>):Holder<T> return a;

	public static function eachOf<T>(a:Holder<T>, f:T->Void):Void for (q in a.l) f(q);

	public static function asFloats(a:Holder<Float>):Void {}

	public static function anyOf(a:Dynamic):Void {}

	public static function filled<T>(o:Opt<T>, v:T):Opt<T> return o == Non ? Som(v) : o;

	public static function value<T>(o:Opt<T>):Null<T> return switch (o) {
		case Som(v): v;
		case Non: null;
	};
}
