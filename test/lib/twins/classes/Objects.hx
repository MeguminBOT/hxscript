package twins.classes;

import twins.classes.Till;

/** Objects of classes over classes. */
class Objects {
	public static function making():Void {
		Say.that({ Till.begin(); new Till(5); Till.log; });
		Say.that({ Till.begin(); new Mid(5); Till.log; });
		Say.that({ Till.begin(); new Low(5, "z"); Till.log; });
		Say.that(new Till(5).tell());
		Say.that(new Mid(5).tell());
		Say.that(new Low(5, "z").tell());
		Say.that(new Low(5, "z").grand());
		Say.that(new Mid(5).call());
		Say.that(Till.make(0).tell() + Till.make(1).tell() + Till.make(2).tell());
	}

	public static function asking():Void {
		Say.that({ var t = Till.make(1); (t is Mid) + "," + (t is Low) + "," + (t is Till); });
		Say.that({ var t = Till.make(2); Std.isOfType(t, Mid) + "," + Std.isOfType(t, Low); });
		Say.that({ var t = Till.make(1); (cast t : Mid).only(); });
		Say.that({ var t = Till.make(1); cast(t, Mid).only(); });
		Say.that({ var t = Till.make(0); try { cast(t, Mid).only() + ""; } catch (e:Dynamic) "no cast"; });
		Say.that({ var t = Till.make(1); var m = t is Mid ? cast(t, Mid) : null; m.d; });
		Say.that(Type.getClassName(Type.getClass(Till.make(2))).split(".").pop());
		Say.that(Type.getClassName(Type.getSuperClass(Type.getClass(Till.make(2)))).split(".").pop());
	}

	public static function calling():Void {
		Say.that(Till.read(new Low(1, "q")));
		Say.that(new Mid(1).chain().chain().only());
		Say.that({ var t:Till = new Mid(1); t.chain().chain().a; });
		Say.that({ var t = new Till(1); t.same(t) + "," + t.same(new Till(1)); });
		Say.that(new Till(3).c[0] + new Mid(3).c[0]);
		Say.that({ var t = new Mid(1); t.a = 5; t.b = "n"; t.d = 6; t.a + t.b + t.d + t.e; });
		Say.that(new Sq(3).area() + new Sq(3).twice() + new Sq(3).n);
	}

	public static function texts():Void {
		Say.that(new Till(4) + "");
		Say.that("" + new Mid(4) + [new Till(1)]);
		Say.that(Std.string(new Low(1, "s")));
	}

	public static function interfaces():Void {
		Say.that({ var s:Shape = new Sq(4); s.area() + s.twice(); });
		Say.that({ var l:Array<Shape> = [new Sq(1), new Sq(2)]; var n = 0; for (s in l) n += s.area(); n; });
		Say.that({ var c:Can = new Doer(); c.can(); });
		Say.that({ var c:Can = new Doer2(); c.can(); });
		Say.that({ var c:More = new Doer2(); c.can() + c.more(4); });
		Say.that({ var c:Can = new Doer(); (c is More) + "," + (c is Doer) + "," + (c is Doer2); });
		Say.that({ var c:Can = new Doer2(); c is More ? (cast c : More).more(1) : 0; });
		Say.that({ var l:Array<Can> = [new Doer(), new Doer2()]; [for (c in l) c.can()].join(","); });
	}

	public static function counting():Void {
		Say.that({ Counted.clear(); new Counted(); new Counted(); Counted.count + "," + Counted.list.length + "," + Counted.list[1].id; });
		Say.that({ Counted.clear(); var c = new Counted(); c.id + Counted.list.indexOf(c); });
	}

	public static function trees():Void {
		Say.that({ var t = new Tree(1); new Tree(2, t); var u = new Tree(3, t); new Tree(4, u); t.sum() + "," + t.kids.length + "," + u.kids[0].depth(); });
		Say.that({ var t = new Tree(1); var u = new Tree(2, t); u.up.v + u.up.kids[0].v; });
		Say.that({ var t = new Tree(1); t.up == null; });
		Say.that({ var u = new Tree(2, new Tree(1)); u.up.up?.v; });
	}

	public static function reflected():Void {
		Say.that({ var t = Type.createInstance(Mid, [3]); t.d + t.a; });
		Say.that({ var t = Type.createEmptyInstance(Till); t.b; });
		Say.that({ var t = new Mid(2); Reflect.field(t, "d") + Reflect.field(t, "a"); });
		Say.that({ var t = new Mid(2); Reflect.setField(t, "d", 50); t.only(); });
		Say.that({ var t = new Mid(2); Reflect.callMethod(t, Reflect.field(t, "only"), []); });
		Say.that({ var t:Dynamic = new Mid(2); t.only() + t.a + t.tell(); });
		Say.that({ var t:Dynamic = new Mid(2); t.d = 9; t.d++; t.d += 2; t.only(); });
		Say.that({ var c:Class<Dynamic> = Mid; Type.createInstance(c, [1]).tell(); });
		Say.that({ var t = new Low(1, "k"); Std.string(Type.getInstanceFields(Low).indexOf("grand") >= 0) + (Type.getInstanceFields(Mid).indexOf("grand") >= 0); });
	}

	public static function keys():Void {
		Say.that({ var m = [new Till(1) => "a"]; m.keys().next().a; });
		Say.that({ var t = new Till(1); var m = [t => "a"]; m[t] + m[new Till(1)]; });
		Say.that({ var t = new Till(1), u = new Till(2); var l = [t, u]; l.indexOf(u) + "," + l.indexOf(new Till(2)) + "," + l.contains(t); });
	}

	public static function lists():Void {
		Say.that({ var l = [new Till(3), new Mid(1), new Till(1)]; l.sort((a, b) -> a.a - b.a); [for (t in l) t.a].join(","); });
		Say.that({ var l:Array<Till> = [new Till(3), new Mid(1)]; [for (t in l) if (t is Mid) t.a].join(","); });
	}

	public static function variables():Void {
		Say.that({ var o = {t: new Mid(2)}; o.t.d = 4; o.t.chain(); o.t.d + o.t.a; });
		Say.that({ var t = new Mid(2); var f = () -> t.chain(); f(); f().d; });
		Say.that({ var a = new Till(1); var b = a; b.a = 9; a.a; });
		Say.that({ var t = null; t = new Till(6); t.a; });
		Say.that({ var t:Null<Till> = null; t == null ? "none" : t.tell(); });
		Say.that({ var t:Null<Till> = null; (t ?? new Till(8)).a; });
		Say.that({ var t = new Till(1); t.a += 5; t.a *= 2; t.a++; t.a; });
		Say.that({ var t = new Till(1); t.c.push(4); t.c[0] += 3; t.c.join(","); });
		Say.that({ var t = new Till(1); t.b += t.a; t.b; });
		Say.that({ var t = new Till(1); var s = 0; for (i in 0...3) s += t.chain().a; s; });
	}
}
