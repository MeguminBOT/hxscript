package twins;

/** What a number is stays known wherever it is kept: 100.0 times 50000000 does not wrap, 100 times 50000000 does. */
class NumberPlaces {
	static var big:Int = 50000000;

	static var staticFloat:Float = 100.0;

	static var staticInt:Int = 100;

	static var guessedFloat = 100.0;

	static var guessedInt = 100;

	static inline var CONSTANT_FLOAT:Float = 100.0;

	static inline var CONSTANT_INT:Int = 100;

	var ownFloat:Float = 100.0;

	var ownInt:Int = 100;

	var ownGuessedFloat = 100.0;

	var ownGuessedInt = 100;

	public var property(get, set):Float;

	var kept:Float = 100.0;

	function new() {}

	function get_property():Float
		return kept;

	function set_property(v:Float):Float
		return kept = v;

	static function float():Float
		return 100.0;

	static function int():Int
		return 100;

	static function passedFloat(v:Float):Float
		return v * big;

	static function passedInt(v:Int):Int
		return v * big;

	static function passedMaybe(?v:Float):Float
		return v * big;

	static function byDefault(v:Float = 100.0):Float
		return v * big;

	static function guessedByDefault(v = 100.0)
		return v * big;

	static function guessedIntByDefault(v = 100)
		return v * big;

	public static function locals():Void {
		var typedFloat:Float = 100.0;
		var typedInt:Int = 100;
		var guessedFloat = 100.0;
		var guessedInt = 100;
		var maybeFloat:Null<Float> = 100.0;
		var maybeInt:Null<Int> = 100;
		var later:Float;
		later = 100.0;
		final fixed = 100.0;
		Say.that([typedFloat * big, guessedFloat * big, maybeFloat * big, later * big, fixed * big]);
		Say.that([typedInt * big, guessedInt * big, maybeInt * big]);
		Say.that([big * typedFloat, big * guessedFloat, big * maybeFloat, big * later, big * fixed]);
		Say.that([big * typedInt, big * guessedInt, big * maybeInt]);
	}

	public static function copies():Void {
		var first = 100.0;
		var second = first;
		var third = second + 1;
		var fourth = -second;
		var fifth = (second);
		var whole = 100;
		var other = whole;
		var more = other + 1;
		Say.that([second * big, third * big, fourth * big, fifth * big]);
		Say.that([other * big, more * big]);
	}

	public static function statics():Void {
		Say.that([staticFloat * big, guessedFloat * big, CONSTANT_FLOAT * big, NumberPlaces.staticFloat * big, NumberPlaces.guessedFloat * big]);
		Say.that([staticInt * big, guessedInt * big, CONSTANT_INT * big, NumberPlaces.staticInt * big, NumberPlaces.guessedInt * big]);
	}

	public static function fields():Void {
		var o:NumberPlaces = new NumberPlaces();
		Say.that([o.ownFloat * big, o.ownGuessedFloat * big, o.property * big]);
		Say.that([o.ownInt * big, o.ownGuessedInt * big]);
		o.bare();
		o.property = 50.0;
		Say.that(o.property * big);
	}

	function bare():Void {
		Say.that([ownFloat * big, ownGuessedFloat * big, property * big, this.ownFloat * big, this.property * big]);
		Say.that([ownInt * big, ownGuessedInt * big, this.ownInt * big]);
	}

	public static function results():Void {
		Say.that([float() * big, NumberPlaces.float() * big, (float()) * big, (100.0 : Float) * big]);
		Say.that([int() * big, NumberPlaces.int() * big, (100 : Int) * big]);
		var local = function(v:Float):Float return v;
		function named(v:Float):Float
			return v;
		var arrow:Float->Float = v -> v;
		Say.that([local(100.0) * big, named(100.0) * big, arrow(100.0) * big]);
	}

	public static function parameters():Void {
		Say.that([passedFloat(100.0), passedMaybe(100.0), byDefault(), byDefault(50.0), guessedByDefault(), guessedByDefault(50.0)]);
		Say.that([passedInt(100), guessedIntByDefault(), guessedIntByDefault(50)]);
	}

