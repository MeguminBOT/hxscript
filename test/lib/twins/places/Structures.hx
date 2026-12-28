package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a structure is declared. */
class Structures {
	public static function variables():Void {
		Say.that({ var z:{x:Int} = Till.shape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = Till.noshape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = {x: 0}; z = Till.shape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = {x: 0}; z = Till.noshape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z = (Till.shape : {x:Int}); (z == null ? "null" : "" + z.x); });
		Say.that({ var z = (Till.noshape : {x:Int}); (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = { var q = Till.shape; q; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = { var q = Till.noshape; q; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:Null<{x:Int}> = null; z ??= Till.shape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:Null<{x:Int}> = null; z ??= Till.noshape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = (Till.shape); (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = (Till.noshape); (z == null ? "null" : "" + z.x); });
	}

	public static function branches():Void {
		Say.that({ var z:{x:Int} = Till.yes ? Till.shape : {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = Till.yes ? Till.noshape : {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = if (Till.yes) Till.shape; else {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = if (Till.yes) Till.noshape; else {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = { 1; Till.shape; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = { 1; Till.noshape; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = switch (1) { case 1: Till.shape; case _: {x: 0}; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = switch (1) { case 1: Till.noshape; case _: {x: 0}; }; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = try Till.shape catch (e:Dynamic) {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = try Till.noshape catch (e:Dynamic) {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = if (Till.yes) { switch (1) { case 1: try { Till.shape; } catch (e:Dynamic) {x: 0}; case _: {x: 0}; } } else {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = if (Till.yes) { switch (1) { case 1: try { Till.noshape; } catch (e:Dynamic) {x: 0}; case _: {x: 0}; } } else {x: 0}; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = try { throw "x"; } catch (e:Dynamic) Till.shape; (z == null ? "null" : "" + z.x); });
		Say.that({ var z:{x:Int} = try { throw "x"; } catch (e:Dynamic) Till.noshape; (z == null ? "null" : "" + z.x); });
	}

	public static function arguments():Void {
		Say.that(AtStr.take(Till.shape));
		Say.that(AtStr.take(Till.noshape));
		Say.that(AtStr.maybe(Till.shape));
		Say.that(AtStr.maybe(Till.noshape));
		Say.that(AtStr.second(1, Till.shape));
		Say.that(AtStr.second(1, Till.noshape));
		Say.that(AtStr.rest(Till.shape));
		Say.that(AtStr.rest(Till.noshape));
		Say.that({ var f = (z:{x:Int}) -> "" + (z == null ? "null" : "" + z.x); f(Till.shape); });
		Say.that({ var f = (z:{x:Int}) -> "" + (z == null ? "null" : "" + z.x); f(Till.noshape); });
		Say.that({ function f(z:{x:Int}):String return "" + (z == null ? "null" : "" + z.x); f(Till.shape); });
		Say.that({ function f(z:{x:Int}):String return "" + (z == null ? "null" : "" + z.x); f(Till.noshape); });
		Say.that({ var f = AtStr.take.bind(Till.shape); f(); });
		Say.that({ var f = AtStr.take.bind(Till.noshape); f(); });
		Say.that(ExtStr.call(Till.shape));
		Say.that(ExtStr.call(Till.noshape));
		Say.that({ var o:{f:{x:Int}->String} = {f: AtStr.take}; o.f(Till.shape); });
		Say.that({ var o:{f:{x:Int}->String} = {f: AtStr.take}; o.f(Till.noshape); });
		Say.that({ var f = AtStr.take; f(Till.shape); });
		Say.that({ var f = AtStr.take; f(Till.noshape); });
		Say.that({ var f:{x:Int}->String = AtStr.take; f(Till.shape); });
		Say.that({ var f:{x:Int}->String = AtStr.take; f(Till.noshape); });
		Say.that({ var l = [AtStr.take]; l[0](Till.shape); });
		Say.that({ var l = [AtStr.take]; l[0](Till.noshape); });
		Say.that({ var z = Till.same({x: 0}, Till.shape); (z == null ? "null" : "" + z.x); });
		Say.that({ var z = Till.same({x: 0}, Till.noshape); (z == null ? "null" : "" + z.x); });
	}

	public static function results():Void {
		Say.that({ function f():{x:Int} return Till.shape; var z = f(); (z == null ? "null" : "" + z.x); });
		Say.that({ function f():{x:Int} return Till.noshape; var z = f(); (z == null ? "null" : "" + z.x); });
		Say.that({ var f:Void->{x:Int} = () -> (Till.shape : {x:Int}); var z = f(); (z == null ? "null" : "" + z.x); });
		Say.that({ var f:Void->{x:Int} = () -> (Till.noshape : {x:Int}); var z = f(); (z == null ? "null" : "" + z.x); });
		Say.that({ function f(q:Int):{x:Int} { if (q == 1) return Till.shape; return {x: 0}; } var z = f(1); (z == null ? "null" : "" + z.x); });
		Say.that({ function f(q:Int):{x:Int} { if (q == 1) return Till.noshape; return {x: 0}; } var z = f(1); (z == null ? "null" : "" + z.x); });
		Say.that({ function f():{x:Int} { for (i in 0...3) if (i == 1) return Till.shape; return {x: 0}; } var z = f(); (z == null ? "null" : "" + z.x); });
		Say.that({ function f():{x:Int} { for (i in 0...3) if (i == 1) return Till.noshape; return {x: 0}; } var z = f(); (z == null ? "null" : "" + z.x); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtStr(Till.shape).own; (z == null ? "null" : "" + z.x); });
		Say.that({ var z = new AtStr(Till.noshape).own; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.own = Till.shape; var z = o.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.own = Till.noshape; var z = o.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.put(Till.shape); var z = o.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.put(Till.noshape); var z = o.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.set = Till.shape; o.log; });
		Say.that({ var o = new AtStr({x: 0}); o.set = Till.noshape; o.log; });
		Say.that({ AtStr.shared = Till.shape; var z = AtStr.shared; (z == null ? "null" : "" + z.x); });
		Say.that({ AtStr.shared = Till.noshape; var z = AtStr.shared; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>({x: 0}); p.held = Till.shape; var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>({x: 0}); p.held = Till.noshape; var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>({x: 0}); p.put(Till.shape); var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>({x: 0}); p.put(Till.noshape); var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>(Till.shape); var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ var p = new Purse<{x:Int}>(Till.noshape); var z = p.held; (z == null ? "null" : "" + z.x); });
		Say.that({ AtStr.list = [Till.shape]; var z = AtStr.list[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ AtStr.list = [Till.noshape]; var z = AtStr.list[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.many = [Till.shape]; o.many.push(Till.shape); var z = o.many[1]; (z == null ? "null" : "" + z.x); });
		Say.that({ var o = new AtStr({x: 0}); o.many = [Till.noshape]; o.many.push(Till.noshape); var z = o.many[1]; (z == null ? "null" : "" + z.x); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerStr = new AtStr({x: 0}); t.put(Till.shape); var z = t.give(); (z == null ? "null" : "" + z.x); });
		Say.that({ var t:TakerStr = new AtStr({x: 0}); t.put(Till.noshape); var z = t.give(); (z == null ? "null" : "" + z.x); });
		Say.that({ var t = new SubStr(Till.shape); var z = t.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var t = new SubStr(Till.noshape); var z = t.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var t = new SubStr({x: 0}); t.pass(Till.shape); var z = t.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var t = new SubStr({x: 0}); t.pass(Till.noshape); var z = t.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var h = new HoldStr(); h.take(Till.shape); });
		Say.that({ var h = new HoldStr(); h.take(Till.noshape); });
		Say.that({ var h = new HoldStr(); h.two(1, Till.shape); });
		Say.that({ var h = new HoldStr(); h.two(1, Till.noshape); });
		Say.that({ var h = new HoldStr(); h.through(Till.shape); });
		Say.that({ var h = new HoldStr(); h.through(Till.noshape); });
		Say.that({ var t = new OverStr(Till.shape, 1); var z = t.own; (z == null ? "null" : "" + z.x); });
		Say.that({ var t = new OverStr(Till.noshape, 1); var z = t.own; (z == null ? "null" : "" + z.x); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:{x:Int}} = {v: Till.shape}; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{v:{x:Int}} = {v: Till.noshape}; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{v:{x:Int}} = {v: {x: 0}}; o.v = Till.shape; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{v:{x:Int}} = {v: {x: 0}}; o.v = Till.noshape; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{?v:{x:Int}} = {}; o.v = Till.shape; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{?v:{x:Int}} = {}; o.v = Till.noshape; var z = o.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{a:{v:{x:Int}}} = {a: {v: Till.shape}}; var z = o.a.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var o:{a:{v:{x:Int}}} = {a: {v: Till.noshape}}; var z = o.a.v; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{v:{x:Int}}> = [{v: Till.shape}]; var z = l[0].v; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{v:{x:Int}}> = [{v: Till.noshape}]; var z = l[0].v; (z == null ? "null" : "" + z.x); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<{x:Int}> = [Till.shape]; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [Till.noshape]; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [{x: 0}]; l[0] = Till.shape; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [{x: 0}]; l[0] = Till.noshape; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = []; l.push(Till.shape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = []; l.push(Till.noshape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = []; l.insert(0, Till.shape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = []; l.insert(0, Till.noshape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [for (i in 0...1) Till.shape]; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [for (i in 0...1) Till.noshape]; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<Array<{x:Int}>> = [[Till.shape]]; var z = l[0][0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<Array<{x:Int}>> = [[Till.noshape]]; var z = l[0][0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [{x: 0}]; l.unshift(Till.shape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l:Array<{x:Int}> = [{x: 0}]; l.unshift(Till.noshape); var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l = new haxe.ds.Vector<{x:Int}>(1); l[0] = Till.shape; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l = new haxe.ds.Vector<{x:Int}>(1); l[0] = Till.noshape; var z = l[0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var l = new List<{x:Int}>(); l.add(Till.shape); var z = l.first(); (z == null ? "null" : "" + z.x); });
		Say.that({ var l = new List<{x:Int}>(); l.add(Till.noshape); var z = l.first(); (z == null ? "null" : "" + z.x); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, {x:Int}> = [1 => Till.shape]; var z = m[1]; (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, {x:Int}> = [1 => Till.noshape]; var z = m[1]; (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, {x:Int}> = new Map(); m[1] = Till.shape; var z = m[1]; (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, {x:Int}> = new Map(); m[1] = Till.noshape; var z = m[1]; (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, {x:Int}> = new Map(); m.set(1, Till.shape); var z = m.get(1); (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, {x:Int}> = new Map(); m.set(1, Till.noshape); var z = m.get(1); (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, Array<{x:Int}>> = [1 => [Till.shape]]; var z = m[1][0]; (z == null ? "null" : "" + z.x); });
		Say.that({ var m:Map<Int, Array<{x:Int}>> = [1 => [Till.noshape]]; var z = m[1][0]; (z == null ? "null" : "" + z.x); });
	}

	public static function enums():Void {
		Say.that(switch (HasStr.One(Till.shape)) { case One(z): "" + (z == null ? "null" : "" + z.x); case _: "none"; });
		Say.that(switch (HasStr.One(Till.noshape)) { case One(z): "" + (z == null ? "null" : "" + z.x); case _: "none"; });
		Say.that(switch (HasStr.Two(1, Till.shape)) { case Two(_, z): "" + (z == null ? "null" : "" + z.x); case _: "none"; });
		Say.that(switch (HasStr.Two(1, Till.noshape)) { case Two(_, z): "" + (z == null ? "null" : "" + z.x); case _: "none"; });
		Say.that({ var f = HasStr.One; switch (f(Till.shape)) { case One(z): "" + (z == null ? "null" : "" + z.x); case _: "none"; } });
		Say.that({ var f = HasStr.One; switch (f(Till.noshape)) { case One(z): "" + (z == null ? "null" : "" + z.x); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptStr(Till.shape); var z = h.raw(); (z == null ? "null" : "" + z.x); });
		Say.that({ var h = new KeptStr(Till.noshape); var z = h.raw(); (z == null ? "null" : "" + z.x); });
		Say.that({ var h = new HoldStr(); h[1] = Till.shape; HoldStr.log; });
		Say.that({ var h = new HoldStr(); h[1] = Till.noshape; HoldStr.log; });
		Say.that({ var h = new HoldStr(); h.prop = Till.shape; HoldStr.log; });
		Say.that({ var h = new HoldStr(); h.prop = Till.noshape; HoldStr.log; });
		Say.that({ HoldStr.all = Till.shape; HoldStr.log; });
		Say.that({ HoldStr.all = Till.noshape; HoldStr.log; });
	}
}

interface TakerStr { function put(v:{x:Int}):Void; function give():{x:Int}; }
enum HasStr { One(v:{x:Int}); Two(i:Int, v:{x:Int}); }
class AtStr implements TakerStr {
	public static var shared:{x:Int};
	public static var list:Array<{x:Int}>;
	public var many:Array<{x:Int}>;
	public var own:{x:Int};
	public var log:String = "";
	public var set(default, set):{x:Int};
	public function new(v:{x:Int}) own = v;
	function set_set(z:{x:Int}):{x:Int} { log += (z == null ? "null" : "" + z.x); return z; }
	public function put(v:{x:Int}):Void own = v;
	public function give():{x:Int} return own;
	public static function take(z:{x:Int}):String return "" + (z == null ? "null" : "" + z.x);
	public static function maybe(?z:{x:Int}):String return "" + (z == null ? "null" : "" + z.x);
	public static function second(i:Int, z:{x:Int}):String return i + "" + (z == null ? "null" : "" + z.x);
	public static function rest(...l:{x:Int}):String return [for (z in l) "" + (z == null ? "null" : "" + z.x)].join(",");
}
class SubStr extends AtStr {
	public function new(v:{x:Int}) super(v);
	public function pass(v:{x:Int}):Void super.put(v);
}
class OverStr extends AtStr { public function new(v:{x:Int}, i:Int) { super(v); } }
abstract HoldStr(Int) {
	public static var log:String = "";
	public static var all(default, set):{x:Int};
	static function set_all(z:{x:Int}):{x:Int} { log = "" + (z == null ? "null" : "" + z.x); return z; }
	public var prop(never, set):{x:Int};
	function set_prop(z:{x:Int}):{x:Int} { log = "" + (z == null ? "null" : "" + z.x); return z; }
	public function new() this = 0;
	public function take(z:{x:Int}):String return "" + (z == null ? "null" : "" + z.x);
	public function two(i:Int, z:{x:Int}):String return i + "" + (z == null ? "null" : "" + z.x);
	public function through(z:{x:Int}):String return take(z);
	@:arrayAccess function put(i:Int, z:{x:Int}):{x:Int} { log = "" + (z == null ? "null" : "" + z.x); return z; }
}
abstract KeptStr({x:Int}) { public function new(v:{x:Int}) this = v; public function raw():{x:Int} return this; }
class ExtStr { static function ext(i:Int, z:{x:Int}):String return i + "" + (z == null ? "null" : "" + z.x); public static function call(z:{x:Int}):String return ext(1, z); }
