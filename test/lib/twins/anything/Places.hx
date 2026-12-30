package twins.anything;

import twins.anything.Till;

/** What is declared `Any`, which Haxe takes for a type of its own where it looks for a conversion. */
class Places {
	public static function into():Void {
		Say.that({ var w:Any = new Out(1); Std.string(w); });
		Say.that({ var w:Any = new OutAny(1); Std.string(w); });
		Say.that({ var w:Any = new OutText(1); Std.string(w); });
		Say.that({ var w:Dynamic = new Out(1); Std.string(w); });
		Say.that({ var w:Dynamic = new OutAny(1); Std.string(w); });
		Say.that({ var w:Dynamic = new OutText(1); Std.string(w); });
		Say.that({ var w:Any = null; w = new Out(2); Std.string(w); });
		Say.that({ var w:Any; w = new OutAny(2); Std.string(w); });
		Say.that({ var o = new Out(3); var w:Any = o; Std.string(w); });
		Say.that({ var o = new OutAny(3); var w:Any = o; Std.string(w); });
		Say.that(Std.string((new Out(4) : Any)));
		Say.that(Std.string((new OutAny(4) : Any)));
		Say.that({ var w:Any = Till.yes ? new Out(5) : new Out(6); Std.string(w); });
		Say.that({ var w:Any = if (Till.yes) new OutAny(5) else new OutAny(6); Std.string(w); });
		Say.that({ var w:Any = switch (Till.yes) { case true: new Out(5); case false: null; }; Std.string(w); });
		Say.that({ var w:Any = { var o = new Out(7); o; }; Std.string(w); });
		Say.that({ var w:Null<Any> = new Out(8); Std.string(w); });
		Say.that({ var w:Null<Any> = new OutAny(8); Std.string(w); });
	}

	public static function handed():Void {
		Say.that(Till.tell(new Out(1)));
		Say.that(Till.tell(new OutAny(1)));
		Say.that(Till.tell(new OutText(1)));
		Say.that({ var o = new Out(2); Till.tell(o); });
		Say.that(Till.maybe(new Out(3)));
		Say.that(Till.maybe(new OutAny(3), 4));
		Say.that(Till.perhaps(new Out(5)));
		Say.that(Till.all(new Out(1), new OutAny(2), 3));
		Say.that(Std.string(Till.pass(new Out(6))));
		Say.that(Std.string(Till.loose(new Out(6))));
		Say.that(Std.string(Till.out(7)));
		Say.that(Std.string(Till.outEither(1)));
		Say.that(Std.string(Till.outEither(2)));
		Say.that({ var f = function(v:Any) return Std.string(v); f(new Out(8)); });
		Say.that({ var f:Any->String = v -> Std.string(v); f(new OutAny(8)); });
		Say.that({ var f = Till.tell; f(new Out(9)); });
	}

	public static function kept():Void {
		Say.that({ var h = new Holder(new Out(1)); Std.string(h.any) + Std.string(h.first); });
		Say.that({ var h = new Holder(); h.any = new Out(2); h.loose = new Out(2); Std.string(h.any) + Std.string(h.loose); });
		Say.that({ var h = new Holder(); h.given = new Out(3); Std.string(h.given); });
		Say.that({ var h = new Holder(); h.given = new OutAny(3); Std.string(h.given); });
		Say.that({ Till.held = new Out(4); Std.string(Till.held); });
		Say.that({ var r:Row = {any: new Out(5)}; Std.string(r.any) + r.more; });
		Say.that({ var r:Row = {any: new OutAny(5), more: new Out(6)}; r.any = new Out(7); Std.string(r.any) + Std.string(r.more); });
		Say.that({ var l:Array<Any> = [new Out(1), new OutAny(2), 3]; Std.string(l); });
		Say.that({ var l:Array<Any> = []; l.push(new Out(4)); l[1] = new OutAny(5); Std.string(l); });
		Say.that({ var m:Map<String, Any> = ["a" => new Out(1)]; m["b"] = new OutAny(2); m.set("c", new Out(3)); Std.string(m["a"]) + m["b"] + m.get("c"); });
	}

	public static function outOf():Void {
		var a:Any = "x";
		var d:Dynamic = "x";
		Say.that({ var i:In = a; i.show(); });
		Say.that({ var i:In = d; i.show(); });
		Say.that({ var i:InAny = a; i.show(); });
		Say.that({ var i:InAny = d; i.show(); });
		Say.that({ var i:InText = a; i.show(); });
		Say.that({ var i:InText = d; i.show(); });
		Say.that({ var i:In = null; i = a; i.show(); });
		Say.that((a : In).show());
		Say.that((d : In).show());
		Say.that((a : InAny).show());
		Say.that(Till.into(a));
		Say.that(Till.into(d));
		Say.that(Till.intoAny(a));
		Say.that(Till.intoText(a));
		Say.that(Till.into(Till.pass("y")));
		Say.that(Till.into(Till.open("y")));
		Say.that({ var i:In = Till.yes ? a : null; i.show(); });
	}

	public static function outOfOthers():Void {
		Say.that({ var i:In = Till.texts[1]; i.show(); });
		Say.that([for (t in Till.texts) Till.into(t)]);
		Say.that({ var h = new Holder("h"); var i:In = h.any; i.show(); });
		Say.that({ var h = new Holder("h"); h.loose = "l"; var i:In = h.loose; i.show(); });
		Say.that({ var r:Row = {any: "r"}; var i:In = r.any; i.show(); });
		Say.that({ var m:Map<String, Any> = ["a" => "m"]; var i:In = m["a"]; i.show(); });
		Say.that({ var w = Till.pass("w"); var i:In = w; i.show(); });
		Say.that({ var w = Till.same(Till.pass("s")); var i:In = w; i.show(); });
		Say.that({ var i:In = Till.listOf(Till.pass("l"))[0]; i.show(); });
		Say.that({ var l:Array<In> = [Till.pass("a"), Till.open("b")]; [for (i in l) i.show()]; });
		Say.that({ var f = function(v:Any):In return v; f("f").show(); });
		Say.that({ var f = function(v:Dynamic):In return v; f("f").show(); });
	}

	public static function between():Void {
		Say.that({ var a:Any = "x"; var d:Dynamic = a; var i:In = d; i.show(); });
		Say.that({ var d:Dynamic = "x"; var a:Any = d; var i:In = a; i.show(); });
		Say.that({ var a:Any = 5; var n:Int = a; n + 1; });
		Say.that({ var a:Any = 5; var n:Float = a; n + 0.5; });
		Say.that({ var a:Any = "x"; var t:String = a; t + 1; });
		Say.that({ var a:Any = [1, 2]; var l:Array<Int> = a; l.length; });
		Say.that({ var a:Any = new Holder("q"); var h:Holder = a; Std.string(h.any); });
		Say.that({ var a:Any = "x"; Std.isOfType(a, String); });
		Say.that({ var a:Any = "x"; cast(a, String) + "y"; });
		Say.that({ var a:Any = "x"; var b:Any = "x"; a == b; });
		Say.that({ var a:Any = null; a == null; });
		Say.that({ var a:Any = "x"; switch (a) { case "x": 1; case _: 2; } });
	}
}
