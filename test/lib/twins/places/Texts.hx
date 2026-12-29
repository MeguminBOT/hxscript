package twins.places;

import twins.places.Till;

/** Every place a value can go to, where a text is declared. */
class Texts {
	public static function variables():Void {
		Say.that({ var z:String = Till.cents; z; });
		Say.that({ var z:String = Till.nocents; z; });
		Say.that({ var z:String = Till.word; z; });
		Say.that({ var z:String = Till.noword; z; });
		Say.that({ var z:String = "-"; z = Till.cents; z; });
		Say.that({ var z:String = "-"; z = Till.nocents; z; });
		Say.that({ var z:String = "-"; z = Till.word; z; });
		Say.that({ var z:String = "-"; z = Till.noword; z; });
		Say.that({ var z = (Till.cents : String); z; });
		Say.that({ var z = (Till.nocents : String); z; });
		Say.that({ var z = (Till.word : String); z; });
		Say.that({ var z = (Till.noword : String); z; });
		Say.that({ var z:String = { var q = Till.cents; q; }; z; });
		Say.that({ var z:String = { var q = Till.nocents; q; }; z; });
		Say.that({ var z:String = { var q = Till.word; q; }; z; });
		Say.that({ var z:String = { var q = Till.noword; q; }; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.cents; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.nocents; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.word; z; });
		Say.that({ var z:Null<String> = null; z ??= Till.noword; z; });
		Say.that({ var z:String = (Till.cents); z; });
		Say.that({ var z:String = (Till.nocents); z; });
		Say.that({ var z:String = (Till.word); z; });
		Say.that({ var z:String = (Till.noword); z; });
	}

