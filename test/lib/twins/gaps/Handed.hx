package twins.gaps;

import twins.gaps.Lent;

/**
 * Lists of a type parameter that get something behind their end: what is given for that tells whether null lies in between.
 * A list the class makes itself holds null there in any case on hxcpp, which knows no type parameters while it runs.
 */
class Handed {
	@:judges(cpp, hl)
	public static function toObjects():Void {
		Say.that({ var a = new Shelf<Null<Int>>(); a.put(2, 5).list; });
		Say.that({ var a = new Shelf<Null<Float>>(); a.put(2, 5.5).list; });
		Say.that({ var a = new Shelf<Null<Bool>>(); a.put(2, true).list; });
		Say.that({ var a = new Shelf<Null<Int>>(); a.put(2, 5); a.list[1]; });
		Say.that({ var a = new Shelf<Null<Int>>(); a.put(2, 5); "" + a.at(1) + a.at(7); });
		Say.that({ var a:Shelf<Null<Int>> = new Shelf(); a.put(2, 5).list; });
		Say.that({ var a = new Shelf<Null<Int>>(); var p = a.put; p(2, 5); a.list; });
		Say.that({ var a = new Pile<Null<Int>>([1]); a.put(3, 5); a.list; });
		Say.that({ var a = new Pile<Int>([1]); a.put(3, 5); a.list; });
		Say.that({ var a = new Pile([null, 1]); a.put(3, 5); a.list; });
		Say.that({ var a = new Pile([1]); a.put(3, 5); a.list; });
	}

	@:judges(hl)
	public static function toObjectsWithTheirOwn():Void {
		Say.that({ var a = new Shelf<Int>(); a.put(2, 5).list; });
		Say.that({ var a = new Shelf<Float>(); a.put(2, 5.5).list; });
		Say.that({ var a = new Shelf<Int>(); a.put(2, 5); a.list[1]; });
		Say.that({ var a = new Shelf<Int>(); a.put(2, 5); "" + a.at(1) + a.at(7); });
		Say.that({ var a:Shelf<Int> = new Shelf(); a.put(2, 5).list; });
	}

	@:judges(cpp, hl)
	public static function toLongerLists():Void {
		Say.that({ var a = new Pile<Null<Int>>([]); a.longer(2); a.list; });
		Say.that({ var a = new Pile<Int>([]); a.longer(2); a.list; });
		Say.that({ var a = new Pile<Null<Float>>([1.5]); a.longer(2); a.list; });
		Say.that({ var a = new Pile<Float>([1.5]); a.longer(2); a.list; });
		Say.that({ var a = new Pile<String>([]); a.longer(2); a.list; });
	}

	@:judges(cpp, hl)
	public static function throughClasses():Void {
		Say.that({ var a = new Holder<Null<Int>>(); a.own.put(2, 5); a.own.list; });
		Say.that({ var a = new Wider<Null<Int>>(); a.put(2, 5); a.list; });
		Say.that({ var a = new Maybes(); a.put(2, 5); a.list; });
	}

	@:judges(hl)
	public static function throughClassesWithTheirOwn():Void {
		Say.that({ var a = new Holder<Int>(); a.own.put(2, 5); a.own.list; });
		Say.that({ var a = new Wider<Int>(); a.put(2, 5); a.list; });
		Say.that({ var a = new Sures(); a.put(2, 5); a.list; });
	}

	@:judges(cpp, hl)
	public static function toFunctions():Void {
		Say.that({ var l:Array<Null<Int>> = []; Pile.fill(l, 2, 5); l; });
		Say.that({ var l:Array<Int> = []; Pile.fill(l, 2, 5); l; });
		Say.that({ var l:Array<Null<Int>> = []; Pile.filled(l, 2, 5); });
		Say.that({ var l:Array<Int> = []; Pile.filled(l, 2, 5); });
		Say.that({ var l:Array<Null<Float>> = [1.5]; Pile.filled(l, 3, 5.5); });
		Say.that({ var l:Array<Float> = [1.5]; Pile.filled(l, 3, 5.5); });
		Say.that({ var a = new Pile<Null<Int>>([1]); a.twice(3, 5); a.list; });
		Say.that({ var a = new Pile<Int>([1]); a.twice(3, 5); a.list; });
	}

