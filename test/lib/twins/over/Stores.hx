package twins.over;

import haxe.Constraints.IMap;
import haxe.ds.BalancedTree;
import haxe.ds.EnumValueMap;
import haxe.ds.IntMap;
import haxe.ds.List;
import haxe.ds.ObjectMap;
import haxe.ds.StringMap;

enum Rank {
	Low;
	High(by:Int);
	Top;
}

class Thing {
	public var n:Int;

	public function new(n:Int) this.n = n;
}

/** Numbers from the largest to the smallest. */
class Falling<V> extends BalancedTree<Int, V> {
	public var compared:Int = 0;

	override function compare(k1:Int, k2:Int):Int {
		compared++;
		return k2 - k1;
	}
}

/** Texts whose size counts and nothing else. */
class BySize extends BalancedTree<String, Int> {
	public function new(?first:String) {
		super();
		if (first != null)
			set(first, 0);
	}

	override function compare(k1:String, k2:String):Int return k1.length - k2.length;

	override public function set(key:String, value:Int):Void super.set(key, value + 1);
}

class Downwards extends EnumValueMap<Rank, String> {
	override function compare(k1:EnumValue, k2:EnumValue):Int return super.compare(k2, k1);
}

/** Texts without their case. */
class Folded<V> extends StringMap<V> {
	public var sets:Array<String> = [];

	override public function set(key:String, value:V):Void {
		sets.push(key);
		super.set(key.toLowerCase(), value);
	}

	override public function get(key:String):Null<V> return super.get(key.toLowerCase());

	override public function exists(key:String):Bool return super.exists(key.toLowerCase());
}

/** Answers for what it does not have. */
class Squares extends IntMap<Int> {
	public var made:Int = 0;

	override public function get(key:Int):Null<Int> {
		if (!exists(key)) {
			made++;
			set(key, key * key);
		}
		return super.get(key);
	}
}

class Counted extends ObjectMap<Thing, String> {
	public var left:Int;

	public function new(left:Int) {
		super();
		this.left = left;
	}

	override public function set(key:Thing, value:String):Void {
		if (left-- > 0)
			super.set(key, value);
	}

	override public function remove(key:Thing):Bool {
		left++;
		return super.remove(key);
	}
}

class Unique<T> extends List<T> {
	override public function add(item:T):Void {
		if (!Lambda.has(this, item))
			super.add(item);
	}

	public function twice(item:T):Int {
		add(item);
		add(item);
		return length;
	}
}

/** Classes over the maps, the tree and the list of the library, used by a script and by the library. */
class Stores {
	static function filled(m:IMap<String, Int>):Void {
		m.set("One", 1);
		m.set("two", 2);
	}

	static function sorted(l:Array<String>):String {
		l.sort((a, b) -> a < b ? -1 : a > b ? 1 : 0);
		return l.join(",");
	}

	public static function falling():Void {
		var t = new Falling<String>();
		for (i in [3, 1, 4, 1, 5, 9, 2, 6])
			t.set(i, "v" + i);
		Say.that([for (k in t.keys()) k]);
		Say.that([for (v in t) v]);
		Say.that([for (k => v in t) k + v].join(" "));
		Say.that(t.get(4) + t.exists(7) + t.remove(4) + t.exists(4));
		Say.that(t.compared > 5);
		Say.that(t.toString());
		var c = t.copy();
		c.clear();
		Say.that([for (k in t.keys()) k].length);
	}

	public static function bySize():Void {
		var t = new BySize("abc");
		t.set("x", 1);
		t.set("xyz", 5);
		t.set("four", 7);
		Say.that([for (k => v in t) k + v].join(" "));
		Say.that(t.get("???"));
		Say.that(new BySize().exists(""));
	}

	public static function ranks():Void {
		var m = new Downwards();
		m.set(Low, "l");
		m.set(Top, "t");
		m.set(High(2), "h2");
		m.set(High(1), "h1");
		Say.that([for (v in m) v].join(" "));
		Say.that(m.get(High(2)));
		Say.that(m.exists(High(3)));
	}

	public static function folded():Void {
		var m = new Folded<Int>();
		filled(m);
		Say.that(m.get("ONE"));
		Say.that(m.exists("TWO") + "," + m.exists("three"));
		Say.that(m.sets);
		var as:IMap<String, Int> = m;
		Say.that(as.get("oNe"));
		Say.that(sorted([for (k in as.keys()) k]));
		Say.that(sorted([for (k => v in m) k + v]));
		Say.that(Lambda.count(m));
		Say.that(m.remove("one"));
		Say.that(Lambda.count(m));
	}

	public static function squares():Void {
		var m = new Squares();
		m.set(3, 10);
		Say.that(m.get(3));
		Say.that(m.get(4));
		Say.that(m.get(4));
		Say.that(m.made);
		Say.that([for (v in m) v].length);
	}

	public static function counted():Void {
		var a = new Thing(1), b = new Thing(2), c = new Thing(3);
		var m = new Counted(2);
		m.set(a, "a");
		m.set(b, "b");
		m.set(c, "c");
		Say.that(m.exists(c));
		Say.that(m.remove(a));
		m.set(c, "c");
		Say.that(m.get(c));
		Say.that(sorted([for (k => v in m) k.n + v]));
		Say.that(m.left);
	}

	public static function listed():Void {
		var l = new Unique<String>();
		l.add("a");
		l.add("b");
		l.add("a");
		Say.that(l.length);
		Say.that(l.twice("c"));
		Say.that([for (one in l) one]);
		l.push("b");
		Say.that(l.join("-"));
		Say.that(l.first() + l.last() + l.pop());
		Say.that(l.map(s -> s + s).join(","));
		Say.that(l.filter(s -> s != "a").length);
		Say.that(Lambda.count(l));
		Say.that(l.toString());
	}
}
