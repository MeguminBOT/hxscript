package twins.places;

import twins.places.Till;

/** Every place a value can go to, where another abstract or null is declared. */
class MaybeAbstracts {
	public static function variables():Void {
		Say.that({ var z:Null<Other> = Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = new Other("-"); z = Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = new Other("-"); z = Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = new Other("-"); z = Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = new Other("-"); z = Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.noword : Null<Other>); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.i : Null<Other>); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.ni : Null<Other>); (z == null ? "null" : z.tell()); });
		Say.that({ var z = (Till.nodyn : Null<Other>); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { var q = Till.noword; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { var q = Till.i; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { var q = Till.ni; q; }; (z == null ? "null" : z.tell()); });
		Say.that({ var q:Null<Other> = null; var z:Null<Other> = q ?? Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = null; z ??= Till.nodyn; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = (Till.noword); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = (Till.i); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = (Till.ni); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = (Till.nodyn); (z == null ? "null" : z.tell()); });
	}

	public static function branches():Void {
		Say.that({ var z:Null<Other> = Till.yes ? Till.noword : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.yes ? Till.i : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.yes ? Till.ni : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = Till.yes ? Till.nodyn : new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) Till.noword; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) Till.i; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) Till.ni; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) Till.nodyn; else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { 1; Till.noword; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { 1; Till.i; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { 1; Till.ni; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = { 1; Till.nodyn; }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = switch (1) { case 1: Till.noword; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = switch (1) { case 1: Till.i; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = switch (1) { case 1: Till.ni; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = switch (1) { case 1: Till.nodyn; case _: new Other("-"); }; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try Till.noword catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try Till.i catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try Till.ni catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try Till.nodyn catch (e:Dynamic) new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) { switch (1) { case 1: try { Till.noword; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) { switch (1) { case 1: try { Till.i; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) { switch (1) { case 1: try { Till.ni; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = if (Till.yes) { switch (1) { case 1: try { Till.nodyn; } catch (e:Dynamic) new Other("-"); case _: new Other("-"); } } else new Other("-"); (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try { throw "x"; } catch (e:Dynamic) Till.noword; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try { throw "x"; } catch (e:Dynamic) Till.i; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try { throw "x"; } catch (e:Dynamic) Till.ni; (z == null ? "null" : z.tell()); });
		Say.that({ var z:Null<Other> = try { throw "x"; } catch (e:Dynamic) Till.nodyn; (z == null ? "null" : z.tell()); });
	}

	public static function arguments():Void {
		Say.that(AtNAbs.take(Till.noword));
		Say.that(AtNAbs.take(Till.i));
		Say.that(AtNAbs.take(Till.ni));
		Say.that(AtNAbs.take(Till.nodyn));
		Say.that(AtNAbs.maybe(Till.noword));
		Say.that(AtNAbs.maybe(Till.i));
		Say.that(AtNAbs.maybe(Till.ni));
		Say.that(AtNAbs.maybe(Till.nodyn));
		Say.that(AtNAbs.second(1, Till.noword));
		Say.that(AtNAbs.second(1, Till.i));
		Say.that(AtNAbs.second(1, Till.ni));
		Say.that(AtNAbs.second(1, Till.nodyn));
		Say.that(AtNAbs.rest(Till.noword));
		Say.that(AtNAbs.rest(Till.i));
		Say.that(AtNAbs.rest(Till.ni));
		Say.that(AtNAbs.rest(Till.nodyn));
		Say.that({ var f = (z:Null<Other>) -> "" + (z == null ? "null" : z.tell()); f(Till.noword); });
		Say.that({ var f = (z:Null<Other>) -> "" + (z == null ? "null" : z.tell()); f(Till.i); });
		Say.that({ var f = (z:Null<Other>) -> "" + (z == null ? "null" : z.tell()); f(Till.ni); });
		Say.that({ var f = (z:Null<Other>) -> "" + (z == null ? "null" : z.tell()); f(Till.nodyn); });
		Say.that({ function f(z:Null<Other>):String return "" + (z == null ? "null" : z.tell()); f(Till.noword); });
		Say.that({ function f(z:Null<Other>):String return "" + (z == null ? "null" : z.tell()); f(Till.i); });
		Say.that({ function f(z:Null<Other>):String return "" + (z == null ? "null" : z.tell()); f(Till.ni); });
		Say.that({ function f(z:Null<Other>):String return "" + (z == null ? "null" : z.tell()); f(Till.nodyn); });
		Say.that({ var f = AtNAbs.take.bind(Till.noword); f(); });
		Say.that({ var f = AtNAbs.take.bind(Till.i); f(); });
		Say.that({ var f = AtNAbs.take.bind(Till.ni); f(); });
		Say.that({ var f = AtNAbs.take.bind(Till.nodyn); f(); });
		Say.that(ExtNAbs.call(Till.noword));
		Say.that(ExtNAbs.call(Till.i));
		Say.that(ExtNAbs.call(Till.ni));
		Say.that(ExtNAbs.call(Till.nodyn));
		Say.that({ var o:{f:Null<Other>->String} = {f: AtNAbs.take}; o.f(Till.noword); });
		Say.that({ var o:{f:Null<Other>->String} = {f: AtNAbs.take}; o.f(Till.i); });
		Say.that({ var o:{f:Null<Other>->String} = {f: AtNAbs.take}; o.f(Till.ni); });
		Say.that({ var o:{f:Null<Other>->String} = {f: AtNAbs.take}; o.f(Till.nodyn); });
		Say.that({ var f = AtNAbs.take; f(Till.noword); });
		Say.that({ var f = AtNAbs.take; f(Till.i); });
		Say.that({ var f = AtNAbs.take; f(Till.ni); });
		Say.that({ var f = AtNAbs.take; f(Till.nodyn); });
	}

	public static function argumentsMore():Void {
		Say.that({ var f:Null<Other>->String = AtNAbs.take; f(Till.noword); });
		Say.that({ var f:Null<Other>->String = AtNAbs.take; f(Till.i); });
		Say.that({ var f:Null<Other>->String = AtNAbs.take; f(Till.ni); });
		Say.that({ var f:Null<Other>->String = AtNAbs.take; f(Till.nodyn); });
		Say.that({ var l = [AtNAbs.take]; l[0](Till.noword); });
		Say.that({ var l = [AtNAbs.take]; l[0](Till.i); });
		Say.that({ var l = [AtNAbs.take]; l[0](Till.ni); });
		Say.that({ var l = [AtNAbs.take]; l[0](Till.nodyn); });
		Say.that({ var z = Till.same(new Other("-"), Till.noword); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.i); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.ni); (z == null ? "null" : z.tell()); });
		Say.that({ var z = Till.same(new Other("-"), Till.nodyn); (z == null ? "null" : z.tell()); });
	}

	public static function results():Void {
		Say.that({ function f():Null<Other> return Till.noword; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> return Till.i; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> return Till.ni; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> return Till.nodyn; var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Null<Other> = () -> (Till.noword : Null<Other>); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Null<Other> = () -> (Till.i : Null<Other>); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Null<Other> = () -> (Till.ni : Null<Other>); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ var f:Void->Null<Other> = () -> (Till.nodyn : Null<Other>); var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Null<Other> { if (q == 1) return Till.noword; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Null<Other> { if (q == 1) return Till.i; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Null<Other> { if (q == 1) return Till.ni; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f(q:Int):Null<Other> { if (q == 1) return Till.nodyn; return new Other("-"); } var z = f(1); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> { for (i in 0...3) if (i == 1) return Till.noword; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> { for (i in 0...3) if (i == 1) return Till.i; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> { for (i in 0...3) if (i == 1) return Till.ni; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
		Say.that({ function f():Null<Other> { for (i in 0...3) if (i == 1) return Till.nodyn; return new Other("-"); } var z = f(); (z == null ? "null" : z.tell()); });
	}

	public static function fields():Void {
		Say.that({ var z = new AtNAbs(Till.noword).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtNAbs(Till.i).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtNAbs(Till.ni).own; (z == null ? "null" : z.tell()); });
		Say.that({ var z = new AtNAbs(Till.nodyn).own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.own = Till.noword; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.own = Till.i; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.own = Till.ni; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.own = Till.nodyn; var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.put(Till.noword); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.put(Till.i); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.put(Till.ni); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.put(Till.nodyn); var z = o.own; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.set = Till.noword; o.log; });
		Say.that({ var o = new AtNAbs(new Other("-")); o.set = Till.i; o.log; });
		Say.that({ var o = new AtNAbs(new Other("-")); o.set = Till.ni; o.log; });
		Say.that({ var o = new AtNAbs(new Other("-")); o.set = Till.nodyn; o.log; });
		Say.that({ AtNAbs.shared = Till.noword; var z = AtNAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.shared = Till.i; var z = AtNAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.shared = Till.ni; var z = AtNAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.shared = Till.nodyn; var z = AtNAbs.shared; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.held = Till.noword; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.held = Till.i; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.held = Till.ni; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.held = Till.nodyn; var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.put(Till.noword); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.put(Till.i); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.put(Till.ni); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(new Other("-")); p.put(Till.nodyn); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(Till.noword); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(Till.i); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(Till.ni); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ var p = new Purse<Null<Other>>(Till.nodyn); var z = p.held; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.list = [Till.noword]; var z = AtNAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.list = [Till.i]; var z = AtNAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.list = [Till.ni]; var z = AtNAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ AtNAbs.list = [Till.nodyn]; var z = AtNAbs.list[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.many = [Till.noword]; o.many.push(Till.noword); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.many = [Till.i]; o.many.push(Till.i); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.many = [Till.ni]; o.many.push(Till.ni); var z = o.many[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var o = new AtNAbs(new Other("-")); o.many = [Till.nodyn]; o.many.push(Till.nodyn); var z = o.many[1]; (z == null ? "null" : z.tell()); });
	}

	public static function methods():Void {
		Say.that({ var t:TakerNAbs = new AtNAbs(new Other("-")); t.put(Till.noword); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerNAbs = new AtNAbs(new Other("-")); t.put(Till.i); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerNAbs = new AtNAbs(new Other("-")); t.put(Till.ni); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t:TakerNAbs = new AtNAbs(new Other("-")); t.put(Till.nodyn); var z = t.give(); (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(Till.noword); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(Till.i); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(Till.ni); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(Till.nodyn); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(new Other("-")); t.pass(Till.noword); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(new Other("-")); t.pass(Till.i); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(new Other("-")); t.pass(Till.ni); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new SubNAbs(new Other("-")); t.pass(Till.nodyn); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldNAbs(); h.take(Till.noword); });
		Say.that({ var h = new HoldNAbs(); h.take(Till.i); });
		Say.that({ var h = new HoldNAbs(); h.take(Till.ni); });
		Say.that({ var h = new HoldNAbs(); h.take(Till.nodyn); });
		Say.that({ var h = new HoldNAbs(); h.two(1, Till.noword); });
		Say.that({ var h = new HoldNAbs(); h.two(1, Till.i); });
		Say.that({ var h = new HoldNAbs(); h.two(1, Till.ni); });
		Say.that({ var h = new HoldNAbs(); h.two(1, Till.nodyn); });
		Say.that({ var h = new HoldNAbs(); h.through(Till.noword); });
		Say.that({ var h = new HoldNAbs(); h.through(Till.i); });
		Say.that({ var h = new HoldNAbs(); h.through(Till.ni); });
		Say.that({ var h = new HoldNAbs(); h.through(Till.nodyn); });
		Say.that({ var t = new OverNAbs(Till.noword, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverNAbs(Till.i, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverNAbs(Till.ni, 1); var z = t.own; (z == null ? "null" : z.tell()); });
		Say.that({ var t = new OverNAbs(Till.nodyn, 1); var z = t.own; (z == null ? "null" : z.tell()); });
	}

	public static function structures():Void {
		Say.that({ var o:{v:Null<Other>} = {v: Till.noword}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: Till.i}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: Till.ni}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: Till.nodyn}; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: new Other("-")}; o.v = Till.noword; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: new Other("-")}; o.v = Till.i; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: new Other("-")}; o.v = Till.ni; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{v:Null<Other>} = {v: new Other("-")}; o.v = Till.nodyn; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Null<Other>} = {}; o.v = Till.noword; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Null<Other>} = {}; o.v = Till.i; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Null<Other>} = {}; o.v = Till.ni; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{?v:Null<Other>} = {}; o.v = Till.nodyn; var z = o.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Null<Other>}} = {a: {v: Till.noword}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Null<Other>}} = {a: {v: Till.i}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Null<Other>}} = {a: {v: Till.ni}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var o:{a:{v:Null<Other>}} = {a: {v: Till.nodyn}}; var z = o.a.v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Null<Other>}> = [{v: Till.noword}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Null<Other>}> = [{v: Till.i}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Null<Other>}> = [{v: Till.ni}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<{v:Null<Other>}> = [{v: Till.nodyn}]; var z = l[0].v; (z == null ? "null" : z.tell()); });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Null<Other>> = [Till.noword]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [Till.i]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [Till.ni]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [Till.nodyn]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l[0] = Till.noword; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l[0] = Till.i; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l[0] = Till.ni; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l[0] = Till.nodyn; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.push(Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.push(Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.push(Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.push(Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.insert(0, Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.insert(0, Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.insert(0, Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = []; l.insert(0, Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [for (i in 0...1) Till.noword]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [for (i in 0...1) Till.i]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [for (i in 0...1) Till.ni]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [for (i in 0...1) Till.nodyn]; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Null<Other>>> = [[Till.noword]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Null<Other>>> = [[Till.i]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Null<Other>>> = [[Till.ni]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Array<Null<Other>>> = [[Till.nodyn]]; var z = l[0][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l.unshift(Till.noword); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l.unshift(Till.i); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l.unshift(Till.ni); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l:Array<Null<Other>> = [new Other("-")]; l.unshift(Till.nodyn); var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Null<Other>>(1); l[0] = Till.noword; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Null<Other>>(1); l[0] = Till.i; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Null<Other>>(1); l[0] = Till.ni; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new haxe.ds.Vector<Null<Other>>(1); l[0] = Till.nodyn; var z = l[0]; (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Null<Other>>(); l.add(Till.noword); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Null<Other>>(); l.add(Till.i); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Null<Other>>(); l.add(Till.ni); var z = l.first(); (z == null ? "null" : z.tell()); });
		Say.that({ var l = new List<Null<Other>>(); l.add(Till.nodyn); var z = l.first(); (z == null ? "null" : z.tell()); });
	}

	public static function maps():Void {
		Say.that({ var m:Map<Int, Null<Other>> = [1 => Till.noword]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = [1 => Till.i]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = [1 => Till.ni]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = [1 => Till.nodyn]; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m[1] = Till.noword; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m[1] = Till.i; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m[1] = Till.ni; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m[1] = Till.nodyn; var z = m[1]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m.set(1, Till.noword); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m.set(1, Till.i); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m.set(1, Till.ni); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Null<Other>> = new Map(); m.set(1, Till.nodyn); var z = m.get(1); (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Null<Other>>> = [1 => [Till.noword]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Null<Other>>> = [1 => [Till.i]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Null<Other>>> = [1 => [Till.ni]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
		Say.that({ var m:Map<Int, Array<Null<Other>>> = [1 => [Till.nodyn]]; var z = m[1][0]; (z == null ? "null" : z.tell()); });
	}

	public static function enums():Void {
		Say.that(switch (HasNAbs.One(Till.noword)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.One(Till.i)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.One(Till.ni)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.One(Till.nodyn)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.Two(1, Till.noword)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.Two(1, Till.i)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.Two(1, Till.ni)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that(switch (HasNAbs.Two(1, Till.nodyn)) { case Two(_, z): "" + (z == null ? "null" : z.tell()); case _: "none"; });
		Say.that({ var f = HasNAbs.One; switch (f(Till.noword)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasNAbs.One; switch (f(Till.i)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasNAbs.One; switch (f(Till.ni)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
		Say.that({ var f = HasNAbs.One; switch (f(Till.nodyn)) { case One(z): "" + (z == null ? "null" : z.tell()); case _: "none"; } });
	}

	public static function ofAbstracts():Void {
		Say.that({ var h = new KeptNAbs(Till.noword); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptNAbs(Till.i); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptNAbs(Till.ni); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new KeptNAbs(Till.nodyn); var z = h.raw(); (z == null ? "null" : z.tell()); });
		Say.that({ var h = new HoldNAbs(); h[1] = Till.noword; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h[1] = Till.i; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h[1] = Till.ni; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h[1] = Till.nodyn; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h.prop = Till.noword; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h.prop = Till.i; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h.prop = Till.ni; HoldNAbs.log; });
		Say.that({ var h = new HoldNAbs(); h.prop = Till.nodyn; HoldNAbs.log; });
		Say.that({ HoldNAbs.all = Till.noword; HoldNAbs.log; });
		Say.that({ HoldNAbs.all = Till.i; HoldNAbs.log; });
		Say.that({ HoldNAbs.all = Till.ni; HoldNAbs.log; });
		Say.that({ HoldNAbs.all = Till.nodyn; HoldNAbs.log; });
	}
}

interface TakerNAbs { function put(v:Null<Other>):Void; function give():Null<Other>; }
enum HasNAbs { One(v:Null<Other>); Two(i:Int, v:Null<Other>); }
class AtNAbs implements TakerNAbs {
	public static var shared:Null<Other>;
	public static var list:Array<Null<Other>>;
	public var many:Array<Null<Other>>;
	public var own:Null<Other>;
	public var log:String = "";
	public var set(default, set):Null<Other>;
	public function new(v:Null<Other>) own = v;
	function set_set(z:Null<Other>):Null<Other> { log += (z == null ? "null" : z.tell()); return z; }
	public function put(v:Null<Other>):Void own = v;
	public function give():Null<Other> return own;
	public static function take(z:Null<Other>):String return "" + (z == null ? "null" : z.tell());
	public static function maybe(?z:Null<Other>):String return "" + (z == null ? "null" : z.tell());
	public static function second(i:Int, z:Null<Other>):String return i + "" + (z == null ? "null" : z.tell());
	public static function rest(...l:Null<Other>):String return [for (z in l) "" + (z == null ? "null" : z.tell())].join(",");
}
class SubNAbs extends AtNAbs {
	public function new(v:Null<Other>) super(v);
	public function pass(v:Null<Other>):Void super.put(v);
}
class OverNAbs extends AtNAbs { public function new(v:Null<Other>, i:Int) { super(v); } }
abstract HoldNAbs(Int) {
	public static var log:String = "";
	public static var all(default, set):Null<Other>;
	static function set_all(z:Null<Other>):Null<Other> { log = "" + (z == null ? "null" : z.tell()); return z; }
	public var prop(never, set):Null<Other>;
	function set_prop(z:Null<Other>):Null<Other> { log = "" + (z == null ? "null" : z.tell()); return z; }
	public function new() this = 0;
	public function take(z:Null<Other>):String return "" + (z == null ? "null" : z.tell());
	public function two(i:Int, z:Null<Other>):String return i + "" + (z == null ? "null" : z.tell());
	public function through(z:Null<Other>):String return take(z);
	@:arrayAccess function put(i:Int, z:Null<Other>):Null<Other> { log = "" + (z == null ? "null" : z.tell()); return z; }
}
abstract KeptNAbs(Null<Other>) { public function new(v:Null<Other>) this = v; public function raw():Null<Other> return this; }
class ExtNAbs { static function ext(i:Int, z:Null<Other>):String return i + "" + (z == null ? "null" : z.tell()); public static function call(z:Null<Other>):String return ext(1, z); }