	@:judges(cpp, hl)
	public static function byWhatIsGiven():Void {
		Say.that({ var l:Array<Null<Int>> = [1]; var a = new Pile(l); a.put(3, 5); a.list; });
		Say.that({ var l:Array<Int> = [1]; var a = new Pile(l); a.put(3, 5); a.list; });
		Say.that({ var l:Array<Null<Int>> = [1]; var a = new Higher(l); a.put(3, 5); a.list; });
		Say.that({ var l:Array<Int> = [1]; var a = new Higher(l); a.put(3, 5); a.list; });
		Say.that({ var l:Array<Null<Int>> = []; var a = new Pile(l); a.longer(2); a.list; });
		Say.that({ var l:Array<Int> = []; var a = new Pile(l); a.longer(2); a.list; });
		Say.that(new Pile(maybes()).longerBy(2));
		Say.that(new Pile(sures()).longerBy(2));
	}

	@:judges(cpp, hl)
	public static function byTheFirstUse():Void {
		Say.that({ var a = new Pile([]); a.longer(2); a.put(0, 5); a.list; });
		Say.that({ var a = new Pile([]); var n:Null<Int> = 5; a.longer(2); a.put(0, n); a.list; });
		Say.that({ var a = new Pile([]); a.longer(2); a.put(0, 5.5); a.list; });
		Say.that({ var a = new Shelf(); var n:Null<Int> = 5; a.put(2, n); a.list; });
		Say.that({ var a; a = new Shelf(); var n:Null<Int> = 5; a.put(2, n); a.list; });
		Say.that({ var a = new Pile([]); var l:Array<Null<Int>> = [1]; a.list = l; a.put(2, 5); a.list; });
		Say.that({ var a = new Pile([]); var l:Array<Int> = [1]; a.list = l; a.put(2, 5); a.list; });
		Say.that({ var n:Null<Int> = 5; keptMaybes.put(2, n); keptMaybes.list; });
	}

	@:judges(hl)
	public static function byTheFirstUseWithTheirOwn():Void {
		Say.that({ var a = new Shelf(); a.put(2, 5); a.list; });
		Say.that({ var a = (new Shelf()); (a.put)(2, 5); a.list; });
		Say.that({ kept.put(2, 5); kept.list; });
	}

	static var kept = new Shelf();
	static var keptMaybes = new Shelf();

	static function maybes():Array<Null<Int>>
		return [1];

	static function sures():Array<Int>
		return [1];
}

class Pile<T> {
	public var list:Array<T>;

	public function new(l:Array<T>)
		list = l;

	public function put(i:Int, v:T):Void
		list[i] = v;

	public function longer(n:Int):Void
		list.resize(n);

	public function longerBy(n:Int):Array<T> {
		list.resize(list.length + n);
		return list;
	}

	public function twice(i:Int, v:T):Void {
		fill(list, i, v);
		fill(list, i + 2, v);
	}

	public static function fill<A>(l:Array<A>, i:Int, v:A):Void
		l[i] = v;

	public static function filled<A>(l:Array<A>, i:Int, v:A):Array<A> {
		l[i] = v;
		return l;
	}
}

class Higher<U> extends Pile<U> {
	public function new(m:Array<U>)
		super(m);
}

class Holder<T> {
	public var own:Shelf<T> = new Shelf<T>();

	public function new() {}
}

class Wider<T> extends Shelf<T> {
	public function new()
		super();
}

class Maybes extends Shelf<Null<Int>> {
	public function new()
		super();
}

class Sures extends Shelf<Int> {
	public function new()
		super();
}
