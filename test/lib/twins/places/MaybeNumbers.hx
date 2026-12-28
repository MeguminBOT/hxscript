package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a `Float` or null is declared. */
class MaybeNumbers {
	public static function variables():Void {
		Say.that({ var z:Null<Float> = Till.cents; z; });
		Say.that({ var z:Null<Float> = Till.nocents; z; });
		Say.that({ var z:Null<Float> = Till.i; z; });
		Say.that({ var z:Null<Float> = 0.25; z = Till.cents; z; });
		Say.that({ var z:Null<Float> = 0.25; z = Till.nocents; z; });
		Say.that({ var z:Null<Float> = 0.25; z = Till.i; z; });
		Say.that({ var z = (Till.cents : Null<Float>); z; });
		Say.that({ var z = (Till.nocents : Null<Float>); z; });
		Say.that({ var z = (Till.i : Null<Float>); z; });
		Say.that({ var z:Null<Float> = { var q = Till.cents; q; }; z; });
		Say.that({ var z:Null<Float> = { var q = Till.nocents; q; }; z; });
		Say.that({ var z:Null<Float> = { var q = Till.i; q; }; z; });
		Say.that({ var q:Null<Float> = null; var z:Null<Float> = q ?? Till.i; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.cents; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.nocents; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.i; z; });
		Say.that({ var z:Null<Float> = (Till.cents); z; });
		Say.that({ var z:Null<Float> = (Till.nocents); z; });
		Say.that({ var z:Null<Float> = (Till.i); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Null<Float> = Till.yes ? Till.cents : 0.25; z; });
		Say.that({ var z:Null<Float> = Till.yes ? Till.nocents : 0.25; z; });
		Say.that({ var z:Null<Float> = Till.yes ? Till.i : 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) Till.cents; else 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) Till.nocents; else 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) Till.i; else 0.25; z; });
		Say.that({ var z:Null<Float> = { 1; Till.cents; }; z; });
		Say.that({ var z:Null<Float> = { 1; Till.nocents; }; z; });
		Say.that({ var z:Null<Float> = { 1; Till.i; }; z; });
		Say.that({ var z:Null<Float> = switch (1) { case 1: Till.cents; case _: 0.25; }; z; });
		Say.that({ var z:Null<Float> = switch (1) { case 1: Till.nocents; case _: 0.25; }; z; });
		Say.that({ var z:Null<Float> = switch (1) { case 1: Till.i; case _: 0.25; }; z; });
		Say.that({ var z:Null<Float> = try Till.cents catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Null<Float> = try Till.nocents catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Null<Float> = try Till.i catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) { switch (1) { case 1: try { Till.cents; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) { switch (1) { case 1: try { Till.nocents; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Null<Float> = if (Till.yes) { switch (1) { case 1: try { Till.i; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Null<Float> = try { throw "x"; } catch (e:Dynamic) Till.cents; z; });
		Say.that({ var z:Null<Float> = try { throw "x"; } catch (e:Dynamic) Till.nocents; z; });
		Say.that({ var z:Null<Float> = try { throw "x"; } catch (e:Dynamic) Till.i; z; });
	}

	public static function arguments():Void {
		Say.that(AtNNum.take(Till.cents));
		Say.that(AtNNum.take(Till.nocents));
		Say.that(AtNNum.take(Till.i));
		Say.that(AtNNum.maybe(Till.cents));
		Say.that(AtNNum.maybe(Till.nocents));
		Say.that(AtNNum.maybe(Till.i));
		Say.that(AtNNum.second(1, Till.cents));
		Say.that(AtNNum.second(1, Till.nocents));
		Say.that(AtNNum.second(1, Till.i));
		Say.that(AtNNum.rest(Till.cents));
		Say.that(AtNNum.rest(Till.nocents));
		Say.that(AtNNum.rest(Till.i));
		Say.that({ var f = (z:Null<Float>) -> "" + z; f(Till.cents); });
		Say.that({ var f = (z:Null<Float>) -> "" + z; f(Till.nocents); });
		Say.that({ var f = (z:Null<Float>) -> "" + z; f(Till.i); });
		Say.that({ function f(z:Null<Float>):String return "" + z; f(Till.cents); });
		Say.that({ function f(z:Null<Float>):String return "" + z; f(Till.nocents); });
		Say.that({ function f(z:Null<Float>):String return "" + z; f(Till.i); });
		Say.that({ var f = AtNNum.take.bind(Till.cents); f(); });
		Say.that({ var f = AtNNum.take.bind(Till.nocents); f(); });
		Say.that({ var f = AtNNum.take.bind(Till.i); f(); });
		Say.that(ExtNNum.call(Till.cents));
		Say.that(ExtNNum.call(Till.nocents));
		Say.that(ExtNNum.call(Till.i));
		Say.that({ var o:{f:Null<Float>->String} = {f: AtNNum.take}; o.f(Till.cents); });
		Say.that({ var o:{f:Null<Float>->String} = {f: AtNNum.take}; o.f(Till.nocents); });
		Say.that({ var o:{f:Null<Float>->String} = {f: AtNNum.take}; o.f(Till.i); });
		Say.that({ var f = AtNNum.take; f(Till.cents); });
		Say.that({ var f = AtNNum.take; f(Till.nocents); });
		Say.that({ var f = AtNNum.take; f(Till.i); });
		Say.that({ var f:Null<Float>->String = AtNNum.take; f(Till.cents); });
		Say.that({ var f:Null<Float>->String = AtNNum.take; f(Till.nocents); });
		Say.that({ var f:Null<Float>->String = AtNNum.take; f(Till.i); });
		Say.that({ var l = [AtNNum.take]; l[0](Till.cents); });
		Say.that({ var l = [AtNNum.take]; l[0](Till.nocents); });
		Say.that({ var l = [AtNNum.take]; l[0](Till.i); });
		Say.that({ var z = Till.same(0.25, Till.cents); z; });
		Say.that({ var z = Till.same(0.25, Till.nocents); z; });
		Say.that({ var z = Till.same(0.25, Till.i); z; });
	}

	public static function results():Void {
		Say.that({ function f():Null<Float> return Till.cents; var z = f(); z; });
		Say.that({ function f():Null<Float> return Till.nocents; var z = f(); z; });
		Say.that({ function f():Null<Float> return Till.i; var z = f(); z; });
		Say.that({ var f:Void->Null<Float> = () -> (Till.cents : Null<Float>); var z = f(); z; });
		Say.that({ var f:Void->Null<Float> = () -> (Till.nocents : Null<Float>); var z = f(); z; });
		Say.that({ var f:Void->Null<Float> = () -> (Till.i : Null<Float>); var z = f(); z; });
		Say.that({ function f(q:Int):Null<Float> { if (q == 1) return Till.cents; return 0.25; } var z = f(1); z; });
		Say.that({ function f(q:Int):Null<Float> { if (q == 1) return Till.nocents; return 0.25; } var z = f(1); z; });
		Say.that({ function f(q:Int):Null<Float> { if (q == 1) return Till.i; return 0.25; } var z = f(1); z; });
		Say.that({ function f():Null<Float> { for (i in 0...3) if (i == 1) return Till.cents; return 0.25; } var z = f(); z; });
		Say.that({ function f():Null<Float> { for (i in 0...3) if (i == 1) return Till.nocents; return 0.25; } var z = f(); z; });
		Say.that({ function f():Null<Float> { for (i in 0...3) if (i == 1) return Till.i; return 0.25; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtNNum(Till.cents).own; z; });
		Say.that({ var z = new AtNNum(Till.nocents).own; z; });
		Say.that({ var z = new AtNNum(Till.i).own; z; });
		Say.that({ var o = new AtNNum(0.25); o.own = Till.cents; var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.own = Till.nocents; var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.own = Till.i; var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.put(Till.cents); var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.put(Till.nocents); var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.put(Till.i); var z = o.own; z; });
		Say.that({ var o = new AtNNum(0.25); o.set = Till.cents; o.log; });
		Say.that({ var o = new AtNNum(0.25); o.set = Till.nocents; o.log; });
		Say.that({ var o = new AtNNum(0.25); o.set = Till.i; o.log; });
		Say.that({ AtNNum.shared = Till.cents; var z = AtNNum.shared; z; });
		Say.that({ AtNNum.shared = Till.nocents; var z = AtNNum.shared; z; });
		Say.that({ AtNNum.shared = Till.i; var z = AtNNum.shared; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.held = Till.cents; var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.held = Till.nocents; var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.held = Till.i; var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.put(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.put(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(0.25); p.put(Till.i); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<Float>>(Till.i); var z = p.held; z; });
		Say.that({ AtNNum.list = [Till.cents]; var z = AtNNum.list[0]; z; });
		Say.that({ AtNNum.list = [Till.nocents]; var z = AtNNum.list[0]; z; });
		Say.that({ AtNNum.list = [Till.i]; var z = AtNNum.list[0]; z; });
		Say.that({ var o = new AtNNum(0.25); o.many = [Till.cents]; o.many.push(Till.cents); var z = o.many[1]; z; });
		Say.that({ var o = new AtNNum(0.25); o.many = [Till.nocents]; o.many.push(Till.nocents); var z = o.many[1]; z; });
		Say.that({ var o = new AtNNum(0.25); o.many = [Till.i]; o.many.push(Till.i); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerNNum = new AtNNum(0.25); t.put(Till.cents); var z = t.give(); z; });
		Say.that({ var t:TakerNNum = new AtNNum(0.25); t.put(Till.nocents); var z = t.give(); z; });
		Say.that({ var t:TakerNNum = new AtNNum(0.25); t.put(Till.i); var z = t.give(); z; });
		Say.that({ var t = new SubNNum(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNNum(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubNNum(Till.i); var z = t.own; z; });
		Say.that({ var t = new SubNNum(0.25); t.pass(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNNum(0.25); t.pass(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubNNum(0.25); t.pass(Till.i); var z = t.own; z; });
		Say.that({ var h = new HoldNNum(); h.take(Till.cents); });
		Say.that({ var h = new HoldNNum(); h.take(Till.nocents); });
		Say.that({ var h = new HoldNNum(); h.take(Till.i); });
		Say.that({ var h = new HoldNNum(); h.two(1, Till.cents); });
		Say.that({ var h = new HoldNNum(); h.two(1, Till.nocents); });
		Say.that({ var h = new HoldNNum(); h.two(1, Till.i); });
		Say.that({ var h = new HoldNNum(); h.through(Till.cents); });
		Say.that({ var h = new HoldNNum(); h.through(Till.nocents); });
		Say.that({ var h = new HoldNNum(); h.through(Till.i); });
		Say.that({ var t = new OverNNum(Till.cents, 1); var z = t.own; z; });
		Say.that({ var t = new OverNNum(Till.nocents, 1); var z = t.own; z; });
		Say.that({ var t = new OverNNum(Till.i, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Null<Float>} = {v: Till.cents}; var z = o.v; z; });
		Say.that({ var o:{v:Null<Float>} = {v: Till.nocents}; var z = o.v; z; });
		Say.that({ var o:{v:Null<Float>} = {v: Till.i}; var z = o.v; z; });
		Say.that({ var o:{v:Null<Float>} = {v: 0.25}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{v:Null<Float>} = {v: 0.25}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{v:Null<Float>} = {v: 0.25}; o.v = Till.i; var z = o.v; z; });
		Say.that({ var o:{?v:Null<Float>} = {}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{?v:Null<Float>} = {}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{?v:Null<Float>} = {}; o.v = Till.i; var z = o.v; z; });
		Say.that({ var o:{a:{v:Null<Float>}} = {a: {v: Till.cents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Null<Float>}} = {a: {v: Till.nocents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Null<Float>}} = {a: {v: Till.i}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Null<Float>}> = [{v: Till.cents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Null<Float>}> = [{v: Till.nocents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Null<Float>}> = [{v: Till.i}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Null<Float>> = [Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [Till.i]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l[0] = Till.i; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.push(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.push(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.push(Till.i); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.insert(0, Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.insert(0, Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = []; l.insert(0, Till.i); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [for (i in 0...1) Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [for (i in 0...1) Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [for (i in 0...1) Till.i]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Null<Float>>> = [[Till.cents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Null<Float>>> = [[Till.nocents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Null<Float>>> = [[Till.i]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l.unshift(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l.unshift(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<Float>> = [0.25]; l.unshift(Till.i); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Null<Float>>(1); l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Null<Float>>(1); l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Null<Float>>(1); l[0] = Till.i; var z = l[0]; z; });
		Say.that({ var l = new List<Null<Float>>(); l.add(Till.cents); var z = l.first(); z; });
		Say.that({ var l = new List<Null<Float>>(); l.add(Till.nocents); var z = l.first(); z; });
		Say.that({ var l = new List<Null<Float>>(); l.add(Till.i); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Null<Float>> = [1 => Till.cents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = [1 => Till.nocents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = [1 => Till.i]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m[1] = Till.cents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m[1] = Till.nocents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m[1] = Till.i; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m.set(1, Till.cents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m.set(1, Till.nocents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Null<Float>> = new Map(); m.set(1, Till.i); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Null<Float>>> = [1 => [Till.cents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Null<Float>>> = [1 => [Till.nocents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Null<Float>>> = [1 => [Till.i]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasNNum.One(Till.cents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNNum.One(Till.nocents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNNum.One(Till.i)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNNum.Two(1, Till.cents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasNNum.Two(1, Till.nocents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasNNum.Two(1, Till.i)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasNNum.One; switch (f(Till.cents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasNNum.One; switch (f(Till.nocents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasNNum.One; switch (f(Till.i)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptNNum(Till.cents); var z = h.raw(); z; });
		Say.that({ var h = new KeptNNum(Till.nocents); var z = h.raw(); z; });
		Say.that({ var h = new KeptNNum(Till.i); var z = h.raw(); z; });
		Say.that({ var h = new HoldNNum(); h[1] = Till.cents; HoldNNum.log; });
		Say.that({ var h = new HoldNNum(); h[1] = Till.nocents; HoldNNum.log; });
		Say.that({ var h = new HoldNNum(); h[1] = Till.i; HoldNNum.log; });
		Say.that({ var h = new HoldNNum(); h.prop = Till.cents; HoldNNum.log; });
		Say.that({ var h = new HoldNNum(); h.prop = Till.nocents; HoldNNum.log; });
		Say.that({ var h = new HoldNNum(); h.prop = Till.i; HoldNNum.log; });
		Say.that({ HoldNNum.all = Till.cents; HoldNNum.log; });
		Say.that({ HoldNNum.all = Till.nocents; HoldNNum.log; });
		Say.that({ HoldNNum.all = Till.i; HoldNNum.log; });
	}
}

interface TakerNNum { function put(v:Null<Float>):Void; function give():Null<Float>; }
enum HasNNum { One(v:Null<Float>); Two(i:Int, v:Null<Float>); }
class AtNNum implements TakerNNum {
	public static var shared:Null<Float>;
	public static var list:Array<Null<Float>>;
	public var many:Array<Null<Float>>;
	public var own:Null<Float>;
	public var log:String = "";
	public var set(default, set):Null<Float>;
	public function new(v:Null<Float>) own = v;
	function set_set(z:Null<Float>):Null<Float> { log += z; return z; }
	public function put(v:Null<Float>):Void own = v;
	public function give():Null<Float> return own;
	public static function take(z:Null<Float>):String return "" + z;
	public static function maybe(?z:Null<Float>):String return "" + z;
	public static function second(i:Int, z:Null<Float>):String return i + "" + z;
	public static function rest(...l:Null<Float>):String return [for (z in l) "" + z].join(",");
}
class SubNNum extends AtNNum {
	public function new(v:Null<Float>) super(v);
	public function pass(v:Null<Float>):Void super.put(v);
}
class OverNNum extends AtNNum { public function new(v:Null<Float>, i:Int) { super(v); } }
abstract HoldNNum(Int) {
	public static var log:String = "";
	public static var all(default, set):Null<Float>;
	static function set_all(z:Null<Float>):Null<Float> { log = "" + z; return z; }
	public var prop(never, set):Null<Float>;
	function set_prop(z:Null<Float>):Null<Float> { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Null<Float>):String return "" + z;
	public function two(i:Int, z:Null<Float>):String return i + "" + z;
	public function through(z:Null<Float>):String return take(z);
	@:arrayAccess function put(i:Int, z:Null<Float>):Null<Float> { log = "" + z; return z; }
}
abstract KeptNNum(Null<Float>) { public function new(v:Null<Float>) this = v; public function raw():Null<Float> return this; }
class ExtNNum { static function ext(i:Int, z:Null<Float>):String return i + "" + z; public static function call(z:Null<Float>):String return ext(1, z); }
