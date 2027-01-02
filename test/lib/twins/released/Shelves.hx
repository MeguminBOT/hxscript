package twins.released;

import haxe.DynamicAccess;
import haxe.ds.BalancedTree;
import haxe.ds.EnumValueMap;
import haxe.ds.GenericStack;
import haxe.ds.HashMap;
import haxe.ds.IntMap;
import haxe.ds.ObjectMap;
import haxe.ds.StringMap;
import haxe.ds.Vector;
import twins.released.Charts;
import twins.released.Coins;

/** Containers of the library in fields and statics, and functions that make them. */
class Shelves {
	public var tree:BalancedTree<Int, Int> = new BalancedTree<Int, Int>();
	public var objects:ObjectMap<Coded, Int> = new ObjectMap<Coded, Int>();
	public var marked:EnumValueMap<Purse, Int> = new EnumValueMap<Purse, Int>();
	public var numbers:IntMap<Int> = new IntMap<Int>();
	public var texts:StringMap<Int> = new StringMap<Int>();
	public var names:DynamicAccess<Int> = {};
	public var brackets:DynamicAccess<Int> = {};
	public var hashed:HashMap<Coded, Int> = new HashMap<Coded, Int>();
	public var hashedBrackets:HashMap<Coded, Int> = new HashMap<Coded, Int>();
	public var stack:GenericStack<Int> = new GenericStack<Int>();
	public var linked:List<Int> = new List<Int>();
	public var row:Vector<Int> = new Vector<Int>(2);
	public var rowBrackets:Vector<Int> = new Vector<Int>(2);

	public static var onTree:BalancedTree<Int, Int>;
	public static function makeTree():BalancedTree<Int, Int> return new BalancedTree<Int, Int>();
	public static var onObjects:ObjectMap<Coded, Int>;
	public static function makeObjects():ObjectMap<Coded, Int> return new ObjectMap<Coded, Int>();
	public static var onValues:EnumValueMap<Purse, Int>;
	public static function makeValues():EnumValueMap<Purse, Int> return new EnumValueMap<Purse, Int>();
	public static var onNumbers:IntMap<Int>;
	public static function makeNumbers():IntMap<Int> return new IntMap<Int>();
	public static var onTexts:StringMap<Int>;
	public static function makeTexts():StringMap<Int> return new StringMap<Int>();
	public static var onNames:DynamicAccess<Int>;
	public static function makeNames():DynamicAccess<Int> return {};
	public static var onBrackets:DynamicAccess<Int>;
	public static function makeBrackets():DynamicAccess<Int> return {};
	public static var onHashed:HashMap<Coded, Int>;
	public static function makeHashed():HashMap<Coded, Int> return new HashMap<Coded, Int>();
	public static var onHashedBrackets:HashMap<Coded, Int>;
	public static function makeHashedBrackets():HashMap<Coded, Int> return new HashMap<Coded, Int>();
	public static var onStack:GenericStack<Int>;
	public static function makeStack():GenericStack<Int> return new GenericStack<Int>();
	public static var onLinked:List<Int>;
	public static function makeLinked():List<Int> return new List<Int>();
	public static var onRow:Vector<Int>;
	public static function makeRow():Vector<Int> return new Vector<Int>(2);
	public static var onRowBrackets:Vector<Int>;
	public static function makeRowBrackets():Vector<Int> return new Vector<Int>(2);

	public function new() {}
}
