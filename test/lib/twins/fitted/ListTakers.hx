package twins.fitted;

/** Says what Haxe takes a value for, and what it is. */
abstract Item(String) {
	function new(said:String) this = said;

	@:from static function ofWhole(v:Int):Item return new Item('i$v');

	@:from static function ofPart(v:Float):Item return new Item('f$v');

	@:from static function ofText(v:String):Item return new Item('s$v');

	@:from static function ofTruth(v:Bool):Item return new Item('b$v');

	public function said():String return this;
}

abstract Items(Array<Item>) from Array<Item> {
	public function run():String return [for (one in this) one.said()].join(',');
}

abstract ByList(String) {
	function new(said:String) this = said;

	@:from static function ofItems(v:Array<Item>):ByList return new ByList([for (one in v) one.said()].join(','));

	public function run():String return this;
}

abstract TwoLists(String) {
	function new(said:String) this = said;

	@:from static function ofItems(v:Array<Item>):TwoLists return new TwoLists('items ' + [for (one in v) one.said()].join(','));

	@:from static function ofWholes(v:Array<Int>):TwoLists return new TwoLists('wholes ' + v.join(','));

	public function run():String return this;
}

abstract ListOrText(String) {
	function new(said:String) this = said;

	@:from static function ofText(v:String):ListOrText return new ListOrText('text $v');

	@:from static function ofItems(v:Array<Item>):ListOrText return new ListOrText('items ' + [for (one in v) one.said()].join(','));

	public function run():String return this;
}

typedef Held = {
	k:Item,
	?o:Item
};

abstract Structured(Held) from Held {
	public function run():String return this.k.said() + (this.o == null ? '' : this.o.said());
}

abstract ByStructure(String) {
	function new(said:String) this = said;

	@:from static function ofHeld(v:Held):ByStructure return new ByStructure(v.k.said());

	public function run():String return this;
}

abstract StructureOrList(String) {
	function new(said:String) this = said;

	@:from static function ofItems(v:Array<Item>):StructureOrList return new StructureOrList('list ${v.length}');

	@:from static function ofHeld(v:Held):StructureOrList return new StructureOrList('one ' + v.k.said());

	public function run():String return this;
}

abstract Deep(Array<Array<Item>>) from Array<Array<Item>> {
	public function run():String return [for (l in this) for (one in l) one.said()].join(',');
}

abstract OfItems(Array<Items>) from Array<Items> {
	public function run():String return [for (l in this) l.run()].join('|');
}

abstract Any<T>(Array<T>) from Array<T> {
	public function run():Array<T> return this;
}

abstract Functions(Array<Float->String>) from Array<Float->String> {
	public function run():String return [for (f in this) f(2.5)].join(',');
}

enum Tint {
	Light;
	Dark(k:Item);
}

abstract Tints(Array<Tint>) from Array<Tint> {
	public function run():String return [for (s in this) switch (s) {
		case Light: 'light';
		case Dark(k): 'dark ' + k.said();
	}].join(',');
}

abstract Pair(Array<Item>) from Array<Item> to Array<Item> {
	public var first(get, set):Item;

	function get_first():Item return this[0];

	function set_first(v:Item):Item return this[0] = v;

	public function run():String return first.said();
}

class Keep {
	public static var all:Items = [2, 'z'];

	public var items:Items;
	public var by:ByList = [1, 0.5];

	public function new(items:Items) this.items = items;
}

/** A function for each of them. */
class ListTakers {
	public static function items(t:Items):String return t.run();

	public static function byList(t:ByList):String return t.run();

	public static function twoLists(t:TwoLists):String return t.run();

	public static function listOrText(t:ListOrText):String return t.run();

	public static function structured(t:Structured):String return t.run();

	public static function byStructure(t:ByStructure):String return t.run();

	public static function structureOrList(t:StructureOrList):String return t.run();

	public static function maybe(?t:Items):String return t == null ? 'none' : t.run();

	public static function rest(...t:Items):String return [for (one in t) one.run()].join('|');
}
