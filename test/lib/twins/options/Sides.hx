package twins.options;

import haxe.ds.Either;
import haxe.ds.Option;
import twins.options.Till;

/** `Either` in everything that can hold one. */
class Sides {
	public static function structures():Void {
		Say.that({ var s:Pair = {o: None, e: Left(1.5)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: None, e: Left(1.5)}; switch (s.o) { case Some(v) if (v.raw() > 100): v.show(); case Some(v): "low" + v.show(); case None: "none"; }; });
		Say.that({ var s:Pair = {o: None, e: Left(1.5)}; switch (s.e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var s:Pair = {o: None, e: Left(Cents.make(1.5))}; switch (s.e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var s:Pair = {o: None, e: Left(new Cents(150))}; switch (s.e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var s:Pair = {o: None, e: Right("r")}; switch (s.e) { case Left(v): v.show(); case Right(s): s; }; });
	}

	public static function others():Void {
		Say.that(Till.getl(Some([1.5, 2.5])));
		Say.that({ var o:Option<Array<Cents>> = Some([1.5, 2.5]); switch (o) { case Some(l): l[1].show(); case None: "none"; } });
		Say.that({ var o:Option<Array<Cents>> = Some([1.5, 2.5]); switch (o) { case Some([a, b]): a.show() + b.show(); case _: "none"; } });
		Say.that({ var o:Option<Option<Cents>> = Some(Some(1.5)); switch (o) { case Some(Some(v)): v.show(); case _: "none"; } });
		Say.that({ var o:Option<{x:Cents}> = Some({x: 1.5}); switch (o) { case Some(s): s.x.show(); case None: "none"; } });
		Say.that({ var o:Option<{x:Cents}> = Some({x: 1.5}); switch (o) { case Some({x: v}): v.show(); case None: "none"; } });
		Say.that({ var o:Option<Map<String, Cents>> = Some(["k" => 1.5]); switch (o) { case Some(m): m["k"].show(); case None: "none"; } });
		Say.that({ var o:Option<Cents->String> = Some(c -> c.show()); switch (o) { case Some(f): f(1.5); case None: "none"; } });
		Say.that({ var o:Option<Float->Cents> = Some(n -> n); switch (o) { case Some(f): f(1.5).show(); case None: "none"; } });
		Say.that({ var m:Map<Int, Either<Cents, String>> = [1 => Left(1.5)]; switch (m[1]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var m:Map<Int, Either<Cents, String>> = [1 => Left(Cents.make(1.5))]; switch (m[1]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var m:Map<Int, Either<Cents, String>> = [1 => Left(new Cents(150))]; switch (m[1]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var m:Map<Int, Either<Cents, String>> = [1 => Right("r")]; switch (m[1]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); [for (o in Till.opts) switch (o) { case Some(v): v.show(); case None: "none"; }].join(","); });
		Say.that({ Till.reset(); var r = []; for (k => o in Till.byName) switch (o) { case Some(v): r.push(k + v.show()); case None: r.push(k); } r.sort(Reflect.compare); r.join(","); });
		Say.that({ Till.reset(); Till.opts.map(o -> switch (o) { case Some(v): v.show(); case None: "none"; }).join(","); });
		Say.that({ Till.reset(); Till.opts.map(Till.get).join(","); });
		Say.that({ var a:Option<Cents> = Some(1.5); var b:Option<Cents> = Some(1.5); Type.enumEq(a, b); });
		Say.that({ var o:Option<Int> = Some(3); switch (o) { case Some(v): "" + (v + 1); case None: "none"; } });
		Say.that({ var o:Option<Float> = Some(3); switch (o) { case Some(v): "" + v / 2; case None: "none"; } });
		Say.that({ var o:Option<String> = Some("a"); switch (o) { case Some(v): v.toUpperCase(); case None: "none"; } });
		Say.that({ var o = Some(3); switch (o) { case Some(v): "" + (v + 1); case None: "none"; } });
		Say.that({ var o = Some("a"); switch (o) { case Some(v): v.toUpperCase(); case None: "none"; } });
	}

	public static function locals():Void {
		Say.that({ var e:Either<Cents, String> = Left(1.5); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Till.yes ? Left(1.5) : Right("n"); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Left(Cents.make(1.5)); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Till.yes ? Left(Cents.make(1.5)) : Right("n"); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Left(new Cents(150)); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Till.yes ? Left(new Cents(150)) : Right("n"); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Right("r"); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<Cents, String> = Till.yes ? Right("r") : Right("n"); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var e:Either<String, Cents> = Right(1.5); switch (e) { case Left(s): s; case Right(v): v.show(); }; });
		Say.that({ var e:Either<String, Cents> = Right(Cents.make(1.5)); switch (e) { case Left(s): s; case Right(v): v.show(); }; });
		Say.that({ var e:Either<String, Cents> = Left("l"); switch (e) { case Left(s): s; case Right(v): v.show(); }; });
	}

	public static function statics():Void {
		Say.that({ Till.reset(); Till.ei = Left(1.5); switch (Till.ei) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); Till.ei = Left(Cents.make(1.5)); switch (Till.ei) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); Till.ei = Left(new Cents(150)); switch (Till.ei) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); Till.ei = Right("r"); switch (Till.ei) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); Till.ie = Right(1.5); switch (Till.ie) { case Left(s): s; case Right(v): v.show(); }; });
		Say.that({ Till.reset(); Till.ie = Right(Cents.make(1.5)); switch (Till.ie) { case Left(s): s; case Right(v): v.show(); }; });
		Say.that({ Till.reset(); Till.ie = Left("l"); switch (Till.ie) { case Left(s): s; case Right(v): v.show(); }; });
	}

	public static function lists():Void {
		Say.that({ var l:Array<Either<Cents, String>> = [Left(1.5)]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var l:Array<Either<Cents, String>> = [Left(Cents.make(1.5))]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var l:Array<Either<Cents, String>> = [Left(new Cents(150))]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ var l:Array<Either<Cents, String>> = [Right("r")]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
	}

	public static function handed():Void {
		Say.that(Till.gete(Left(1.5)));
		Say.that(Till.gete(Left(Cents.make(1.5))));
		Say.that(Till.gete(Left(new Cents(150))));
		Say.that(Till.gete(Right("r")));
	}

	public static function withoutType():Void {
		Say.that({ Till.reset(); switch (Till.ei) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var e = Till.ei; switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var l = [Till.ei]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); switch (Till.gives(0)) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var e = Till.gives(0); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var l = [Till.gives(0)]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); switch (Till.gives(1)) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var e = Till.gives(1); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var l = [Till.gives(1)]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); switch (Till.gives(2)) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var e = Till.gives(2); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var l = [Till.gives(2)]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); switch (Till.left(Cents.make(1.5))) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var e = Till.left(Cents.make(1.5)); switch (e) { case Left(v): v.show(); case Right(s): s; }; });
		Say.that({ Till.reset(); var l = [Till.left(Cents.make(1.5))]; switch (l[0]) { case Left(v): v.show(); case Right(s): s; }; });
	}

	public static function fields():Void {
		Say.that(switch (new Till().own2) { case Left(c): c.show(); case Right(l): l[1].show(); });
		Say.that({ var t = new Till(); t.own2 = Left(1.5); switch (t.own2) { case Left(c): c.show(); case Right(l): l[1].show(); } });
		Say.that({ var t = new Till(); t.own2 = Right([3.5]); switch (t.own2) { case Left(c): c.show(); case Right(l): l[0].show(); } });
	}
}
