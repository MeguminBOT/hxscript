package twins.released;

import haxe.ds.StringMap;
import twins.released.Coins;

/** Gives maps and lists that hold null, which a variable put there. */
class Drawn {
	public static function byTexts():Map<String, Int> {
		var gone:Null<Int> = null;
		var m:Map<String, Int> = ["a" => 1];
		m["a"] = gone;
		return m;
	}

	public static function byNumbers():Map<Int, Int> {
		var gone:Null<Int> = null;
		var m:Map<Int, Int> = [1 => 1];
		m[1] = gone;
		return m;
	}

	public static function byObjects():Map<Whole, Int> {
		var gone:Null<Int> = null;
		var key:Whole = new Whole(1);
		var m:Map<Whole, Int> = [key => 1];
		m[key] = gone;
		return m;
	}

	public static function byValues():Map<Purse, Int> {
		var gone:Null<Int> = null;
		var m:Map<Purse, Int> = [Amount(1) => 1];
		m[Amount(1)] = gone;
		return m;
	}

	public static function parts():Map<String, Float> {
		var gone:Null<Float> = null;
		var m:Map<String, Float> = ["a" => 0.5];
		m["a"] = gone;
		return m;
	}

	public static function truths():Map<String, Bool> {
		var gone:Null<Bool> = null;
		var m:Map<String, Bool> = ["a" => true];
		m["a"] = gone;
		return m;
	}

	public static function coins():Map<String, Coin> {
		var gone:Null<Coin> = null;
		var m:Map<String, Coin> = ["a" => new Coin(1)];
		m["a"] = gone;
		return m;
	}

	public static function texts():Map<String, String> {
		var m:Map<String, String> = ["a" => "b"];
		m["a"] = null;
		return m;
	}

	public static function maybes():Map<String, Null<Int>> {
		var m:Map<String, Null<Int>> = ["a" => 1];
		m["a"] = null;
		return m;
	}

	public static function anything():Map<String, Dynamic> {
		var m:Map<String, Dynamic> = ["a" => 1];
		m["a"] = null;
		return m;
	}

	public static function plain():StringMap<Int> {
		var gone:Null<Int> = null;
		var m:StringMap<Int> = new StringMap();
		m.set("a", gone);
		return m;
	}

	public static function linked():List<Int> {
		var gone:Null<Int> = null;
		var l:List<Int> = new List();
		l.add(gone);
		return l;
	}

	public static function linkedParts():List<Float> {
		var gone:Null<Float> = null;
		var l:List<Float> = new List();
		l.add(gone);
		return l;
	}

	public static function named():haxe.DynamicAccess<Int> {
		var gone:Null<Int> = null;
		var d:haxe.DynamicAccess<Int> = {};
		d["a"] = gone;
		return d;
	}

	public static function listed():Array<Null<Int>> {
		return [null];
	}

	public static function own():Bag<Int> {
		var gone:Null<Int> = null;
		return new Bag<Int>([gone]);
	}
}

/** Gives what it was made with one by one. */
class Bag<T> {
	final all:Array<Dynamic>;

	public function new(all:Array<Dynamic>) {
		this.all = all;
	}

	public function iterator():Iterator<T> {
		var i:Int = 0;
		return {hasNext: () -> i < all.length, next: () -> (all[i++] : T)};
	}

	public function keyValueIterator():KeyValueIterator<Int, T> {
		var i:Int = 0;
		return {hasNext: () -> i < all.length, next: () -> {key: i, value: (all[i++] : T)}};
	}
}
