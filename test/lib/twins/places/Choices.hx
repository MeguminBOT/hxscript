package twins.places;

import twins.places.Till;

/** Every place a value can go to, where an enum is declared. */
class Choices {
	public static function variables():Void {
		Say.that({ var z:Side = Till.turn; Std.string(z); });
		Say.that({ var z:Side = Till.noturn; Std.string(z); });
		Say.that({ var z:Side = Left; z = Till.turn; Std.string(z); });
		Say.that({ var z:Side = Left; z = Till.noturn; Std.string(z); });
		Say.that({ var z = (Till.turn : Side); Std.string(z); });
		Say.that({ var z = (Till.noturn : Side); Std.string(z); });
		Say.that({ var z:Side = { var q = Till.turn; q; }; Std.string(z); });
		Say.that({ var z:Side = { var q = Till.noturn; q; }; Std.string(z); });
		Say.that({ var z:Null<Side> = null; z ??= Till.turn; Std.string(z); });
		Say.that({ var z:Null<Side> = null; z ??= Till.noturn; Std.string(z); });
		Say.that({ var z:Side = (Till.turn); Std.string(z); });
		Say.that({ var z:Side = (Till.noturn); Std.string(z); });
	}

	public static function branches():Void {
		Say.that({ var z:Side = Till.yes ? Till.turn : Left; Std.string(z); });
		Say.that({ var z:Side = Till.yes ? Till.noturn : Left; Std.string(z); });
		Say.that({ var z:Side = if (Till.yes) Till.turn; else Left; Std.string(z); });
		Say.that({ var z:Side = if (Till.yes) Till.noturn; else Left; Std.string(z); });
		Say.that({ var z:Side = { 1; Till.turn; }; Std.string(z); });
		Say.that({ var z:Side = { 1; Till.noturn; }; Std.string(z); });
		Say.that({ var z:Side = switch (1) { case 1: Till.turn; case _: Left; }; Std.string(z); });
		Say.that({ var z:Side = switch (1) { case 1: Till.noturn; case _: Left; }; Std.string(z); });
		Say.that({ var z:Side = try Till.turn catch (e:Dynamic) Left; Std.string(z); });
		Say.that({ var z:Side = try Till.noturn catch (e:Dynamic) Left; Std.string(z); });
		Say.that({ var z:Side = if (Till.yes) { switch (1) { case 1: try { Till.turn; } catch (e:Dynamic) Left; case _: Left; } } else Left; Std.string(z); });
		Say.that({ var z:Side = if (Till.yes) { switch (1) { case 1: try { Till.noturn; } catch (e:Dynamic) Left; case _: Left; } } else Left; Std.string(z); });
		Say.that({ var z:Side = try { throw "x"; } catch (e:Dynamic) Till.turn; Std.string(z); });
		Say.that({ var z:Side = try { throw "x"; } catch (e:Dynamic) Till.noturn; Std.string(z); });
	}

	public static function arguments():Void {
		Say.that(AtEnu.take(Till.turn));
		Say.that(AtEnu.take(Till.noturn));
		Say.that(AtEnu.maybe(Till.turn));
		Say.that(AtEnu.maybe(Till.noturn));
		Say.that(AtEnu.second(1, Till.turn));
		Say.that(AtEnu.second(1, Till.noturn));
		Say.that(AtEnu.rest(Till.turn));
		Say.that(AtEnu.rest(Till.noturn));
		Say.that({ var f = (z:Side) -> "" + Std.string(z); f(Till.turn); });
		Say.that({ var f = (z:Side) -> "" + Std.string(z); f(Till.noturn); });
		Say.that({ function f(z:Side):String return "" + Std.string(z); f(Till.turn); });
		Say.that({ function f(z:Side):String return "" + Std.string(z); f(Till.noturn); });
		Say.that({ var f = AtEnu.take.bind(Till.turn); f(); });
		Say.that({ var f = AtEnu.take.bind(Till.noturn); f(); });
		Say.that(ExtEnu.call(Till.turn));
		Say.that(ExtEnu.call(Till.noturn));
		Say.that({ var o:{f:Side->String} = {f: AtEnu.take}; o.f(Till.turn); });
		Say.that({ var o:{f:Side->String} = {f: AtEnu.take}; o.f(Till.noturn); });
		Say.that({ var f = AtEnu.take; f(Till.turn); });
		Say.that({ var f = AtEnu.take; f(Till.noturn); });
		Say.that({ var f:Side->String = AtEnu.take; f(Till.turn); });
		Say.that({ var f:Side->String = AtEnu.take; f(Till.noturn); });
		Say.that({ var l = [AtEnu.take]; l[0](Till.turn); });
		Say.that({ var l = [AtEnu.take]; l[0](Till.noturn); });
		Say.that({ var z = Till.same(Left, Till.turn); Std.string(z); });
		Say.that({ var z = Till.same(Left, Till.noturn); Std.string(z); });
	}

