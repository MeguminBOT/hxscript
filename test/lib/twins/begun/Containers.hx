package twins.begun;

import haxe.ds.GenericStack;
import haxe.ds.IntMap;
import haxe.ds.StringMap;
import haxe.ds.Vector;
import twins.begun.Till;

/** Null given to what holds numbers and truth values: a map leaves it what it is where a variable of a function gave it, a list of the library always does. */
class Containers {
	public static function mapsByStatics():Void {
		Say.that({ var m = new Map<String, Int>(); m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m = new Map<String, Int>(); m["b"] = Till.whole; m.get("b"); });
		Say.that({ var m:Map<String, Int> = []; m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m:Map<String, Int> = []; m["b"] = Till.whole; m["b"]; });
		Say.that({ var m = new Map(); m.set("a", 1); m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m = new Map(); m["a"] = 1; m["b"] = Till.whole; m["b"]; });
		Say.that({ var m = new Map(); m["a"] = Till.whole; m["b"] = 1; m["a"]; });
		Say.that({ var m = ["a" => 1]; m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m = ["a" => 1]; m["b"] = Till.whole; m["b"]; });
		Say.that({ var m = new Map<String, Int>(); m.set("b", Till.none()); m.get("b"); });
		Say.that({ var m = new Map<String, Int>(); m["b"] = Till.none(); m.get("b"); });
		Say.that({ var m = new Map<String, Int>(); m["b"] = m["nothing"]; m.get("b"); });
	}

	public static function mapsByVariables():Void {
		var n:Null<Int> = null;
		var b:Null<Bool> = null;
		Say.that({ var m = new Map<String, Int>(); m.set("b", n); m.get("b"); });
		Say.that({ var m:Map<String, Int> = []; m.set("b", n); m.get("b"); });
		Say.that({ var m = ["a" => 1]; m["b"] = n; m["b"]; });
		Say.that({ var m:Map<Int, Bool> = []; m.set(1, b); m.get(1); });
		Say.that({ var m:Map<Int, Bool> = []; m[2] = b; m[2]; });
		Say.that({ var m:Map<Int, Float> = []; m.set(1, n); m.get(1); });
		Say.that({ var m:Map<Int, Float> = []; m[2] = n; m[2]; });
		Say.that({ var m:Map<Int, Null<Int>> = []; m.set(1, n); m.get(1); });
		Say.that({ var m:Map<Int, Dynamic> = []; m.set(1, n); m.get(1); });
		byArguments(null);
	}

	static function byArguments(n:Null<Int>):Void {
		Say.that({ var m = new Map<String, Int>(); m.set("b", n); m.get("b"); });
		Say.that({ var m:Map<String, Int> = []; m.set("b", n); m.get("b"); });
		Say.that({ var m = new Map(); m.set("a", 1); m.set("b", n); m.get("b"); });
		Say.that({ var m = ["a" => 1]; m["b"] = n; m["b"]; });
		Say.that({ var v = new Vector<Int>(3); v[0] = n; v[0]; });
		Say.that({ var v = new Vector<Int>(3); v.set(1, n); v.get(1); });
		Say.that({ var l = new Array<Int>(); l.push(n); l[1] = n; l.insert(0, n); l.unshift(n); l; });
	}

	public static function keys():Void {
		var n:Null<Int> = null;
		Say.that({ var m = [1 => "one"]; m[Till.whole] = "none"; m[0]; });
		Say.that({ var m = [1 => "a"]; m.set(Till.whole, "b"); m.get(0); });
		Say.that({ var m = [1 => "a"]; m.set(Till.whole, "b"); m.exists(Till.whole); });
		Say.that({ var m = [1 => "a"]; m.set(Till.whole, "b"); m[Till.whole]; });
		Say.that({ var m:Map<Int, Float> = []; m.set(n, 5); m.exists(0); });
	}

	public static function platformMaps():Void {
		var n:Null<Int> = null;
		Say.that({ var m = new StringMap<Int>(); m.set("a", 1); m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m = new IntMap<Int>(); m.set(1, 1); m.set(2, Till.whole); m.get(2); });
		Say.that({ var m = new StringMap(); m.set("a", 1); m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m:StringMap<Int> = new StringMap(); m.set("a", 1); m.set("b", Till.whole); m.get("b"); });
		Say.that({ var m:IntMap<Int> = new IntMap<Int>(); m.set(1, n); m.get(1); });
		Say.that({ var m:IntMap<Int> = new IntMap<Int>(); m.set(2, Till.none()); m.get(2); });
	}

	public static function listsOfTheLibrary():Void {
		Say.that({ var l = new List<Int>(); l.add(1); l.add(Till.whole); l.last(); });
		Say.that({ var l = new List(); l.add(1); l.add(Till.whole); l.last(); });
		Say.that({ var v = new Vector<Int>(2); v[0] = Till.whole; v[0]; });
		Say.that({ var v = new Vector<Int>(2); v.set(1, Till.whole); v.get(1); });
	}

	public static function stacks():Void {
		var g = new GenericStack<Int>();
		g.add(Till.whole);
		g.add(1);
		g.add(Till.whole);
		Say.that(g.first());
		g.pop();
		Say.that(g.first());
		g.pop();
		Say.that(g.first());
		Say.that(g.isEmpty());
		var h:GenericStack<Bool> = new GenericStack<Bool>();
		h.add(null == Till.whole);
		Say.that([for (x in h) x]);
		var i = new GenericStack<String>();
		i.add(null);
		i.add("a");
		Say.that(i.pop());
		Say.that(i.pop());
		Say.that(i.isEmpty());
		var j = new GenericStack<Float>();
		j.add(Till.whole);
		Say.that([for (x in j) x + 1]);
	}
}
