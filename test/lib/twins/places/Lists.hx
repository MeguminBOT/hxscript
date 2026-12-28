package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a list is declared. */
class Lists {
	public static function variables():Void {
		Say.that({ var z:Array<Int> = Till.many; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = Till.nomany; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = [0]; z = Till.many; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = [0]; z = Till.nomany; (z == null ? "null" : z.join("")); });
		Say.that({ var z = (Till.many : Array<Int>); (z == null ? "null" : z.join("")); });
		Say.that({ var z = (Till.nomany : Array<Int>); (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = { var q = Till.many; q; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = { var q = Till.nomany; q; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Null<Array<Int>> = null; z ??= Till.many; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Null<Array<Int>> = null; z ??= Till.nomany; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = (Till.many); (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = (Till.nomany); (z == null ? "null" : z.join("")); });
	}

	public static function branches():Void {
		Say.that({ var z:Array<Int> = Till.yes ? Till.many : [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = Till.yes ? Till.nomany : [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = if (Till.yes) Till.many; else [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = if (Till.yes) Till.nomany; else [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = { 1; Till.many; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = { 1; Till.nomany; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = switch (1) { case 1: Till.many; case _: [0]; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = switch (1) { case 1: Till.nomany; case _: [0]; }; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = try Till.many catch (e:Dynamic) [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = try Till.nomany catch (e:Dynamic) [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = if (Till.yes) { switch (1) { case 1: try { Till.many; } catch (e:Dynamic) [0]; case _: [0]; } } else [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = if (Till.yes) { switch (1) { case 1: try { Till.nomany; } catch (e:Dynamic) [0]; case _: [0]; } } else [0]; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = try { throw "x"; } catch (e:Dynamic) Till.many; (z == null ? "null" : z.join("")); });
		Say.that({ var z:Array<Int> = try { throw "x"; } catch (e:Dynamic) Till.nomany; (z == null ? "null" : z.join("")); });
	}

	public static function arguments():Void {
		Say.that(AtLst.take(Till.many));
		Say.that(AtLst.take(Till.nomany));
		Say.that(AtLst.maybe(Till.many));
		Say.that(AtLst.maybe(Till.nomany));
		Say.that(AtLst.second(1, Till.many));
		Say.that(AtLst.second(1, Till.nomany));
		Say.that(AtLst.rest(Till.many));
		Say.that(AtLst.rest(Till.nomany));
		Say.that({ var f = (z:Array<Int>) -> "" + (z == null ? "null" : z.join("")); f(Till.many); });
		Say.that({ var f = (z:Array<Int>) -> "" + (z == null ? "null" : z.join("")); f(Till.nomany); });
		Say.that({ function f(z:Array<Int>):String return "" + (z == null ? "null" : z.join("")); f(Till.many); });
		Say.that({ function f(z:Array<Int>):String return "" + (z == null ? "null" : z.join("")); f(Till.nomany); });
		Say.that({ var f = AtLst.take.bind(Till.many); f(); });
		Say.that({ var f = AtLst.take.bind(Till.nomany); f(); });
		Say.that(ExtLst.call(Till.many));
		Say.that(ExtLst.call(Till.nomany));
		Say.that({ var o:{f:Array<Int>->String} = {f: AtLst.take}; o.f(Till.many); });
		Say.that({ var o:{f:Array<Int>->String} = {f: AtLst.take}; o.f(Till.nomany); });
		Say.that({ var f = AtLst.take; f(Till.many); });
		Say.that({ var f = AtLst.take; f(Till.nomany); });
		Say.that({ var f:Array<Int>->String = AtLst.take; f(Till.many); });
		Say.that({ var f:Array<Int>->String = AtLst.take; f(Till.nomany); });
		Say.that({ var l = [AtLst.take]; l[0](Till.many); });
		Say.that({ var l = [AtLst.take]; l[0](Till.nomany); });
		Say.that({ var z = Till.same([0], Till.many); (z == null ? "null" : z.join("")); });
		Say.that({ var z = Till.same([0], Till.nomany); (z == null ? "null" : z.join("")); });
	}

	public static function results():Void {
		Say.that({ function f():Array<Int> return Till.many; var z = f(); (z == null ? "null" : z.join("")); });
		Say.that({ function f():Array<Int> return Till.nomany; var z = f(); (z == null ? "null" : z.join("")); });
		Say.that({ var f:Void->Array<Int> = () -> (Till.many : Array<Int>); var z = f(); (z == null ? "null" : z.join("")); });
		Say.that({ var f:Void->Array<Int> = () -> (Till.nomany : Array<Int>); var z = f(); (z == null ? "null" : z.join("")); });
		Say.that({ function f(q:Int):Array<Int> { if (q == 1) return Till.many; return [0]; } var z = f(1); (z == null ? "null" : z.join("")); });
		Say.that({ function f(q:Int):Array<Int> { if (q == 1) return Till.nomany; return [0]; } var z = f(1); (z == null ? "null" : z.join("")); });
		Say.that({ function f():Array<Int> { for (i in 0...3) if (i == 1) return Till.many; return [0]; } var z = f(); (z == null ? "null" : z.join("")); });
		Say.that({ function f():Array<Int> { for (i in 0...3) if (i == 1) return Till.nomany; return [0]; } var z = f(); (z == null ? "null" : z.join("")); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtLst(Till.many).own; (z == null ? "null" : z.join("")); });
		Say.that({ var z = new AtLst(Till.nomany).own; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.own = Till.many; var z = o.own; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.own = Till.nomany; var z = o.own; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.put(Till.many); var z = o.own; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.put(Till.nomany); var z = o.own; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.set = Till.many; o.log; });
		Say.that({ var o = new AtLst([0]); o.set = Till.nomany; o.log; });
		Say.that({ AtLst.shared = Till.many; var z = AtLst.shared; (z == null ? "null" : z.join("")); });
		Say.that({ AtLst.shared = Till.nomany; var z = AtLst.shared; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>([0]); p.held = Till.many; var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>([0]); p.held = Till.nomany; var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>([0]); p.put(Till.many); var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>([0]); p.put(Till.nomany); var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>(Till.many); var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ var p = new Purse<Array<Int>>(Till.nomany); var z = p.held; (z == null ? "null" : z.join("")); });
		Say.that({ AtLst.list = [Till.many]; var z = AtLst.list[0]; (z == null ? "null" : z.join("")); });
		Say.that({ AtLst.list = [Till.nomany]; var z = AtLst.list[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.many = [Till.many]; o.many.push(Till.many); var z = o.many[1]; (z == null ? "null" : z.join("")); });
		Say.that({ var o = new AtLst([0]); o.many = [Till.nomany]; o.many.push(Till.nomany); var z = o.many[1]; (z == null ? "null" : z.join("")); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerLst = new AtLst([0]); t.put(Till.many); var z = t.give(); (z == null ? "null" : z.join("")); });
		Say.that({ var t:TakerLst = new AtLst([0]); t.put(Till.nomany); var z = t.give(); (z == null ? "null" : z.join("")); });
		Say.that({ var t = new SubLst(Till.many); var z = t.own; (z == null ? "null" : z.join("")); });
		Say.that({ var t = new SubLst(Till.nomany); var z = t.own; (z == null ? "null" : z.join("")); });
		Say.that({ var t = new SubLst([0]); t.pass(Till.many); var z = t.own; (z == null ? "null" : z.join("")); });
		Say.that({ var t = new SubLst([0]); t.pass(Till.nomany); var z = t.own; (z == null ? "null" : z.join("")); });
		Say.that({ var h = new HoldLst(); h.take(Till.many); });
		Say.that({ var h = new HoldLst(); h.take(Till.nomany); });
		Say.that({ var h = new HoldLst(); h.two(1, Till.many); });
		Say.that({ var h = new HoldLst(); h.two(1, Till.nomany); });
		Say.that({ var h = new HoldLst(); h.through(Till.many); });
		Say.that({ var h = new HoldLst(); h.through(Till.nomany); });
		Say.that({ var t = new OverLst(Till.many, 1); var z = t.own; (z == null ? "null" : z.join("")); });
		Say.that({ var t = new OverLst(Till.nomany, 1); var z = t.own; (z == null ? "null" : z.join("")); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Array<Int>} = {v: Till.many}; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{v:Array<Int>} = {v: Till.nomany}; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{v:Array<Int>} = {v: [0]}; o.v = Till.many; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{v:Array<Int>} = {v: [0]}; o.v = Till.nomany; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{?v:Array<Int>} = {}; o.v = Till.many; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{?v:Array<Int>} = {}; o.v = Till.nomany; var z = o.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{a:{v:Array<Int>}} = {a: {v: Till.many}}; var z = o.a.v; (z == null ? "null" : z.join("")); });
		Say.that({ var o:{a:{v:Array<Int>}} = {a: {v: Till.nomany}}; var z = o.a.v; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<{v:Array<Int>}> = [{v: Till.many}]; var z = l[0].v; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<{v:Array<Int>}> = [{v: Till.nomany}]; var z = l[0].v; (z == null ? "null" : z.join("")); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Array<Int>> = [Till.many]; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [Till.nomany]; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [[0]]; l[0] = Till.many; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [[0]]; l[0] = Till.nomany; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = []; l.push(Till.many); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = []; l.push(Till.nomany); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = []; l.insert(0, Till.many); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = []; l.insert(0, Till.nomany); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [for (i in 0...1) Till.many]; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [for (i in 0...1) Till.nomany]; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Array<Int>>> = [[Till.many]]; var z = l[0][0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Array<Int>>> = [[Till.nomany]]; var z = l[0][0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [[0]]; l.unshift(Till.many); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l:Array<Array<Int>> = [[0]]; l.unshift(Till.nomany); var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l = new haxe.ds.Vector<Array<Int>>(1); l[0] = Till.many; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l = new haxe.ds.Vector<Array<Int>>(1); l[0] = Till.nomany; var z = l[0]; (z == null ? "null" : z.join("")); });
		Say.that({ var l = new List<Array<Int>>(); l.add(Till.many); var z = l.first(); (z == null ? "null" : z.join("")); });
		Say.that({ var l = new List<Array<Int>>(); l.add(Till.nomany); var z = l.first(); (z == null ? "null" : z.join("")); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Array<Int>> = [1 => Till.many]; var z = m[1]; (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Int>> = [1 => Till.nomany]; var z = m[1]; (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Int>> = new Map(); m[1] = Till.many; var z = m[1]; (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Int>> = new Map(); m[1] = Till.nomany; var z = m[1]; (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Int>> = new Map(); m.set(1, Till.many); var z = m.get(1); (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Int>> = new Map(); m.set(1, Till.nomany); var z = m.get(1); (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Array<Int>>> = [1 => [Till.many]]; var z = m[1][0]; (z == null ? "null" : z.join("")); });
		Say.that({ var m:Map<Int, Array<Array<Int>>> = [1 => [Till.nomany]]; var z = m[1][0]; (z == null ? "null" : z.join("")); });
	}

	public static function enums():Void {
		Say.that(switch (HasLst.One(Till.many)) { case One(z): "" + (z == null ? "null" : z.join("")); case _: "none"; });
		Say.that(switch (HasLst.One(Till.nomany)) { case One(z): "" + (z == null ? "null" : z.join("")); case _: "none"; });
		Say.that(switch (HasLst.Two(1, Till.many)) { case Two(_, z): "" + (z == null ? "null" : z.join("")); case _: "none"; });
		Say.that(switch (HasLst.Two(1, Till.nomany)) { case Two(_, z): "" + (z == null ? "null" : z.join("")); case _: "none"; });
		Say.that({ var f = HasLst.One; switch (f(Till.many)) { case One(z): "" + (z == null ? "null" : z.join("")); case _: "none"; } });
		Say.that({ var f = HasLst.One; switch (f(Till.nomany)) { case One(z): "" + (z == null ? "null" : z.join("")); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptLst(Till.many); var z = h.raw(); (z == null ? "null" : z.join("")); });
		Say.that({ var h = new KeptLst(Till.nomany); var z = h.raw(); (z == null ? "null" : z.join("")); });
		Say.that({ var h = new HoldLst(); h[1] = Till.many; HoldLst.log; });
		Say.that({ var h = new HoldLst(); h[1] = Till.nomany; HoldLst.log; });
		Say.that({ var h = new HoldLst(); h.prop = Till.many; HoldLst.log; });
		Say.that({ var h = new HoldLst(); h.prop = Till.nomany; HoldLst.log; });
		Say.that({ HoldLst.all = Till.many; HoldLst.log; });
		Say.that({ HoldLst.all = Till.nomany; HoldLst.log; });
	}
}

interface TakerLst { function put(v:Array<Int>):Void; function give():Array<Int>; }
enum HasLst { One(v:Array<Int>); Two(i:Int, v:Array<Int>); }
class AtLst implements TakerLst {
	public static var shared:Array<Int>;
	public static var list:Array<Array<Int>>;
	public var many:Array<Array<Int>>;
	public var own:Array<Int>;
	public var log:String = "";
	public var set(default, set):Array<Int>;
	public function new(v:Array<Int>) own = v;
	function set_set(z:Array<Int>):Array<Int> { log += (z == null ? "null" : z.join("")); return z; }
	public function put(v:Array<Int>):Void own = v;
	public function give():Array<Int> return own;
	public static function take(z:Array<Int>):String return "" + (z == null ? "null" : z.join(""));
	public static function maybe(?z:Array<Int>):String return "" + (z == null ? "null" : z.join(""));
	public static function second(i:Int, z:Array<Int>):String return i + "" + (z == null ? "null" : z.join(""));
	public static function rest(...l:Array<Int>):String return [for (z in l) "" + (z == null ? "null" : z.join(""))].join(",");
}
class SubLst extends AtLst {
	public function new(v:Array<Int>) super(v);
	public function pass(v:Array<Int>):Void super.put(v);
}
class OverLst extends AtLst { public function new(v:Array<Int>, i:Int) { super(v); } }
abstract HoldLst(Int) {
	public static var log:String = "";
	public static var all(default, set):Array<Int>;
	static function set_all(z:Array<Int>):Array<Int> { log = "" + (z == null ? "null" : z.join("")); return z; }
	public var prop(never, set):Array<Int>;
	function set_prop(z:Array<Int>):Array<Int> { log = "" + (z == null ? "null" : z.join("")); return z; }
	public function new() this = 0;
	public function take(z:Array<Int>):String return "" + (z == null ? "null" : z.join(""));
	public function two(i:Int, z:Array<Int>):String return i + "" + (z == null ? "null" : z.join(""));
	public function through(z:Array<Int>):String return take(z);
	@:arrayAccess function put(i:Int, z:Array<Int>):Array<Int> { log = "" + (z == null ? "null" : z.join("")); return z; }
}
abstract KeptLst(Array<Int>) { public function new(v:Array<Int>) this = v; public function raw():Array<Int> return this; }
class ExtLst { static function ext(i:Int, z:Array<Int>):String return i + "" + (z == null ? "null" : z.join("")); public static function call(z:Array<Int>):String return ext(1, z); }
