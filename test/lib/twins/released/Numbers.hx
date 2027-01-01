package twins.released;

import twins.released.Places;

/** Numbers and truth values out of `Dynamic`: each becomes what is declared where it goes. */
class Numbers {
	static var wholes:Array<Dynamic> = [2.5, true, false, -3.9, 7];
	static var parts:Array<Dynamic> = [true, false, 3, -2.25];
	static var truths:Array<Dynamic> = [3, 0, 0.5, -1.5, true, false];

	public static function variables():Void {
		for (d in wholes) {
			var a:Int = d;
			var b:Int = 9;
			b = d;
			var c:Int;
			c = d;
			var set = () -> { b = d; };
			set();
			Say.that([a, b, c]);
		}
		for (d in parts) {
			var a:Float = d;
			var b:Float = 9.5;
			b = d;
			Say.that([a, b, a / 2]);
		}
		for (d in truths) {
			var a:Bool = d;
			var b:Bool = true;
			b = d;
			Say.that(a + " " + b + (a ? " yes" : " no"));
		}
	}

	public static function fields():Void {
		var o = new Places();
		for (d in wholes) {
			o.whole = d;
			Say.that("" + o.whole + o.byThis(d) + o.byName(d));
			o.heard = d;
			Say.that(o.heard);
		}
		for (d in parts) {
			o.part = d;
			Say.that(o.part);
		}
		for (d in truths) {
			o.truth = d;
			Say.that(o.truth);
		}
	}

	public static function statics():Void {
		for (d in wholes) {
			Places.ofAll = d;
			Say.that("" + Places.ofAll + Places.allByName(d));
		}
		for (d in parts) {
			Places.ofAllPart = d;
			Say.that(Places.ofAllPart);
		}
		for (d in truths) {
			Places.ofAllTruth = d;
			Say.that(Places.ofAllTruth);
		}
	}

	public static function lists():Void {
		var o = new Places();
		for (d in wholes) {
			var l:Array<Int> = [9, d];
			l.push(d);
			l.unshift(d);
			l.insert(1, d);
			l[2] = d;
			l[6] = d;
			Say.that(l);
			Say.that(l.contains(d) + " " + l.indexOf(d) + " " + l.lastIndexOf(d) + l.remove(d));
			o.wholes[0] = d;
			o.wholes.push(d);
			Say.that(o.wholes);
			Say.that([for (i in 0...2) (d : Int)]);
		}
		for (d in parts) {
			var l:Array<Float> = [d, 9];
			l.push(d);
			l[1] = d;
			Say.that(l);
		}
	}

	public static function arguments():Void {
		var o = new Places();
		var arrow = (v:Int) -> "" + v;
		function local(v:Int, w:Float):String return v + " " + w;
		for (d in wholes) {
			Say.that(o.takes(d) + " " + o.may(d) + " " + o.has(d));
			Say.that(o.all(d, 1, d));
			Say.that(new Places(d).whole);
			Say.that(arrow(d) + " " + local(d, d));
			Say.that(Places.takesCents(d) + Places.takesShade(d));
		}
		for (d in parts)
			Say.that(Places.takesPart(d) + " " + new Places(1, d).part);
		for (d in truths)
			Say.that(Places.takesTruth(d));
	}

	public static function results():Void {
		var o = new Places();
		var arrow = function(d:Dynamic):Int return d;
		for (d in wholes)
			Say.that(o.gives(d) + " " + arrow(d));
		for (d in parts)
			Say.that(o.givesPart(d));
		for (d in truths)
			Say.that(o.givesTruth(d));
	}

	public static function enums():Void {
		for (d in wholes)
			Say.that(Places.shown(Whole(d)));
		for (d in parts)
			Say.that(Places.shown(Part(d)));
		for (d in truths)
			Say.that(Places.shown(Is(d)));
	}

	public static function choices():Void {
		for (d in wholes) {
			var a:Int = d != null ? d : 9;
			var b:Int = if (d == null) 9 else d;
			var c:Int = switch (d) {
				case null: 9;
				case _: d;
			}
			var e:Int = {
				var twice = 2;
				d;
			}
			var f:Int = try d catch (e:Dynamic) 9;
			Say.that([a, b, c, e, f]);
		}
	}

	public static function marks():Void {
		for (d in wholes) {
			var a:Int = cast d;
			Say.that("" + (d : Int) + a);
		}
		for (d in truths) {
			if ((d : Bool))
				Say.that("so");
			var a:Bool = cast d;
			Say.that(a);
		}
	}

	public static function keys():Void {
		var m:Map<Int, String> = [2 => "b", 1 => "a"];
		for (d in wholes) {
			Say.that(m[d] + m.get(d) + m.exists(d));
			var o:Map<Int, String> = [d => "q"];
			Say.that([for (k in o.keys()) k]);
			o.set(d, "r");
			o[d] = "s";
			Say.that([for (k => v in o) k + v]);
		}
	}

	public static function sums():Void {
		var o = new Places();
		for (d in wholes)
			if (!(d is Bool)) {
				var a:Int = 1;
				a += d;
				o.whole = 1;
				o.whole += d;
				Places.ofAll = 1;
				Places.ofAll += d;
				var b:Float = 1;
				b += d;
				Say.that([a, o.whole, Places.ofAll]);
				Say.that(b);
			}
	}

	public static function missing():Void {
		var d:Dynamic = null;
		var a:Int = d;
		var b:Float = 9.5;
		b = d;
		var c:Bool = d;
		var o = new Places();
		o.whole = d;
		Say.that("" + a + b + c + o.whole + o.takes(d) + o.gives(d));
	}
}
