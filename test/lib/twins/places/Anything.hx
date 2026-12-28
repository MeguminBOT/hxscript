package twins.places;

import twins.places.Till;

/** Every place a value can go to, where `Dynamic` is declared. */
class Anything {
	public static function variables():Void {
		Say.that({ var z:Dynamic = Till.open; z; });
		Say.that({ var z:Dynamic = Till.noopen; z; });
		Say.that({ var z:Dynamic = Till.cents; z; });
		Say.that({ var z:Dynamic = 0; z = Till.open; z; });
		Say.that({ var z:Dynamic = 0; z = Till.noopen; z; });
		Say.that({ var z:Dynamic = 0; z = Till.cents; z; });
		Say.that({ var z = (Till.open : Dynamic); z; });
		Say.that({ var z = (Till.noopen : Dynamic); z; });
		Say.that({ var z = (Till.cents : Dynamic); z; });
		Say.that({ var z:Dynamic = { var q = Till.open; q; }; z; });
		Say.that({ var z:Dynamic = { var q = Till.noopen; q; }; z; });
		Say.that({ var z:Dynamic = { var q = Till.cents; q; }; z; });
		Say.that({ var q:Null<Dynamic> = null; var z:Null<Dynamic> = q ?? Till.open; z; });
		Say.that({ var q:Null<Dynamic> = null; var z:Null<Dynamic> = q ?? Till.noopen; z; });
		Say.that({ var q:Null<Dynamic> = null; var z:Null<Dynamic> = q ?? Till.cents; z; });
		Say.that({ var z:Null<Dynamic> = null; z ??= Till.open; z; });
		Say.that({ var z:Null<Dynamic> = null; z ??= Till.noopen; z; });
		Say.that({ var z:Null<Dynamic> = null; z ??= Till.cents; z; });
		Say.that({ var z:Dynamic = (Till.open); z; });
		Say.that({ var z:Dynamic = (Till.noopen); z; });
		Say.that({ var z:Dynamic = (Till.cents); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Dynamic = Till.yes ? Till.open : 0; z; });
		Say.that({ var z:Dynamic = Till.yes ? Till.noopen : 0; z; });
		Say.that({ var z:Dynamic = Till.yes ? Till.cents : 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) Till.open; else 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) Till.noopen; else 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) Till.cents; else 0; z; });
		Say.that({ var z:Dynamic = { 1; Till.open; }; z; });
		Say.that({ var z:Dynamic = { 1; Till.noopen; }; z; });
		Say.that({ var z:Dynamic = { 1; Till.cents; }; z; });
		Say.that({ var z:Dynamic = switch (1) { case 1: Till.open; case _: 0; }; z; });
		Say.that({ var z:Dynamic = switch (1) { case 1: Till.noopen; case _: 0; }; z; });
		Say.that({ var z:Dynamic = switch (1) { case 1: Till.cents; case _: 0; }; z; });
		Say.that({ var z:Dynamic = try Till.open catch (e:Dynamic) 0; z; });
		Say.that({ var z:Dynamic = try Till.noopen catch (e:Dynamic) 0; z; });
		Say.that({ var z:Dynamic = try Till.cents catch (e:Dynamic) 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) { switch (1) { case 1: try { Till.open; } catch (e:Dynamic) 0; case _: 0; } } else 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) { switch (1) { case 1: try { Till.noopen; } catch (e:Dynamic) 0; case _: 0; } } else 0; z; });
		Say.that({ var z:Dynamic = if (Till.yes) { switch (1) { case 1: try { Till.cents; } catch (e:Dynamic) 0; case _: 0; } } else 0; z; });
		Say.that({ var z:Dynamic = try { throw "x"; } catch (e:Dynamic) Till.open; z; });
		Say.that({ var z:Dynamic = try { throw "x"; } catch (e:Dynamic) Till.noopen; z; });
		Say.that({ var z:Dynamic = try { throw "x"; } catch (e:Dynamic) Till.cents; z; });
	}

	public static function arguments():Void {
		Say.that(AtAny.take(Till.open));
		Say.that(AtAny.take(Till.noopen));
		Say.that(AtAny.take(Till.cents));
		Say.that(AtAny.maybe(Till.open));
		Say.that(AtAny.maybe(Till.noopen));
		Say.that(AtAny.maybe(Till.cents));
		Say.that(AtAny.second(1, Till.open));
		Say.that(AtAny.second(1, Till.noopen));
		Say.that(AtAny.second(1, Till.cents));
		Say.that(AtAny.rest(Till.open));
		Say.that(AtAny.rest(Till.noopen));
		Say.that({ var f = (z:Dynamic) -> "" + z; f(Till.open); });
		Say.that({ var f = (z:Dynamic) -> "" + z; f(Till.noopen); });
		Say.that({ var f = (z:Dynamic) -> "" + z; f(Till.cents); });
		Say.that({ function f(z:Dynamic):String return "" + z; f(Till.open); });
		Say.that({ function f(z:Dynamic):String return "" + z; f(Till.noopen); });
		Say.that({ function f(z:Dynamic):String return "" + z; f(Till.cents); });
		Say.that({ var f = AtAny.take.bind(Till.open); f(); });
		Say.that({ var f = AtAny.take.bind(Till.noopen); f(); });
		Say.that({ var f = AtAny.take.bind(Till.cents); f(); });
		Say.that(ExtAny.call(Till.open));
		Say.that(ExtAny.call(Till.noopen));
		Say.that(ExtAny.call(Till.cents));
		Say.that({ var o:{f:Dynamic->String} = {f: AtAny.take}; o.f(Till.open); });
		Say.that({ var o:{f:Dynamic->String} = {f: AtAny.take}; o.f(Till.noopen); });
		Say.that({ var o:{f:Dynamic->String} = {f: AtAny.take}; o.f(Till.cents); });
		Say.that({ var f = AtAny.take; f(Till.open); });
		Say.that({ var f = AtAny.take; f(Till.noopen); });
		Say.that({ var f = AtAny.take; f(Till.cents); });
		Say.that({ var f:Dynamic->String = AtAny.take; f(Till.open); });
		Say.that({ var f:Dynamic->String = AtAny.take; f(Till.noopen); });
		Say.that({ var f:Dynamic->String = AtAny.take; f(Till.cents); });
		Say.that({ var l = [AtAny.take]; l[0](Till.open); });
		Say.that({ var l = [AtAny.take]; l[0](Till.noopen); });
		Say.that({ var l = [AtAny.take]; l[0](Till.cents); });
	}

	public static function results():Void {
		Say.that({ function f():Dynamic return Till.open; var z = f(); z; });
		Say.that({ function f():Dynamic return Till.noopen; var z = f(); z; });
		Say.that({ function f():Dynamic return Till.cents; var z = f(); z; });
		Say.that({ var f:Void->Dynamic = () -> (Till.open : Dynamic); var z = f(); z; });
		Say.that({ var f:Void->Dynamic = () -> (Till.noopen : Dynamic); var z = f(); z; });
		Say.that({ var f:Void->Dynamic = () -> (Till.cents : Dynamic); var z = f(); z; });
		Say.that({ function f(q:Int):Dynamic { if (q == 1) return Till.open; return 0; } var z = f(1); z; });
		Say.that({ function f(q:Int):Dynamic { if (q == 1) return Till.noopen; return 0; } var z = f(1); z; });
		Say.that({ function f(q:Int):Dynamic { if (q == 1) return Till.cents; return 0; } var z = f(1); z; });
		Say.that({ function f():Dynamic { for (i in 0...3) if (i == 1) return Till.open; return 0; } var z = f(); z; });
		Say.that({ function f():Dynamic { for (i in 0...3) if (i == 1) return Till.noopen; return 0; } var z = f(); z; });
		Say.that({ function f():Dynamic { for (i in 0...3) if (i == 1) return Till.cents; return 0; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtAny(Till.open).own; z; });
		Say.that({ var z = new AtAny(Till.noopen).own; z; });
		Say.that({ var z = new AtAny(Till.cents).own; z; });
		Say.that({ var o = new AtAny(0); o.own = Till.open; var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.own = Till.noopen; var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.own = Till.cents; var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.put(Till.open); var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.put(Till.noopen); var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.put(Till.cents); var z = o.own; z; });
		Say.that({ var o = new AtAny(0); o.set = Till.open; o.log; });
		Say.that({ var o = new AtAny(0); o.set = Till.noopen; o.log; });
		Say.that({ var o = new AtAny(0); o.set = Till.cents; o.log; });
		Say.that({ AtAny.shared = Till.open; var z = AtAny.shared; z; });
		Say.that({ AtAny.shared = Till.noopen; var z = AtAny.shared; z; });
		Say.that({ AtAny.shared = Till.cents; var z = AtAny.shared; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.held = Till.open; var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.held = Till.noopen; var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.held = Till.cents; var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.put(Till.open); var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.put(Till.noopen); var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(0); p.put(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(Till.open); var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(Till.noopen); var z = p.held; z; });
		Say.that({ var p = new Purse<Dynamic>(Till.cents); var z = p.held; z; });
		Say.that({ AtAny.list = [Till.open]; var z = AtAny.list[0]; z; });
		Say.that({ AtAny.list = [Till.noopen]; var z = AtAny.list[0]; z; });
		Say.that({ AtAny.list = [Till.cents]; var z = AtAny.list[0]; z; });
		Say.that({ var o = new AtAny(0); o.many = [Till.open]; o.many.push(Till.open); var z = o.many[1]; z; });
		Say.that({ var o = new AtAny(0); o.many = [Till.noopen]; o.many.push(Till.noopen); var z = o.many[1]; z; });
		Say.that({ var o = new AtAny(0); o.many = [Till.cents]; o.many.push(Till.cents); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerAny = new AtAny(0); t.put(Till.open); var z = t.give(); z; });
		Say.that({ var t:TakerAny = new AtAny(0); t.put(Till.noopen); var z = t.give(); z; });
		Say.that({ var t:TakerAny = new AtAny(0); t.put(Till.cents); var z = t.give(); z; });
		Say.that({ var t = new SubAny(Till.open); var z = t.own; z; });
		Say.that({ var t = new SubAny(Till.noopen); var z = t.own; z; });
		Say.that({ var t = new SubAny(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubAny(0); t.pass(Till.open); var z = t.own; z; });
		Say.that({ var t = new SubAny(0); t.pass(Till.noopen); var z = t.own; z; });
		Say.that({ var t = new SubAny(0); t.pass(Till.cents); var z = t.own; z; });
		Say.that({ var h = new HoldAny(); h.take(Till.open); });
		Say.that({ var h = new HoldAny(); h.take(Till.noopen); });
		Say.that({ var h = new HoldAny(); h.take(Till.cents); });
		Say.that({ var h = new HoldAny(); h.two(1, Till.open); });
		Say.that({ var h = new HoldAny(); h.two(1, Till.noopen); });
		Say.that({ var h = new HoldAny(); h.two(1, Till.cents); });
		Say.that({ var h = new HoldAny(); h.through(Till.open); });
		Say.that({ var h = new HoldAny(); h.through(Till.noopen); });
		Say.that({ var h = new HoldAny(); h.through(Till.cents); });
		Say.that({ var t = new OverAny(Till.open, 1); var z = t.own; z; });
		Say.that({ var t = new OverAny(Till.noopen, 1); var z = t.own; z; });
		Say.that({ var t = new OverAny(Till.cents, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Dynamic} = {v: Till.open}; var z = o.v; z; });
		Say.that({ var o:{v:Dynamic} = {v: Till.noopen}; var z = o.v; z; });
		Say.that({ var o:{v:Dynamic} = {v: Till.cents}; var z = o.v; z; });
		Say.that({ var o:{v:Dynamic} = {v: 0}; o.v = Till.open; var z = o.v; z; });
		Say.that({ var o:{v:Dynamic} = {v: 0}; o.v = Till.noopen; var z = o.v; z; });
		Say.that({ var o:{v:Dynamic} = {v: 0}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{?v:Dynamic} = {}; o.v = Till.open; var z = o.v; z; });
		Say.that({ var o:{?v:Dynamic} = {}; o.v = Till.noopen; var z = o.v; z; });
		Say.that({ var o:{?v:Dynamic} = {}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{a:{v:Dynamic}} = {a: {v: Till.open}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Dynamic}} = {a: {v: Till.noopen}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Dynamic}} = {a: {v: Till.cents}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Dynamic}> = [{v: Till.open}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Dynamic}> = [{v: Till.noopen}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Dynamic}> = [{v: Till.cents}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Dynamic> = [Till.open]; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [Till.noopen]; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l[0] = Till.open; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l[0] = Till.noopen; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.push(Till.open); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.push(Till.noopen); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.push(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.insert(0, Till.open); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.insert(0, Till.noopen); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = []; l.insert(0, Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [for (i in 0...1) Till.open]; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [for (i in 0...1) Till.noopen]; var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [for (i in 0...1) Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Dynamic>> = [[Till.open]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Dynamic>> = [[Till.noopen]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Dynamic>> = [[Till.cents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l.unshift(Till.open); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l.unshift(Till.noopen); var z = l[0]; z; });
		Say.that({ var l:Array<Dynamic> = [0]; l.unshift(Till.cents); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Dynamic>(1); l[0] = Till.open; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Dynamic>(1); l[0] = Till.noopen; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Dynamic>(1); l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l = new List<Dynamic>(); l.add(Till.open); var z = l.first(); z; });
		Say.that({ var l = new List<Dynamic>(); l.add(Till.noopen); var z = l.first(); z; });
		Say.that({ var l = new List<Dynamic>(); l.add(Till.cents); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Dynamic> = [1 => Till.open]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = [1 => Till.noopen]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = [1 => Till.cents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m[1] = Till.open; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m[1] = Till.noopen; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m[1] = Till.cents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m.set(1, Till.open); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m.set(1, Till.noopen); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Dynamic> = new Map(); m.set(1, Till.cents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Dynamic>> = [1 => [Till.open]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Dynamic>> = [1 => [Till.noopen]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Dynamic>> = [1 => [Till.cents]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasAny.One(Till.open)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasAny.One(Till.noopen)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasAny.One(Till.cents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasAny.Two(1, Till.open)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasAny.Two(1, Till.noopen)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasAny.Two(1, Till.cents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasAny.One; switch (f(Till.open)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasAny.One; switch (f(Till.noopen)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasAny.One; switch (f(Till.cents)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptAny(Till.open); var z = h.raw(); z; });
		Say.that({ var h = new KeptAny(Till.noopen); var z = h.raw(); z; });
		Say.that({ var h = new KeptAny(Till.cents); var z = h.raw(); z; });
		Say.that({ var h = new HoldAny(); h[1] = Till.open; HoldAny.log; });
		Say.that({ var h = new HoldAny(); h[1] = Till.noopen; HoldAny.log; });
		Say.that({ var h = new HoldAny(); h[1] = Till.cents; HoldAny.log; });
		Say.that({ var h = new HoldAny(); h.prop = Till.open; HoldAny.log; });
		Say.that({ var h = new HoldAny(); h.prop = Till.noopen; HoldAny.log; });
		Say.that({ var h = new HoldAny(); h.prop = Till.cents; HoldAny.log; });
		Say.that({ HoldAny.all = Till.open; HoldAny.log; });
		Say.that({ HoldAny.all = Till.noopen; HoldAny.log; });
		Say.that({ HoldAny.all = Till.cents; HoldAny.log; });
	}
}

interface TakerAny { function put(v:Dynamic):Void; function give():Dynamic; }
enum HasAny { One(v:Dynamic); Two(i:Int, v:Dynamic); }
class AtAny implements TakerAny {
	public static var shared:Dynamic;
	public static var list:Array<Dynamic>;
	public var many:Array<Dynamic>;
	public var own:Dynamic;
	public var log:String = "";
	public var set(default, set):Dynamic;
	public function new(v:Dynamic) own = v;
	function set_set(z:Dynamic):Dynamic { log += z; return z; }
	public function put(v:Dynamic):Void own = v;
	public function give():Dynamic return own;
	public static function take(z:Dynamic):String return "" + z;
	public static function maybe(?z:Dynamic):String return "" + z;
	public static function second(i:Int, z:Dynamic):String return i + "" + z;
	public static function rest(...l:Dynamic):String return [for (z in l) "" + z].join(",");
}
class SubAny extends AtAny {
	public function new(v:Dynamic) super(v);
	public function pass(v:Dynamic):Void super.put(v);
}
class OverAny extends AtAny { public function new(v:Dynamic, i:Int) { super(v); } }
abstract HoldAny(Int) {
	public static var log:String = "";
	public static var all(default, set):Dynamic;
	static function set_all(z:Dynamic):Dynamic { log = "" + z; return z; }
	public var prop(never, set):Dynamic;
	function set_prop(z:Dynamic):Dynamic { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Dynamic):String return "" + z;
	public function two(i:Int, z:Dynamic):String return i + "" + z;
	public function through(z:Dynamic):String return take(z);
	@:arrayAccess function put(i:Int, z:Dynamic):Dynamic { log = "" + z; return z; }
}
abstract KeptAny(Dynamic) { public function new(v:Dynamic) this = v; public function raw():Dynamic return this; }
class ExtAny { static function ext(i:Int, z:Dynamic):String return i + "" + z; public static function call(z:Dynamic):String return ext(1, z); }
