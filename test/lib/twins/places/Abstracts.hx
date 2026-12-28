package twins.places;

import twins.places.Till;

/** Every place a value can go to, where another abstract is declared. */
class Abstracts {
	public static function variables():Void {
		Say.that({ var z:Other = Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.s; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = new Other("-"); z = Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = new Other("-"); z = Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = new Other("-"); z = Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = new Other("-"); z = Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = new Other("-"); z = Till.s; (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.noword : Other); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.i : Other); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.ni : Other); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.nodyn : Other); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.s : Other); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { var q = Till.noword; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { var q = Till.i; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { var q = Till.ni; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { var q = Till.s; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var q:Null<Other> = null; var z:Null<Other> = q ?? Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.s; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = (Till.noword); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = (Till.i); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = (Till.ni); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = (Till.nodyn); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = (Till.s); (z == null ? "null" : z.tell()); });
	}

	public static function branches():Void {
		Say.that({ var z:Other = Till.yes ? Till.noword : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.yes ? Till.i : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.yes ? Till.ni : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.yes ? Till.nodyn : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = Till.yes ? Till.s : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) Till.noword; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) Till.i; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) Till.ni; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) Till.nodyn; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) Till.s; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { 1; Till.noword; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { 1; Till.i; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { 1; Till.ni; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { 1; Till.nodyn; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = { 1; Till.s; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = switch (1) { case 1: Till.noword; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = switch (1) { case 1: Till.i; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = switch (1) { case 1: Till.ni; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = switch (1) { case 1: Till.nodyn; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = switch (1) { case 1: Till.s; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try Till.noword catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try Till.i catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try Till.ni catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try Till.nodyn catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try Till.s catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) { switch (1) { case 1: try { Till.noword; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) { switch (1) { case 1: try { Till.i; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) { switch (1) { case 1: try { Till.ni; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) { switch (1) { case 1: try { Till.nodyn; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = if (Till.yes) { switch (1) { case 1: try { Till.s; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try { throw "x"; } catch (e:Dynamic) Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try { throw "x"; } catch (e:Dynamic) Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try { throw "x"; } catch (e:Dynamic) Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try { throw "x"; } catch (e:Dynamic) Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Other = try { throw "x"; } catch (e:Dynamic) Till.s; (z == null ? "null" : z.tell()); });
	}

	public static function arguments():Void {
		Say.that(AtAbs.take(Till.noword));
		Say.that(AtAbs.take(Till.i));
		Say.that(AtAbs.take(Till.ni));
		Say.that(AtAbs.take(Till.nodyn));
		Say.that(AtAbs.take(Till.s));
		Say.that(AtAbs.maybe(Till.noword));
		Say.that(AtAbs.maybe(Till.i));
		Say.that(AtAbs.maybe(Till.ni));
		Say.that(AtAbs.maybe(Till.nodyn));
		Say.that(AtAbs.maybe(Till.s));
		Say.that(AtAbs.second(1, Till.noword));
		Say.that(AtAbs.second(1, Till.i));
		Say.that(AtAbs.second(1, Till.ni));
		Say.that(AtAbs.second(1, Till.nodyn));
		Say.that(AtAbs.second(1, Till.s));
		Say.that(AtAbs.rest(Till.noword));
		Say.that(AtAbs.rest(Till.i));
		Say.that(AtAbs.rest(Till.ni));
		Say.that(AtAbs.rest(Till.nodyn));
		Say.that(AtAbs.rest(Till.s));
		Say.that({ var f = (z:Other) -> "" + (z == null ? "null" : z.tell()); f(Till.noword); });
		Say.that({ var f = (z:Other) -> "" + (z == null ? "null" : z.tell()); f(Till.i); });
		Say.that({ var f = (z:Other) -> "" + (z == null ? "null" : z.tell()); f(Till.ni); });
		Say.that({ var f = (z:Other) -> "" + (z == null ? "null" : z.tell()); f(Till.nodyn); });
		Say.that({ var f = (z:Other) -> "" + (z == null ? "null" : z.tell()); f(Till.s); });
		Say.that({ function f(z:Other):String return "" + (z == null ? "null" : z.tell()); f(Till.noword); });
		Say.that({ function f(z:Other):String return "" + (z == null ? "null" : z.tell()); f(Till.i); });
		Say.that({ function f(z:Other):String return "" + (z == null ? "null" : z.tell()); f(Till.ni); });
		Say.that({ function f(z:Other):String return "" + (z == null ? "null" : z.tell()); f(Till.nodyn); });
		Say.that({ function f(z:Other):String return "" + (z == null ? "null" : z.tell()); f(Till.s); });
		Say.that({ var f = AtAbs.take.bind(Till.noword); f(); });
		Say.that({ var f = AtAbs.take.bind(Till.i); f(); });
		Say.that({ var f = AtAbs.take.bind(Till.ni); f(); });
		Say.that({ var f = AtAbs.take.bind(Till.nodyn); f(); });
		Say.that({ var f = AtAbs.take.bind(Till.s); f(); });
		Say.that(ExtAbs.call(Till.noword));
		Say.that(ExtAbs.call(Till.i));
		Say.that(ExtAbs.call(Till.ni));
		Say.that(ExtAbs.call(Till.nodyn));
		Say.that(ExtAbs.call(Till.s));
	}

	public static function argumentsMore():Void {
		Say.that({ var o:{f:Other->String} = {f: AtAbs.take}; o.f(Till.noword); });
		Say.that({ var o:{f:Other->String} = {f: AtAbs.take}; o.f(Till.i); });
		Say.that({ var o:{f:Other->String} = {f: AtAbs.take}; o.f(Till.ni); });
		Say.that({ var o:{f:Other->String} = {f: AtAbs.take}; o.f(Till.nodyn); });
		Say.that({ var o:{f:Other->String} = {f: AtAbs.take}; o.f(Till.s); });
		Say.that({ var f = AtAbs.take; f(Till.noword); });
		Say.that({ var f = AtAbs.take; f(Till.i); });
		Say.that({ var f = AtAbs.take; f(Till.ni); });
		Say.that({ var f = AtAbs.take; f(Till.nodyn); });
		Say.that({ var f = AtAbs.take; f(Till.s); });
		Say.that({ var f:Other->String = AtAbs.take; f(Till.noword); });
		Say.that({ var f:Other->String = AtAbs.take; f(Till.i); });
		Say.that({ var f:Other->String = AtAbs.take; f(Till.ni); });
		Say.that({ var f:Other->String = AtAbs.take; f(Till.nodyn); });
		Say.that({ var f:Other->String = AtAbs.take; f(Till.s); });
		Say.that({ var l = [AtAbs.take]; l[0](Till.noword); });
		Say.that({ var l = [AtAbs.take]; l[0](Till.i); });
		Say.that({ var l = [AtAbs.take]; l[0](Till.ni); });
		Say.that({ var l = [AtAbs.take]; l[0](Till.nodyn); });
		Say.that({ var l = [AtAbs.take]; l[0](Till.s); });
		Say.that({ var z = Till.same(new Other("-"), Till.noword); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.i); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.ni); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.nodyn); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.s); (z == null ? "null" : z.tell()); });
	}

	public static function results():Void {
		Say.that({ function f():Other return Till.noword; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other return Till.i; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other return Till.ni; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other return Till.nodyn; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other return Till.s; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Other = () -> (Till.noword : Other); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Other = () -> (Till.i : Other); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Other = () -> (Till.ni : Other); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Other = () -> (Till.nodyn : Other); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Other = () -> (Till.s : Other); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Other { if (q == 1) return Till.noword; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Other { if (q == 1) return Till.i; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Other { if (q == 1) return Till.ni; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Other { if (q == 1) return Till.nodyn; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Other { if (q == 1) return Till.s; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other { for (i in 0...3) if (i == 1) return Till.noword; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other { for (i in 0...3) if (i == 1) return Till.i; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other { for (i in 0...3) if (i == 1) return Till.ni; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other { for (i in 0...3) if (i == 1) return Till.nodyn; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Other { for (i in 0...3) if (i == 1) return Till.s; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtAbs(Till.noword).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtAbs(Till.i).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtAbs(Till.ni).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtAbs(Till.nodyn).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtAbs(Till.s).own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.own = Till.noword; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.own = Till.i; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.own = Till.ni; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.own = Till.nodyn; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.own = Till.s; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.put(Till.noword); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.put(Till.i); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.put(Till.ni); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.put(Till.nodyn); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.put(Till.s); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.set = Till.noword; o.log; });
		Say.that({ var o = new AtAbs(new Other("-")); o.set = Till.i; o.log; });
		Say.that({ var o = new AtAbs(new Other("-")); o.set = Till.ni; o.log; });
		Say.that({ var o = new AtAbs(new Other("-")); o.set = Till.nodyn; o.log; });
		Say.that({ var o = new AtAbs(new Other("-")); o.set = Till.s; o.log; });
		Say.that({ AtAbs.shared = Till.noword; var z = AtAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.shared = Till.i; var z = AtAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.shared = Till.ni; var z = AtAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.shared = Till.nodyn; var z = AtAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.shared = Till.s; var z = AtAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.held = Till.noword; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.held = Till.i; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.held = Till.ni; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.held = Till.nodyn; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.held = Till.s; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.put(Till.noword); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.put(Till.i); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.put(Till.ni); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.put(Till.nodyn); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(new Other("-")); p.put(Till.s); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(Till.noword); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(Till.i); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(Till.ni); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(Till.nodyn); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Other>(Till.s); var z = p.held; (z == null ? "null" : z.tell()); });
	}

	public static function fieldsMore():Void {
		Say.that({ AtAbs.list = [Till.noword]; var z = AtAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.list = [Till.i]; var z = AtAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.list = [Till.ni]; var z = AtAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.list = [Till.nodyn]; var z = AtAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtAbs.list = [Till.s]; var z = AtAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.many = [Till.noword]; o.many.push(Till.noword); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.many = [Till.i]; o.many.push(Till.i); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.many = [Till.ni]; o.many.push(Till.ni); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.many = [Till.nodyn]; o.many.push(Till.nodyn); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtAbs(new Other("-")); o.many = [Till.s]; o.many.push(Till.s); var z = o.many[1]; (z == null ? "null" : z.tell()); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerAbs = new AtAbs(new Other("-")); t.put(Till.noword); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerAbs = new AtAbs(new Other("-")); t.put(Till.i); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerAbs = new AtAbs(new Other("-")); t.put(Till.ni); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerAbs = new AtAbs(new Other("-")); t.put(Till.nodyn); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerAbs = new AtAbs(new Other("-")); t.put(Till.s); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(Till.noword); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(Till.i); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(Till.ni); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(Till.nodyn); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(Till.s); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(new Other("-")); t.pass(Till.noword); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(new Other("-")); t.pass(Till.i); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(new Other("-")); t.pass(Till.ni); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(new Other("-")); t.pass(Till.nodyn); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubAbs(new Other("-")); t.pass(Till.s); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldAbs(); h.take(Till.noword); });
		Say.that({ var h = new HoldAbs(); h.take(Till.i); });
		Say.that({ var h = new HoldAbs(); h.take(Till.ni); });
		Say.that({ var h = new HoldAbs(); h.take(Till.nodyn); });
		Say.that({ var h = new HoldAbs(); h.take(Till.s); });
		Say.that({ var h = new HoldAbs(); h.two(1, Till.noword); });
		Say.that({ var h = new HoldAbs(); h.two(1, Till.i); });
		Say.that({ var h = new HoldAbs(); h.two(1, Till.ni); });
		Say.that({ var h = new HoldAbs(); h.two(1, Till.nodyn); });
		Say.that({ var h = new HoldAbs(); h.two(1, Till.s); });
		Say.that({ var h = new HoldAbs(); h.through(Till.noword); });
		Say.that({ var h = new HoldAbs(); h.through(Till.i); });
		Say.that({ var h = new HoldAbs(); h.through(Till.ni); });
		Say.that({ var h = new HoldAbs(); h.through(Till.nodyn); });
		Say.that({ var h = new HoldAbs(); h.through(Till.s); });
		Say.that({ var t = new OverAbs(Till.noword, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverAbs(Till.i, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverAbs(Till.ni, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverAbs(Till.nodyn, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverAbs(Till.s, 1); var z = t.own; (z == null ? "null" : z.tell()); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Other} = {v: Till.noword}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: Till.i}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: Till.ni}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: Till.nodyn}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: Till.s}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: new Other("-")}; o.v = Till.noword; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: new Other("-")}; o.v = Till.i; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: new Other("-")}; o.v = Till.ni; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: new Other("-")}; o.v = Till.nodyn; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Other} = {v: new Other("-")}; o.v = Till.s; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Other} = {}; o.v = Till.noword; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Other} = {}; o.v = Till.i; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Other} = {}; o.v = Till.ni; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Other} = {}; o.v = Till.nodyn; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Other} = {}; o.v = Till.s; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Other}} = {a: {v: Till.noword}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Other}} = {a: {v: Till.i}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Other}} = {a: {v: Till.ni}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Other}} = {a: {v: Till.nodyn}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Other}} = {a: {v: Till.s}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Other}> = [{v: Till.noword}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Other}> = [{v: Till.i}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Other}> = [{v: Till.ni}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Other}> = [{v: Till.nodyn}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Other}> = [{v: Till.s}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Other> = [Till.noword]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [Till.i]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [Till.ni]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [Till.nodyn]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [Till.s]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l[0] = Till.noword; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l[0] = Till.i; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l[0] = Till.ni; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l[0] = Till.nodyn; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l[0] = Till.s; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.push(Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.push(Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.push(Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.push(Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.push(Till.s); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.insert(0, Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.insert(0, Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.insert(0, Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.insert(0, Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = []; l.insert(0, Till.s); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [for (i in 0...1) Till.noword]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [for (i in 0...1) Till.i]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [for (i in 0...1) Till.ni]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [for (i in 0...1) Till.nodyn]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [for (i in 0...1) Till.s]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Other>> = [[Till.noword]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Other>> = [[Till.i]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Other>> = [[Till.ni]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Other>> = [[Till.nodyn]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Other>> = [[Till.s]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l.unshift(Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l.unshift(Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l.unshift(Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l.unshift(Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Other> = [new Other("-")]; l.unshift(Till.s); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Other>(1); l[0] = Till.noword; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Other>(1); l[0] = Till.i; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Other>(1); l[0] = Till.ni; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Other>(1); l[0] = Till.nodyn; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Other>(1); l[0] = Till.s; var z = l[0]; (z == null ? "null" : z.tell()); });
	}

	public static function listsMore():Void {
		Say.that({ var l = new List<Other>(); l.add(Till.noword); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Other>(); l.add(Till.i); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Other>(); l.add(Till.ni); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Other>(); l.add(Till.nodyn); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Other>(); l.add(Till.s); var z = l.first(); (z == null ? "null" : z.tell()); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Other> = [1 => Till.noword]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = [1 => Till.i]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = [1 => Till.ni]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = [1 => Till.nodyn]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = [1 => Till.s]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m[1] = Till.noword; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m[1] = Till.i; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m[1] = Till.ni; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m[1] = Till.nodyn; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m[1] = Till.s; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m.set(1, Till.noword); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m.set(1, Till.i); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m.set(1, Till.ni); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m.set(1, Till.nodyn); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Other> = new Map(); m.set(1, Till.s); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Other>> = [1 => [Till.noword]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Other>> = [1 => [Till.i]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Other>> = [1 => [Till.ni]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Other>> = [1 => [Till.nodyn]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Other>> = [1 => [Till.s]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
	}

	public static function enums():Void {
		Say.that(switch (HasAbs.One(Till.noword)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.One(Till.i)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.One(Till.ni)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.One(Till.nodyn)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.One(Till.s)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.Two(1, Till.noword)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.Two(1, Till.i)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.Two(1, Till.ni)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.Two(1, Till.nodyn)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasAbs.Two(1, Till.s)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that({ var f = HasAbs.One; switch (f(Till.noword)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasAbs.One; switch (f(Till.i)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasAbs.One; switch (f(Till.ni)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasAbs.One; switch (f(Till.nodyn)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasAbs.One; switch (f(Till.s)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptAbs(Till.noword); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptAbs(Till.i); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptAbs(Till.ni); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptAbs(Till.nodyn); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptAbs(Till.s); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldAbs(); h[1] = Till.noword; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h[1] = Till.i; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h[1] = Till.ni; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h[1] = Till.nodyn; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h[1] = Till.s; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h.prop = Till.noword; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h.prop = Till.i; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h.prop = Till.ni; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h.prop = Till.nodyn; HoldAbs.log; });
		Say.that({ var h = new HoldAbs(); h.prop = Till.s; HoldAbs.log; });
		Say.that({ HoldAbs.all = Till.noword; HoldAbs.log; });
		Say.that({ HoldAbs.all = Till.i; HoldAbs.log; });
		Say.that({ HoldAbs.all = Till.ni; HoldAbs.log; });
		Say.that({ HoldAbs.all = Till.nodyn; HoldAbs.log; });
		Say.that({ HoldAbs.all = Till.s; HoldAbs.log; });
	}
}

interface TakerAbs { function put(v:Other):Void; function give():Other; }
enum HasAbs { One(v:Other); Two(i:Int, v:Other); }
class AtAbs implements TakerAbs {
	public static var shared:Other;
	public static var list:Array<Other>;
	public var many:Array<Other>;
	public var own:Other;
	public var log:String = "";
	public var set(default, set):Other;
	public function new(v:Other) own = v;
	function set_set(z:Other):Other { log += (z == null ? "null" : z.tell()); return z; }
	public function put(v:Other):Void own = v;
	public function give():Other return own;
	public static function take(z:Other):String return "" + (z == null ? "null" : z.tell());
	public static function maybe(?z:Other):String return "" + (z == null ? "null" : z.tell());
	public static function second(i:Int, z:Other):String return i + "" + (z == null ? "null" : z.tell());
	public static function rest(...l:Other):String return [for (z in l) "" + (z == null ? "null" : z.tell())].join(",");
}
class SubAbs extends AtAbs {
	public function new(v:Other) super(v);
	public function pass(v:Other):Void super.put(v);
}
class OverAbs extends AtAbs { public function new(v:Other, i:Int) { super(v); } }
abstract HoldAbs(Int) {
	public static var log:String = "";
	public static var all(default, set):Other;
	static function set_all(z:Other):Other { log = "" + (z == null ? "null" : z.tell()); return z; }
	public var prop(never, set):Other;
	function set_prop(z:Other):Other { log = "" + (z == null ? "null" : z.tell()); return z; }
	public function new() this = 0;
	public function take(z:Other):String return "" + (z == null ? "null" : z.tell());
	public function two(i:Int, z:Other):String return i + "" + (z == null ? "null" : z.tell());
	public function through(z:Other):String return take(z);
	@:arrayAccess function put(i:Int, z:Other):Other { log = "" + (z == null ? "null" : z.tell()); return z; }
}
abstract KeptAbs(Other) { public function new(v:Other) this = v; public function raw():Other return this; }
class ExtAbs { static function ext(i:Int, z:Other):String return i + "" + (z == null ? "null" : z.tell()); public static function call(z:Other):String return ext(1, z); }
