package twins.options;

import haxe.ds.Either;
import haxe.ds.Option;
import twins.options.Till;

/** `Option` written where the type is known. */
class Placed {
	public static function locals():Void {
		Say.that({ var o:Option<Cents> = Some(1.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(1.5); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(Cents.make(1.5)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(new Cents(150)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(new Cents(150)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some((1.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some((1.5 : Cents)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(1.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(1.5); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(Cents.make(1.5)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(new Cents(150)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some(new Cents(150)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some((1.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = Some((1.5 : Cents)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Maybe = None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(1.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(1.5); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(Cents.make(1.5)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(new Cents(150)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some(new Cents(150)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some((1.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = Some((1.5 : Cents)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents>; o = None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(1.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(1.5); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(Cents.make(1.5)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(new Cents(150)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some(new Cents(150)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some((1.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = Some((1.5 : Cents)); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = None; o = None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Some(1.5); o.match(Some(_)); });
		Say.that({ var o:Option<Cents> = Some(1.5); Type.enumConstructor(o) + Type.enumParameters(o).length; });
	}

	public static function statics():Void {
		Say.that({ Till.reset(); Till.opt = Some(1.5); switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some(1.5); switch (Till.opt) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some(Cents.make(1.5)); switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some(Cents.make(1.5)); switch (Till.opt) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some(new Cents(150)); switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some(new Cents(150)); switch (Till.opt) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some((1.5 : Cents)); switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = Some((1.5 : Cents)); switch (Till.opt) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = None; switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.opt = None; switch (Till.opt) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function fields():Void {
		Say.that({ var t = new Till(); t.own = Some(1.5); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some(1.5); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some(Cents.make(1.5)); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some(Cents.make(1.5)); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some(new Cents(150)); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some(new Cents(150)); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some((1.5 : Cents)); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = Some((1.5 : Cents)); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = None; switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); t.own = None; switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(1.5)); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(1.5)); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(Cents.make(1.5))); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(Cents.make(1.5))); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(new Cents(150))); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some(new Cents(150))); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some((1.5 : Cents))); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(Some((1.5 : Cents))); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(None); switch (t.own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(None); switch (t.own) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Option<Cents>> = [Some(1.5)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some(1.5)]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some(Cents.make(1.5))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some(Cents.make(1.5))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some(new Cents(150))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some(new Cents(150))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some((1.5 : Cents))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [Some((1.5 : Cents))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(1.5)); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(1.5)); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(Cents.make(1.5))); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(Cents.make(1.5))); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(new Cents(150))); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some(new Cents(150))); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some((1.5 : Cents))); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(Some((1.5 : Cents))); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(None); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = []; l.push(None); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(1.5); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(1.5); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(Cents.make(1.5)); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(Cents.make(1.5)); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(new Cents(150)); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some(new Cents(150)); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some((1.5 : Cents)); switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = Some((1.5 : Cents)); switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = None; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [None]; l[0] = None; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(1.5)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(1.5)]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(Cents.make(1.5))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(Cents.make(1.5))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(new Cents(150))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some(new Cents(150))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some((1.5 : Cents))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) Some((1.5 : Cents))]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) None]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var l:Array<Option<Cents>> = [for (i in 0...1) None]; switch (l[0]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function maps():Void {
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(1.5)]; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(1.5)]; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(Cents.make(1.5))]; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(Cents.make(1.5))]; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(new Cents(150))]; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some(new Cents(150))]; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some((1.5 : Cents))]; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => Some((1.5 : Cents))]; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => None]; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = ["k" => None]; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some(Cents.make(1.5)); switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some(Cents.make(1.5)); switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some(new Cents(150)); switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some(new Cents(150)); switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some((1.5 : Cents)); switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = Some((1.5 : Cents)); switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = None; switch (m["k"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var m:Map<String, Option<Cents>> = []; m["k"] = None; switch (m["k"]) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function structures():Void {
		Say.that({ var s:{o:Option<Cents>} = {o: Some(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some(Cents.make(1.5))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some(Cents.make(1.5))}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some(new Cents(150))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some(new Cents(150))}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some((1.5 : Cents))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: Some((1.5 : Cents))}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(1.5), e: Left(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(1.5), e: Left(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(Cents.make(1.5)), e: Left(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(Cents.make(1.5)), e: Left(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(new Cents(150)), e: Left(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some(new Cents(150)), e: Left(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some((1.5 : Cents)), e: Left(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: Some((1.5 : Cents)), e: Left(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(1.5); switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(1.5); switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(Cents.make(1.5)); switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(Cents.make(1.5)); switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(new Cents(150)); switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some(new Cents(150)); switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some((1.5 : Cents)); switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = Some((1.5 : Cents)); switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = None; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:{o:Option<Cents>} = {o: None}; s.o = None; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function checked():Void {
		Say.that({ var o = (Some(1.5) : Option<Cents>); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = (Some(1.5) : Option<Cents>); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o = (Some(Cents.make(1.5)) : Option<Cents>); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = (Some(Cents.make(1.5)) : Option<Cents>); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o = (Some(new Cents(150)) : Option<Cents>); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = (Some(new Cents(150)) : Option<Cents>); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o = (Some((1.5 : Cents)) : Option<Cents>); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = (Some((1.5 : Cents)) : Option<Cents>); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o = (None : Option<Cents>); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = (None : Option<Cents>); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}

	public static function chosen():Void {
		Say.that({ var o:Option<Cents> = Till.yes ? Some(1.5) : None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some(1.5) : None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some(Cents.make(1.5)) : None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some(Cents.make(1.5)) : None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some(new Cents(150)) : None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some(new Cents(150)) : None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some((1.5 : Cents)) : None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? Some((1.5 : Cents)) : None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? None : None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = Till.yes ? None : None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(1.5); case false: None; }; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(1.5); case false: None; }; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(Cents.make(1.5)); case false: None; }; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(Cents.make(1.5)); case false: None; }; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(new Cents(150)); case false: None; }; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some(new Cents(150)); case false: None; }; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some((1.5 : Cents)); case false: None; }; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: Some((1.5 : Cents)); case false: None; }; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: None; case false: None; }; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = switch (Till.yes) { case true: None; case false: None; }; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(1.5) catch (e:Dynamic) None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(1.5) catch (e:Dynamic) None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(Cents.make(1.5)) catch (e:Dynamic) None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(Cents.make(1.5)) catch (e:Dynamic) None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(new Cents(150)) catch (e:Dynamic) None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some(new Cents(150)) catch (e:Dynamic) None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some((1.5 : Cents)) catch (e:Dynamic) None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try Some((1.5 : Cents)) catch (e:Dynamic) None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try None catch (e:Dynamic) None; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Option<Cents> = try None catch (e:Dynamic) None; switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch ((Till.yes ? Till.opt : None)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = (Till.yes ? Till.opt : None); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = (Till.yes ? Till.opt : None); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [(Till.yes ? Till.opt : None)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: (Till.yes ? Till.opt : None)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); Till.get((Till.yes ? Till.opt : None)); });
		Say.that({ Till.reset(); Till.or((Till.yes ? Till.opt : None), Cents.make(9)).show(); });
		Say.that({ Till.reset(); var o = (Till.yes ? Till.opt : None); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var r = "-"; switch ((Till.yes ? Till.opt : None)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); switch ((Till.yes ? Till.opt : None)) { case Some(_.show() => t): t; case None: "none"; } });
	}

	public static function enums():Void {
		Say.that({ var w = Wrap.Held(Some(1.5)); switch (w) { case Held(o): switch (o) { case Some(v): v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some(1.5)); switch (w) { case Held(o): switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some(Cents.make(1.5))); switch (w) { case Held(o): switch (o) { case Some(v): v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some(Cents.make(1.5))); switch (w) { case Held(o): switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some(new Cents(150))); switch (w) { case Held(o): switch (o) { case Some(v): v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some(new Cents(150))); switch (w) { case Held(o): switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some((1.5 : Cents))); switch (w) { case Held(o): switch (o) { case Some(v): v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(Some((1.5 : Cents))); switch (w) { case Held(o): switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(None); switch (w) { case Held(o): switch (o) { case Some(v): v.show(); case None: "none"; }; case _: "other"; } });
		Say.that({ var w = Wrap.Held(None); switch (w) { case Held(o): switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; case _: "other"; } });
	}

	public static function functions():Void {
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v): v.show(); case None: "none"; }; f(Some(1.5)); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; f(Some(1.5)); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v): v.show(); case None: "none"; }; f(Some(Cents.make(1.5))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; f(Some(Cents.make(1.5))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v): v.show(); case None: "none"; }; f(Some(new Cents(150))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; f(Some(new Cents(150))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v): v.show(); case None: "none"; }; f(Some((1.5 : Cents))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; f(Some((1.5 : Cents))); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v): v.show(); case None: "none"; }; f(None); });
		Say.that({ var f = function(o:Option<Cents>) return switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; f(None); });
		Say.that({ var f = function():Option<Cents> return Some(1.5); var o = f(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some(1.5); var o = f(); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some(Cents.make(1.5)); var o = f(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some(Cents.make(1.5)); var o = f(); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some(new Cents(150)); var o = f(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some(new Cents(150)); var o = f(); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some((1.5 : Cents)); var o = f(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return Some((1.5 : Cents)); var o = f(); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return None; var o = f(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = function():Option<Cents> return None; var o = f(); switch (o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
	}
}
