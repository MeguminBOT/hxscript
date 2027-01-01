package twins.released;

import twins.released.Places;

/** Numbers and truth values out of `Dynamic` that go where no type is written: what was there first tells it. */
class Told {
	static var wholes:Array<Dynamic> = [2.5, true, false, -3.9, 7];
	static var parts:Array<Dynamic> = [true, false, 3, -2.25];
	static var truths:Array<Dynamic> = [3, 0, 0.5, -1.5, true, false];

	public static function variables():Void {
		for (d in wholes) {
			var a = 9;
			a = d;
			var b;
			b = 9;
			b = d;
			var c = a;
			c = d;
			var e = 9;
			var set = () -> { e = d; };
			set();
			Say.that([a, b, c, e]);
		}
		for (d in parts) {
			var a = 9.5;
			a = d;
			Say.that([a, a / 2]);
		}
		for (d in truths) {
			var a = true;
			a = d;
			Say.that(a + (a ? " yes" : " no"));
		}
	}

	public static function fields():Void {
		var o = new Places();
		for (d in wholes) {
			o.toldWhole = d;
			Places.toldOfAll = d;
			Say.that([o.toldWhole, Places.toldOfAll]);
		}
		for (d in parts) {
			o.toldPart = d;
			Say.that(o.toldPart);
		}
		for (d in truths) {
			o.toldTruth = d;
			Say.that(o.toldTruth);
		}
	}

	public static function lists():Void {
		var o = new Places();
		for (d in wholes) {
			var l = [9];
			l.push(d);
			l.unshift(d);
			l.insert(1, d);
			l[2] = d;
			l[5] = d;
			Say.that(l);
			Say.that(l.contains(d) + " " + l.indexOf(d) + " " + l.remove(d));
			var later = [];
			later.push(9);
			later.push(d);
			later[0] = d;
			Say.that(later);
			var deep = [[9]];
			deep[0].push(d);
			deep[0][0] = d;
			Say.that(deep);
			o.toldWholes[0] = d;
			o.toldWholes.push(d);
			Say.that(o.toldWholes);
		}
	}

	public static function results():Void {
		var arrow = function(isFirst:Bool, d:Dynamic) {
			if (isFirst)
				return 9;
			return d;
		}
		for (d in wholes)
			Say.that(Places.either(false, d) + " " + arrow(false, d));
	}

	public static function arguments():Void {
		var o = new Places();
		for (d in wholes)
			Say.that(o.hasTold(d));
		for (d in truths)
			Say.that(Places.hasTruth(d));
	}

	public static function chains():Void {
		for (d in wholes) {
			var a = 9;
			var b = 9;
			var l = [9];
			a = b = d;
			Say.that([a, b]);
			a = l[0] = d;
			Say.that([a, l[0]]);
		}
	}

	public static function sums():Void {
		var o = new Places();
		for (d in wholes)
			if (!(d is Bool)) {
				var a = 1;
				a += d;
				var b = 1;
				b = b + d;
				var c = 1;
				c = d + c;
				o.toldWhole = 1;
				o.toldWhole += d;
				Places.toldOfAll = 1;
				Places.toldOfAll += d;
				Say.that([a, b, c, o.toldWhole, Places.toldOfAll]);
			}
	}

	public static function from():Void {
		for (d in wholes) {
			var a = 9;
			var list:Array<Dynamic> = [d];
			a = list[0];
			Say.that(a);
			for (one in list)
				a = one;
			Say.that(a);
			var map:Map<String, Dynamic> = ["k" => d];
			a = map["k"];
			Say.that(a);
			var o:Dynamic = {v: d, f: () -> d};
			a = o.v;
			Say.that(a);
			a = o.f();
			Say.that(a);
			a = Reflect.field(o, "v");
			Say.that(a);
			a = Places.loose(d);
			Say.that(a);
			a = cast d;
			Say.that(a);
			a = d != null ? d : 9;
			Say.that(a);
			a = switch (3) {
				case 3: d;
				case _: 9;
			}
			Say.that(a);
			switch (d) {
				case one: a = one;
			}
			Say.that(a);
		}
		var a = 9;
		a = haxe.Json.parse('{"v": 4.5}').v;
		Say.that(a);
	}

	public static function arithmetic():Void {
		var d:Dynamic = 2;
		var a = 7 - d;
		a = 1.5;
		var b = 7 * d;
		b = 1.5;
		var c = 7 % d;
		c = 1.5;
		var e = 7 | d;
		var f = d & 3;
		Say.that([a, b, c]);
		Say.that([e, f]);
		var g = 7 + d;
		Say.that(g + d);
	}

	public static function missing():Void {
		var d:Dynamic = null;
		var a = 9;
		a = d;
		var b = 9.5;
		b = d;
		var c = true;
		c = d;
		var l = [9];
		l.push(d);
		l[0] = d;
		var o = new Places();
		o.toldWhole = d;
		Say.that("" + a + b + c + l + o.toldWhole + o.hasTold(d));
	}
}
