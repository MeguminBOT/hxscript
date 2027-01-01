package twins.followed;

/** Takes a list, and says what Haxe takes its elements for. */
abstract Kind(String) {
	function new(said:String) this = said;

	@:from static function ofWholes(v:Array<Int>):Kind return new Kind('Int $v');

	@:from static function ofParts(v:Array<Float>):Kind return new Kind('Float $v');

	@:from static function ofTexts(v:Array<String>):Kind return new Kind('String $v');

	@:from static function ofTruths(v:Array<Bool>):Kind return new Kind('Bool $v');

	public function said():String return this;
}

/** Takes a map, and says what Haxe takes its values for. */
abstract Chart(String) {
	function new(said:String) this = said;

	@:from static function ofWholes(v:Map<String, Int>):Chart return new Chart('Int ${v['a']}');

	@:from static function ofParts(v:Map<String, Float>):Chart return new Chart('Float ${v['a']}');

	@:from static function ofTexts(v:Map<String, String>):Chart return new Chart('String ${v['a']}');

	public function said():String return this;
}

/** Functions an open list is handed to. */
class Kinds {
	public static var held:Array<Float>;

	public static function floats(x:Array<Float>):Void {}

	public static function lists(x:Array<Array<Float>>):Void {}

	public static function any(x:Dynamic):Void {}

	public static function same<T>(x:T):T return x;

	public static function first<T>(x:Array<T>):T return x[0];

	public static function some():Array<Float> return [1.5];

	public static function halves(x) {
		x.map(q -> q + 0.5);
		return x;
	}
}
