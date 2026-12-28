package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a text or null is declared. */
class MaybeTexts {
	public static function variables():Void {
		Say.that({ var z:Null<String> = Till.cents; z; });
		Say.that({ var z:Null<String> = Till.nocents; z; });
		Say.that({ var z:Null<String> = "-"; z = Till.cents; z; });
		Say.that({ var z:Null<String> = "-"; z = Till.nocents; z; });
		Say.that({ var z = (Till.cents : Null<String>); z; });
		Say.that({ var z = (Till.nocents : Null<String>); z; });
		Say.that({ var z:Null<String> = { var q = Till.cents; q; }; z; });
		Say.that({ var z:Null<String> = { var q = Till.nocents; q; }; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.cents; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.nocents; z; });
		Say.that({ var z:Null<String> = (Till.cents); z; });
		Say.that({ var z:Null<String> = (Till.nocents); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Null<String> = Till.yes ? Till.cents : "-"; z; });
		Say.that({ var z:Null<String> = Till.yes ? Till.nocents : "-"; z; });
		Say.that({ var z:Null<String> = if (Till.yes) Till.cents; else "-"; z; });
		Say.that({ var z:Null<String> = if (Till.yes) Till.nocents; else "-"; z; });
		Say.that({ var z:Null<String> = { 1; Till.cents; }; z; });
		Say.that({ var z:Null<String> = { 1; Till.nocents; }; z; });
		Say.that({ var z:Null<String> = switch (1) { case 1: Till.cents; case _: "-"; }; z; });
		Say.that({ var z:Null<String> = switch (1) { case 1: Till.nocents; case _: "-"; }; z; });
		Say.that({ var z:Null<String> = try Till.cents catch (e:Dynamic) "-"; z; });
		Say.that({ var z:Null<String> = try Till.nocents catch (e:Dynamic) "-"; z; });
		Say.that({ var z:Null<String> = if (Till.yes) { switch (1) { case 1: try { Till.cents; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:Null<String> = if (Till.yes) { switch (1) { case 1: try { Till.nocents; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:Null<String> = try { throw "x"; } catch (e:Dynamic) Till.cents; z; });
		Say.that({ var z:Null<String> = try { throw "x"; } catch (e:Dynamic) Till.nocents; z; });
	}

	public static function arguments():Void {
		Say.that(AtNTxt.take(Till.cents));
		Say.that(AtNTxt.take(Till.nocents));
		Say.that(AtNTxt.maybe(Till.cents));
		Say.that(AtNTxt.maybe(Till.nocents));
		Say.that(AtNTxt.second(1, Till.cents));
		Say.that(AtNTxt.second(1, Till.nocents));
		Say.that(AtNTxt.rest(Till.cents));
		Say.that(AtNTxt.rest(Till.nocents));
		Say.that({ var f = (z:Null<String>) -> "" + z; f(Till.cents); });
		Say.that({ var f = (z:Null<String>) -> "" + z; f(Till.nocents); });
		Say.that({ function f(z:Null<String>):String return "" + z; f(Till.cents); });
		Say.that({ function f(z:Null<String>):String return "" + z; f(Till.nocents); });
		Say.that({ var f = AtNTxt.take.bind(Till.cents); f(); });
		Say.that({ var f = AtNTxt.take.bind(Till.nocents); f(); });
		Say.that(ExtNTxt.call(Till.cents));
		Say.that(ExtNTxt.call(Till.nocents));
		Say.that({ var o:{f:Null<String>->String} = {f: AtNTxt.take}; o.f(Till.cents); });
		Say.that({ var o:{f:Null<String>->String} = {f: AtNTxt.take}; o.f(Till.nocents); });
		Say.that({ var f = AtNTxt.take; f(Till.cents); });
		Say.that({ var f = AtNTxt.take; f(Till.nocents); });
		Say.that({ var f:Null<String>->String = AtNTxt.take; f(Till.cents); });
		Say.that({ var f:Null<String>->String = AtNTxt.take; f(Till.nocents); });
		Say.that({ var l = [AtNTxt.take]; l[0](Till.cents); });
		Say.that({ var l = [AtNTxt.take]; l[0](Till.nocents); });
		Say.that({ var z = Till.same("-", Till.cents); z; });
		Say.that({ var z = Till.same("-", Till.nocents); z; });
	}

	public static function results():Void {
		Say.that({ function f():Null<String> return Till.cents; var z = f(); z; });
		Say.that({ function f():Null<String> return Till.nocents; var z = f(); z; });
		Say.that({ var f:Void->Null<String> = () -> (Till.cents : Null<String>); var z = f(); z; });
		Say.that({ var f:Void->Null<String> = () -> (Till.nocents : Null<String>); var z = f(); z; });
		Say.that({ function f(q:Int):Null<String> { if (q == 1) return Till.cents; return "-"; } var z = f(1); z; });
		Say.that({ function f(q:Int):Null<String> { if (q == 1) return Till.nocents; return "-"; } var z = f(1); z; });
		Say.that({ function f():Null<String> { for (i in 0...3) if (i == 1) return Till.cents; return "-"; } var z = f(); z; });
		Say.that({ function f():Null<String> { for (i in 0...3) if (i == 1) return Till.nocents; return "-"; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtNTxt(Till.cents).own; z; });
		Say.that({ var z = new AtNTxt(Till.nocents).own; z; });
		Say.that({ var o = new AtNTxt("-"); o.own = Till.cents; var z = o.own; z; });
		Say.that({ var o = new AtNTxt("-"); o.own = Till.nocents; var z = o.own; z; });
		Say.that({ var o = new AtNTxt("-"); o.put(Till.cents); var z = o.own; z; });
		Say.that({ var o = new AtNTxt("-"); o.put(Till.nocents); var z = o.own; z; });
		Say.that({ var o = new AtNTxt("-"); o.set = Till.cents; o.log; });
		Say.that({ var o = new AtNTxt("-"); o.set = Till.nocents; o.log; });
		Say.that({ AtNTxt.shared = Till.cents; var z = AtNTxt.shared; z; });
		Say.that({ AtNTxt.shared = Till.nocents; var z = AtNTxt.shared; z; });
		Say.that({ var p = new Purse<Null<String>>("-"); p.held = Till.cents; var z = p.held; z; });
		Say.that({ var p = new Purse<Null<String>>("-"); p.held = Till.nocents; var z = p.held; z; });
		Say.that({ var p = new Purse<Null<String>>("-"); p.put(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<String>>("-"); p.put(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<String>>(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<Null<String>>(Till.nocents); var z = p.held; z; });
		Say.that({ AtNTxt.list = [Till.cents]; var z = AtNTxt.list[0]; z; });
		Say.that({ AtNTxt.list = [Till.nocents]; var z = AtNTxt.list[0]; z; });
		Say.that({ var o = new AtNTxt("-"); o.many = [Till.cents]; o.many.push(Till.cents); var z = o.many[1]; z; });
		Say.that({ var o = new AtNTxt("-"); o.many = [Till.nocents]; o.many.push(Till.nocents); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerNTxt = new AtNTxt("-"); t.put(Till.cents); var z = t.give(); z; });
		Say.that({ var t:TakerNTxt = new AtNTxt("-"); t.put(Till.nocents); var z = t.give(); z; });
		Say.that({ var t = new SubNTxt(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNTxt(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubNTxt("-"); t.pass(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubNTxt("-"); t.pass(Till.nocents); var z = t.own; z; });
		Say.that({ var h = new HoldNTxt(); h.take(Till.cents); });
		Say.that({ var h = new HoldNTxt(); h.take(Till.nocents); });
		Say.that({ var h = new HoldNTxt(); h.two(1, Till.cents); });
		Say.that({ var h = new HoldNTxt(); h.two(1, Till.nocents); });
		Say.that({ var h = new HoldNTxt(); h.through(Till.cents); });
		Say.that({ var h = new HoldNTxt(); h.through(Till.nocents); });
		Say.that({ var t = new OverNTxt(Till.cents, 1); var z = t.own; z; });
		Say.that({ var t = new OverNTxt(Till.nocents, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Null<String>} = {v: Till.cents}; var z = o.v; z; });
		Say.that({ var o:{v:Null<String>} = {v: Till.nocents}; var z = o.v; z; });
		Say.that({ var o:{v:Null<String>} = {v: "-"}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{v:Null<String>} = {v: "-"}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{?v:Null<String>} = {}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{?v:Null<String>} = {}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{a:{v:Null<String>}} = {a: {v: Till.cents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Null<String>}} = {a: {v: Till.nocents}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Null<String>}> = [{v: Till.cents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Null<String>}> = [{v: Till.nocents}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Null<String>> = [Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = [Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = ["-"]; l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = ["-"]; l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = []; l.push(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = []; l.push(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = []; l.insert(0, Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = []; l.insert(0, Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = [for (i in 0...1) Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = [for (i in 0...1) Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Null<String>>> = [[Till.cents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Null<String>>> = [[Till.nocents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Null<String>> = ["-"]; l.unshift(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<Null<String>> = ["-"]; l.unshift(Till.nocents); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Null<String>>(1); l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Null<String>>(1); l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l = new List<Null<String>>(); l.add(Till.cents); var z = l.first(); z; });
		Say.that({ var l = new List<Null<String>>(); l.add(Till.nocents); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Null<String>> = [1 => Till.cents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<String>> = [1 => Till.nocents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<String>> = new Map(); m[1] = Till.cents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<String>> = new Map(); m[1] = Till.nocents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Null<String>> = new Map(); m.set(1, Till.cents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Null<String>> = new Map(); m.set(1, Till.nocents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Null<String>>> = [1 => [Till.cents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Null<String>>> = [1 => [Till.nocents]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasNTxt.One(Till.cents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNTxt.One(Till.nocents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasNTxt.Two(1, Till.cents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasNTxt.Two(1, Till.nocents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasNTxt.One; switch (f(Till.cents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasNTxt.One; switch (f(Till.nocents)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptNTxt(Till.cents); var z = h.raw(); z; });
		Say.that({ var h = new KeptNTxt(Till.nocents); var z = h.raw(); z; });
		Say.that({ var h = new HoldNTxt(); h[1] = Till.cents; HoldNTxt.log; });
		Say.that({ var h = new HoldNTxt(); h[1] = Till.nocents; HoldNTxt.log; });
		Say.that({ var h = new HoldNTxt(); h.prop = Till.cents; HoldNTxt.log; });
		Say.that({ var h = new HoldNTxt(); h.prop = Till.nocents; HoldNTxt.log; });
		Say.that({ HoldNTxt.all = Till.cents; HoldNTxt.log; });
		Say.that({ HoldNTxt.all = Till.nocents; HoldNTxt.log; });
	}
}

interface TakerNTxt { function put(v:Null<String>):Void; function give():Null<String>; }
enum HasNTxt { One(v:Null<String>); Two(i:Int, v:Null<String>); }
class AtNTxt implements TakerNTxt {
	public static var shared:Null<String>;
	public static var list:Array<Null<String>>;
	public var many:Array<Null<String>>;
	public var own:Null<String>;
	public var log:String = "";
	public var set(default, set):Null<String>;
	public function new(v:Null<String>) own = v;
	function set_set(z:Null<String>):Null<String> { log += z; return z; }
	public function put(v:Null<String>):Void own = v;
	public function give():Null<String> return own;
	public static function take(z:Null<String>):String return "" + z;
	public static function maybe(?z:Null<String>):String return "" + z;
	public static function second(i:Int, z:Null<String>):String return i + "" + z;
	public static function rest(...l:Null<String>):String return [for (z in l) "" + z].join(",");
}
class SubNTxt extends AtNTxt {
	public function new(v:Null<String>) super(v);
	public function pass(v:Null<String>):Void super.put(v);
}
class OverNTxt extends AtNTxt { public function new(v:Null<String>, i:Int) { super(v); } }
abstract HoldNTxt(Int) {
	public static var log:String = "";
	public static var all(default, set):Null<String>;
	static function set_all(z:Null<String>):Null<String> { log = "" + z; return z; }
	public var prop(never, set):Null<String>;
	function set_prop(z:Null<String>):Null<String> { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Null<String>):String return "" + z;
	public function two(i:Int, z:Null<String>):String return i + "" + z;
	public function through(z:Null<String>):String return take(z);
	@:arrayAccess function put(i:Int, z:Null<String>):Null<String> { log = "" + z; return z; }
}
abstract KeptNTxt(Null<String>) { public function new(v:Null<String>) this = v; public function raw():Null<String> return this; }
class ExtNTxt { static function ext(i:Int, z:Null<String>):String return i + "" + z; public static function call(z:Null<String>):String return ext(1, z); }
