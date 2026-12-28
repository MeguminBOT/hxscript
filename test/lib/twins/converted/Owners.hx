package twins.converted;

import twins.converted.Till;

/** What stands in front of a dot or an index, written in every way. */
class Owners {
	public static function objectsChosen():Void {
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).v.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).v; d.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).put(3.5).get().show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).l) c.show()].join(","); });
		Say.that({ switch (((Std.int(1.5) == 1) ? Till.gen(2.5) : Till.gen(1)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : null).v.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : null).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.gen(2.5) : null).v; d.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.gen(2.5) : null).put(3.5).get().show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 1) ? Till.gen(2.5) : null).l) c.show()].join(","); });
		Say.that({ switch (((Std.int(1.5) == 1) ? Till.gen(2.5) : null).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.gen(2.5)).v.show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 2) ? null : Till.gen(2.5)).v; d.show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 2) ? null : Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ switch (((Std.int(1.5) == 2) ? null : Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).v.show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = (if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).v; d.show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ [for (c in (if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ switch ((if ((Std.int(1.5) == 2)) Till.gen(1) else Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).v.show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = (switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).v; d.show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).put(3.5).get().show(); });
		Say.that({ [for (c in (switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).l) c.show()].join(","); });
		Say.that({ switch ((switch (Std.int(1.5)) { case 1: Till.gen(2.5); case _: Till.gen(1); }).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ (try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).v.show(); });
		Say.that({ (try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = (try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).v; d.show(); });
		Say.that({ (try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).put(3.5).get().show(); });
		Say.that({ [for (c in (try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).l) c.show()].join(","); });
		Say.that({ switch ((try Till.gen(2.5) catch (x:Dynamic) Till.gen(1)).o) { case Some(c): c.show(); case None: "none"; }; });
	}

	public static function objectsTried():Void {
		Say.that({ ({ Std.int(1.5); Till.gen(2.5); }).v.show(); });
		Say.that({ ({ Std.int(1.5); Till.gen(2.5); }).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = ({ Std.int(1.5); Till.gen(2.5); }).v; d.show(); });
		Say.that({ ({ Std.int(1.5); Till.gen(2.5); }).put(3.5).get().show(); });
		Say.that({ [for (c in ({ Std.int(1.5); Till.gen(2.5); }).l) c.show()].join(","); });
		Say.that({ switch (({ Std.int(1.5); Till.gen(2.5); }).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Gen<Cents> = null; (z ?? Till.gen(2.5)).v.show(); });
		Say.that({ var z:Gen<Cents> = null; (z ?? Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var z:Gen<Cents> = null; var d:Cents = (z ?? Till.gen(2.5)).v; d.show(); });
		Say.that({ var z:Gen<Cents> = null; (z ?? Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ var z:Gen<Cents> = null; [for (c in (z ?? Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ var z:Gen<Cents> = null; switch ((z ?? Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Gen<Cents> = null; (z = Till.gen(2.5)).v.show(); });
		Say.that({ var z:Gen<Cents> = null; (z = Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var z:Gen<Cents> = null; var d:Cents = (z = Till.gen(2.5)).v; d.show(); });
		Say.that({ var z:Gen<Cents> = null; (z = Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ var z:Gen<Cents> = null; [for (c in (z = Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ var z:Gen<Cents> = null; switch ((z = Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Gen<Cents> = null; (z ??= Till.gen(2.5)).v.show(); });
		Say.that({ var z:Gen<Cents> = null; (z ??= Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var z:Gen<Cents> = null; var d:Cents = (z ??= Till.gen(2.5)).v; d.show(); });
		Say.that({ var z:Gen<Cents> = null; (z ??= Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ var z:Gen<Cents> = null; [for (c in (z ??= Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ var z:Gen<Cents> = null; switch ((z ??= Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ (Till.gen(2.5) : Gen<Cents>).v.show(); });
		Say.that({ (Till.gen(2.5) : Gen<Cents>).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = (Till.gen(2.5) : Gen<Cents>).v; d.show(); });
		Say.that({ (Till.gen(2.5) : Gen<Cents>).put(3.5).get().show(); });
		Say.that({ [for (c in (Till.gen(2.5) : Gen<Cents>).l) c.show()].join(","); });
		Say.that({ switch ((Till.gen(2.5) : Gen<Cents>).o) { case Some(c): c.show(); case None: "none"; }; });
	}

	public static function objectsWritten():Void {
		Say.that({ [Till.gen(2.5), Till.gen(1)][0].v.show(); });
		Say.that({ [Till.gen(2.5), Till.gen(1)][0].each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = [Till.gen(2.5), Till.gen(1)][0].v; d.show(); });
		Say.that({ [Till.gen(2.5), Till.gen(1)][0].put(3.5).get().show(); });
		Say.that({ [for (c in [Till.gen(2.5), Till.gen(1)][0].l) c.show()].join(","); });
		Say.that({ switch ([Till.gen(2.5), Till.gen(1)][0].o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ ["a" => Till.gen(2.5)]["a"].v.show(); });
		Say.that({ ["a" => Till.gen(2.5)]["a"].each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = ["a" => Till.gen(2.5)]["a"].v; d.show(); });
		Say.that({ ["a" => Till.gen(2.5)]["a"].put(3.5).get().show(); });
		Say.that({ [for (c in ["a" => Till.gen(2.5)]["a"].l) c.show()].join(","); });
		Say.that({ switch (["a" => Till.gen(2.5)]["a"].o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ {z: Till.gen(2.5)}.z.v.show(); });
		Say.that({ {z: Till.gen(2.5)}.z.each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = {z: Till.gen(2.5)}.z.v; d.show(); });
		Say.that({ {z: Till.gen(2.5)}.z.put(3.5).get().show(); });
		Say.that({ [for (c in {z: Till.gen(2.5)}.z.l) c.show()].join(","); });
		Say.that({ switch ({z: Till.gen(2.5)}.z.o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); f().v.show(); });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); f().each(q -> q + 1.5).show(); });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); var d:Cents = f().v; d.show(); });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); f().put(3.5).get().show(); });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); [for (c in f().l) c.show()].join(","); });
		Say.that({ var f = function():Gen<Cents> return Till.gen(2.5); switch (f().o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var f = () -> Till.gen(2.5); f().v.show(); });
		Say.that({ var f = () -> Till.gen(2.5); f().each(q -> q + 1.5).show(); });
		Say.that({ var f = () -> Till.gen(2.5); var d:Cents = f().v; d.show(); });
		Say.that({ var f = () -> Till.gen(2.5); f().put(3.5).get().show(); });
		Say.that({ var f = () -> Till.gen(2.5); [for (c in f().l) c.show()].join(","); });
		Say.that({ var f = () -> Till.gen(2.5); switch (f().o) { case Some(c): c.show(); case None: "none"; }; });
	}

	public static function objectsAnswered():Void {
		Say.that({ (() -> Till.gen(2.5))().v.show(); });
		Say.that({ (() -> Till.gen(2.5))().each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = (() -> Till.gen(2.5))().v; d.show(); });
		Say.that({ (() -> Till.gen(2.5))().put(3.5).get().show(); });
		Say.that({ [for (c in (() -> Till.gen(2.5))().l) c.show()].join(","); });
		Say.that({ switch ((() -> Till.gen(2.5))().o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ Till.id(Till.gen(2.5)).v.show(); });
		Say.that({ Till.id(Till.gen(2.5)).each(q -> q + 1.5).show(); });
		Say.that({ var d:Cents = Till.id(Till.gen(2.5)).v; d.show(); });
		Say.that({ Till.id(Till.gen(2.5)).put(3.5).get().show(); });
		Say.that({ [for (c in Till.id(Till.gen(2.5)).l) c.show()].join(","); });
		Say.that({ switch (Till.id(Till.gen(2.5)).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; z.pop().v.show(); });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; z.pop().each(q -> q + 1.5).show(); });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; var d:Cents = z.pop().v; d.show(); });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; z.pop().put(3.5).get().show(); });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; [for (c in z.pop().l) c.show()].join(","); });
		Say.that({ var z:Array<Gen<Cents>> = [Till.gen(1), Till.gen(2.5)]; switch (z.pop().o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; z[1].v.show(); });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; z[1].each(q -> q + 1.5).show(); });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; var d:Cents = z[1].v; d.show(); });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; z[1].put(3.5).get().show(); });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; [for (c in z[1].l) c.show()].join(","); });
		Say.that({ var z = [Till.gen(1), Till.gen(2.5)]; switch (z[1].o) { case Some(c): c.show(); case None: "none"; }; });
	}

	public static function objectsHeld():Void {
		Say.that({ var z = Till.gen(2.5); z.v.show(); });
		Say.that({ var z = Till.gen(2.5); z.each(q -> q + 1.5).show(); });
		Say.that({ var z = Till.gen(2.5); var d:Cents = z.v; d.show(); });
		Say.that({ var z = Till.gen(2.5); z.put(3.5).get().show(); });
		Say.that({ var z = Till.gen(2.5); [for (c in z.l) c.show()].join(","); });
		Say.that({ var z = Till.gen(2.5); switch (z.o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); z.v.show(); });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); z.each(q -> q + 1.5).show(); });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); var d:Cents = z.v; d.show(); });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); z.put(3.5).get().show(); });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); [for (c in z.l) c.show()].join(","); });
		Say.that({ var z:Null<Gen<Cents>> = Till.gen(2.5); switch (z.o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z = {g: Till.gen(2.5)}; z.g.v.show(); });
		Say.that({ var z = {g: Till.gen(2.5)}; z.g.each(q -> q + 1.5).show(); });
		Say.that({ var z = {g: Till.gen(2.5)}; var d:Cents = z.g.v; d.show(); });
		Say.that({ var z = {g: Till.gen(2.5)}; z.g.put(3.5).get().show(); });
		Say.that({ var z = {g: Till.gen(2.5)}; [for (c in z.g.l) c.show()].join(","); });
		Say.that({ var z = {g: Till.gen(2.5)}; switch (z.g.o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).v.show(); });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).each(q -> q + 1.5).show(); });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.gen(1); }).v; d.show(); });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).put(3.5).get().show(); });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); [for (c in (switch (z) { case Some(x): x; case None: Till.gen(1); }).l) c.show()].join(","); });
		Say.that({ var z:Opt<Gen<Cents>> = Some(Till.gen(2.5)); switch ((switch (z) { case Some(x): x; case None: Till.gen(1); }).o) { case Some(c): c.show(); case None: "none"; }; });
		Say.that({ var z = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).v.show(); });
		Say.that({ var z = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).each(q -> q + 1.5).show(); });
		Say.that({ var z = Some(Till.gen(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.gen(1); }).v; d.show(); });
		Say.that({ var z = Some(Till.gen(2.5)); (switch (z) { case Some(x): x; case None: Till.gen(1); }).put(3.5).get().show(); });
		Say.that({ var z = Some(Till.gen(2.5)); [for (c in (switch (z) { case Some(x): x; case None: Till.gen(1); }).l) c.show()].join(","); });
		Say.that({ var z = Some(Till.gen(2.5)); switch ((switch (z) { case Some(x): x; case None: Till.gen(1); }).o) { case Some(c): c.show(); case None: "none"; }; });
	}

	public static function listsChosen():Void {
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1))[0].show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1))[0]; d.show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1))) c.show()].join(","); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1)).map(q -> q + 1.5)[0].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1)).concat([3.5])[2].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : Till.list(1)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : null)[0].show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.list(2.5) : null)[0]; d.show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 1) ? Till.list(2.5) : null)) c.show()].join(","); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : null).map(q -> q + 1.5)[0].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : null).concat([3.5])[2].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.list(2.5) : null).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.list(2.5))[0].show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 2) ? null : Till.list(2.5))[0]; d.show(); });
		Say.that({ [for (c in ((Std.int(1.5) == 2) ? null : Till.list(2.5))) c.show()].join(","); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5))[0].show(); });
		Say.that({ var d:Cents = (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5))[0]; d.show(); });
		Say.that({ [for (c in (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5))) c.show()].join(","); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.list(1) else Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); })[0].show(); });
		Say.that({ var d:Cents = (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); })[0]; d.show(); });
		Say.that({ [for (c in (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); })) c.show()].join(","); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); }).map(q -> q + 1.5)[0].show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); }).concat([3.5])[2].show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.list(2.5); case _: Till.list(1); }).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ (try Till.list(2.5) catch (x:Dynamic) Till.list(1))[0].show(); });
		Say.that({ var d:Cents = (try Till.list(2.5) catch (x:Dynamic) Till.list(1))[0]; d.show(); });
		Say.that({ [for (c in (try Till.list(2.5) catch (x:Dynamic) Till.list(1))) c.show()].join(","); });
		Say.that({ (try Till.list(2.5) catch (x:Dynamic) Till.list(1)).map(q -> q + 1.5)[0].show(); });
		Say.that({ (try Till.list(2.5) catch (x:Dynamic) Till.list(1)).concat([3.5])[2].show(); });
		Say.that({ (try Till.list(2.5) catch (x:Dynamic) Till.list(1)).filter(q -> q.raw() > 200)[0].show(); });
	}

	public static function listsTried():Void {
		Say.that({ ({ Std.int(1.5); Till.list(2.5); })[0].show(); });
		Say.that({ var d:Cents = ({ Std.int(1.5); Till.list(2.5); })[0]; d.show(); });
		Say.that({ [for (c in ({ Std.int(1.5); Till.list(2.5); })) c.show()].join(","); });
		Say.that({ ({ Std.int(1.5); Till.list(2.5); }).map(q -> q + 1.5)[0].show(); });
		Say.that({ ({ Std.int(1.5); Till.list(2.5); }).concat([3.5])[2].show(); });
		Say.that({ ({ Std.int(1.5); Till.list(2.5); }).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z ?? Till.list(2.5))[0].show(); });
		Say.that({ var z:Array<Cents> = null; var d:Cents = (z ?? Till.list(2.5))[0]; d.show(); });
		Say.that({ var z:Array<Cents> = null; [for (c in (z ?? Till.list(2.5))) c.show()].join(","); });
		Say.that({ var z:Array<Cents> = null; (z ?? Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z ?? Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ var z:Array<Cents> = null; (z ?? Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z = Till.list(2.5))[0].show(); });
		Say.that({ var z:Array<Cents> = null; var d:Cents = (z = Till.list(2.5))[0]; d.show(); });
		Say.that({ var z:Array<Cents> = null; [for (c in (z = Till.list(2.5))) c.show()].join(","); });
		Say.that({ var z:Array<Cents> = null; (z = Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z = Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ var z:Array<Cents> = null; (z = Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z ??= Till.list(2.5))[0].show(); });
		Say.that({ var z:Array<Cents> = null; var d:Cents = (z ??= Till.list(2.5))[0]; d.show(); });
		Say.that({ var z:Array<Cents> = null; [for (c in (z ??= Till.list(2.5))) c.show()].join(","); });
		Say.that({ var z:Array<Cents> = null; (z ??= Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Array<Cents> = null; (z ??= Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ var z:Array<Cents> = null; (z ??= Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ (Till.list(2.5) : Array<Cents>)[0].show(); });
		Say.that({ var d:Cents = (Till.list(2.5) : Array<Cents>)[0]; d.show(); });
		Say.that({ [for (c in (Till.list(2.5) : Array<Cents>)) c.show()].join(","); });
		Say.that({ (Till.list(2.5) : Array<Cents>).map(q -> q + 1.5)[0].show(); });
		Say.that({ (Till.list(2.5) : Array<Cents>).concat([3.5])[2].show(); });
		Say.that({ (Till.list(2.5) : Array<Cents>).filter(q -> q.raw() > 200)[0].show(); });
	}

	public static function listsWritten():Void {
		Say.that({ [Till.list(2.5), Till.list(1)][0][0].show(); });
		Say.that({ var d:Cents = [Till.list(2.5), Till.list(1)][0][0]; d.show(); });
		Say.that({ [for (c in [Till.list(2.5), Till.list(1)][0]) c.show()].join(","); });
		Say.that({ [Till.list(2.5), Till.list(1)][0].map(q -> q + 1.5)[0].show(); });
		Say.that({ [Till.list(2.5), Till.list(1)][0].concat([3.5])[2].show(); });
		Say.that({ [Till.list(2.5), Till.list(1)][0].filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ ["a" => Till.list(2.5)]["a"][0].show(); });
		Say.that({ var d:Cents = ["a" => Till.list(2.5)]["a"][0]; d.show(); });
		Say.that({ [for (c in ["a" => Till.list(2.5)]["a"]) c.show()].join(","); });
		Say.that({ ["a" => Till.list(2.5)]["a"].map(q -> q + 1.5)[0].show(); });
		Say.that({ ["a" => Till.list(2.5)]["a"].concat([3.5])[2].show(); });
		Say.that({ ["a" => Till.list(2.5)]["a"].filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ {z: Till.list(2.5)}.z[0].show(); });
		Say.that({ var d:Cents = {z: Till.list(2.5)}.z[0]; d.show(); });
		Say.that({ [for (c in {z: Till.list(2.5)}.z) c.show()].join(","); });
		Say.that({ {z: Till.list(2.5)}.z.map(q -> q + 1.5)[0].show(); });
		Say.that({ {z: Till.list(2.5)}.z.concat([3.5])[2].show(); });
		Say.that({ {z: Till.list(2.5)}.z.filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); f()[0].show(); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); var d:Cents = f()[0]; d.show(); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); [for (c in f()) c.show()].join(","); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); f().map(q -> q + 1.5)[0].show(); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); f().concat([3.5])[2].show(); });
		Say.that({ var f = function():Array<Cents> return Till.list(2.5); f().filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var f = () -> Till.list(2.5); f()[0].show(); });
		Say.that({ var f = () -> Till.list(2.5); var d:Cents = f()[0]; d.show(); });
		Say.that({ var f = () -> Till.list(2.5); [for (c in f()) c.show()].join(","); });
		Say.that({ var f = () -> Till.list(2.5); f().map(q -> q + 1.5)[0].show(); });
		Say.that({ var f = () -> Till.list(2.5); f().concat([3.5])[2].show(); });
		Say.that({ var f = () -> Till.list(2.5); f().filter(q -> q.raw() > 200)[0].show(); });
	}

	public static function listsAnswered():Void {
		Say.that({ (() -> Till.list(2.5))()[0].show(); });
		Say.that({ var d:Cents = (() -> Till.list(2.5))()[0]; d.show(); });
		Say.that({ [for (c in (() -> Till.list(2.5))()) c.show()].join(","); });
		Say.that({ (() -> Till.list(2.5))().map(q -> q + 1.5)[0].show(); });
		Say.that({ (() -> Till.list(2.5))().concat([3.5])[2].show(); });
		Say.that({ (() -> Till.list(2.5))().filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ Till.id(Till.list(2.5))[0].show(); });
		Say.that({ var d:Cents = Till.id(Till.list(2.5))[0]; d.show(); });
		Say.that({ [for (c in Till.id(Till.list(2.5))) c.show()].join(","); });
		Say.that({ Till.id(Till.list(2.5)).map(q -> q + 1.5)[0].show(); });
		Say.that({ Till.id(Till.list(2.5)).concat([3.5])[2].show(); });
		Say.that({ Till.id(Till.list(2.5)).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; z.pop()[0].show(); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; var d:Cents = z.pop()[0]; d.show(); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; [for (c in z.pop()) c.show()].join(","); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; z.pop().map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; z.pop().concat([3.5])[2].show(); });
		Say.that({ var z:Array<Array<Cents>> = [Till.list(1), Till.list(2.5)]; z.pop().filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; z[1][0].show(); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; var d:Cents = z[1][0]; d.show(); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; [for (c in z[1]) c.show()].join(","); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; z[1].map(q -> q + 1.5)[0].show(); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; z[1].concat([3.5])[2].show(); });
		Say.that({ var z = [Till.list(1), Till.list(2.5)]; z[1].filter(q -> q.raw() > 200)[0].show(); });
	}

	public static function listsHeld():Void {
		Say.that({ var z = Till.list(2.5); z[0].show(); });
		Say.that({ var z = Till.list(2.5); var d:Cents = z[0]; d.show(); });
		Say.that({ var z = Till.list(2.5); [for (c in z) c.show()].join(","); });
		Say.that({ var z = Till.list(2.5); z.map(q -> q + 1.5)[0].show(); });
		Say.that({ var z = Till.list(2.5); z.concat([3.5])[2].show(); });
		Say.that({ var z = Till.list(2.5); z.filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); z[0].show(); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); var d:Cents = z[0]; d.show(); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); [for (c in z) c.show()].join(","); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); z.map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); z.concat([3.5])[2].show(); });
		Say.that({ var z:Null<Array<Cents>> = Till.list(2.5); z.filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z = {g: Till.list(2.5)}; z.g[0].show(); });
		Say.that({ var z = {g: Till.list(2.5)}; var d:Cents = z.g[0]; d.show(); });
		Say.that({ var z = {g: Till.list(2.5)}; [for (c in z.g) c.show()].join(","); });
		Say.that({ var z = {g: Till.list(2.5)}; z.g.map(q -> q + 1.5)[0].show(); });
		Say.that({ var z = {g: Till.list(2.5)}; z.g.concat([3.5])[2].show(); });
		Say.that({ var z = {g: Till.list(2.5)}; z.g.filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); })[0].show(); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.list(1); })[0]; d.show(); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); [for (c in (switch (z) { case Some(x): x; case None: Till.list(1); })) c.show()].join(","); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).map(q -> q + 1.5)[0].show(); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).concat([3.5])[2].show(); });
		Say.that({ var z:Opt<Array<Cents>> = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).filter(q -> q.raw() > 200)[0].show(); });
		Say.that({ var z = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); })[0].show(); });
		Say.that({ var z = Some(Till.list(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.list(1); })[0]; d.show(); });
		Say.that({ var z = Some(Till.list(2.5)); [for (c in (switch (z) { case Some(x): x; case None: Till.list(1); })) c.show()].join(","); });
		Say.that({ var z = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).map(q -> q + 1.5)[0].show(); });
		Say.that({ var z = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).concat([3.5])[2].show(); });
		Say.that({ var z = Some(Till.list(2.5)); (switch (z) { case Some(x): x; case None: Till.list(1); }).filter(q -> q.raw() > 200)[0].show(); });
	}

	public static function valuesChosen():Void {
		Say.that({ ((Std.int(1.5) == 1) ? new Cents(5) : new Cents(6)).show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? new Cents(5) : new Cents(6)); d.show(); });
		Say.that({ (((Std.int(1.5) == 1) ? new Cents(5) : new Cents(6)) + 1.5).show(); });
		Say.that({ Till.takes(((Std.int(1.5) == 1) ? new Cents(5) : new Cents(6))); });
		Say.that({ ((Std.int(1.5) == 1) ? new Cents(5) : null).show(); });
		Say.that({ (((Std.int(1.5) == 1) ? new Cents(5) : null) + 1.5).show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : new Cents(5)).show(); });
		Say.that({ (((Std.int(1.5) == 2) ? null : new Cents(5)) + 1.5).show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) new Cents(6) else new Cents(5)).show(); });
		Say.that({ var d:Cents = (if ((Std.int(1.5) == 2)) new Cents(6) else new Cents(5)); d.show(); });
		Say.that({ ((if ((Std.int(1.5) == 2)) new Cents(6) else new Cents(5)) + 1.5).show(); });
		Say.that({ Till.takes((if ((Std.int(1.5) == 2)) new Cents(6) else new Cents(5))); });
		Say.that({ (switch (Std.int(1.5)) { case 1: new Cents(5); case _: new Cents(6); }).show(); });
		Say.that({ var d:Cents = (switch (Std.int(1.5)) { case 1: new Cents(5); case _: new Cents(6); }); d.show(); });
		Say.that({ ((switch (Std.int(1.5)) { case 1: new Cents(5); case _: new Cents(6); }) + 1.5).show(); });
		Say.that({ Till.takes((switch (Std.int(1.5)) { case 1: new Cents(5); case _: new Cents(6); })); });
		Say.that({ (try new Cents(5) catch (x:Dynamic) new Cents(6)).show(); });
		Say.that({ var d:Cents = (try new Cents(5) catch (x:Dynamic) new Cents(6)); d.show(); });
		Say.that({ ((try new Cents(5) catch (x:Dynamic) new Cents(6)) + 1.5).show(); });
		Say.that({ Till.takes((try new Cents(5) catch (x:Dynamic) new Cents(6))); });
	}

	public static function valuesTried():Void {
		Say.that({ ({ Std.int(1.5); new Cents(5); }).show(); });
		Say.that({ var d:Cents = ({ Std.int(1.5); new Cents(5); }); d.show(); });
		Say.that({ (({ Std.int(1.5); new Cents(5); }) + 1.5).show(); });
		Say.that({ Till.takes(({ Std.int(1.5); new Cents(5); })); });
		Say.that({ (new Cents(5) : Cents).show(); });
		Say.that({ var d:Cents = (new Cents(5) : Cents); d.show(); });
		Say.that({ ((new Cents(5) : Cents) + 1.5).show(); });
		Say.that({ Till.takes((new Cents(5) : Cents)); });
	}

	public static function valuesWritten():Void {
		Say.that({ [new Cents(5), new Cents(6)][0].show(); });
		Say.that({ var d:Cents = [new Cents(5), new Cents(6)][0]; d.show(); });
		Say.that({ ([new Cents(5), new Cents(6)][0] + 1.5).show(); });
		Say.that({ Till.takes([new Cents(5), new Cents(6)][0]); });
		Say.that({ ["a" => new Cents(5)]["a"].show(); });
		Say.that({ var d:Cents = ["a" => new Cents(5)]["a"]; d.show(); });
		Say.that({ (["a" => new Cents(5)]["a"] + 1.5).show(); });
		Say.that({ Till.takes(["a" => new Cents(5)]["a"]); });
		Say.that({ {z: new Cents(5)}.z.show(); });
		Say.that({ var d:Cents = {z: new Cents(5)}.z; d.show(); });
		Say.that({ ({z: new Cents(5)}.z + 1.5).show(); });
		Say.that({ Till.takes({z: new Cents(5)}.z); });
		Say.that({ var f = function():Cents return new Cents(5); f().show(); });
		Say.that({ var f = function():Cents return new Cents(5); var d:Cents = f(); d.show(); });
		Say.that({ var f = function():Cents return new Cents(5); (f() + 1.5).show(); });
		Say.that({ var f = function():Cents return new Cents(5); Till.takes(f()); });
		Say.that({ var f = () -> new Cents(5); f().show(); });
		Say.that({ var f = () -> new Cents(5); var d:Cents = f(); d.show(); });
		Say.that({ var f = () -> new Cents(5); (f() + 1.5).show(); });
		Say.that({ var f = () -> new Cents(5); Till.takes(f()); });
	}

	public static function valuesAnswered():Void {
		Say.that({ (() -> new Cents(5))().show(); });
		Say.that({ var d:Cents = (() -> new Cents(5))(); d.show(); });
		Say.that({ ((() -> new Cents(5))() + 1.5).show(); });
		Say.that({ Till.takes((() -> new Cents(5))()); });
		Say.that({ Till.id(new Cents(5)).show(); });
		Say.that({ var d:Cents = Till.id(new Cents(5)); d.show(); });
		Say.that({ (Till.id(new Cents(5)) + 1.5).show(); });
		Say.that({ Till.takes(Till.id(new Cents(5))); });
		Say.that({ var z:Array<Cents> = [new Cents(6), new Cents(5)]; z.pop().show(); });
		Say.that({ var z:Array<Cents> = [new Cents(6), new Cents(5)]; var d:Cents = z.pop(); d.show(); });
		Say.that({ var z:Array<Cents> = [new Cents(6), new Cents(5)]; (z.pop() + 1.5).show(); });
		Say.that({ var z:Array<Cents> = [new Cents(6), new Cents(5)]; Till.takes(z.pop()); });
		Say.that({ var z = [new Cents(6), new Cents(5)]; z[1].show(); });
		Say.that({ var z = [new Cents(6), new Cents(5)]; var d:Cents = z[1]; d.show(); });
		Say.that({ var z = [new Cents(6), new Cents(5)]; (z[1] + 1.5).show(); });
		Say.that({ var z = [new Cents(6), new Cents(5)]; Till.takes(z[1]); });
	}

	public static function valuesHeld():Void {
		Say.that({ var z = new Cents(5); z.show(); });
		Say.that({ var z = new Cents(5); var d:Cents = z; d.show(); });
		Say.that({ var z = new Cents(5); (z + 1.5).show(); });
		Say.that({ var z = new Cents(5); Till.takes(z); });
		Say.that({ var z:Null<Cents> = new Cents(5); z.show(); });
		Say.that({ var z:Null<Cents> = new Cents(5); var d:Cents = z; d.show(); });
		Say.that({ var z:Null<Cents> = new Cents(5); (z + 1.5).show(); });
		Say.that({ var z:Null<Cents> = new Cents(5); Till.takes(z); });
		Say.that({ var z = {g: new Cents(5)}; z.g.show(); });
		Say.that({ var z = {g: new Cents(5)}; var d:Cents = z.g; d.show(); });
		Say.that({ var z = {g: new Cents(5)}; (z.g + 1.5).show(); });
		Say.that({ var z = {g: new Cents(5)}; Till.takes(z.g); });
		Say.that({ var z:Opt<Cents> = Some(new Cents(5)); (switch (z) { case Some(x): x; case None: new Cents(6); }).show(); });
		Say.that({ var z:Opt<Cents> = Some(new Cents(5)); var d:Cents = (switch (z) { case Some(x): x; case None: new Cents(6); }); d.show(); });
		Say.that({ var z:Opt<Cents> = Some(new Cents(5)); ((switch (z) { case Some(x): x; case None: new Cents(6); }) + 1.5).show(); });
		Say.that({ var z:Opt<Cents> = Some(new Cents(5)); Till.takes((switch (z) { case Some(x): x; case None: new Cents(6); })); });
		Say.that({ var z = Some(new Cents(5)); (switch (z) { case Some(x): x; case None: new Cents(6); }).show(); });
		Say.that({ var z = Some(new Cents(5)); var d:Cents = (switch (z) { case Some(x): x; case None: new Cents(6); }); d.show(); });
		Say.that({ var z = Some(new Cents(5)); ((switch (z) { case Some(x): x; case None: new Cents(6); }) + 1.5).show(); });
		Say.that({ var z = Some(new Cents(5)); Till.takes((switch (z) { case Some(x): x; case None: new Cents(6); })); });
	}

	public static function structuresChosen():Void {
		Say.that({ ((Std.int(1.5) == 1) ? Till.held(2.5) : Till.held(1)).c.show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.held(2.5) : Till.held(1)).c; d.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.held(2.5) : Till.held(1)).l[0].show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.held(2.5) : null).c.show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 1) ? Till.held(2.5) : null).c; d.show(); });
		Say.that({ ((Std.int(1.5) == 1) ? Till.held(2.5) : null).l[0].show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.held(2.5)).c.show(); });
		Say.that({ var d:Cents = ((Std.int(1.5) == 2) ? null : Till.held(2.5)).c; d.show(); });
		Say.that({ ((Std.int(1.5) == 2) ? null : Till.held(2.5)).l[0].show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.held(1) else Till.held(2.5)).c.show(); });
		Say.that({ var d:Cents = (if ((Std.int(1.5) == 2)) Till.held(1) else Till.held(2.5)).c; d.show(); });
		Say.that({ (if ((Std.int(1.5) == 2)) Till.held(1) else Till.held(2.5)).l[0].show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.held(2.5); case _: Till.held(1); }).c.show(); });
		Say.that({ var d:Cents = (switch (Std.int(1.5)) { case 1: Till.held(2.5); case _: Till.held(1); }).c; d.show(); });
		Say.that({ (switch (Std.int(1.5)) { case 1: Till.held(2.5); case _: Till.held(1); }).l[0].show(); });
		Say.that({ (try Till.held(2.5) catch (x:Dynamic) Till.held(1)).c.show(); });
		Say.that({ var d:Cents = (try Till.held(2.5) catch (x:Dynamic) Till.held(1)).c; d.show(); });
		Say.that({ (try Till.held(2.5) catch (x:Dynamic) Till.held(1)).l[0].show(); });
	}

	public static function structuresTried():Void {
		Say.that({ ({ Std.int(1.5); Till.held(2.5); }).c.show(); });
		Say.that({ var d:Cents = ({ Std.int(1.5); Till.held(2.5); }).c; d.show(); });
		Say.that({ ({ Std.int(1.5); Till.held(2.5); }).l[0].show(); });
		Say.that({ var z:Held = null; (z ?? Till.held(2.5)).c.show(); });
		Say.that({ var z:Held = null; var d:Cents = (z ?? Till.held(2.5)).c; d.show(); });
		Say.that({ var z:Held = null; (z ?? Till.held(2.5)).l[0].show(); });
		Say.that({ var z:Held = null; (z = Till.held(2.5)).c.show(); });
		Say.that({ var z:Held = null; var d:Cents = (z = Till.held(2.5)).c; d.show(); });
		Say.that({ var z:Held = null; (z = Till.held(2.5)).l[0].show(); });
		Say.that({ var z:Held = null; (z ??= Till.held(2.5)).c.show(); });
		Say.that({ var z:Held = null; var d:Cents = (z ??= Till.held(2.5)).c; d.show(); });
		Say.that({ var z:Held = null; (z ??= Till.held(2.5)).l[0].show(); });
		Say.that({ (Till.held(2.5) : Held).c.show(); });
		Say.that({ var d:Cents = (Till.held(2.5) : Held).c; d.show(); });
		Say.that({ (Till.held(2.5) : Held).l[0].show(); });
	}

	public static function structuresWritten():Void {
		Say.that({ [Till.held(2.5), Till.held(1)][0].c.show(); });
		Say.that({ var d:Cents = [Till.held(2.5), Till.held(1)][0].c; d.show(); });
		Say.that({ [Till.held(2.5), Till.held(1)][0].l[0].show(); });
		Say.that({ ["a" => Till.held(2.5)]["a"].c.show(); });
		Say.that({ var d:Cents = ["a" => Till.held(2.5)]["a"].c; d.show(); });
		Say.that({ ["a" => Till.held(2.5)]["a"].l[0].show(); });
		Say.that({ {z: Till.held(2.5)}.z.c.show(); });
		Say.that({ var d:Cents = {z: Till.held(2.5)}.z.c; d.show(); });
		Say.that({ {z: Till.held(2.5)}.z.l[0].show(); });
		Say.that({ var f = function():Held return Till.held(2.5); f().c.show(); });
		Say.that({ var f = function():Held return Till.held(2.5); var d:Cents = f().c; d.show(); });
		Say.that({ var f = function():Held return Till.held(2.5); f().l[0].show(); });
		Say.that({ var f = () -> Till.held(2.5); f().c.show(); });
		Say.that({ var f = () -> Till.held(2.5); var d:Cents = f().c; d.show(); });
		Say.that({ var f = () -> Till.held(2.5); f().l[0].show(); });
	}

	public static function structuresAnswered():Void {
		Say.that({ (() -> Till.held(2.5))().c.show(); });
		Say.that({ var d:Cents = (() -> Till.held(2.5))().c; d.show(); });
		Say.that({ (() -> Till.held(2.5))().l[0].show(); });
		Say.that({ Till.id(Till.held(2.5)).c.show(); });
		Say.that({ var d:Cents = Till.id(Till.held(2.5)).c; d.show(); });
		Say.that({ Till.id(Till.held(2.5)).l[0].show(); });
		Say.that({ var z:Array<Held> = [Till.held(1), Till.held(2.5)]; z.pop().c.show(); });
		Say.that({ var z:Array<Held> = [Till.held(1), Till.held(2.5)]; var d:Cents = z.pop().c; d.show(); });
		Say.that({ var z:Array<Held> = [Till.held(1), Till.held(2.5)]; z.pop().l[0].show(); });
		Say.that({ var z = [Till.held(1), Till.held(2.5)]; z[1].c.show(); });
		Say.that({ var z = [Till.held(1), Till.held(2.5)]; var d:Cents = z[1].c; d.show(); });
		Say.that({ var z = [Till.held(1), Till.held(2.5)]; z[1].l[0].show(); });
	}

	public static function structuresHeld():Void {
		Say.that({ var z = Till.held(2.5); z.c.show(); });
		Say.that({ var z = Till.held(2.5); var d:Cents = z.c; d.show(); });
		Say.that({ var z = Till.held(2.5); z.l[0].show(); });
		Say.that({ var z:Null<Held> = Till.held(2.5); z.c.show(); });
		Say.that({ var z:Null<Held> = Till.held(2.5); var d:Cents = z.c; d.show(); });
		Say.that({ var z:Null<Held> = Till.held(2.5); z.l[0].show(); });
		Say.that({ var z = {g: Till.held(2.5)}; z.g.c.show(); });
		Say.that({ var z = {g: Till.held(2.5)}; var d:Cents = z.g.c; d.show(); });
		Say.that({ var z = {g: Till.held(2.5)}; z.g.l[0].show(); });
		Say.that({ var z:Opt<Held> = Some(Till.held(2.5)); (switch (z) { case Some(x): x; case None: Till.held(1); }).c.show(); });
		Say.that({ var z:Opt<Held> = Some(Till.held(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.held(1); }).c; d.show(); });
		Say.that({ var z:Opt<Held> = Some(Till.held(2.5)); (switch (z) { case Some(x): x; case None: Till.held(1); }).l[0].show(); });
		Say.that({ var z = Some(Till.held(2.5)); (switch (z) { case Some(x): x; case None: Till.held(1); }).c.show(); });
		Say.that({ var z = Some(Till.held(2.5)); var d:Cents = (switch (z) { case Some(x): x; case None: Till.held(1); }).c; d.show(); });
		Say.that({ var z = Some(Till.held(2.5)); (switch (z) { case Some(x): x; case None: Till.held(1); }).l[0].show(); });
	}
}