	public static function elements():Void {
		var typed:Array<Float> = [100.0, 200.0];
		var guessed = [100.0, 200.0];
		var mixed = [100.0, 0.5];
		var whole:Array<Int> = [100, 200];
		var guessedWhole = [100, 200];
		Say.that([typed[0] * big, guessed[0] * big, mixed[0] * big]);
		Say.that([whole[0] * big, guessedWhole[0] * big]);

		for (v in typed)
			Say.that(v * big);
		for (v in guessed)
			Say.that(v * big);
		for (v in whole)
			Say.that(v * big);
		for (i => v in typed)
			Say.that([v * big, i * big]);
	}

	public static function mapped():Void {
		var typed:Map<String, Float> = ['a' => 100.0];
		var whole:Map<String, Int> = ['a' => 100];
		Say.that(typed['a'] * big);
		Say.that(whole['a'] * big);
		for (k => v in typed)
			Say.that(v * big);
		for (v in whole)
			Say.that(v * big);
	}

	public static function captured():Void {
		var float = 100.0;
		var int = 100;
		var f = function() return float * big;
		var i = function() return int * big;
		Say.that(f());
		Say.that(i());
		var structure = {float: 100.0, int: 100};
		Say.that(structure.float * big);
		Say.that(structure.int * big);
	}

	public static function totals():Void {
		var total = 0.0;
		for (i in 0...10)
			total += 500000000;
		Say.that(total);
		var count = 0;
		for (i in 0...10)
			count += 500000000;
		Say.that(count);
		var product = 1.0;
		for (i in 0...20)
			product *= 10;
		Say.that(product);
		var wrapped = 1;
		for (i in 0...20)
			wrapped *= 10;
		Say.that(wrapped);
		var down:Float = -2000000000.0;
		down -= 2000000000;
		Say.that(down);
		var half = 5.0;
		half /= 2;
		Say.that(half * 4);
		var left = 17.0;
		left %= 5;
		Say.that(left * 2147483647);
	}

	public static function hashes():Void {
		var hash = 5381;
		for (i in 0...20)
			hash = hash * 33 + i;
		Say.that(hash);
		var other:Int = 7;
		var text:String = 'the quick brown fox';
		for (i in 0...text.length)
			other = other * 31 + text.charCodeAt(i);
		Say.that(other);
		var seed = 12345;
		for (i in 0...10) {
			seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
			Say.that(seed);
		}
	}

	@:judges(cpp, hl)
	public static function wholeGivenToFloat():Void {
		var typed:Float = 100;
		var maybe:Null<Float> = 100;
		var later:Float;
		later = 100;
		Say.that([typed * big, maybe * big, later * big]);
		var o:NumberPlaces = new NumberPlaces();
		o.ownFloat = 50;
		Say.that(o.ownFloat * big);
		o.property = 50;
		Say.that(o.property * big);
		staticFloat = 50;
		Say.that(staticFloat * big);
		staticFloat = 100.0;
		Say.that([passedFloat(100), passedMaybe(100), byDefault(50), guessedByDefault(50)]);
		Say.that([(100 : Float) * big, (false ? 2.0 : 100) * big, Math.ffloor(100.7) * big, Math.abs(-100) * big, Math.max(1, 100) * big]);
		var local = function(v:Float):Float return v;
		function named(v:Float):Float
			return v;
		var arrow:Float->Float = v -> v;
		Say.that([local(100) * big, named(100) * big, arrow(100) * big]);
		var list:Array<Float> = [100, 200.0];
		list.push(100);
		list[1] = 100;
		Say.that([for (v in list) v * big]);
		var mixed = [100, 0.5];
		Say.that(mixed[0] * big);
		var map:Map<String, Float> = ['a' => 100];
		map['b'] = 100;
		Say.that([map['a'] * big, map['b'] * big]);
		var structure:{float:Float} = {float: 100};
		Say.that(structure.float * big);
		var down:Float = -2000000000;
		down -= 2000000000;
		Say.that(down);
	}
}
