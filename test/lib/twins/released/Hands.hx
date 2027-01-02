package twins.released;

/** Gives what it holds to functions that are handed to it, and keeps some. */
class Hands<T> {
	public var v:T;
	public var list:Array<T>;
	public var byName:Map<String, T>;
	public var heard:T->Void;
	public var hearers:Array<T->Void> = [];

	public function new(v:T) {
		this.v = v;
		list = [v];
		byName = ['a' => v];
	}

	public function one(f:T->Void):Void f(v);

	public function each(f:T->Void):Void {
		for (x in list)
			f(x);
	}

	public function two(f:(T, T)->Void):Void f(v, v);

	public function called(name:String, f:(String, T)->Void):Void f(name, v);

	public function maybe(f:Null<T>->Void):Void f(v);

	public function made<U>(f:T->U):U return f(v);

	public function changed(f:T->T):Hands<T> {
		v = f(v);
		return this;
	}

	public function kept(f:T->Bool):Array<T> return list.filter(f);

	public function all(f:Array<T>->Void):Void f(list);

	public function named(f:Map<String, T>->Void):Void f(byName);

	public function paired(f:{v:T}->Void):Void f({v: v});

	public function tell():Void heard(v);

	public function tellAll():Void {
		for (f in hearers)
			f(v);
	}

	public static function first<U>(from:Hands<U>, f:U->Void):Void f(from.v);

	public static function firstOf<U>(from:Array<U>, f:U->Void):Void f(from[0]);
}

/** Is told something by its functions, which say what they take. */
class Heard {
	public static var said:String = '';

	public var own:String = '';

	public function new() {}

	public static function whole(x:Int):Void said += Std.string(x);

	public static function wholes(l:Array<Int>):Void said += Std.string(l);

	public function take(x:Int):Void own += Std.string(x);
}
