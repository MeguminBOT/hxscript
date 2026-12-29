package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a `Float` is declared. */
class Numbers {
	public static function variables():Void {
		Say.that({ var z:Float = Till.cents; z; });
		Say.that({ var z:Float = Till.nocents; z; });
		Say.that({ var z:Float = Till.i; z; });
		Say.that({ var z:Float = 0.25; z = Till.cents; z; });
		Say.that({ var z:Float = 0.25; z = Till.nocents; z; });
		Say.that({ var z:Float = 0.25; z = Till.i; z; });
		Say.that({ var z = (Till.cents : Float); z; });
		Say.that({ var z = (Till.nocents : Float); z; });
		Say.that({ var z = (Till.i : Float); z; });
		Say.that({ var z:Float = { var q = Till.cents; q; }; z; });
		Say.that({ var z:Float = { var q = Till.nocents; q; }; z; });
		Say.that({ var z:Float = { var q = Till.i; q; }; z; });
		Say.that({ var q:Null<Float> = null; var z:Null<Float> = q ?? Till.i; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.cents; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.nocents; z; });
		Say.that({ var z:Null<Float> = null; z ??= Till.i; z; });
		Say.that({ var z:Float = (Till.cents); z; });
		Say.that({ var z:Float = (Till.nocents); z; });
		Say.that({ var z:Float = (Till.i); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Float = Till.yes ? Till.cents : 0.25; z; });
		Say.that({ var z:Float = Till.yes ? Till.nocents : 0.25; z; });
		Say.that({ var z:Float = Till.yes ? Till.i : 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) Till.cents; else 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) Till.nocents; else 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) Till.i; else 0.25; z; });
		Say.that({ var z:Float = { 1; Till.cents; }; z; });
		Say.that({ var z:Float = { 1; Till.nocents; }; z; });
		Say.that({ var z:Float = { 1; Till.i; }; z; });
		Say.that({ var z:Float = switch (1) { case 1: Till.cents; case _: 0.25; }; z; });
		Say.that({ var z:Float = switch (1) { case 1: Till.nocents; case _: 0.25; }; z; });
		Say.that({ var z:Float = switch (1) { case 1: Till.i; case _: 0.25; }; z; });
		Say.that({ var z:Float = try Till.cents catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Float = try Till.nocents catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Float = try Till.i catch (e:Dynamic) 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) { switch (1) { case 1: try { Till.cents; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) { switch (1) { case 1: try { Till.nocents; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Float = if (Till.yes) { switch (1) { case 1: try { Till.i; } catch (e:Dynamic) 0.25; case _: 0.25; } } else 0.25; z; });
		Say.that({ var z:Float = try { throw "x"; } catch (e:Dynamic) Till.cents; z; });
		Say.that({ var z:Float = try { throw "x"; } catch (e:Dynamic) Till.nocents; z; });
		Say.that({ var z:Float = try { throw "x"; } catch (e:Dynamic) Till.i; z; });
	}

	public static function arguments():Void {
		Say.that(AtNum.take(Till.cents));
		Say.that(AtNum.take(Till.nocents));
		Say.that(AtNum.take(Till.i));
		Say.that(AtNum.maybe(Till.cents));
		Say.that(AtNum.maybe(Till.nocents));
		Say.that(AtNum.maybe(Till.i));
		Say.that(AtNum.second(1, Till.cents));
		Say.that(AtNum.second(1, Till.nocents));
		Say.that(AtNum.second(1, Till.i));
		Say.that(AtNum.rest(Till.cents));
		Say.that(AtNum.rest(Till.nocents));
		Say.that(AtNum.rest(Till.i));
		Say.that({ var f = (z:Float) -> "" + z; f(Till.cents); });
		Say.that({ var f = (z:Float) -> "" + z; f(Till.nocents); });
		Say.that({ var f = (z:Float) -> "" + z; f(Till.i); });
		Say.that({ function f(z:Float):String return "" + z; f(Till.cents); });
		Say.that({ function f(z:Float):String return "" + z; f(Till.nocents); });
		Say.that({ function f(z:Float):String return "" + z; f(Till.i); });
		Say.that({ var f = AtNum.take.bind(Till.cents); f(); });
		Say.that({ var f = AtNum.take.bind(Till.nocents); f(); });
		Say.that({ var f = AtNum.take.bind(Till.i); f(); });
		Say.that(ExtNum.call(Till.cents));
		Say.that(ExtNum.call(Till.nocents));
		Say.that(ExtNum.call(Till.i));
		Say.that({ var o:{f:Float->String} = {f: AtNum.take}; o.f(Till.cents); });
		Say.that({ var o:{f:Float->String} = {f: AtNum.take}; o.f(Till.nocents); });
		Say.that({ var o:{f:Float->String} = {f: AtNum.take}; o.f(Till.i); });
		Say.that({ var f = AtNum.take; f(Till.cents); });
		Say.that({ var f = AtNum.take; f(Till.nocents); });
		Say.that({ var f = AtNum.take; f(Till.i); });
		Say.that({ var f:Float->String = AtNum.take; f(Till.cents); });
		Say.that({ var f:Float->String = AtNum.take; f(Till.nocents); });
		Say.that({ var f:Float->String = AtNum.take; f(Till.i); });
		Say.that({ var l = [AtNum.take]; l[0](Till.cents); });
		Say.that({ var l = [AtNum.take]; l[0](Till.nocents); });
		Say.that({ var l = [AtNum.take]; l[0](Till.i); });
		Say.that({ var z = Till.same(0.25, Till.cents); z; });
		Say.that({ var z = Till.same(0.25, Till.nocents); z; });
		Say.that({ var z = Till.same(0.25, Till.i); z; });
	}

	public static function results():Void {
		Say.that({ function f():Float return Till.cents; var z = f(); z; });
		Say.that({ function f():Float return Till.nocents; var z = f(); z; });
		Say.that({ function f():Float return Till.i; var z = f(); z; });
		Say.that({ var f:Void->Float = () -> (Till.cents : Float); var z = f(); z; });
		Say.that({ var f:Void->Float = () -> (Till.nocents : Float); var z = f(); z; });
		Say.that({ var f:Void->Float = () -> (Till.i : Float); var z = f(); z; });
		Say.that({ function f(q:Int):Float { if (q == 1) return Till.cents; return 0.25; } var z = f(1); z; });
		Say.that({ function f(q:Int):Float { if (q == 1) return Till.nocents; return 0.25; } var z = f(1); z; });
		Say.that({ function f(q:Int):Float { if (q == 1) return Till.i; return 0.25; } var z = f(1); z; });
		Say.that({ function f():Float { for (i in 0...3) if (i == 1) return Till.cents; return 0.25; } var z = f(); z; });
		Say.that({ function f():Float { for (i in 0...3) if (i == 1) return Till.nocents; return 0.25; } var z = f(); z; });
		Say.that({ function f():Float { for (i in 0...3) if (i == 1) return Till.i; return 0.25; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtNum(Till.cents).own; z; });
		Say.that({ var z = new AtNum(Till.nocents).own; z; });
		Say.that({ var z = new AtNum(Till.i).own; z; });
		Say.that({ var o = new AtNum(0.25); o.own = Till.cents; var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.own = Till.nocents; var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.own = Till.i; var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.put(Till.cents); var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.put(Till.nocents); var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.put(Till.i); var z = o.own; z; });
		Say.that({ var o = new AtNum(0.25); o.set = Till.cents; o.log; });
		Say.that({ var o = new AtNum(0.25); o.set = Till.nocents; o.log; });
		Say.that({ var o = new AtNum(0.25); o.set = Till.i; o.log; });
		Say.that({ AtNum.shared = Till.cents; var z = AtNum.shared; z; });
		Say.that({ AtNum.shared = Till.nocents; var z = AtNum.shared; z; });
		Say.that({ AtNum.shared = Till.i; var z = AtNum.shared; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.held = Till.cents; var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.held = Till.nocents; var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.held = Till.i; var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.put(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.put(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(0.25); p.put(Till.i); var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<Float>(Till.i); var z = p.held; z; });
		Say.that({ AtNum.list = [Till.cents]; var z = AtNum.list[0]; z; });
		Say.that({ AtNum.list = [Till.nocents]; var z = AtNum.list[0]; z; });
		Say.that({ AtNum.list = [Till.i]; var z = AtNum.list[0]; z; });
		Say.that({ var o = new AtNum(0.25); o.many = [Till.cents]; o.many.push(Till.cents); var z = o.many[1]; z; });
		Say.that({ var o = new AtNum(0.25); o.many = [Till.nocents]; o.many.push(Till.nocents); var z = o.many[1]; z; });
		Say.that({ var o = new AtNum(0.25); o.many = [Till.i]; o.many.push(Till.i); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerNum = new AtNum(0.25); t.put(Till.cents); var z = t.give(); z; });
		Say.that({ var t:TakerNum = new AtNum(0.25); t.put(Till.nocents); var z = t.give(); z; });
		Say.that({ var t:TakerNum = new AtNum(0.25); t.put(Till.i); var z = t.give(); z; });
		Say.that({ var t = new SubNum(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNum(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubNum(Till.i); var z = t.own; z; });
		Say.that({ var t = new SubNum(0.25); t.pass(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNum(0.25); t.pass(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubNum(0.25); t.pass(Till.i); var z = t.own; z; });
		Say.that({ var h = new HoldNum(); h.take(Till.cents); });
		Say.that({ var h = new HoldNum(); h.take(Till.nocents); });
		Say.that({ var h = new HoldNum(); h.take(Till.i); });
		Say.that({ var h = new HoldNum(); h.two(1, Till.cents); });
		Say.that({ var h = new HoldNum(); h.two(1, Till.nocents); });
		Say.that({ var h = new HoldNum(); h.two(1, Till.i); });
		Say.that({ var h = new HoldNum(); h.through(Till.cents); });
		Say.that({ var h = new HoldNum(); h.through(Till.nocents); });
		Say.that({ var h = new HoldNum(); h.through(Till.i); });
		Say.that({ var t = new OverNum(Till.cents, 1); var z = t.own; z; });
		Say.that({ var t = new OverNum(Till.nocents, 1); var z = t.own; z; });
		Say.that({ var t = new OverNum(Till.i, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Float} = {v: Till.cents}; var z = o.v; z; });
		Say.that({ var o:{v:Float} = {v: Till.nocents}; var z = o.v; z; });
		Say.that({ var o:{v:Float} = {v: Till.i}; var z = o.v; z; });
		Say.that({ var o:{v:Float} = {v: 0.25}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{v:Float} = {v: 0.25}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{v:Float} = {v: 0.25}; o.v = Till.i; var z = o.v; z; });
		Say.that({ var o:{?v:Float} = {}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{?v:Float} = {}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{?v:Float} = {}; o.v = Till.i; var z = o.v; z; });
		Say.that({ var o:{a:{v:Float}} = {a: {v: Till.cents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Float}} = {a: {v: Till.nocents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Float}} = {a: {v: Till.i}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Float}> = [{v: Till.cents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Float}> = [{v: Till.nocents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Float}> = [{v: Till.i}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Float> = [Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [Till.i]; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l[0] = Till.i; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.push(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.push(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.push(Till.i); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.insert(0, Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.insert(0, Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = []; l.insert(0, Till.i); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [for (i in 0...1) Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [for (i in 0...1) Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [for (i in 0...1) Till.i]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Float>> = [[Till.cents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Float>> = [[Till.nocents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Float>> = [[Till.i]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l.unshift(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l.unshift(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Float> = [0.25]; l.unshift(Till.i); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Float>(1); l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Float>(1); l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Float>(1); l[0] = Till.i; var z = l[0]; z; });
		Say.that({ var l = new List<Float>(); l.add(Till.cents); var z = l.first(); z; });
		Say.that({ var l = new List<Float>(); l.add(Till.nocents); var z = l.first(); z; });
		Say.that({ var l = new List<Float>(); l.add(Till.i); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Float> = [1 => Till.cents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = [1 => Till.nocents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = [1 => Till.i]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m[1] = Till.cents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m[1] = Till.nocents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m[1] = Till.i; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m.set(1, Till.cents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m.set(1, Till.nocents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Float> = new Map(); m.set(1, Till.i); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Float>> = [1 => [Till.cents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Float>> = [1 => [Till.nocents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Float>> = [1 => [Till.i]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasNum.One(Till.cents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNum.One(Till.nocents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNum.One(Till.i)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNum.Two(1, Till.cents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasNum.Two(1, Till.nocents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasNum.Two(1, Till.i)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasNum.One; switch (f(Till.cents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasNum.One; switch (f(Till.nocents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasNum.One; switch (f(Till.i)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptNum(Till.cents); var z = h.raw(); z; });
		Say.that({ var h = new KeptNum(Till.nocents); var z = h.raw(); z; });
		Say.that({ var h = new KeptNum(Till.i); var z = h.raw(); z; });
		Say.that({ var h = new HoldNum(); h[1] = Till.cents; HoldNum.log; });
		Say.that({ var h = new HoldNum(); h[1] = Till.nocents; HoldNum.log; });
		Say.that({ var h = new HoldNum(); h[1] = Till.i; HoldNum.log; });
		Say.that({ var h = new HoldNum(); h.prop = Till.cents; HoldNum.log; });
		Say.that({ var h = new HoldNum(); h.prop = Till.nocents; HoldNum.log; });
		Say.that({ var h = new HoldNum(); h.prop = Till.i; HoldNum.log; });
		Say.that({ HoldNum.all = Till.cents; HoldNum.log; });
		Say.that({ HoldNum.all = Till.nocents; HoldNum.log; });
		Say.that({ HoldNum.all = Till.i; HoldNum.log; });
	}
}

interface TakerNum { function put(v:Float):Void; function give():Float; }
enum HasNum { One(v:Float); Two(i:Int, v:Float); }
class AtNum implements TakerNum {
	public static var shared:Float;
	public static var list:Array<Float>;
	public var many:Array<Float>;
	public var own:Float;
	public var log:String = "";
	public var set(default, set):Float;
	public function new(v:Float) own = v;
	function set_set(z:Float):Float { log += z; return z; }
	public function put(v:Float):Void own = v;
	public function give():Float return own;
	public static function take(z:Float):String return "" + z;
	public static function maybe(?z:Float):String return "" + z;
	public static function second(i:Int, z:Float):String return i + "" + z;
	public static function rest(...l:Float):String return [for (z in l) "" + z].join(",");
}
class SubNum extends AtNum {
	public function new(v:Float) super(v);
	public function pass(v:Float):Void super.put(v);
}
class OverNum extends AtNum { public function new(v:Float, i:Int) { super(v); } }
abstract HoldNum(Int) {
	public static var log:String = "";
	public static var all(default, set):Float;
	static function set_all(z:Float):Float { log = "" + z; return z; }
	public var prop(never, set):Float;
	function set_prop(z:Float):Float { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Float):String return "" + z;
	public function two(i:Int, z:Float):String return i + "" + z;
	public function through(z:Float):String return take(z);
	@:arrayAccess function put(i:Int, z:Float):Float { log = "" + z; return z; }
}
abstract KeptNum(Float) { public function new(v:Float) this = v; public function raw():Float return this; }
class ExtNum { static function ext(i:Int, z:Float):String return i + "" + z; public static function call(z:Float):String return ext(1, z); }
