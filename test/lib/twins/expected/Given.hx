package twins.expected;

import twins.expected.Till;

/** Values a function is called with. */
class Given {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents) return v.show(); f(2.5); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents) return v.show(); f((2.5)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents) return v.show(); f({ n++; 2.5; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f(2.5); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f((2.5)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f(true ? 2.5 : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f(if (n == 1) 2.5 else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f(switch (n) { case 1: 2.5; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f({ n++; 2.5; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Null<Cents>) return v.show(); f(try 2.5 catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f(3); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f((3)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f(true ? 3 : 0); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f(if (n == 1) 3 else 0); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f(switch (n) { case 1: 3; case _: 0; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f({ n++; 3; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Float) return Till.half(v); f(try 3 catch (e:Dynamic) 0); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f(HIGH); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f((HIGH)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f(true ? HIGH : LOW); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f(if (n == 1) HIGH else LOW); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f(switch (n) { case 1: HIGH; case _: LOW; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f({ n++; HIGH; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Level) return t.high(v); f(try HIGH catch (e:Dynamic) LOW); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f([LOW, HIGH]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(([LOW, HIGH])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(true ? [LOW, HIGH] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(if (n == 1) [LOW, HIGH] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(switch (n) { case 1: [LOW, HIGH]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f({ n++; [LOW, HIGH]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(try [LOW, HIGH] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Level>) return [for (l in v) t.high(l)].join(","); f(null ?? [LOW, HIGH]); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f([1, 2.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(([1, 2.5])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(true ? [1, 2.5] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(if (n == 1) [1, 2.5] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(switch (n) { case 1: [1, 2.5]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f({ n++; [1, 2.5]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(try [1, 2.5] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(null ?? [1, 2.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f([for (i in 0...3) i]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(([for (i in 0...3) i])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(true ? [for (i in 0...3) i] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(if (n == 1) [for (i in 0...3) i] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(switch (n) { case 1: [for (i in 0...3) i]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f({ n++; [for (i in 0...3) i]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(try [for (i in 0...3) i] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(null ?? [for (i in 0...3) i]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f([for (i in 0...3) if (i != 1) i + 0.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(([for (i in 0...3) if (i != 1) i + 0.5])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(true ? [for (i in 0...3) if (i != 1) i + 0.5] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f({ n++; [for (i in 0...3) if (i != 1) i + 0.5]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Cents>) return t.puts(v); f(null ?? [for (i in 0...3) if (i != 1) i + 0.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f([1, 2]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(([1, 2])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(true ? [1, 2] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(if (n == 1) [1, 2] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(switch (n) { case 1: [1, 2]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f({ n++; [1, 2]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(try [1, 2] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(null ?? [1, 2]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f([for (i in 0...3) i]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(([for (i in 0...3) i])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(true ? [for (i in 0...3) i] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(if (n == 1) [for (i in 0...3) i] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(switch (n) { case 1: [for (i in 0...3) i]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f({ n++; [for (i in 0...3) i]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(try [for (i in 0...3) i] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Float>) return Till.halves(v); f(null ?? [for (i in 0...3) i]); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(["a" => 1, "b" => 2.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f((["a" => 1, "b" => 2.5])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(true ? ["a" => 1, "b" => 2.5] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(if (n == 1) ["a" => 1, "b" => 2.5] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f({ n++; ["a" => 1, "b" => 2.5]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Cents>) return v["b"].show() + v["a"].show(); f(null ?? ["a" => 1, "b" => 2.5]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(["a" => {x: 1}]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f((["a" => {x: 1}])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(true ? ["a" => {x: 1}] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(if (n == 1) ["a" => {x: 1}] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(switch (n) { case 1: ["a" => {x: 1}]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f({ n++; ["a" => {x: 1}]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(try ["a" => {x: 1}] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Map<String, Spot>) return v["a"].text(); f(null ?? ["a" => {x: 1}]); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f({first: 3, second: 2.5}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(({first: 3, second: 2.5})); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(true ? {first: 3, second: 2.5} : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(if (n == 1) {first: 3, second: 2.5} else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(switch (n) { case 1: {first: 3, second: 2.5}; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f({ n++; {first: 3, second: 2.5}; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(try {first: 3, second: 2.5} catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:{first:Cents, second:Cents}) return v.first.show() + v.second.show(); f(null ?? {first: 3, second: 2.5}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f({x: 1}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(({x: 1})); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(true ? {x: 1} : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(if (n == 1) {x: 1} else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(switch (n) { case 1: {x: 1}; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f({ n++; {x: 1}; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(try {x: 1} catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(null ?? {x: 1}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f({x: 1, c: 2.5}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(({x: 1, c: 2.5})); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(true ? {x: 1, c: 2.5} : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(if (n == 1) {x: 1, c: 2.5} else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(switch (n) { case 1: {x: 1, c: 2.5}; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f({ n++; {x: 1, c: 2.5}; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(try {x: 1, c: 2.5} catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Spot) return t.where(v); f(null ?? {x: 1, c: 2.5}); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f([{x: 1}, {x: 2, c: 3}]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(([{x: 1}, {x: 2, c: 3}])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(true ? [{x: 1}, {x: 2, c: 3}] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(if (n == 1) [{x: 1}, {x: 2, c: 3}] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f({ n++; [{x: 1}, {x: 2, c: 3}]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(null ?? [{x: 1}, {x: 2, c: 3}]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f([for (i in 0...2) {x: i}]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(([for (i in 0...2) {x: i}])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(true ? [for (i in 0...2) {x: i}] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(if (n == 1) [for (i in 0...2) {x: i}] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f({ n++; [for (i in 0...2) {x: i}]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(try [for (i in 0...2) {x: i}] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Spot>) return t.wheres(v); f(null ?? [for (i in 0...2) {x: i}]); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f([[1], [2.5, 3]]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(([[1], [2.5, 3]])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(true ? [[1], [2.5, 3]] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(if (n == 1) [[1], [2.5, 3]] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(switch (n) { case 1: [[1], [2.5, 3]]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f({ n++; [[1], [2.5, 3]]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(try [[1], [2.5, 3]] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[0][0].show(); f(null ?? [[1], [2.5, 3]]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f([for (i in 0...2) [i, 2.5]]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(([for (i in 0...2) [i, 2.5]])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(true ? [for (i in 0...2) [i, 2.5]] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(if (n == 1) [for (i in 0...2) [i, 2.5]] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f({ n++; [for (i in 0...2) [i, 2.5]]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Array<Cents>>) return v[1][0].show() + v[1][1].show(); f(null ?? [for (i in 0...2) [i, 2.5]]); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(On(2.5)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f((On(2.5))); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(true ? On(2.5) : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(if (n == 1) On(2.5) else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(switch (n) { case 1: On(2.5); case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f({ n++; On(2.5); }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(try On(2.5) catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(null ?? On(2.5)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(Many([1, 2.5])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f((Many([1, 2.5]))); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(true ? Many([1, 2.5]) : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(if (n == 1) Many([1, 2.5]) else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(switch (n) { case 1: Many([1, 2.5]); case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f({ n++; Many([1, 2.5]); }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(try Many([1, 2.5]) catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(null ?? Many([1, 2.5])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(At({x: 3})); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f((At({x: 3}))); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(true ? At({x: 3}) : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(if (n == 1) At({x: 3}) else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(switch (n) { case 1: At({x: 3}); case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f({ n++; At({x: 3}); }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(try At({x: 3}) catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(null ?? At({x: 3})); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(Off); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f((Off)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(true ? Off : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(if (n == 1) Off else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(switch (n) { case 1: Off; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f({ n++; Off; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(try Off catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Kind) return t.tell(v); f(null ?? Off); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f([Off, On(1)]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(([Off, On(1)])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(true ? [Off, On(1)] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(if (n == 1) [Off, On(1)] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(switch (n) { case 1: [Off, On(1)]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f({ n++; [Off, On(1)]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(try [Off, On(1)] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(null ?? [Off, On(1)]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f([for (i in 0...2) On(i)]); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(([for (i in 0...2) On(i)])); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(true ? [for (i in 0...2) On(i)] : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(if (n == 1) [for (i in 0...2) On(i)] else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f({ n++; [for (i in 0...2) On(i)]; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(try [for (i in 0...2) On(i)] catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Array<Kind>) return [for (k in v) t.tell(k)].join(","); f(null ?? [for (i in 0...2) On(i)]); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(v -> v + 1); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f((v -> v + 1)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(true ? v -> v + 1 : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(if (n == 1) v -> v + 1 else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(switch (n) { case 1: v -> v + 1; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f({ n++; v -> v + 1; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(try v -> v + 1 catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(null ?? v -> v + 1); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(function(v) return 2); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f((function(v) return 2)); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(true ? function(v) return 2 : null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(if (n == 1) function(v) return 2 else null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(switch (n) { case 1: function(v) return 2; case _: null; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f({ n++; function(v) return 2; }); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(try function(v) return 2 catch (e:Dynamic) null); });
		Say.that({ var n = 1; var t = new Till(); function f(v:Cents->Cents) return v(2.5).show(); f(null ?? function(v) return 2); });
	}
}
