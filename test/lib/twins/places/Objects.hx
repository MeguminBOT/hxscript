package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a class is declared. */
class Objects {
	public static function variables():Void {
		Say.that({ var z:Point = Till.spot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = Till.nospot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = new Point(0); z = Till.spot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = new Point(0); z = Till.nospot; (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.spot : Point); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.nospot : Point); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = { var q = Till.spot; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = { var q = Till.nospot; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Point> = null; z ??= Till.spot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Point> = null; z ??= Till.nospot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = (Till.spot); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = (Till.nospot); (z == null ? "null" : z.tell()); });
	}

	public static function branches():Void {
		Say.that({ var z:Point = Till.yes ? Till.spot : new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = Till.yes ? Till.nospot : new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = if (Till.yes) Till.spot; else new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = if (Till.yes) Till.nospot; else new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = { 1; Till.spot; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = { 1; Till.nospot; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = switch (1) { case 1: Till.spot; case _: new Point(0); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = switch (1) { case 1: Till.nospot; case _: new Point(0); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = try Till.spot catch (e:Dynamic) new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = try Till.nospot catch (e:Dynamic) new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = if (Till.yes) { switch (1) { case 1: try { Till.spot; } catch (e:Dynamic) new Point(0); case _: new Point(0); } } else new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = if (Till.yes) { switch (1) { case 1: try { Till.nospot; } catch (e:Dynamic) new Point(0); case _: new Point(0); } } else new Point(0); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = try { throw "x"; } catch (e:Dynamic) Till.spot; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Point = try { throw "x"; } catch (e:Dynamic) Till.nospot; (z == null ? "null" : z.tell()); });
	}

	public static function arguments():Void {
		Say.that(AtObj.take(Till.spot));
		Say.that(AtObj.take(Till.nospot));
		Say.that(AtObj.maybe(Till.spot));
		Say.that(AtObj.maybe(Till.nospot));
		Say.that(AtObj.second(1, Till.spot));
		Say.that(AtObj.second(1, Till.nospot));
		Say.that(AtObj.rest(Till.spot));
		Say.that(AtObj.rest(Till.nospot));
		Say.that({ var f = (z:Point) -> "" + (z == null ? "null" : z.tell()); f(Till.spot); });
		Say.that({ var f = (z:Point) -> "" + (z == null ? "null" : z.tell()); f(Till.nospot); });
		Say.that({ function f(z:Point):String return "" + (z == null ? "null" : z.tell()); f(Till.spot); });
		Say.that({ function f(z:Point):String return "" + (z == null ? "null" : z.tell()); f(Till.nospot); });
		Say.that({ var f = AtObj.take.bind(Till.spot); f(); });
		Say.that({ var f = AtObj.take.bind(Till.nospot); f(); });
		Say.that(ExtObj.call(Till.spot));
		Say.that(ExtObj.call(Till.nospot));
		Say.that({ var o:{f:Point->String} = {f: AtObj.take}; o.f(Till.spot); });
		Say.that({ var o:{f:Point->String} = {f: AtObj.take}; o.f(Till.nospot); });
		Say.that({ var f = AtObj.take; f(Till.spot); });
		Say.that({ var f = AtObj.take; f(Till.nospot); });
		Say.that({ var f:Point->String = AtObj.take; f(Till.spot); });
		Say.that({ var f:Point->String = AtObj.take; f(Till.nospot); });
		Say.that({ var l = [AtObj.take]; l[0](Till.spot); });
		Say.that({ var l = [AtObj.take]; l[0](Till.nospot); });
		Say.that({ var z = Till.same(new Point(0), Till.spot); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Point(0), Till.nospot); (z == null ? "null" : z.tell()); });
	}

	public static function results():Void {
		Say.that({ function f():Point return Till.spot; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Point return Till.nospot; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Point = () -> (Till.spot : Point); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Point = () -> (Till.nospot : Point); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Point { if (q == 1) return Till.spot; return new Point(0); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Point { if (q == 1) return Till.nospot; return new Point(0); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Point { for (i in 0...3) if (i == 1) return Till.spot; return new Point(0); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Point { for (i in 0...3) if (i == 1) return Till.nospot; return new Point(0); } var z = f(); (z == null ? "null" : z.tell()); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtObj(Till.spot).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtObj(Till.nospot).own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.own = Till.spot; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.own = Till.nospot; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.put(Till.spot); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.put(Till.nospot); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.set = Till.spot; o.log; });
		Say.that({ var o = new AtObj(new Point(0)); o.set = Till.nospot; o.log; });
		Say.that({ AtObj.shared = Till.spot; var z = AtObj.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtObj.shared = Till.nospot; var z = AtObj.shared; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(new Point(0)); p.held = Till.spot; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(new Point(0)); p.held = Till.nospot; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(new Point(0)); p.put(Till.spot); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(new Point(0)); p.put(Till.nospot); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(Till.spot); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Point>(Till.nospot); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ AtObj.list = [Till.spot]; var z = AtObj.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtObj.list = [Till.nospot]; var z = AtObj.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.many = [Till.spot]; o.many.push(Till.spot); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtObj(new Point(0)); o.many = [Till.nospot]; o.many.push(Till.nospot); var z = o.many[1]; (z == null ? "null" : z.tell()); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerObj = new AtObj(new Point(0)); t.put(Till.spot); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerObj = new AtObj(new Point(0)); t.put(Till.nospot); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubObj(Till.spot); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubObj(Till.nospot); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubObj(new Point(0)); t.pass(Till.spot); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubObj(new Point(0)); t.pass(Till.nospot); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldObj(); h.take(Till.spot); });
		Say.that({ var h = new HoldObj(); h.take(Till.nospot); });
		Say.that({ var h = new HoldObj(); h.two(1, Till.spot); });
		Say.that({ var h = new HoldObj(); h.two(1, Till.nospot); });
		Say.that({ var h = new HoldObj(); h.through(Till.spot); });
		Say.that({ var h = new HoldObj(); h.through(Till.nospot); });
		Say.that({ var t = new OverObj(Till.spot, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverObj(Till.nospot, 1); var z = t.own; (z == null ? "null" : z.tell()); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Point} = {v: Till.spot}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Point} = {v: Till.nospot}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Point} = {v: new Point(0)}; o.v = Till.spot; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Point} = {v: new Point(0)}; o.v = Till.nospot; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Point} = {}; o.v = Till.spot; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Point} = {}; o.v = Till.nospot; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Point}} = {a: {v: Till.spot}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Point}} = {a: {v: Till.nospot}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Point}> = [{v: Till.spot}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Point}> = [{v: Till.nospot}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Point> = [Till.spot]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [Till.nospot]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [new Point(0)]; l[0] = Till.spot; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [new Point(0)]; l[0] = Till.nospot; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = []; l.push(Till.spot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = []; l.push(Till.nospot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = []; l.insert(0, Till.spot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = []; l.insert(0, Till.nospot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [for (i in 0...1) Till.spot]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [for (i in 0...1) Till.nospot]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Point>> = [[Till.spot]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Point>> = [[Till.nospot]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [new Point(0)]; l.unshift(Till.spot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Point> = [new Point(0)]; l.unshift(Till.nospot); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Point>(1); l[0] = Till.spot; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Point>(1); l[0] = Till.nospot; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Point>(); l.add(Till.spot); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Point>(); l.add(Till.nospot); var z = l.first(); (z == null ? "null" : z.tell()); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Point> = [1 => Till.spot]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Point> = [1 => Till.nospot]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Point> = new Map(); m[1] = Till.spot; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Point> = new Map(); m[1] = Till.nospot; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Point> = new Map(); m.set(1, Till.spot); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Point> = new Map(); m.set(1, Till.nospot); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Point>> = [1 => [Till.spot]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Point>> = [1 => [Till.nospot]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
	}

	public static function enums():Void {
		Say.that(switch (HasObj.One(Till.spot)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasObj.One(Till.nospot)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasObj.Two(1, Till.spot)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasObj.Two(1, Till.nospot)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that({ var f = HasObj.One; switch (f(Till.spot)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasObj.One; switch (f(Till.nospot)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptObj(Till.spot); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptObj(Till.nospot); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldObj(); h[1] = Till.spot; HoldObj.log; });
		Say.that({ var h = new HoldObj(); h[1] = Till.nospot; HoldObj.log; });
		Say.that({ var h = new HoldObj(); h.prop = Till.spot; HoldObj.log; });
		Say.that({ var h = new HoldObj(); h.prop = Till.nospot; HoldObj.log; });
		Say.that({ HoldObj.all = Till.spot; HoldObj.log; });
		Say.that({ HoldObj.all = Till.nospot; HoldObj.log; });
	}
}

interface TakerObj { function put(v:Point):Void; function give():Point; }
enum HasObj { One(v:Point); Two(i:Int, v:Point); }
class AtObj implements TakerObj {
	public static var shared:Point;
	public static var list:Array<Point>;
	public var many:Array<Point>;
	public var own:Point;
	public var log:String = "";
	public var set(default, set):Point;
	public function new(v:Point) own = v;
	function set_set(z:Point):Point { log += (z == null ? "null" : z.tell()); return z; }
	public function put(v:Point):Void own = v;
	public function give():Point return own;
	public static function take(z:Point):String return "" + (z == null ? "null" : z.tell());
	public static function maybe(?z:Point):String return "" + (z == null ? "null" : z.tell());
	public static function second(i:Int, z:Point):String return i + "" + (z == null ? "null" : z.tell());
	public static function rest(...l:Point):String return [for (z in l) "" + (z == null ? "null" : z.tell())].join(",");
}
class SubObj extends AtObj {
	public function new(v:Point) super(v);
	public function pass(v:Point):Void super.put(v);
}
class OverObj extends AtObj { public function new(v:Point, i:Int) { super(v); } }
abstract HoldObj(Int) {
	public static var log:String = "";
	public static var all(default, set):Point;
	static function set_all(z:Point):Point { log = "" + (z == null ? "null" : z.tell()); return z; }
	public var prop(never, set):Point;
	function set_prop(z:Point):Point { log = "" + (z == null ? "null" : z.tell()); return z; }
	public function new() this = 0;
	public function take(z:Point):String return "" + (z == null ? "null" : z.tell());
	public function two(i:Int, z:Point):String return i + "" + (z == null ? "null" : z.tell());
	public function through(z:Point):String return take(z);
	@:arrayAccess function put(i:Int, z:Point):Point { log = "" + (z == null ? "null" : z.tell()); return z; }
}
abstract KeptObj(Point) { public function new(v:Point) this = v; public function raw():Point return this; }
class ExtObj { static function ext(i:Int, z:Point):String return i + "" + (z == null ? "null" : z.tell()); public static function call(z:Point):String return ext(1, z); }
