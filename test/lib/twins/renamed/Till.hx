package twins.renamed;

/** Other names for types with values of an abstract in them. */
typedef Amounts = Array<Cents>;
typedef Named = Map<String, Cents>;
typedef Two = {a:Cents, b:Cents};
typedef Of<T> = Array<T>;
typedef Shown = Cents->String;
typedef One = Cents;
typedef Maybe = Null<Cents>;
typedef Deep = Array<Array<Cents>>;
typedef Again = Amounts;

abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	public function show():String return "c" + this;
}
