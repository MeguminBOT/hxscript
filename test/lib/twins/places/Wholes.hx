package twins.places;

import twins.places.Till;

/** Every place a value can go to, where an `Int` is declared. */
class Wholes {
	public static function variables():Void {
		Say.that({ var z:Int = Till.tens; z; });
		Say.that({ var z:Int = Till.notens; z; });
		Say.that({ var z:Int = 0; z = Till.tens; z; });
		Say.that({ var z:Int = 0; z = Till.notens; z; });
		Say.that({ var z = (Till.tens : Int); z; });
		Say.that({ var z = (Till.notens : Int); z; });
		Say.that({ var z:Int = { var q = Till.tens; q; }; z; });
		Say.that({ var z:Int = { var q = Till.notens; q; }; z; });
		Say.that({ var z:Null<Int> = null; z ??= Till.tens; z; });
		Say.that({ var z:Null<Int> = null; z ??= Till.notens; z; });
		Say.that({ var z:Int = (Till.tens); z; });
		Say.that({ var z:Int = (Till.notens); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Int = Till.yes ? Till.tens : 0; z; });
		Say.that({ var z:Int = Till.yes ? Till.notens : 0; z; });
		Say.that({ var z:Int = if (Till.yes) Till.tens; else 0; z; });
		Say.that({ var z:Int = if (Till.yes) Till.notens; else 0; z; });
		Say.that({ var z:Int = { 1; Till.tens; }; z; });
		Say.that({ var z:Int = { 1; Till.notens; }; z; });
		Say.that({ var z:Int = switch (1) { case 1: Till.tens; case _: 0; }; z; });
		Say.that({ var z:Int = switch (1) { case 1: Till.notens; case _: 0; }; z; });
		Say.that({ var z:Int = try Till.tens catch (e:Dynamic) 0; z; });
		Say.that({ var z:Int = try Till.notens catch (e:Dynamic) 0; z; });
		Say.that({ var z:Int = if (Till.yes) { switch (1) { case 1: try { Till.tens; } catch (e:Dynamic) 0; case _: 0; } } else 0; z; });
		Say.that({ var z:Int = if (Till.yes) { switch (1) { case 1: try { Till.notens; } catch (e:Dynamic) 0; case _: 0; } } else 0; z; });
		Say.that({ var z:Int = try { throw "x"; } catch (e:Dynamic) Till.tens; z; });
		Say.that({ var z:Int = try { throw "x"; } catch (e:Dynamic) Till.notens; z; });
	}

	public static function arguments():Void {
		Say.that(AtWhole.take(Till.tens));
		Say.that(AtWhole.take(Till.notens));
		Say.that(AtWhole.maybe(Till.tens));
		Say.that(AtWhole.maybe(Till.notens));
		Say.that(AtWhole.second(1, Till.tens));
		Say.that(AtWhole.second(1, Till.notens));
		Say.that(AtWhole.rest(Till.tens));
		Say.that(AtWhole.rest(Till.notens));
		Say.that({ var f = (z:Int) -> "" + z; f(Till.tens); });
		Say.that({ var f = (z:Int) -> "" + z; f(Till.notens); });
		Say.that({ function f(z:Int):String return "" + z; f(Till.tens); });
		Say.that({ function f(z:Int):String return "" + z; f(Till.notens); });
		Say.that({ var f = AtWhole.take.bind(Till.tens); f(); });
		Say.that({ var f = AtWhole.take.bind(Till.notens); f(); });
		Say.that(ExtWhole.call(Till.tens));
		Say.that(ExtWhole.call(Till.notens));
		Say.that({ var o:{f:Int->String} = {f: AtWhole.take}; o.f(Till.tens); });
		Say.that({ var o:{f:Int->String} = {f: AtWhole.take}; o.f(Till.notens); });
		Say.that({ var f = AtWhole.take; f(Till.tens); });
		Say.that({ var f = AtWhole.take; f(Till.notens); });
		Say.that({ var f:Int->String = AtWhole.take; f(Till.tens); });
		Say.that({ var f:Int->String = AtWhole.take; f(Till.notens); });
		Say.that({ var l = [AtWhole.take]; l[0](Till.tens); });
		Say.that({ var l = [AtWhole.take]; l[0](Till.notens); });
		Say.that({ var z = Till.same(0, Till.tens); z; });
		Say.that({ var z = Till.same(0, Till.notens); z; });
	}

