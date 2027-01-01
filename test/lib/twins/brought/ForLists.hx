package twins.brought;

/** What a `using` brings for lists, maps, structures and numbers. */
class ForLists {
	public static function twice(l:Array<Float>):Array<Float> return l.concat(l);

	public static function half(v:Float):Float return v;

	public static function more<T>(l:Array<T>, v:T):Void l.push(v);

	public static function keep<T>(l:Array<T>, f:T->Bool):Array<T> return l.filter(f);

	public static function turn<T, R>(l:Array<T>, f:T->R):Array<R> return l.map(f);

	public static function tap<T>(v:T, f:T->Void):T {
		f(v);
		return v;
	}

	public static function pair<T>(v:T, w:T):Array<T> return [v, w];

	public static function boxed<T>(v:T):{v:T} return {v: v};

	public static function lists<T>(l:Array<T>):Array<Array<T>> return [l];

	public static function head<T>(l:Array<T>):T return l[0];

	public static function floats(l:Array<Float>):Array<Float> return l;

	public static function size(l:Array<Dynamic>):Int return l.length;

	public static function eachOf<T>(l:Array<T>, f:T->Void):Void for (q in l) f(q);

	public static function both(l:Array<Int>):Array<Int> return l;

	public static function shown(v:Int):Array<Int> return [v];

	public static function named(o:{v:Float}):Array<Float> return [o.v];

	public static function under<K>(m:Map<K, Float>, k:K):Float return m[k];

	public static function mapped<V>(m:Map<String, V>, k:String):V return m[k];

	public static function untold(l:Array<Float>) return l.concat(l);

	public static function untoldOf<T>(l:Array<T>) return l.filter(q -> true);

	public static function rest(l:Array<Float>, ...more:Int):Array<Float> return l;

	public static function maybe(l:Array<Float>, ?by:Int):Array<Float> return l;
}

/** Has one of these for lists of another kind. */
class ForParts {
	public static function both(l:Array<Float>):Array<Float> return l;
}

/** Has one of these for a number of another kind. */
class ForPart {
	public static function shown(v:Float):Array<Float> return [v];
}
