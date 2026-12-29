package twins.converted;

import twins.converted.Till;

/** Values of enums with type parameters, matched. */
class Matched {
	public static function answers():Void {
		Say.that({ switch (Till.some(2.5)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var d:Cents = switch (Till.some(2.5)) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ switch (Till.some(2.5)) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ switch (Till.some(2.5)) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var r = ""; for (i in 0...2) r += switch (Till.some(2.5)) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ switch (Till.gen(2.5).some()) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var d:Cents = switch (Till.gen(2.5).some()) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ switch (Till.gen(2.5).some()) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ switch (Till.gen(2.5).some()) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var r = ""; for (i in 0...2) r += switch (Till.gen(2.5).some()) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var f = (v:Cents) -> Some(v); switch (f(2.5)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var f = (v:Cents) -> Some(v); var d:Cents = switch (f(2.5)) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var f = (v:Cents) -> Some(v); switch (f(2.5)) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var f = (v:Cents) -> Some(v); switch (f(2.5)) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var f = (v:Cents) -> Some(v); var r = ""; for (i in 0...2) r += switch (f(2.5)) { case Some(v): Till.takes(v); case None: "none"; }; r; });
	}

	public static function variables():Void {
		Say.that({ var o:Opt<Cents> = Some(2.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Opt<Cents> = Some(2.5); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:Opt<Cents> = Some(2.5); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:Opt<Cents> = Some(2.5); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:Opt<Cents> = Some(2.5); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o = Some((2.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = Some((2.5 : Cents)); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o = Some((2.5 : Cents)); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o = Some((2.5 : Cents)); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o = Some((2.5 : Cents)); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o = Some(new Cents(250)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = Some(new Cents(250)); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o = Some(new Cents(250)); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o = Some(new Cents(250)); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o = Some(new Cents(250)); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o:Array<Opt<Cents>> = [None, Some(2.5)]; switch (o[1]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Array<Opt<Cents>> = [None, Some(2.5)]; var d:Cents = switch (o[1]) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:Array<Opt<Cents>> = [None, Some(2.5)]; switch (o[1]) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:Array<Opt<Cents>> = [None, Some(2.5)]; switch (o[1]) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:Array<Opt<Cents>> = [None, Some(2.5)]; var r = ""; for (i in 0...2) r += switch (o[1]) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o:Null<Opt<Cents>> = Some(2.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Null<Opt<Cents>> = Some(2.5); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:Null<Opt<Cents>> = Some(2.5); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:Null<Opt<Cents>> = Some(2.5); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:Null<Opt<Cents>> = Some(2.5); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o = Till.some(2.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o = Till.some(2.5); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o = Till.some(2.5); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o = Till.some(2.5); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o = Till.some(2.5); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o:Opt<Cents> = None; o = Some(2.5); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Opt<Cents> = None; o = Some(2.5); var d:Cents = switch (o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:Opt<Cents> = None; o = Some(2.5); switch (o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:Opt<Cents> = None; o = Some(2.5); switch (o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:Opt<Cents> = None; o = Some(2.5); var r = ""; for (i in 0...2) r += switch (o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
	}

	public static function checks():Void {
		Say.that({ switch ((Some(2.5) : Opt<Cents>)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var d:Cents = switch ((Some(2.5) : Opt<Cents>)) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ switch ((Some(2.5) : Opt<Cents>)) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ switch ((Some(2.5) : Opt<Cents>)) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var r = ""; for (i in 0...2) r += switch ((Some(2.5) : Opt<Cents>)) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ switch ((Some(new Cents(250)) : Opt<Cents>)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var d:Cents = switch ((Some(new Cents(250)) : Opt<Cents>)) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ switch ((Some(new Cents(250)) : Opt<Cents>)) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ switch ((Some(new Cents(250)) : Opt<Cents>)) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var r = ""; for (i in 0...2) r += switch ((Some(new Cents(250)) : Opt<Cents>)) { case Some(v): Till.takes(v); case None: "none"; }; r; });
	}

	public static function fields():Void {
		Say.that({ var t = new Till(); switch (t.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); var d:Cents = switch (t.o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var t = new Till(); switch (t.o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var t = new Till(); switch (t.o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var t = new Till(); var r = ""; for (i in 0...2) r += switch (t.o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var t = new Till(); switch (t.os[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); var d:Cents = switch (t.os[0]) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var t = new Till(); switch (t.os[0]) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var t = new Till(); switch (t.os[0]) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var t = new Till(); var r = ""; for (i in 0...2) r += switch (t.os[0]) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var t = new Till(); switch (t.g.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var t = new Till(); var d:Cents = switch (t.g.o) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var t = new Till(); switch (t.g.o) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var t = new Till(); switch (t.g.o) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var t = new Till(); var r = ""; for (i in 0...2) r += switch (t.g.o) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o:{z:Opt<Cents>} = {z: Some(2.5)}; switch (o.z) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:{z:Opt<Cents>} = {z: Some(2.5)}; var d:Cents = switch (o.z) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:{z:Opt<Cents>} = {z: Some(2.5)}; switch (o.z) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:{z:Opt<Cents>} = {z: Some(2.5)}; switch (o.z) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:{z:Opt<Cents>} = {z: Some(2.5)}; var r = ""; for (i in 0...2) r += switch (o.z) { case Some(v): Till.takes(v); case None: "none"; }; r; });
		Say.that({ var o:Map<String, Opt<Cents>> = ["a" => Some(2.5)]; switch (o["a"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ var o:Map<String, Opt<Cents>> = ["a" => Some(2.5)]; var d:Cents = switch (o["a"]) { case Some(v): v; case None: 0; }; d.show(); });
		Say.that({ var o:Map<String, Opt<Cents>> = ["a" => Some(2.5)]; switch (o["a"]) { case Some(v) if (v < 1): "less"; case Some(v): (v + 1.5).show(); case _: "none"; }; });
		Say.that({ var o:Map<String, Opt<Cents>> = ["a" => Some(2.5)]; switch (o["a"]) { case Some(_.show() => "c250"): "yes"; case Some(v): v.show(); case _: "none"; }; });
		Say.that({ var o:Map<String, Opt<Cents>> = ["a" => Some(2.5)]; var r = ""; for (i in 0...2) r += switch (o["a"]) { case Some(v): Till.takes(v); case None: "none"; }; r; });
	}

	public static function firstOfTwo():Void {
		Say.that({ var o:Two<Cents, Int> = Both(2.5, 4); switch (o) { case Both(x, y): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Both(2.5, 4); switch (o) { case Both(x, y): { var p:Cents = x; var q:Int = y; Std.string((p : Cents).show()) + "," + q; } case _: "none"; }; });
		Say.that({ switch ((Both(2.5, 4) : Two<Cents, Int>)) { case Both(x, y): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Lists([2.5], {b: 4}); switch (o) { case Lists([x], {b: y}): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Lists([2.5], {b: 4}); switch (o) { case Lists([x], {b: y}): { var p:Cents = x; var q:Int = y; Std.string((p : Cents).show()) + "," + q; } case _: "none"; }; });
		Say.that({ switch ((Lists([2.5], {b: 4}) : Two<Cents, Int>)) { case Lists([x], {b: y}): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Deep(Some(2.5), 4); switch (o) { case Deep(Some(x), y): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Deep(Some(2.5), 4); switch (o) { case Deep(Some(x), y): { var p:Cents = x; var q:Int = y; Std.string((p : Cents).show()) + "," + q; } case _: "none"; }; });
		Say.that({ switch ((Deep(Some(2.5), 4) : Two<Cents, Int>)) { case Deep(Some(x), y): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Again(Both(4, 2.5)); switch (o) { case Again(Both(y, x)): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Again(Both(4, 2.5)); switch (o) { case Again(Both(y, x)): { var p:Cents = x; var q:Int = y; Std.string((p : Cents).show()) + "," + q; } case _: "none"; }; });
		Say.that({ switch ((Again(Both(4, 2.5)) : Two<Cents, Int>)) { case Again(Both(y, x)): (x : Cents).show() + "," + y; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Left(2.5); switch (o) { case Left(x): (x : Cents).show() + ""; case Right(y): y + ""; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Right(4); switch (o) { case Left(x): (x : Cents).show() + ""; case Right(y): y + ""; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Int> = Right(4); switch (o) { case Lists(l, s): "l" + l.length; case Right(y = _): y + ""; case _: "none"; }; });
	}

	public static function secondOfTwo():Void {
		Say.that({ var o:Two<Int, Cents> = Both(3, 1.5); switch (o) { case Both(x, y): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Both(3, 1.5); switch (o) { case Both(x, y): { var p:Int = x; var q:Cents = y; Std.string(p) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Both(3, 1.5) : Two<Int, Cents>)) { case Both(x, y): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Lists([3], {b: 1.5}); switch (o) { case Lists([x], {b: y}): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Lists([3], {b: 1.5}); switch (o) { case Lists([x], {b: y}): { var p:Int = x; var q:Cents = y; Std.string(p) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Lists([3], {b: 1.5}) : Two<Int, Cents>)) { case Lists([x], {b: y}): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Deep(Some(3), 1.5); switch (o) { case Deep(Some(x), y): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Deep(Some(3), 1.5); switch (o) { case Deep(Some(x), y): { var p:Int = x; var q:Cents = y; Std.string(p) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Deep(Some(3), 1.5) : Two<Int, Cents>)) { case Deep(Some(x), y): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Again(Both(1.5, 3)); switch (o) { case Again(Both(y, x)): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Again(Both(1.5, 3)); switch (o) { case Again(Both(y, x)): { var p:Int = x; var q:Cents = y; Std.string(p) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Again(Both(1.5, 3)) : Two<Int, Cents>)) { case Again(Both(y, x)): x + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Left(3); switch (o) { case Left(x): x + ""; case Right(y): (y : Cents).show() + ""; case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Right(1.5); switch (o) { case Left(x): x + ""; case Right(y): (y : Cents).show() + ""; case _: "none"; }; });
		Say.that({ var o:Two<Int, Cents> = Right(1.5); switch (o) { case Lists(l, s): "l" + l.length; case Right(y = _): (y : Cents).show() + ""; case _: "none"; }; });
	}

	public static function bothOfTwo():Void {
		Say.that({ var o:Two<Cents, Cents> = Both(2.5, 1.5); switch (o) { case Both(x, y): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Both(2.5, 1.5); switch (o) { case Both(x, y): { var p:Cents = x; var q:Cents = y; Std.string((p : Cents).show()) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Both(2.5, 1.5) : Two<Cents, Cents>)) { case Both(x, y): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Lists([2.5], {b: 1.5}); switch (o) { case Lists([x], {b: y}): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Lists([2.5], {b: 1.5}); switch (o) { case Lists([x], {b: y}): { var p:Cents = x; var q:Cents = y; Std.string((p : Cents).show()) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Lists([2.5], {b: 1.5}) : Two<Cents, Cents>)) { case Lists([x], {b: y}): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Deep(Some(2.5), 1.5); switch (o) { case Deep(Some(x), y): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Deep(Some(2.5), 1.5); switch (o) { case Deep(Some(x), y): { var p:Cents = x; var q:Cents = y; Std.string((p : Cents).show()) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Deep(Some(2.5), 1.5) : Two<Cents, Cents>)) { case Deep(Some(x), y): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Again(Both(1.5, 2.5)); switch (o) { case Again(Both(y, x)): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Again(Both(1.5, 2.5)); switch (o) { case Again(Both(y, x)): { var p:Cents = x; var q:Cents = y; Std.string((p : Cents).show()) + "," + (q : Cents).show(); } case _: "none"; }; });
		Say.that({ switch ((Again(Both(1.5, 2.5)) : Two<Cents, Cents>)) { case Again(Both(y, x)): (x : Cents).show() + "," + (y : Cents).show(); case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Left(2.5); switch (o) { case Left(x): (x : Cents).show() + ""; case Right(y): (y : Cents).show() + ""; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Right(1.5); switch (o) { case Left(x): (x : Cents).show() + ""; case Right(y): (y : Cents).show() + ""; case _: "none"; }; });
		Say.that({ var o:Two<Cents, Cents> = Right(1.5); switch (o) { case Lists(l, s): "l" + l.length; case Right(y = _): (y : Cents).show() + ""; case _: "none"; }; });
	}

	public static function others():Void {
		Say.that(switch (Cost(2.5)) { case Cost(c): c.show(); case _: ""; });
		Say.that(switch (Costs([2.5, 3], {c: 1.5})) { case Costs([a, b], {c: c}): a.show() + b.show() + c.show(); case _: ""; });
		Say.that(switch (Costs([2.5, 3])) { case Costs(l, null): l[1].show(); case _: ""; });
		Say.that(switch (Nested(Some(2.5))) { case Nested(Some(c)): c.show(); case _: ""; });
		Say.that({ var p = Nested(Some(2.5)); switch (p) { case Nested(o): switch (o) { case Some(c): c.show(); case _: ""; } case _: ""; }; });
		Say.that(switch (Asks(c -> c + 1)) { case Asks(f): f(2.5).show(); case _: ""; });
		Say.that({ var l:Array<Opt<Cents>> = [Some(2.5), None, Some(1)]; [for (o in l) switch (o) { case Some(c): c.show(); case None: "-"; }].join(","); });
		Say.that({ var l:Array<Opt<Cents>> = [Some(2.5), None, Some(1)]; [for (o in l) if (o.match(Some(_))) o.getParameters().length].join(","); });
		Say.that({ switch ([Till.some(2.5), Till.some(1)]) { case [Some(a), Some(b)]: (a + b).show(); case _: ""; }; });
		Say.that({ switch ({a: Till.some(2.5), b: (3 : Cents)}) { case {a: Some(a), b: b}: (a + b).show(); case _: ""; }; });
		Say.that({ var g = Till.gen(2.5).pair("s"); switch (g) { case Both(a, s): a.show() + s; case _: ""; }; });
		Say.that({ switch (Till.gen(2.5).pair((1.5 : Cents))) { case Both(a, s): (a + s).show(); case _: ""; }; });
		Say.that({ var o:Opt<Array<Cents>> = Some([2.5, 1]); switch (o) { case Some(l): l[0].show() + l.length; case None: ""; }; });
		Say.that({ var o:Opt<Array<Cents>> = Some([2.5, 1]); switch (o) { case Some([a, b]): (a + b).show(); case _: ""; }; });
		Say.that({ var o:Opt<Held> = Some({c: 2.5}); switch (o) { case Some(h): h.c.show(); case None: ""; }; });
		Say.that({ var o:Opt<Held> = Some({c: 2.5}); switch (o) { case Some({c: c}): c.show(); case _: ""; }; });
		Say.that({ var o:Opt<Opt<Cents>> = Some(Some(2.5)); switch (o) { case Some(Some(c)): c.show(); case _: ""; }; });
		Say.that({ var o:Opt<Cents->Cents> = Some(c -> c + 1); switch (o) { case Some(f): f(2.5).show(); case _: ""; }; });
		Say.that({ var o:Opt<Map<String, Cents>> = Some(["a" => 2.5]); switch (o) { case Some(m): m["a"].show(); case _: ""; }; });
		Say.that({ var o:Opt<Gen<Cents>> = Some(new Gen<Cents>(2.5)); switch (o) { case Some(g): g.v.show(); case _: ""; }; });
	}
}
