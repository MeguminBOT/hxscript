package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a `Bool` is declared. */
class Truths {
	public static function variables():Void {
		Say.that({ var z:Bool = Till.flag; z; });
		Say.that({ var z:Bool = Till.noflag; z; });
		Say.that({ var z:Bool = false; z = Till.flag; z; });
		Say.that({ var z:Bool = false; z = Till.noflag; z; });
		Say.that({ var z = (Till.flag : Bool); z; });
		Say.that({ var z = (Till.noflag : Bool); z; });
		Say.that({ var z:Bool = { var q = Till.flag; q; }; z; });
		Say.that({ var z:Bool = { var q = Till.noflag; q; }; z; });
		Say.that({ var z:Null<Bool> = null; z ??= Till.flag; z; });
		Say.that({ var z:Null<Bool> = null; z ??= Till.noflag; z; });
		Say.that({ var z:Bool = (Till.flag); z; });
		Say.that({ var z:Bool = (Till.noflag); z; });
	}

	public static function branches():Void {
		Say.that({ var z:Bool = Till.yes ? Till.flag : false; z; });
		Say.that({ var z:Bool = Till.yes ? Till.noflag : false; z; });
		Say.that({ var z:Bool = if (Till.yes) Till.flag; else false; z; });
		Say.that({ var z:Bool = if (Till.yes) Till.noflag; else false; z; });
		Say.that({ var z:Bool = { 1; Till.flag; }; z; });
		Say.that({ var z:Bool = { 1; Till.noflag; }; z; });
		Say.that({ var z:Bool = switch (1) { case 1: Till.flag; case _: false; }; z; });
		Say.that({ var z:Bool = switch (1) { case 1: Till.noflag; case _: false; }; z; });
		Say.that({ var z:Bool = try Till.flag catch (e:Dynamic) false; z; });
		Say.that({ var z:Bool = try Till.noflag catch (e:Dynamic) false; z; });
		Say.that({ var z:Bool = if (Till.yes) { switch (1) { case 1: try { Till.flag; } catch (e:Dynamic) false; case _: false; } } else false; z; });
		Say.that({ var z:Bool = if (Till.yes) { switch (1) { case 1: try { Till.noflag; } catch (e:Dynamic) false; case _: false; } } else false; z; });
		Say.that({ var z:Bool = try { throw "x"; } catch (e:Dynamic) Till.flag; z; });
		Say.that({ var z:Bool = try { throw "x"; } catch (e:Dynamic) Till.noflag; z; });
	}

	public static function arguments():Void {
		Say.that(AtYes.take(Till.flag));
		Say.that(AtYes.take(Till.noflag));
		Say.that(AtYes.maybe(Till.flag));
		Say.that(AtYes.maybe(Till.noflag));
		Say.that(AtYes.second(1, Till.flag));
		Say.that(AtYes.second(1, Till.noflag));
		Say.that(AtYes.rest(Till.flag));
		Say.that(AtYes.rest(Till.noflag));
		Say.that({ var f = (z:Bool) -> "" + z; f(Till.flag); });
		Say.that({ var f = (z:Bool) -> "" + z; f(Till.noflag); });
		Say.that({ function f(z:Bool):String return "" + z; f(Till.flag); });
		Say.that({ function f(z:Bool):String return "" + z; f(Till.noflag); });
		Say.that({ var f = AtYes.take.bind(Till.flag); f(); });
		Say.that({ var f = AtYes.take.bind(Till.noflag); f(); });
		Say.that(ExtYes.call(Till.flag));
		Say.that(ExtYes.call(Till.noflag));
		Say.that({ var o:{f:Bool->String} = {f: AtYes.take}; o.f(Till.flag); });
		Say.that({ var o:{f:Bool->String} = {f: AtYes.take}; o.f(Till.noflag); });
		Say.that({ var f = AtYes.take; f(Till.flag); });
		Say.that({ var f = AtYes.take; f(Till.noflag); });
		Say.that({ var f:Bool->String = AtYes.take; f(Till.flag); });
		Say.that({ var f:Bool->String = AtYes.take; f(Till.noflag); });
		Say.that({ var l = [AtYes.take]; l[0](Till.flag); });
		Say.that({ var l = [AtYes.take]; l[0](Till.noflag); });
		Say.that({ var z = Till.same(false, Till.flag); z; });
		Say.that({ var z = Till.same(false, Till.noflag); z; });
	}