	public static function branches():Void {
		Say.that({ var z:String = Till.yes ? Till.cents : "-"; z; });
		Say.that({ var z:String = Till.yes ? Till.nocents : "-"; z; });
		Say.that({ var z:String = Till.yes ? Till.word : "-"; z; });
		Say.that({ var z:String = Till.yes ? Till.noword : "-"; z; });
		Say.that({ var z:String = if (Till.yes) Till.cents; else "-"; z; });
		Say.that({ var z:String = if (Till.yes) Till.nocents; else "-"; z; });
		Say.that({ var z:String = if (Till.yes) Till.word; else "-"; z; });
		Say.that({ var z:String = if (Till.yes) Till.noword; else "-"; z; });
		Say.that({ var z:String = { 1; Till.cents; }; z; });
		Say.that({ var z:String = { 1; Till.nocents; }; z; });
		Say.that({ var z:String = { 1; Till.word; }; z; });
		Say.that({ var z:String = { 1; Till.noword; }; z; });
		Say.that({ var z:String = switch (1) { case 1: Till.cents; case _: "-"; }; z; });
		Say.that({ var z:String = switch (1) { case 1: Till.nocents; case _: "-"; }; z; });
		Say.that({ var z:String = switch (1) { case 1: Till.word; case _: "-"; }; z; });
		Say.that({ var z:String = switch (1) { case 1: Till.noword; case _: "-"; }; z; });
		Say.that({ var z:String = try Till.cents catch (e:Dynamic) "-"; z; });
		Say.that({ var z:String = try Till.nocents catch (e:Dynamic) "-"; z; });
		Say.that({ var z:String = try Till.word catch (e:Dynamic) "-"; z; });
		Say.that({ var z:String = try Till.noword catch (e:Dynamic) "-"; z; });
		Say.that({ var z:String = if (Till.yes) { switch (1) { case 1: try { Till.cents; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:String = if (Till.yes) { switch (1) { case 1: try { Till.nocents; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:String = if (Till.yes) { switch (1) { case 1: try { Till.word; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:String = if (Till.yes) { switch (1) { case 1: try { Till.noword; } catch (e:Dynamic) "-"; case _: "-"; } } else "-"; z; });
		Say.that({ var z:String = try { throw "x"; } catch (e:Dynamic) Till.cents; z; });
		Say.that({ var z:String = try { throw "x"; } catch (e:Dynamic) Till.nocents; z; });
		Say.that({ var z:String = try { throw "x"; } catch (e:Dynamic) Till.word; z; });
		Say.that({ var z:String = try { throw "x"; } catch (e:Dynamic) Till.noword; z; });
	}

	public static function arguments():Void {
		Say.that(AtTxt.take(Till.cents));
		Say.that(AtTxt.take(Till.nocents));
		Say.that(AtTxt.take(Till.word));
		Say.that(AtTxt.take(Till.noword));
		Say.that(AtTxt.maybe(Till.cents));
		Say.that(AtTxt.maybe(Till.nocents));
		Say.that(AtTxt.maybe(Till.word));
		Say.that(AtTxt.maybe(Till.noword));
		Say.that(AtTxt.second(1, Till.cents));
		Say.that(AtTxt.second(1, Till.nocents));
		Say.that(AtTxt.second(1, Till.word));
		Say.that(AtTxt.second(1, Till.noword));
		Say.that(AtTxt.rest(Till.cents));
		Say.that(AtTxt.rest(Till.nocents));
		Say.that(AtTxt.rest(Till.word));
		Say.that(AtTxt.rest(Till.noword));
		Say.that({ var f = (z:String) -> "" + z; f(Till.cents); });
		Say.that({ var f = (z:String) -> "" + z; f(Till.nocents); });
		Say.that({ var f = (z:String) -> "" + z; f(Till.word); });
		Say.that({ var f = (z:String) -> "" + z; f(Till.noword); });
		Say.that({ function f(z:String):String return "" + z; f(Till.cents); });
		Say.that({ function f(z:String):String return "" + z; f(Till.nocents); });
		Say.that({ function f(z:String):String return "" + z; f(Till.word); });
		Say.that({ function f(z:String):String return "" + z; f(Till.noword); });
		Say.that({ var f = AtTxt.take.bind(Till.cents); f(); });
		Say.that({ var f = AtTxt.take.bind(Till.nocents); f(); });
		Say.that({ var f = AtTxt.take.bind(Till.word); f(); });
		Say.that({ var f = AtTxt.take.bind(Till.noword); f(); });
		Say.that(ExtTxt.call(Till.cents));
		Say.that(ExtTxt.call(Till.nocents));
		Say.that(ExtTxt.call(Till.word));
		Say.that(ExtTxt.call(Till.noword));
		Say.that({ var o:{f:String->String} = {f: AtTxt.take}; o.f(Till.cents); });
		Say.that({ var o:{f:String->String} = {f: AtTxt.take}; o.f(Till.nocents); });
		Say.that({ var o:{f:String->String} = {f: AtTxt.take}; o.f(Till.word); });
		Say.that({ var o:{f:String->String} = {f: AtTxt.take}; o.f(Till.noword); });
		Say.that({ var f = AtTxt.take; f(Till.cents); });
		Say.that({ var f = AtTxt.take; f(Till.nocents); });
		Say.that({ var f = AtTxt.take; f(Till.word); });
		Say.that({ var f = AtTxt.take; f(Till.noword); });
	}

	public static function argumentsMore():Void {
		Say.that({ var f:String->String = AtTxt.take; f(Till.cents); });
		Say.that({ var f:String->String = AtTxt.take; f(Till.nocents); });
		Say.that({ var f:String->String = AtTxt.take; f(Till.word); });
		Say.that({ var f:String->String = AtTxt.take; f(Till.noword); });
		Say.that({ var l = [AtTxt.take]; l[0](Till.cents); });
		Say.that({ var l = [AtTxt.take]; l[0](Till.nocents); });
		Say.that({ var l = [AtTxt.take]; l[0](Till.word); });
		Say.that({ var l = [AtTxt.take]; l[0](Till.noword); });
		Say.that({ var z = Till.same("-", Till.cents); z; });
		Say.that({ var z = Till.same("-", Till.nocents); z; });
		Say.that({ var z = Till.same("-", Till.word); z; });
		Say.that({ var z = Till.same("-", Till.noword); z; });
	}

	public static function results():Void {
		Say.that({ function f():String return Till.cents; var z = f(); z; });
		Say.that({ function f():String return Till.nocents; var z = f(); z; });
		Say.that({ function f():String return Till.word; var z = f(); z; });
		Say.that({ function f():String return Till.noword; var z = f(); z; });
		Say.that({ var f:Void->String = () -> (Till.cents : String); var z = f(); z; });
		Say.that({ var f:Void->String = () -> (Till.nocents : String); var z = f(); z; });
		Say.that({ var f:Void->String = () -> (Till.word : String); var z = f(); z; });
		Say.that({ var f:Void->String = () -> (Till.noword : String); var z = f(); z; });
		Say.that({ function f(q:Int):String { if (q == 1) return Till.cents; return "-"; } var z = f(1); z; });
		Say.that({ function f(q:Int):String { if (q == 1) return Till.nocents; return "-"; } var z = f(1); z; });
		Say.that({ function f(q:Int):String { if (q == 1) return Till.word; return "-"; } var z = f(1); z; });
		Say.that({ function f(q:Int):String { if (q == 1) return Till.noword; return "-"; } var z = f(1); z; });
		Say.that({ function f():String { for (i in 0...3) if (i == 1) return Till.cents; return "-"; } var z = f(); z; });
		Say.that({ function f():String { for (i in 0...3) if (i == 1) return Till.nocents; return "-"; } var z = f(); z; });
		Say.that({ function f():String { for (i in 0...3) if (i == 1) return Till.word; return "-"; } var z = f(); z; });
		Say.that({ function f():String { for (i in 0...3) if (i == 1) return Till.noword; return "-"; } var z = f(); z; });
	}

	public static function fields():Void {
		Say.that({ var z = new AtTxt(Till.cents).own; z; });
		Say.that({ var z = new AtTxt(Till.nocents).own; z; });
		Say.that({ var z = new AtTxt(Till.word).own; z; });
		Say.that({ var z = new AtTxt(Till.noword).own; z; });
		Say.that({ var o = new AtTxt("-"); o.own = Till.cents; var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.own = Till.nocents; var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.own = Till.word; var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.own = Till.noword; var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.put(Till.cents); var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.put(Till.nocents); var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.put(Till.word); var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.put(Till.noword); var z = o.own; z; });
		Say.that({ var o = new AtTxt("-"); o.set = Till.cents; o.log; });
		Say.that({ var o = new AtTxt("-"); o.set = Till.nocents; o.log; });
		Say.that({ var o = new AtTxt("-"); o.set = Till.word; o.log; });
		Say.that({ var o = new AtTxt("-"); o.set = Till.noword; o.log; });
		Say.that({ AtTxt.shared = Till.cents; var z = AtTxt.shared; z; });
		Say.that({ AtTxt.shared = Till.nocents; var z = AtTxt.shared; z; });
		Say.that({ AtTxt.shared = Till.word; var z = AtTxt.shared; z; });
		Say.that({ AtTxt.shared = Till.noword; var z = AtTxt.shared; z; });
		Say.that({ var p = new Purse<String>("-"); p.held = Till.cents; var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.held = Till.nocents; var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.held = Till.word; var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.held = Till.noword; var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.put(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.put(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.put(Till.word); var z = p.held; z; });
		Say.that({ var p = new Purse<String>("-"); p.put(Till.noword); var z = p.held; z; });
		Say.that({ var p = new Purse<String>(Till.cents); var z = p.held; z; });
		Say.that({ var p = new Purse<String>(Till.nocents); var z = p.held; z; });
		Say.that({ var p = new Purse<String>(Till.word); var z = p.held; z; });
		Say.that({ var p = new Purse<String>(Till.noword); var z = p.held; z; });
		Say.that({ AtTxt.list = [Till.cents]; var z = AtTxt.list[0]; z; });
		Say.that({ AtTxt.list = [Till.nocents]; var z = AtTxt.list[0]; z; });
		Say.that({ AtTxt.list = [Till.word]; var z = AtTxt.list[0]; z; });
		Say.that({ AtTxt.list = [Till.noword]; var z = AtTxt.list[0]; z; });
		Say.that({ var o = new AtTxt("-"); o.many = [Till.cents]; o.many.push(Till.cents); var z = o.many[1]; z; });
		Say.that({ var o = new AtTxt("-"); o.many = [Till.nocents]; o.many.push(Till.nocents); var z = o.many[1]; z; });
		Say.that({ var o = new AtTxt("-"); o.many = [Till.word]; o.many.push(Till.word); var z = o.many[1]; z; });
		Say.that({ var o = new AtTxt("-"); o.many = [Till.noword]; o.many.push(Till.noword); var z = o.many[1]; z; });
	}

	public static function methods():Void {
		Say.that({ var t:TakerTxt = new AtTxt("-"); t.put(Till.cents); var z = t.give(); z; });
		Say.that({ var t:TakerTxt = new AtTxt("-"); t.put(Till.nocents); var z = t.give(); z; });
		Say.that({ var t:TakerTxt = new AtTxt("-"); t.put(Till.word); var z = t.give(); z; });
		Say.that({ var t:TakerTxt = new AtTxt("-"); t.put(Till.noword); var z = t.give(); z; });
		Say.that({ var t = new SubTxt(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubTxt(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubTxt(Till.word); var z = t.own; z; });
		Say.that({ var t = new SubTxt(Till.noword); var z = t.own; z; });
		Say.that({ var t = new SubTxt("-"); t.pass(Till.cents); var z = t.own; z; });
		Say.that({ var t = new SubTxt("-"); t.pass(Till.nocents); var z = t.own; z; });
		Say.that({ var t = new SubTxt("-"); t.pass(Till.word); var z = t.own; z; });
		Say.that({ var t = new SubTxt("-"); t.pass(Till.noword); var z = t.own; z; });
		Say.that({ var h = new HoldTxt(); h.take(Till.cents); });
		Say.that({ var h = new HoldTxt(); h.take(Till.nocents); });
		Say.that({ var h = new HoldTxt(); h.take(Till.word); });
		Say.that({ var h = new HoldTxt(); h.take(Till.noword); });
		Say.that({ var h = new HoldTxt(); h.two(1, Till.cents); });
		Say.that({ var h = new HoldTxt(); h.two(1, Till.nocents); });
		Say.that({ var h = new HoldTxt(); h.two(1, Till.word); });
		Say.that({ var h = new HoldTxt(); h.two(1, Till.noword); });
		Say.that({ var h = new HoldTxt(); h.through(Till.cents); });
		Say.that({ var h = new HoldTxt(); h.through(Till.nocents); });
		Say.that({ var h = new HoldTxt(); h.through(Till.word); });
		Say.that({ var h = new HoldTxt(); h.through(Till.noword); });
		Say.that({ var t = new OverTxt(Till.cents, 1); var z = t.own; z; });
		Say.that({ var t = new OverTxt(Till.nocents, 1); var z = t.own; z; });
		Say.that({ var t = new OverTxt(Till.word, 1); var z = t.own; z; });
		Say.that({ var t = new OverTxt(Till.noword, 1); var z = t.own; z; });
	}

	public static function structures():Void {
		Say.that({ var o:{v:String} = {v: Till.cents}; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: Till.nocents}; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: Till.word}; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: Till.noword}; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: "-"}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: "-"}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: "-"}; o.v = Till.word; var z = o.v; z; });
		Say.that({ var o:{v:String} = {v: "-"}; o.v = Till.noword; var z = o.v; z; });
		Say.that({ var o:{?v:String} = {}; o.v = Till.cents; var z = o.v; z; });
		Say.that({ var o:{?v:String} = {}; o.v = Till.nocents; var z = o.v; z; });
		Say.that({ var o:{?v:String} = {}; o.v = Till.word; var z = o.v; z; });
		Say.that({ var o:{?v:String} = {}; o.v = Till.noword; var z = o.v; z; });
		Say.that({ var o:{a:{v:String}} = {a: {v: Till.cents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:String}} = {a: {v: Till.nocents}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:String}} = {a: {v: Till.word}}; var z = o.a.v; z; });
		Say.that({ var o:{a:{v:String}} = {a: {v: Till.noword}}; var z = o.a.v; z; });
		Say.that({ var l:Array<{v:String}> = [{v: Till.cents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:String}> = [{v: Till.nocents}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:String}> = [{v: Till.word}]; var z = l[0].v; z; });
		Say.that({ var l:Array<{v:String}> = [{v: Till.noword}]; var z = l[0].v; z; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<String> = [Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [Till.word]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [Till.noword]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l[0] = Till.word; var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l[0] = Till.noword; var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.push(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.push(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.push(Till.word); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.push(Till.noword); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.insert(0, Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.insert(0, Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.insert(0, Till.word); var z = l[0]; z; });
		Say.that({ var l:Array<String> = []; l.insert(0, Till.noword); var z = l[0]; z; });
		Say.that({ var l:Array<String> = [for (i in 0...1) Till.cents]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [for (i in 0...1) Till.nocents]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [for (i in 0...1) Till.word]; var z = l[0]; z; });
		Say.that({ var l:Array<String> = [for (i in 0...1) Till.noword]; var z = l[0]; z; });
		Say.that({ var l:Array<Array<String>> = [[Till.cents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<String>> = [[Till.nocents]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<String>> = [[Till.word]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<Array<String>> = [[Till.noword]]; var z = l[0][0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l.unshift(Till.cents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l.unshift(Till.nocents); var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l.unshift(Till.word); var z = l[0]; z; });
		Say.that({ var l:Array<String> = ["-"]; l.unshift(Till.noword); var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<String>(1); l[0] = Till.cents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<String>(1); l[0] = Till.nocents; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<String>(1); l[0] = Till.word; var z = l[0]; z; });
		Say.that({ var l = new haxe.ds.Vector<String>(1); l[0] = Till.noword; var z = l[0]; z; });
		Say.that({ var l = new List<String>(); l.add(Till.cents); var z = l.first(); z; });
		Say.that({ var l = new List<String>(); l.add(Till.nocents); var z = l.first(); z; });
		Say.that({ var l = new List<String>(); l.add(Till.word); var z = l.first(); z; });
		Say.that({ var l = new List<String>(); l.add(Till.noword); var z = l.first(); z; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, String> = [1 => Till.cents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = [1 => Till.nocents]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = [1 => Till.word]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = [1 => Till.noword]; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = new Map(); m[1] = Till.cents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = new Map(); m[1] = Till.nocents; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = new Map(); m[1] = Till.word; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = new Map(); m[1] = Till.noword; var z = m[1]; z; });
		Say.that({ var m:Map<Int, String> = new Map(); m.set(1, Till.cents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, String> = new Map(); m.set(1, Till.nocents); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, String> = new Map(); m.set(1, Till.word); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, String> = new Map(); m.set(1, Till.noword); var z = m.get(1); z; });
		Say.that({ var m:Map<Int, Array<String>> = [1 => [Till.cents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<String>> = [1 => [Till.nocents]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<String>> = [1 => [Till.word]]; var z = m[1][0]; z; });
		Say.that({ var m:Map<Int, Array<String>> = [1 => [Till.noword]]; var z = m[1][0]; z; });
	}

	public static function enums():Void {
		Say.that(switch (HasTxt.One(Till.cents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.One(Till.nocents)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.One(Till.word)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.One(Till.noword)) { case One(z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.Two(1, Till.cents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.Two(1, Till.nocents)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.Two(1, Till.word)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that(switch (HasTxt.Two(1, Till.noword)) { case Two(_, z): "" + z; case _: "none"; });
		Say.that({ var f = HasTxt.One; switch (f(Till.cents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasTxt.One; switch (f(Till.nocents)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasTxt.One; switch (f(Till.word)) { case One(z): "" + z; case _: "none"; } });
		Say.that({ var f = HasTxt.One; switch (f(Till.noword)) { case One(z): "" + z; case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptTxt(Till.cents); var z = h.raw(); z; });
		Say.that({ var h = new KeptTxt(Till.nocents); var z = h.raw(); z; });
		Say.that({ var h = new KeptTxt(Till.word); var z = h.raw(); z; });
		Say.that({ var h = new KeptTxt(Till.noword); var z = h.raw(); z; });
		Say.that({ var h = new HoldTxt(); h[1] = Till.cents; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h[1] = Till.nocents; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h[1] = Till.word; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h[1] = Till.noword; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h.prop = Till.cents; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h.prop = Till.nocents; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h.prop = Till.word; HoldTxt.log; });
		Say.that({ var h = new HoldTxt(); h.prop = Till.noword; HoldTxt.log; });
		Say.that({ HoldTxt.all = Till.cents; HoldTxt.log; });
		Say.that({ HoldTxt.all = Till.nocents; HoldTxt.log; });
		Say.that({ HoldTxt.all = Till.word; HoldTxt.log; });
		Say.that({ HoldTxt.all = Till.noword; HoldTxt.log; });
	}
}

interface TakerTxt { function put(v:String):Void; function give():String; }
enum HasTxt { One(v:String); Two(i:Int, v:String); }
class AtTxt implements TakerTxt {
	public static var shared:String;
	public static var list:Array<String>;
	public var many:Array<String>;
	public var own:String;
	public var log:String = "";
	public var set(default, set):String;
	public function new(v:String) own = v;
	function set_set(z:String):String { log += z; return z; }
	public function put(v:String):Void own = v;
	public function give():String return own;
	public static function take(z:String):String return "" + z;
	public static function maybe(?z:String):String return "" + z;
	public static function second(i:Int, z:String):String return i + "" + z;
	public static function rest(...l:String):String return [for (z in l) "" + z].join(",");
}
class SubTxt extends AtTxt {
	public function new(v:String) super(v);
	public function pass(v:String):Void super.put(v);
}
class OverTxt extends AtTxt { public function new(v:String, i:Int) { super(v); } }
abstract HoldTxt(Int) {
	public static var log:String = "";
	public static var all(default, set):String;
	static function set_all(z:String):String { log = "" + z; return z; }
	public var prop(never, set):String;
	function set_prop(z:String):String { log = "" + z; return z; }
	public function new() this = 0;
	public function take(z:String):String return "" + z;
	public function two(i:Int, z:String):String return i + "" + z;
	public function through(z:String):String return take(z);
	@:arrayAccess function put(i:Int, z:String):String { log = "" + z; return z; }
}
abstract KeptTxt(String) { public function new(v:String) this = v; public function raw():String return this; }
class ExtTxt { static function ext(i:Int, z:String):String return i + "" + z; public static function call(z:String):String return ext(1, z); }
