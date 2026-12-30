package twins.renamed;

/** Other names for numbers and truth values, and for what may be null. */
typedef Num = Int;
typedef Frac = Float;
typedef Yes = Bool;
typedef NumAgain = Num;
typedef Bits = UInt;
typedef Same<T> = T;
typedef Text = String;
typedef MaybeInt = Null<Int>;
typedef MaybeNum = Null<Num>;
typedef MaybeAgain = MaybeInt;
typedef MaybeOf<T> = Null<T>;
typedef MaybeShape = Null<{a:Int, ?b:Null<Float>}>;
typedef MaybeCall = Null<Int->Int>;
typedef MaybeList = Null<Array<Num>>;
typedef MaybeYes = Null<Bool>;
typedef Inside = (Null<Int>);
typedef Call = (Int->Int);

abstract Meters(Int) {
	public inline function new(v:Int) this = v;
	public function raw():Int return this;
}

abstract Feet(Num) {
	public inline function new(v:Int) this = v;
	public function raw():Int return this;
}

abstract Miles(Meters) {
	public inline function new(v:Meters) this = v;
	public function raw():Int return this.raw();
}

typedef Far = Meters;