	public static function results():Void {
		Say.that({ function f():Int return Till.tens; var z = f(); z; });
		Say.that({ function f():Int return Till.notens; var z = f(); z; });
		Say.that({ var f:Void->Int = () -> (Till.tens : Int); var z = f(); z; });
		Say.that({ var f:Void->Int = () -> (Till.notens : Int); var z = f(); z; });
		Say.that({ function f(q:Int):Int { if (q == 1) return Till.tens; return 0; } var z = f(1); z; });
		Say.that({ function f(q:Int):Int { if (q == 1) return Till.notens; return 0; } var z = f(1); z; });
		Say.that({ function f():Int { for (i in 0...3) if (i == 1) return Till.tens; return 0; } var z = f(); z; });
		Say.that({ function f():Int { for (i in 0...3) if (i == 1) return Till.notens; return 0; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtWhole(Till.tens).own; z; });
		Say.that({ var z = new AtWhole(Till.notens).own; z; });
		Say.that({ var o = new AtWhole(0); o.own = Till.tens; var z = o.own; z; });
		Say.that({ var o = new AtWhole(0); o.own = Till.notens; var z = o.own; z; });
		Say.that({ var o = new AtWhole(0); o.put(Till.tens); var z = o.own; z; });
		Say.that({ var o = new AtWhole(0); o.put(Till.notens); var z = o.own; z; });
		Say.that({ var o = new AtWhole(0); o.set = Till.tens; o.log; });
		Say.that({ var o = new AtWhole(0); o.set = Till.notens; o.log; });
		Say.that({ AtWhole.shared = Till.tens; var z = AtWhole.shared; z; });
		Say.that({ AtWhole.shared = Till.notens; var z = AtWhole.shared; z; });
		Say.that({ var p = new Purse<Int>(0); p.held = Till.tens; var z = p.held; z; });
		Say.that({ var p = new Purse<Int>(0); p.held = Till.notens; var z = p.held; z; });
		Say.that({ var p = new Purse<Int>(0); p.put(Till.tens); var z = p.held; z; });
		Say.that({ var p = new Purse<Int>(0); p.put(Till.notens); var z = p.held; z; });
		Say.that({ var p = new Purse<Int>(Till.tens); var z = p.held; z; });
		Say.that({ var p = new Purse<Int>(Till.notens); var z = p.held; z; });
		Say.that({ AtWhole.list = [Till.tens]; var z = AtWhole.list[0]; z; });
		Say.that({ AtWhole.list = [Till.notens]; var z = AtWhole.list[0]; z; });
		Say.that({ var o = new AtWhole(0); o.many = [Till.tens]; o.many.push(Till.tens); var z = o.many[1]; z; });
		Say.that({ var o = new AtWhole(0); o.many = [Till.notens]; o.many.push(Till.notens); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerWhole = new AtWhole(0); t.put(Till.tens); var z = t.give(); z; });
		Say.that({ var t:TakerWhole = new AtWhole(0); t.put(Till.notens); var z = t.give(); z; });
		Say.that({ var t = new SubWhole(Till.tens); var z = t.own; z; });
		Say.that({ var t = new SubWhole(Till.notens); var z = t.own; z; });
		Say.that({ var t = new SubWhole(0); t.pass(Till.tens); var z = t.own; z; });
		Say.that({ var t = new SubWhole(0); t.pass(Till.notens); var z = t.own; z; });
		Say.that({ var h = new HoldWhole(); h.take(Till.tens); });
		Say.that({ var h = new HoldWhole(); h.take(Till.notens); });
		Say.that({ var h = new HoldWhole(); h.two(1, Till.tens); });
		Say.that({ var h = new HoldWhole(); h.two(1, Till.notens); });
		Say.that({ var h = new HoldWhole(); h.through(Till.tens); });
		Say.that({ var h = new HoldWhole(); h.through(Till.notens); });
		Say.that({ var t = new OverWhole(Till.tens, 1); var z = t.own; z; });
		Say.that({ var t = new OverWhole(Till.notens, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Int} = {v: Till.tens}; var z = o.v; z; });
		Say.that({ var o:{v:Int} = {v: Till.notens}; var z = o.v; z; });
		Say.that({ var o:{v:Int} = {v: 0}; o.v = Till.tens; var z = o.v; z; });
		Say.that({ var o:{v:Int} = {v: 0}; o.v = Till.notens; var z = o.v; z; });
		Say.that({ var o:{?v:Int} = {}; o.v = Till.tens; var z = o.v; z; });
		Say.that({ var o:{?v:Int} = {}; o.v = Till.notens; var z = o.v; z; });
		Say.that({ var o:{a:{v:Int}} = {a: {v: Till.tens}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Int}} = {a: {v: Till.notens}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Int}> = [{v: Till.tens}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Int}> = [{v: Till.notens}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Int> = [Till.tens]; var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [Till.notens]; var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [0]; l[0] = Till.tens; var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [0]; l[0] = Till.notens; var z = l[0]; z; });
		Say.that({ var l:Array<Int> = []; l.push(Till.tens); var z = l[0]; z; });
		Say.that({ var l:Array<Int> = []; l.push(Till.notens); var z = l[0]; z; });
		Say.that({ var l:Array<Int> = []; l.insert(0, Till.tens); var z = l[0]; z; });
		Say.that({ var l:Array<Int> = []; l.insert(0, Till.notens); var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [for (i in 0...1) Till.tens]; var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [for (i in 0...1) Till.notens]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Int>> = [[Till.tens]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Int>> = [[Till.notens]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Int> = [0]; l.unshift(Till.tens); var z = l[0]; z; });
		Say.that({ var l:Array<Int> = [0]; l.unshift(Till.notens); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Int>(1); l[0] = Till.tens; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Int>(1); l[0] = Till.notens; var z = l[0]; z; });
		Say.that({ var l = new List<Int>(); l.add(Till.tens); var z = l.first(); z; });
		Say.that({ var l = new List<Int>(); l.add(Till.notens); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Int> = [1 => Till.tens]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Int> = [1 => Till.notens]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Int> = new Map(); m[1] = Till.tens; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Int> = new Map(); m[1] = Till.notens; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Int> = new Map(); m.set(1, Till.tens); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Int> = new Map(); m.set(1, Till.notens); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Int>> = [1 => [Till.tens]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Int>> = [1 => [Till.notens]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasWhole.One(Till.tens)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasWhole.One(Till.notens)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasWhole.Two(1, Till.tens)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasWhole.Two(1, Till.notens)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasWhole.One; switch (f(Till.tens)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasWhole.One; switch (f(Till.notens)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptWhole(Till.tens); var z = h.raw(); z; });
		Say.that({ var h = new KeptWhole(Till.notens); var z = h.raw(); z; });
		Say.that({ var h = new HoldWhole(); h[1] = Till.tens; HoldWhole.log; });
		Say.that({ var h = new HoldWhole(); h[1] = Till.notens; HoldWhole.log; });
		Say.that({ var h = new HoldWhole(); h.prop = Till.tens; HoldWhole.log; });
		Say.that({ var h = new HoldWhole(); h.prop = Till.notens; HoldWhole.log; });
		Say.that({ HoldWhole.all = Till.tens; HoldWhole.log; });
		Say.that({ HoldWhole.all = Till.notens; HoldWhole.log; });
	}
}

interface TakerWhole { function put(v:Int):Void; function give():Int; }
enum HasWhole { One(v:Int); Two(i:Int, v:Int); }
class AtWhole implements TakerWhole {
	public static var shared:Int;
	public static var list:Array<Int>;
	public var many:Array<Int>;
	public var own:Int;
	public var log:String = "";
	public var set(default, set):Int;
	public function new(v:Int) own = v;
	function set_set(z:Int):Int { log += z; return z; }
	public function put(v:Int):Void own = v;
	public function give():Int return own;
	public static function take(z:Int):String return "" + z;
	public static function maybe(?z:Int):String return "" + z;
	public static function second(i:Int, z:Int):String return i + "" + z;
	public static function rest(...l:Int):String return [for (z in l) "" + z].join(",");
}
class SubWhole extends AtWhole {
	public function new(v:Int) super(v);
	public function pass(v:Int):Void super.put(v);
}
class OverWhole extends AtWhole { public function new(v:Int, i:Int) { super(v); } }
abstract HoldWhole(Int) {
	public static var log:String = "";
	public static var all(default, set):Int;
	static function set_all(z:Int):Int { log = "" + z; return z; }
	public var prop(never, set):Int;
	function set_prop(z:Int):Int { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Int):String return "" + z;
	public function two(i:Int, z:Int):String return i + "" + z;
	public function through(z:Int):String return take(z);
	@:arrayAccess function put(i:Int, z:Int):Int { log = "" + z; return z; }
}
abstract KeptWhole(Int) { public function new(v:Int) this = v; public function raw():Int return this; }
class ExtWhole { static function ext(i:Int, z:Int):String return i + "" + z; public static function call(z:Int):String return ext(1, z); }