	public static function results():Void {
		Say.that({ function f():Side return Till.turn; var z = f(); Std.string(z); });
		Say.that({ function f():Side return Till.noturn; var z = f(); Std.string(z); });
		Say.that({ var f:Void->Side = () -> (Till.turn : Side); var z = f(); Std.string(z); });
		Say.that({ var f:Void->Side = () -> (Till.noturn : Side); var z = f(); Std.string(z); });
		Say.that({ function f(q:Int):Side { if (q == 1) return Till.turn; return Left; } var z = f(1); Std.string(z); });
		Say.that({ function f(q:Int):Side { if (q == 1) return Till.noturn; return Left; } var z = f(1); Std.string(z); });
		Say.that({ function f():Side { for (i in 0...3) if (i == 1) return Till.turn; return Left; } var z = f(); Std.string(z); });
		Say.that({ function f():Side { for (i in 0...3) if (i == 1) return Till.noturn; return Left; } var z = f(); Std.string(z); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtEnu(Till.turn).own; Std.string(z); });
		Say.that({ var z = new AtEnu(Till.noturn).own; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.own = Till.turn; var z = o.own; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.own = Till.noturn; var z = o.own; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.put(Till.turn); var z = o.own; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.put(Till.noturn); var z = o.own; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.set = Till.turn; o.log; });
		Say.that({ var o = new AtEnu(Left); o.set = Till.noturn; o.log; });
		Say.that({ AtEnu.shared = Till.turn; var z = AtEnu.shared; Std.string(z); });
		Say.that({ AtEnu.shared = Till.noturn; var z = AtEnu.shared; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Left); p.held = Till.turn; var z = p.held; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Left); p.held = Till.noturn; var z = p.held; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Left); p.put(Till.turn); var z = p.held; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Left); p.put(Till.noturn); var z = p.held; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Till.turn); var z = p.held; Std.string(z); });
		Say.that({ var p = new Purse<Side>(Till.noturn); var z = p.held; Std.string(z); });
		Say.that({ AtEnu.list = [Till.turn]; var z = AtEnu.list[0]; Std.string(z); });
		Say.that({ AtEnu.list = [Till.noturn]; var z = AtEnu.list[0]; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.many = [Till.turn]; o.many.push(Till.turn); var z = o.many[1]; Std.string(z); });
		Say.that({ var o = new AtEnu(Left); o.many = [Till.noturn]; o.many.push(Till.noturn); var z = o.many[1]; Std.string(z); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerEnu = new AtEnu(Left); t.put(Till.turn); var z = t.give(); Std.string(z); });
		Say.that({ var t:TakerEnu = new AtEnu(Left); t.put(Till.noturn); var z = t.give(); Std.string(z); });
		Say.that({ var t = new SubEnu(Till.turn); var z = t.own; Std.string(z); });
		Say.that({ var t = new SubEnu(Till.noturn); var z = t.own; Std.string(z); });
		Say.that({ var t = new SubEnu(Left); t.pass(Till.turn); var z = t.own; Std.string(z); });
		Say.that({ var t = new SubEnu(Left); t.pass(Till.noturn); var z = t.own; Std.string(z); });
		Say.that({ var h = new HoldEnu(); h.take(Till.turn); });
		Say.that({ var h = new HoldEnu(); h.take(Till.noturn); });
		Say.that({ var h = new HoldEnu(); h.two(1, Till.turn); });
		Say.that({ var h = new HoldEnu(); h.two(1, Till.noturn); });
		Say.that({ var h = new HoldEnu(); h.through(Till.turn); });
		Say.that({ var h = new HoldEnu(); h.through(Till.noturn); });
		Say.that({ var t = new OverEnu(Till.turn, 1); var z = t.own; Std.string(z); });
		Say.that({ var t = new OverEnu(Till.noturn, 1); var z = t.own; Std.string(z); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Side} = {v: Till.turn}; var z = o.v; Std.string(z); });
		Say.that({ var o:{v:Side} = {v: Till.noturn}; var z = o.v; Std.string(z); });
		Say.that({ var o:{v:Side} = {v: Left}; o.v = Till.turn; var z = o.v; Std.string(z); });
		Say.that({ var o:{v:Side} = {v: Left}; o.v = Till.noturn; var z = o.v; Std.string(z); });
		Say.that({ var o:{?v:Side} = {}; o.v = Till.turn; var z = o.v; Std.string(z); });
		Say.that({ var o:{?v:Side} = {}; o.v = Till.noturn; var z = o.v; Std.string(z); });
		Say.that({ var o:{a:{v:Side}} = {a: {v: Till.turn}}; var z = o.a.v; Std.string(z); });
		Say.that({ var o:{a:{v:Side}} = {a: {v: Till.noturn}}; var z = o.a.v; Std.string(z); });
		Say.that({ var l:Array<{v:Side}> = [{v: Till.turn}]; var z = l[0].v; Std.string(z); });
		Say.that({ var l:Array<{v:Side}> = [{v: Till.noturn}]; var z = l[0].v; Std.string(z); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Side> = [Till.turn]; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [Till.noturn]; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [Left]; l[0] = Till.turn; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [Left]; l[0] = Till.noturn; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = []; l.push(Till.turn); var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = []; l.push(Till.noturn); var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = []; l.insert(0, Till.turn); var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = []; l.insert(0, Till.noturn); var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [for (i in 0...1) Till.turn]; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [for (i in 0...1) Till.noturn]; var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Array<Side>> = [[Till.turn]]; var z = l[0][0]; Std.string(z); });
		Say.that({ var l:Array<Array<Side>> = [[Till.noturn]]; var z = l[0][0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [Left]; l.unshift(Till.turn); var z = l[0]; Std.string(z); });
		Say.that({ var l:Array<Side> = [Left]; l.unshift(Till.noturn); var z = l[0]; Std.string(z); });
		Say.that({ var l = new haxe.ds.Vector<Side>(1); l[0] = Till.turn; var z = l[0]; Std.string(z); });
		Say.that({ var l = new haxe.ds.Vector<Side>(1); l[0] = Till.noturn; var z = l[0]; Std.string(z); });
		Say.that({ var l = new List<Side>(); l.add(Till.turn); var z = l.first(); Std.string(z); });
		Say.that({ var l = new List<Side>(); l.add(Till.noturn); var z = l.first(); Std.string(z); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Side> = [1 => Till.turn]; var z = m[1]; Std.string(z); });
		Say.that({ var m:Map<Int, Side> = [1 => Till.noturn]; var z = m[1]; Std.string(z); });
		Say.that({ var m:Map<Int, Side> = new Map(); m[1] = Till.turn; var z = m[1]; Std.string(z); });
		Say.that({ var m:Map<Int, Side> = new Map(); m[1] = Till.noturn; var z = m[1]; Std.string(z); });
		Say.that({ var m:Map<Int, Side> = new Map(); m.set(1, Till.turn); var z = m.get(1); Std.string(z); });
		Say.that({ var m:Map<Int, Side> = new Map(); m.set(1, Till.noturn); var z = m.get(1); Std.string(z); });
		Say.that({ var m:Map<Int, Array<Side>> = [1 => [Till.turn]]; var z = m[1][0]; Std.string(z); });
		Say.that({ var m:Map<Int, Array<Side>> = [1 => [Till.noturn]]; var z = m[1][0]; Std.string(z); });
	}

	public static function enums():Void {
		Say.that(switch (HasEnu.One(Till.turn)) { case One(z): "" + Std.string(z); case _: "none"; });
		Say.that(switch (HasEnu.One(Till.noturn)) { case One(z): "" + Std.string(z); case _: "none"; });
		Say.that(switch (HasEnu.Two(1, Till.turn)) { case Two(_, z): "" + Std.string(z); case _: "none"; });
		Say.that(switch (HasEnu.Two(1, Till.noturn)) { case Two(_, z): "" + Std.string(z); case _: "none"; });
		Say.that({ var f = HasEnu.One; switch (f(Till.turn)) { case One(z): "" + Std.string(z); case _: "none"; } });
		Say.that({ var f = HasEnu.One; switch (f(Till.noturn)) { case One(z): "" + Std.string(z); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptEnu(Till.turn); var z = h.raw(); Std.string(z); });
		Say.that({ var h = new KeptEnu(Till.noturn); var z = h.raw(); Std.string(z); });
		Say.that({ var h = new HoldEnu(); h[1] = Till.turn; HoldEnu.log; });
		Say.that({ var h = new HoldEnu(); h[1] = Till.noturn; HoldEnu.log; });
		Say.that({ var h = new HoldEnu(); h.prop = Till.turn; HoldEnu.log; });
		Say.that({ var h = new HoldEnu(); h.prop = Till.noturn; HoldEnu.log; });
		Say.that({ HoldEnu.all = Till.turn; HoldEnu.log; });
		Say.that({ HoldEnu.all = Till.noturn; HoldEnu.log; });
	}
}

