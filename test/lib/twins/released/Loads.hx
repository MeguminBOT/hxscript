package twins.released;

/** Another name for a whole number. */
typedef LoadCount = Int;

/** A whole number with a meaning. */
abstract LoadSize(Int) from Int to Int {
	public function twice():Int return this * 2;
}

/** A number with a meaning. */
abstract LoadShare(Float) from Float to Float {
	public function half():Float return this / 2;
}

/** A truth value with a meaning. */
abstract LoadMark(Bool) from Bool to Bool {
	public function shown():String return "m" + this;
}

/** One over another one. */
abstract LoadOver(LoadSize) from LoadSize {
	public function shown():String return "o" + this.twice();
}

/** What a file holds that was written by somebody else. */
typedef Loaded = {
	var whole:Int;
	var part:Float;
	var truth:Bool;
	var count:LoadCount;
	var size:LoadSize;
	var maybe:Null<Int>;
	var within:{deep:Int};
	@:optional var left:Int;
}

/** One with more in it. */
typedef LoadedMore = {
	> Loaded,
	var more:Int;
}

/** One that is put together. */
typedef LoadedBoth = Loaded & {both:Int};

/** What an object is taken for. */
typedef LoadedBox = {v:Int};

/** One of nothing but numbers with a meaning. */
typedef LoadedMeant = {
	var size:LoadSize;
	var share:LoadShare;
	var mark:LoadMark;
	var over:LoadOver;
	var maybe:Null<LoadSize>;
	@:optional var left:LoadSize;
}

/** Gives what was loaded, with the same value in all of its parts. */
class Loads {
	public static function raw(v:Dynamic):Dynamic {
		return {whole: v, part: v, truth: v, count: v, size: v, maybe: v, within: {deep: v}, left: v, more: v, both: v};
	}

	public static function one(v:Dynamic):Loaded return raw(v);

	public static function more(v:Dynamic):LoadedMore return raw(v);

	public static function both(v:Dynamic):LoadedBoth return raw(v);

	public static function meant(v:Dynamic):LoadedMeant {
		var d:Dynamic = {size: v, share: v, mark: v, over: v, maybe: v, left: v};
		return d;
	}

	public static function bare():Loaded {
		var d:Dynamic = {};
		return d;
	}

	public static function all(v:Dynamic):Array<Loaded> {
		var made:Array<Loaded> = [];
		made.push(raw(v));
		return made;
	}

	public static function byName(v:Dynamic):Map<String, Loaded> {
		var made:Map<String, Loaded> = new Map();
		made.set("a", raw(v));
		return made;
	}
}

/** Keeps what was loaded. */
class LoadKeeper {
	public static var last:Loaded;

	public var at:Loaded;

	public function new(v:Dynamic) {
		at = Loads.raw(v);
		last = Loads.raw(v);
	}

	public function whole():Int return at.whole;

	public function text():String return "n" + at.whole + at.part;
}

/** Keeps anything, and is taken for a structure. */
class LoadCrate<T> {
	public var v:T;

	public function new(v:T) this.v = v;
}
