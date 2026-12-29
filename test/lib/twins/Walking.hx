package twins;

using twins.Walking.TextWalk;
using twins.Walking.HalfWalk;
using twins.Walking.CountWalk;
using twins.Walking.TruthWalk;
using twins.Walking.WholeWalk;
using twins.Walking.RoadWalk;
using twins.Walking.SpanWalk;

/** What a loop walks when a `using` brings the way to walk it, and when a value has one of its own. */
@:hosted
class Walking {
	public static function overTexts():Void {
		for (letter in 'abc')
			Say.that(letter);
		for (at => letter in 'xyz')
			Say.that(at + letter);
		Say.that([for (letter in 'round') letter].length);
	}

	public static function overNumbers():Void {
		for (at in 3)
			Say.that(at);
		var sum = 0;
		for (at in 5)
			sum += at;
		Say.that(sum);
		for (half in 1.5)
			Say.that(half);
	}

	public static function overConditions():Void {
		for (key => value in true) {
			Say.that(key);
			Say.that(value);
		}
	}

	public static function overObjects():Void {
		for (part in new Whole())
			Say.that(part);
		for (part in new Countdown(3))
			Say.that(part);
		for (name => size in new Whole())
			Say.that(name + size);
	}

	public static function overEnums():Void {
		for (part in Road.Long(3))
			Say.that(part);
		for (part in Road.Short)
			Say.that(part);
	}

	public static function overStructures():Void {
		for (part in {from: 2, to: 5})
			Say.that(part);
		for (part in {iterator: () -> [7, 8].iterator()})
			Say.that(part);
	}

	public static function overWhatFunctionsGive():Void {
		for (part in give(4))
			Say.that(part);
		for (at => part in ['a', 'b'].reversed())
			Say.that(at + part);
		for (part in new Whole().parts())
			Say.that(part.length);
	}

	static function give(count:Int):Iterator<Int>
		return 0...count;
}

class Whole {
	public function new() {}

	public function parts():Array<String>
		return ['left', 'right', 'in between'];
}

class Countdown {
	var left:Int;

	public function new(left:Int)
		this.left = left;

	public function hasNext():Bool
		return left > 0;

	public function next():Int
		return left--;
}

enum Road {
	Short;
	Long(parts:Int);
}

class TextWalk {
	public static function iterator(text:String):Iterator<String>
		return text.split('').iterator();

	public static function keyValueIterator(text:String):KeyValueIterator<Int, String> {
		var at = 0;
		return {hasNext: () -> at < text.length, next: () -> {key: at * 10, value: text.charAt(at++)}};
	}

	public static function reversed(list:Array<String>):Array<String> {
		var turned = list.copy();
		turned.reverse();
		return turned;
	}
}

class CountWalk {
	public static function iterator(count:Int):Iterator<Int>
		return 0...count;
}

class HalfWalk {
	public static function iterator(half:Float):Iterator<Float>
		return [half / 2, half].iterator();
}

class TruthWalk {
	public static function keyValueIterator(isSo:Bool):KeyValueIterator<String, Bool>
		return ['first' => isSo].keyValueIterator();
}

class WholeWalk {
	public static function iterator(whole:Whole):Iterator<String>
		return whole.parts().iterator();

	public static function keyValueIterator(whole:Whole):KeyValueIterator<String, Int> {
		var names = whole.parts().iterator();
		return {
			hasNext: () -> names.hasNext(),
			next: function() {
				var name = names.next();
				return {key: name, value: name.length};
			}
		};
	}
}

class RoadWalk {
	public static function iterator(road:Road):Iterator<Int>
		return switch (road) {
			case Short: [0].iterator();
			case Long(parts): 0...parts;
		}
}

class SpanWalk {
	public static function iterator(span:{from:Int, to:Int}):Iterator<Int>
		return span.from...span.to;
}
