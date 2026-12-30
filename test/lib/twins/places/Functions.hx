package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a function is declared. */
class Functions {
	public static function variables():Void {
		Say.that({ var z:Int->Int = Till.act; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = Till.noact; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = (q -> q); z = Till.act; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = (q -> q); z = Till.noact; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z = (Till.act : Int->Int); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z = (Till.noact : Int->Int); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = { var q = Till.act; q; }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = { var q = Till.noact; q; }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Null<Int->Int> = null; z ??= Till.act; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Null<Int->Int> = null; z ??= Till.noact; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = (Till.act); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = (Till.noact); (z == null ? "null" : "" + z(1)); });
	}

	public static function branches():Void {
		Say.that({ var z:Int->Int = Till.yes ? Till.act : (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = Till.yes ? Till.noact : (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = if (Till.yes) Till.act; else (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = if (Till.yes) Till.noact; else (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = { 1; Till.act; }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = { 1; Till.noact; }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = switch (1) { case 1: Till.act; case _: (q -> q); }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = switch (1) { case 1: Till.noact; case _: (q -> q); }; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = try Till.act catch (e:Dynamic) (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = try Till.noact catch (e:Dynamic) (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = if (Till.yes) { switch (1) { case 1: try { Till.act; } catch (e:Dynamic) (q -> q); case _: (q -> q); } } else (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = if (Till.yes) { switch (1) { case 1: try { Till.noact; } catch (e:Dynamic) (q -> q); case _: (q -> q); } } else (q -> q); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = try { throw "x"; } catch (e:Dynamic) Till.act; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z:Int->Int = try { throw "x"; } catch (e:Dynamic) Till.noact; (z == null ? "null" : "" + z(1)); });
	}

	public static function arguments():Void {
		Say.that(AtFun.take(Till.act));
		Say.that(AtFun.take(Till.noact));
		Say.that(AtFun.maybe(Till.act));
		Say.that(AtFun.maybe(Till.noact));
		Say.that(AtFun.second(1, Till.act));
		Say.that(AtFun.second(1, Till.noact));
		Say.that(AtFun.rest(Till.act));
		Say.that(AtFun.rest(Till.noact));
		Say.that({ var f = (z:Int->Int) -> "" + (z == null ? "null" : "" + z(1)); f(Till.act); });
		Say.that({ var f = (z:Int->Int) -> "" + (z == null ? "null" : "" + z(1)); f(Till.noact); });
		Say.that({ function f(z:Int->Int):String return "" + (z == null ? "null" : "" + z(1)); f(Till.act); });
		Say.that({ function f(z:Int->Int):String return "" + (z == null ? "null" : "" + z(1)); f(Till.noact); });
		Say.that({ var f = AtFun.take.bind(Till.act); f(); });
		Say.that({ var f = AtFun.take.bind(Till.noact); f(); });
		Say.that(ExtFun.call(Till.act));
		Say.that(ExtFun.call(Till.noact));
		Say.that({ var f = AtFun.take; f(Till.act); });
		Say.that({ var f = AtFun.take; f(Till.noact); });
		Say.that({ var l = [AtFun.take]; l[0](Till.act); });
		Say.that({ var l = [AtFun.take]; l[0](Till.noact); });
	}

	public static function results():Void {
		Say.that({ function f():Int->Int return Till.act; var z = f(); (z == null ? "null" : "" + z(1)); });
		Say.that({ function f():Int->Int return Till.noact; var z = f(); (z == null ? "null" : "" + z(1)); });
		Say.that({ function f(q:Int):Int->Int { if (q == 1) return Till.act; return (q -> q); } var z = f(1); (z == null ? "null" : "" + z(1)); });
		Say.that({ function f(q:Int):Int->Int { if (q == 1) return Till.noact; return (q -> q); } var z = f(1); (z == null ? "null" : "" + z(1)); });
		Say.that({ function f():Int->Int { for (i in 0...3) if (i == 1) return Till.act; return (q -> q); } var z = f(); (z == null ? "null" : "" + z(1)); });
		Say.that({ function f():Int->Int { for (i in 0...3) if (i == 1) return Till.noact; return (q -> q); } var z = f(); (z == null ? "null" : "" + z(1)); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtFun(Till.act).own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var z = new AtFun(Till.noact).own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.own = Till.act; var z = o.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.own = Till.noact; var z = o.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.put(Till.act); var z = o.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.put(Till.noact); var z = o.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.set = Till.act; o.log; });
		Say.that({ var o = new AtFun((q -> q)); o.set = Till.noact; o.log; });
		Say.that({ AtFun.shared = Till.act; var z = AtFun.shared; (z == null ? "null" : "" + z(1)); });
		Say.that({ AtFun.shared = Till.noact; var z = AtFun.shared; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>((q -> q)); p.held = Till.act; var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>((q -> q)); p.held = Till.noact; var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>((q -> q)); p.put(Till.act); var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>((q -> q)); p.put(Till.noact); var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>(Till.act); var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ var p = new Purse<Int->Int>(Till.noact); var z = p.held; (z == null ? "null" : "" + z(1)); });
		Say.that({ AtFun.list = [Till.act]; var z = AtFun.list[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ AtFun.list = [Till.noact]; var z = AtFun.list[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.many = [Till.act]; o.many.push(Till.act); var z = o.many[1]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o = new AtFun((q -> q)); o.many = [Till.noact]; o.many.push(Till.noact); var z = o.many[1]; (z == null ? "null" : "" + z(1)); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerFun = new AtFun((q -> q)); t.put(Till.act); var z = t.give(); (z == null ? "null" : "" + z(1)); });
		Say.that({ var t:TakerFun = new AtFun((q -> q)); t.put(Till.noact); var z = t.give(); (z == null ? "null" : "" + z(1)); });
		Say.that({ var t = new SubFun(Till.act); var z = t.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var t = new SubFun(Till.noact); var z = t.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var t = new SubFun((q -> q)); t.pass(Till.act); var z = t.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var t = new SubFun((q -> q)); t.pass(Till.noact); var z = t.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var h = new HoldFun(); h.take(Till.act); });
		Say.that({ var h = new HoldFun(); h.take(Till.noact); });
		Say.that({ var h = new HoldFun(); h.two(1, Till.act); });
		Say.that({ var h = new HoldFun(); h.two(1, Till.noact); });
		Say.that({ var h = new HoldFun(); h.through(Till.act); });
		Say.that({ var h = new HoldFun(); h.through(Till.noact); });
		Say.that({ var t = new OverFun(Till.act, 1); var z = t.own; (z == null ? "null" : "" + z(1)); });
		Say.that({ var t = new OverFun(Till.noact, 1); var z = t.own; (z == null ? "null" : "" + z(1)); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Int->Int} = {v: Till.act}; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{v:Int->Int} = {v: Till.noact}; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{v:Int->Int} = {v: (q -> q)}; o.v = Till.act; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{v:Int->Int} = {v: (q -> q)}; o.v = Till.noact; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{?v:Int->Int} = {}; o.v = Till.act; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{?v:Int->Int} = {}; o.v = Till.noact; var z = o.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{a:{v:Int->Int}} = {a: {v: Till.act}}; var z = o.a.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var o:{a:{v:Int->Int}} = {a: {v: Till.noact}}; var z = o.a.v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<{v:Int->Int}> = [{v: Till.act}]; var z = l[0].v; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<{v:Int->Int}> = [{v: Till.noact}]; var z = l[0].v; (z == null ? "null" : "" + z(1)); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Int->Int> = [Till.act]; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [Till.noact]; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [(q -> q)]; l[0] = Till.act; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [(q -> q)]; l[0] = Till.noact; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = []; l.push(Till.act); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = []; l.push(Till.noact); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = []; l.insert(0, Till.act); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = []; l.insert(0, Till.noact); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [for (i in 0...1) Till.act]; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [for (i in 0...1) Till.noact]; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Array<Int->Int>> = [[Till.act]]; var z = l[0][0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Array<Int->Int>> = [[Till.noact]]; var z = l[0][0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [(q -> q)]; l.unshift(Till.act); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l:Array<Int->Int> = [(q -> q)]; l.unshift(Till.noact); var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l = new haxe.ds.Vector<Int->Int>(1); l[0] = Till.act; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l = new haxe.ds.Vector<Int->Int>(1); l[0] = Till.noact; var z = l[0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var l = new List<Int->Int>(); l.add(Till.act); var z = l.first(); (z == null ? "null" : "" + z(1)); });
		Say.that({ var l = new List<Int->Int>(); l.add(Till.noact); var z = l.first(); (z == null ? "null" : "" + z(1)); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Int->Int> = [1 => Till.act]; var z = m[1]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Int->Int> = [1 => Till.noact]; var z = m[1]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Int->Int> = new Map(); m[1] = Till.act; var z = m[1]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Int->Int> = new Map(); m[1] = Till.noact; var z = m[1]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Int->Int> = new Map(); m.set(1, Till.act); var z = m.get(1); (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Int->Int> = new Map(); m.set(1, Till.noact); var z = m.get(1); (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Array<Int->Int>> = [1 => [Till.act]]; var z = m[1][0]; (z == null ? "null" : "" + z(1)); });
		Say.that({ var m:Map<Int, Array<Int->Int>> = [1 => [Till.noact]]; var z = m[1][0]; (z == null ? "null" : "" + z(1)); });
	}

	public static function enums():Void {
		Say.that(switch (HasFun.One(Till.act)) { case One(z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; });
		Say.that(switch (HasFun.One(Till.noact)) { case One(z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; });
		Say.that(switch (HasFun.Two(1, Till.act)) { case Two(_, z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; });
		Say.that(switch (HasFun.Two(1, Till.noact)) { case Two(_, z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; });
		Say.that({ var f = HasFun.One; switch (f(Till.act)) { case One(z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; } });
		Say.that({ var f = HasFun.One; switch (f(Till.noact)) { case One(z): "" + (z == null ? "null" : "" + z(1)); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptFun(Till.act); var z = h.raw(); (z == null ? "null" : "" + z(1)); });
		Say.that({ var h = new KeptFun(Till.noact); var z = h.raw(); (z == null ? "null" : "" + z(1)); });
		Say.that({ var h = new HoldFun(); h[1] = Till.act; HoldFun.log; });
		Say.that({ var h = new HoldFun(); h[1] = Till.noact; HoldFun.log; });
		Say.that({ var h = new HoldFun(); h.prop = Till.act; HoldFun.log; });
		Say.that({ var h = new HoldFun(); h.prop = Till.noact; HoldFun.log; });
		Say.that({ HoldFun.all = Till.act; HoldFun.log; });
		Say.that({ HoldFun.all = Till.noact; HoldFun.log; });
	}

	public static function besideFunction():Void {
		Say.that({ var z = Till.same((q -> q), Till.act); (z == null ? "null" : "" + z(1)); });
		Say.that({ var z = Till.same((q -> q), Till.noact); (z == null ? "null" : "" + z(1)); });
	}

	public static function besideOtherFunctions():Void {
		Say.that({ var z = Till.same(q -> q + 1, Till.act); "" + z(1); });
		Say.that({ var z = Till.same((q:Int) -> q, Till.act); "" + z(1); });
		Say.that({ var z = Till.same(function(q) return q, Till.act); "" + z(1); });
		Say.that({ var z = Till.same((q -> q), Till.same(q -> q, Till.act)); "" + z(1); });
		Say.that({ var z = Till.same((q:Int) -> q, Till.noact); z == null; });
	}
}

interface TakerFun { function put(v:Int->Int):Void; function give():Int->Int; }
enum HasFun { One(v:Int->Int); Two(i:Int, v:Int->Int); }
class AtFun implements TakerFun {
	public static var shared:Int->Int;
	public static var list:Array<Int->Int>;
	public var many:Array<Int->Int>;
	public var own:Int->Int;
	public var log:String = "";
	public var set(default, set):Int->Int;
	public function new(v:Int->Int) own = v;
	function set_set(z:Int->Int):Int->Int { log += (z == null ? "null" : "" + z(1)); return z; }
	public function put(v:Int->Int):Void own = v;
	public function give():Int->Int return own;
	public static function take(z:Int->Int):String return "" + (z == null ? "null" : "" + z(1));
	public static function maybe(?z:Int->Int):String return "" + (z == null ? "null" : "" + z(1));
	public static function second(i:Int, z:Int->Int):String return i + "" + (z == null ? "null" : "" + z(1));
	public static function rest(...l:Int->Int):String return [for (z in l) "" + (z == null ? "null" : "" + z(1))].join(",");
}
class SubFun extends AtFun {
	public function new(v:Int->Int) super(v);
	public function pass(v:Int->Int):Void super.put(v);
}
class OverFun extends AtFun { public function new(v:Int->Int, i:Int) { super(v); } }
abstract HoldFun(Int) {
	public static var log:String = "";
	public static var all(default, set):Int->Int;
	static function set_all(z:Int->Int):Int->Int { log = "" + (z == null ? "null" : "" + z(1)); return z; }
	public var prop(never, set):Int->Int;
	function set_prop(z:Int->Int):Int->Int { log = "" + (z == null ? "null" : "" + z(1)); return z; }
	public function new() this = 0;
	public function take(z:Int->Int):String return "" + (z == null ? "null" : "" + z(1));
	public function two(i:Int, z:Int->Int):String return i + "" + (z == null ? "null" : "" + z(1));
	public function through(z:Int->Int):String return take(z);
	@:arrayAccess function put(i:Int, z:Int->Int):Int->Int { log = "" + (z == null ? "null" : "" + z(1)); return z; }
}
abstract KeptFun(Int->Int) { public function new(v:Int->Int) this = v; public function raw():Int->Int return this; }
class ExtFun { static function ext(i:Int, z:Int->Int):String return i + "" + (z == null ? "null" : "" + z(1)); public static function call(z:Int->Int):String return ext(1, z); }