	public static function results():Void {
		Say.that({ function f():Bool return Till.flag; var z = f(); z; });
		Say.that({ function f():Bool return Till.noflag; var z = f(); z; });
		Say.that({ var f:Void->Bool = () -> (Till.flag : Bool); var z = f(); z; });
		Say.that({ var f:Void->Bool = () -> (Till.noflag : Bool); var z = f(); z; });
		Say.that({ function f(q:Int):Bool { if (q == 1) return Till.flag; return false; } var z = f(1); z; });
		Say.that({ function f(q:Int):Bool { if (q == 1) return Till.noflag; return false; } var z = f(1); z; });
		Say.that({ function f():Bool { for (i in 0...3) if (i == 1) return Till.flag; return false; } var z = f(); z; });
		Say.that({ function f():Bool { for (i in 0...3) if (i == 1) return Till.noflag; return false; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtYes(Till.flag).own; z; });
		Say.that({ var z = new AtYes(Till.noflag).own; z; });
		Say.that({ var o = new AtYes(false); o.own = Till.flag; var z = o.own; z; });
		Say.that({ var o = new AtYes(false); o.own = Till.noflag; var z = o.own; z; });
		Say.that({ var o = new AtYes(false); o.put(Till.flag); var z = o.own; z; });
		Say.that({ var o = new AtYes(false); o.put(Till.noflag); var z = o.own; z; });
		Say.that({ var o = new AtYes(false); o.set = Till.flag; o.log; });
		Say.that({ var o = new AtYes(false); o.set = Till.noflag; o.log; });
		Say.that({ AtYes.shared = Till.flag; var z = AtYes.shared; z; });
		Say.that({ AtYes.shared = Till.noflag; var z = AtYes.shared; z; });
		Say.that({ var p = new Purse<Bool>(false); p.held = Till.flag; var z = p.held; z; });
		Say.that({ var p = new Purse<Bool>(false); p.held = Till.noflag; var z = p.held; z; });
		Say.that({ var p = new Purse<Bool>(false); p.put(Till.flag); var z = p.held; z; });
		Say.that({ var p = new Purse<Bool>(false); p.put(Till.noflag); var z = p.held; z; });
		Say.that({ var p = new Purse<Bool>(Till.flag); var z = p.held; z; });
		Say.that({ var p = new Purse<Bool>(Till.noflag); var z = p.held; z; });
		Say.that({ AtYes.list = [Till.flag]; var z = AtYes.list[0]; z; });
		Say.that({ AtYes.list = [Till.noflag]; var z = AtYes.list[0]; z; });
		Say.that({ var o = new AtYes(false); o.many = [Till.flag]; o.many.push(Till.flag); var z = o.many[1]; z; });
		Say.that({ var o = new AtYes(false); o.many = [Till.noflag]; o.many.push(Till.noflag); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerYes = new AtYes(false); t.put(Till.flag); var z = t.give(); z; });
		Say.that({ var t:TakerYes = new AtYes(false); t.put(Till.noflag); var z = t.give(); z; });
		Say.that({ var t = new SubYes(Till.flag); var z = t.own; z; });
		Say.that({ var t = new SubYes(Till.noflag); var z = t.own; z; });
		Say.that({ var t = new SubYes(false); t.pass(Till.flag); var z = t.own; z; });
		Say.that({ var t = new SubYes(false); t.pass(Till.noflag); var z = t.own; z; });
		Say.that({ var h = new HoldYes(); h.take(Till.flag); });
		Say.that({ var h = new HoldYes(); h.take(Till.noflag); });
		Say.that({ var h = new HoldYes(); h.two(1, Till.flag); });
		Say.that({ var h = new HoldYes(); h.two(1, Till.noflag); });
		Say.that({ var h = new HoldYes(); h.through(Till.flag); });
		Say.that({ var h = new HoldYes(); h.through(Till.noflag); });
		Say.that({ var t = new OverYes(Till.flag, 1); var z = t.own; z; });
		Say.that({ var t = new OverYes(Till.noflag, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Bool} = {v: Till.flag}; var z = o.v; z; });
		Say.that({ var o:{v:Bool} = {v: Till.noflag}; var z = o.v; z; });
		Say.that({ var o:{v:Bool} = {v: false}; o.v = Till.flag; var z = o.v; z; });
		Say.that({ var o:{v:Bool} = {v: false}; o.v = Till.noflag; var z = o.v; z; });
		Say.that({ var o:{?v:Bool} = {}; o.v = Till.flag; var z = o.v; z; });
		Say.that({ var o:{?v:Bool} = {}; o.v = Till.noflag; var z = o.v; z; });
		Say.that({ var o:{a:{v:Bool}} = {a: {v: Till.flag}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:Bool}} = {a: {v: Till.noflag}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:Bool}> = [{v: Till.flag}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:Bool}> = [{v: Till.noflag}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Bool> = [Till.flag]; var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [Till.noflag]; var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [false]; l[0] = Till.flag; var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [false]; l[0] = Till.noflag; var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = []; l.push(Till.flag); var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = []; l.push(Till.noflag); var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = []; l.insert(0, Till.flag); var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = []; l.insert(0, Till.noflag); var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [for (i in 0...1) Till.flag]; var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [for (i in 0...1) Till.noflag]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<Bool>> = [[Till.flag]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<Bool>> = [[Till.noflag]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Bool> = [false]; l.unshift(Till.flag); var z = l[0]; z; });
		Say.that({ var l:Array<Bool> = [false]; l.unshift(Till.noflag); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Bool>(1); l[0] = Till.flag; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<Bool>(1); l[0] = Till.noflag; var z = l[0]; z; });
		Say.that({ var l = new List<Bool>(); l.add(Till.flag); var z = l.first(); z; });
		Say.that({ var l = new List<Bool>(); l.add(Till.noflag); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Bool> = [1 => Till.flag]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Bool> = [1 => Till.noflag]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Bool> = new Map(); m[1] = Till.flag; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Bool> = new Map(); m[1] = Till.noflag; var z = m[1]; z; });
		Say.that({ var m:Map<Int, Bool> = new Map(); m.set(1, Till.flag); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Bool> = new Map(); m.set(1, Till.noflag); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<Bool>> = [1 => [Till.flag]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<Bool>> = [1 => [Till.noflag]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasYes.One(Till.flag)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasYes.One(Till.noflag)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasYes.Two(1, Till.flag)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasYes.Two(1, Till.noflag)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasYes.One; switch (f(Till.flag)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasYes.One; switch (f(Till.noflag)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptYes(Till.flag); var z = h.raw(); z; });
		Say.that({ var h = new KeptYes(Till.noflag); var z = h.raw(); z; });
		Say.that({ var h = new HoldYes(); h[1] = Till.flag; HoldYes.log; });
		Say.that({ var h = new HoldYes(); h[1] = Till.noflag; HoldYes.log; });
		Say.that({ var h = new HoldYes(); h.prop = Till.flag; HoldYes.log; });
		Say.that({ var h = new HoldYes(); h.prop = Till.noflag; HoldYes.log; });
		Say.that({ HoldYes.all = Till.flag; HoldYes.log; });
		Say.that({ HoldYes.all = Till.noflag; HoldYes.log; });
	}
}

interface TakerYes { function put(v:Bool):Void; function give():Bool; }
enum HasYes { One(v:Bool); Two(i:Int, v:Bool); }
class AtYes implements TakerYes {
	public static var shared:Bool;
	public static var list:Array<Bool>;
	public var many:Array<Bool>;
	public var own:Bool;
	public var log:String = "";
	public var set(default, set):Bool;
	public function new(v:Bool) own = v;
	function set_set(z:Bool):Bool { log += z; return z; }
	public function put(v:Bool):Void own = v;
	public function give():Bool return own;
	public static function take(z:Bool):String return "" + z;
	public static function maybe(?z:Bool):String return "" + z;
	public static function second(i:Int, z:Bool):String return i + "" + z;
	public static function rest(...l:Bool):String return [for (z in l) "" + z].join(",");
}
class SubYes extends AtYes {
	public function new(v:Bool) super(v);
	public function pass(v:Bool):Void super.put(v);
}
class OverYes extends AtYes { public function new(v:Bool, i:Int) { super(v); } }
abstract HoldYes(Int) {
	public static var log:String = "";
	public static var all(default, set):Bool;
	static function set_all(z:Bool):Bool { log = "" + z; return z; }
	public var prop(never, set):Bool;
	function set_prop(z:Bool):Bool { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:Bool):String return "" + z;
	public function two(i:Int, z:Bool):String return i + "" + z;
	public function through(z:Bool):String return take(z);
	@:arrayAccess function put(i:Int, z:Bool):Bool { log = "" + z; return z; }
}
abstract KeptYes(Bool) { public function new(v:Bool) this = v; public function raw():Bool return this; }
class ExtYes { static function ext(i:Int, z:Bool):String return i + "" + z; public static function call(z:Bool):String return ext(1, z); }
