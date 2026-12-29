package twins.given;

/** Keys and values without a type, or of a narrower one, given to lists and maps whose types are written where they are made. */
class Unsaid {
	static var key:Dynamic = "a";
	static var at:Dynamic = 3;
	static var whole:Dynamic = 1;
	static var part:Dynamic = 2.5;
	static var text:Dynamic = "t";

	public static function texts():Void {
		var m = new Map<String, Int>();
		m.set(key, whole);
		m.set("b", 2);
		m.set(key + "b", 3);
		Say.that(m.get("a"));
		Say.that(m.get(key) + 1);
		Say.that(m.exists(key));
		Say.that(m["ab"]);
		m[key] = 5;
		m[key] += 2;
		Say.that(m["a"]);
		var said = [for (k in m.keys()) k.length + k];
		said.sort(Reflect.compare);
		Say.that(said.join(" "));
		Say.that(m.remove(key));
		Say.that(m.exists("a"));
	}

	public static function numbers():Void {
		var m = new Map<Int, String>();
		m.set(at, text);
		m.set(4, "four");
		for (n in [3, 4])
			Say.that(m.get(n));
		Say.that(m.exists(at));
		var total = 0;
		for (n in m.keys())
			total += n;
		Say.that(total);
		for (n => s in m)
			total += n * s.length;
		Say.that(total);
	}

	public static function faces():Void {
		var one = new Worded("one");
		var two = new Worded("two");
		var m = new Map<Named, Array<String>>();
		m.set(one, ["foo", "bar"]);
		m[two] = ["baz"];
		var said = [];
		for (k in m.keys()) {
			var value = m.get(k);
			said.push(k.called() + value.length + (value == null));
		}
		said.sort(Reflect.compare);
		Say.that(said.join(" "));
		Say.that(m.get(one)[1]);
		Say.that(m.exists(two));
		var l = new Array<Named>();
		l.push(one);
		l.push(two);
		for (n in l)
			Say.that(n.called());
		var first = l.length > 5 ? l[0] : two;
		Say.that(first.called());
		first = one;
		Say.that(first.called());
		var held = new Map<String, Named>();
		held.set(key, one);
		held["b"] = two;
		for (k in ["a", "b"])
			Say.that(held[k].called());
	}

	public static function lists():Void {
		var l = new Array<Int>();
		l.push(whole);
		l.push(2);
		l.unshift(at);
		l.insert(1, whole);
		Say.that(l);
		Say.that(l[0] + l[1]);
		var total = 0;
		for (n in l)
			total += n;
		Say.that(total);
		Say.that(l.indexOf(at));
		Say.that(l.contains(whole));
		Say.that(l.map(n -> n * 2));
		var f = new Array<Float>();
		f.push(part);
		f.push(whole);
		Say.that(f[0] + f[1]);
		var s = new Array<String>();
		s.push(text);
		s.push("u");
		Say.that(s.join(","));
		Say.that(s[0].length);
	}

	public static function nested():Void {
		var m = new Map<String, Map<String, Int>>();
		m.set(key, new Map<String, Int>());
		m.get("a").set(key, whole);
		m["a"]["b"] = 2;
		Say.that(m["a"]["a"] + m["a"]["b"]);
		m[key] = ["c" => 7];
		Say.that(m["a"].exists("b"));
		Say.that(m[key]["c"]);
		var l = new Array<Array<Int>>();
		l.push([whole]);
		l.push([]);
		l[1].push(at);
		Say.that(l);
		Say.that(l[0][0] + l[1][0]);
	}

	@:judges(cpp, hlvm)
	public static function negated():Void {
		var none:Null<Int> = null;
		var broken:Null<Float> = null;
		var nothing:Dynamic = null;
		var m = new Map<String, Float>();
		Say.that(-none);
		Say.that(-broken);
		Say.that(-nothing);
		Say.that(-m.get("a"));
		Say.that(-(m.exists("a") ? 1 : none));
	}
}

interface Named {
	function called():String;
}

class Worded implements Named {
	final word:String;

	public function new(word:String) this.word = word;

	public function called():String return word;
}
