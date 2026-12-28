import haxe.Constraints.Function;

/** Calls every function it was given, one after the other. How it is called depends on what they take. */
interface HostCalls<T> {
	/** Calls them. */
	var call(default, null):T;

	/** @param f One more to call. */
	function add(f:T):Void;

	/** @return How many there are. */
	function count():Int;
}

/** What the lists of functions have in common. */
class HostCallsBase<T> implements HostCalls<T> {
	public var call(default, null):T;

	var all:Array<T> = [];

	public function new() {}

	public function add(f:T):Void {
		all.push(f);
	}

	public function count():Int {
		return all.length;
	}
}

/** Functions that take nothing. */
class HostCalls0 extends HostCallsBase<Void->Void> {
	public function new() {
		super();
		call = () -> for (f in all) Reflect.callMethod(null, f, []);
	}
}

/** Functions that take one value. */
class HostCalls1<A> extends HostCallsBase<A->Void> {
	public function new() {
		super();
		call = a -> for (f in all) Reflect.callMethod(null, f, [a]);
	}
}

/** Functions that take two. */
class HostCalls2<A, B> extends HostCallsBase<A->B->Void> {
	public function new() {
		super();
		call = (a, b) -> for (f in all) Reflect.callMethod(null, f, [a, b]);
	}
}

/** The list of functions that fits what they take, as `flixel.util.FlxSignal` is made. */
@:multiType
@:build(hxscript.macro.Abstract.build())
abstract HostMany<T>(HostCalls<T>) {
	/** Calls every function. */
	public var call(get, never):T;

	public function new();

	/** @param f One more to call. */
	public inline function add(f:T):Void {
		this.add(f);
	}

	/** @return How many functions there are. */
	public inline function count():Int {
		return this.count();
	}

	inline function get_call():T {
		return this.call;
	}

	@:to static inline function toNone(calls:HostCalls<Void->Void>):HostCalls0 {
		return new HostCalls0();
	}

	@:to static inline function toOne<A>(calls:HostCalls<A->Void>):HostCalls1<A> {
		return new HostCalls1();
	}

	@:to static inline function toTwo<A, B>(calls:HostCalls<A->B->Void>):HostCalls2<A, B> {
		return new HostCalls2();
	}
}

/** A row of values. */
interface HostCells<T> {
	/** What kind of row it is. */
	var kind(default, null):String;

	/** Its values. */
	var values(default, null):Array<T>;
}

/** A row of values, filled up to a length with the value nothing was put in for. */
class HostCellsOf<T> implements HostCells<T> {
	public var kind(default, null):String;
	public var values(default, null):Array<T>;

	public function new(kind:String, none:T, length:Int, values:Array<T>) {
		this.kind = kind;
		this.values = values == null ? [] : values;
		while (this.values.length < length)
			this.values.push(none);
	}
}

/** The row that fits what is in it, as `openfl.Vector` is made. */
@:multiType(T)
@:build(hxscript.macro.Abstract.build())
abstract HostRow<T>(HostCells<T>) {
	/** How many values it has. */
	public var length(get, never):Int;

	public function new(?length:Int, ?values:Array<T>);

	inline function get_length():Int {
		return this.values.length;
	}

	/** @return What kind of row it is, and its values. */
	public inline function tell():String {
		return this.kind + this.values.length;
	}

	@:arrayAccess inline function get(at:Int):T {
		return this.values[at];
	}

	@:arrayAccess inline function set(at:Int, value:T):T {
		return this.values[at] = value;
	}

	@:to static inline function toFlags<T:Bool>(row:HostCells<T>, length:Int, values:Array<T>):HostCellsOf<Bool> {
		return new HostCellsOf<Bool>('flags', false, length, cast values);
	}

	@:to static inline function toWholes<T:Int>(row:HostCells<T>, length:Int, values:Array<T>):HostCellsOf<Int> {
		return new HostCellsOf<Int>('wholes', 0, length, cast values);
	}

	@:to static inline function toFractions<T:Float>(row:HostCells<T>, length:Int, values:Array<T>):HostCellsOf<Float> {
		return new HostCellsOf<Float>('fractions', 0.5, length, cast values);
	}

	@:to static inline function toFunctions<T:Function>(row:HostCells<T>, length:Int, values:Array<T>):HostCellsOf<Function> {
		return new HostCellsOf<Function>('functions', null, length, cast values);
	}

	@:to static inline function toObjects<T:{}>(row:HostCells<T>, length:Int, values:Array<T>):HostCellsOf<T> {
		return new HostCellsOf<T>('objects', null, length, values);
	}
}