interface TakerEnu { function put(v:Side):Void; function give():Side; }
enum HasEnu { One(v:Side); Two(i:Int, v:Side); }
class AtEnu implements TakerEnu {
	public static var shared:Side;
	public static var list:Array<Side>;
	public var many:Array<Side>;
	public var own:Side;
	public var log:String = "";
	public var set(default, set):Side;
	public function new(v:Side) own = v;
	function set_set(z:Side):Side { log += Std.string(z); return z; }
	public function put(v:Side):Void own = v;
	public function give():Side return own;
	public static function take(z:Side):String return "" + Std.string(z);
	public static function maybe(?z:Side):String return "" + Std.string(z);
	public static function second(i:Int, z:Side):String return i + "" + Std.string(z);
	public static function rest(...l:Side):String return [for (z in l) "" + Std.string(z)].join(",");
}
class SubEnu extends AtEnu {
	public function new(v:Side) super(v);
	public function pass(v:Side):Void super.put(v);
}
class OverEnu extends AtEnu { public function new(v:Side, i:Int) { super(v); } }
abstract HoldEnu(Int) {
	public static var log:String = "";
	public static var all(default, set):Side;
	static function set_all(z:Side):Side { log = "" + Std.string(z); return z; }
	public var prop(never, set):Side;
	function set_prop(z:Side):Side { log = "" + Std.string(z); return z; }
	public function new() this = 0;
	public function take(z:Side):String return "" + Std.string(z);
	public function two(i:Int, z:Side):String return i + "" + Std.string(z);
	public function through(z:Side):String return take(z);
	@:arrayAccess function put(i:Int, z:Side):Side { log = "" + Std.string(z); return z; }
}
abstract KeptEnu(Side) { public function new(v:Side) this = v; public function raw():Side return this; }
class ExtEnu { static function ext(i:Int, z:Side):String return i + "" + Std.string(z); public static function call(z:Side):String return ext(1, z); }
