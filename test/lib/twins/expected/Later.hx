package twins.expected;

import twins.expected.Till;

/** Values given to a variable afterwards. */
class Later {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Cents; v = 2.5; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents; v = (2.5); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents; v = { n++; 2.5; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = 2.5; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = (2.5); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = true ? 2.5 : null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = if (n == 1) 2.5 else null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = switch (n) { case 1: 2.5; case _: null; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = { n++; 2.5; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents>; v = try 2.5 catch (e:Dynamic) null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = 3; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = (3); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = true ? 3 : 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = if (n == 1) 3 else 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = switch (n) { case 1: 3; case _: 0; }; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = { n++; 3; }; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float; v = try 3 catch (e:Dynamic) 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = HIGH; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = (HIGH); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = true ? HIGH : LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = if (n == 1) HIGH else LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = switch (n) { case 1: HIGH; case _: LOW; }; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = { n++; HIGH; }; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level; v = try HIGH catch (e:Dynamic) LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = [LOW, HIGH]; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = ([LOW, HIGH]); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = true ? [LOW, HIGH] : null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = if (n == 1) [LOW, HIGH] else null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = switch (n) { case 1: [LOW, HIGH]; case _: null; }; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = { n++; [LOW, HIGH]; }; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = try [LOW, HIGH] catch (e:Dynamic) null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level>; v = null ?? [LOW, HIGH]; [for (l in v) t.high(l)].join(","); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = [1, 2.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = ([1, 2.5]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = true ? [1, 2.5] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = if (n == 1) [1, 2.5] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = switch (n) { case 1: [1, 2.5]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = { n++; [1, 2.5]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = try [1, 2.5] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = null ?? [1, 2.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = [for (i in 0...3) i]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = ([for (i in 0...3) i]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = true ? [for (i in 0...3) i] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = if (n == 1) [for (i in 0...3) i] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = { n++; [for (i in 0...3) i]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = try [for (i in 0...3) i] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = null ?? [for (i in 0...3) i]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = ([for (i in 0...3) if (i != 1) i + 0.5]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = true ? [for (i in 0...3) if (i != 1) i + 0.5] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = { n++; [for (i in 0...3) if (i != 1) i + 0.5]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents>; v = null ?? [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = [1, 2]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = ([1, 2]); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = true ? [1, 2] : null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = if (n == 1) [1, 2] else null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = switch (n) { case 1: [1, 2]; case _: null; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = { n++; [1, 2]; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = try [1, 2] catch (e:Dynamic) null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = null ?? [1, 2]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = [for (i in 0...3) i]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = ([for (i in 0...3) i]); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = true ? [for (i in 0...3) i] : null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = if (n == 1) [for (i in 0...3) i] else null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = { n++; [for (i in 0...3) i]; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = try [for (i in 0...3) i] catch (e:Dynamic) null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float>; v = null ?? [for (i in 0...3) i]; Till.halves(v); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = ["a" => 1, "b" => 2.5]; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = (["a" => 1, "b" => 2.5]); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = true ? ["a" => 1, "b" => 2.5] : null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = if (n == 1) ["a" => 1, "b" => 2.5] else null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; }; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = { n++; ["a" => 1, "b" => 2.5]; }; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents>; v = null ?? ["a" => 1, "b" => 2.5]; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = ["a" => {x: 1}]; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = (["a" => {x: 1}]); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = true ? ["a" => {x: 1}] : null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = if (n == 1) ["a" => {x: 1}] else null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = switch (n) { case 1: ["a" => {x: 1}]; case _: null; }; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = { n++; ["a" => {x: 1}]; }; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = try ["a" => {x: 1}] catch (e:Dynamic) null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot>; v = null ?? ["a" => {x: 1}]; v["a"].text(); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = {first: 3, second: 2.5}; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = ({first: 3, second: 2.5}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = true ? {first: 3, second: 2.5} : null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = if (n == 1) {first: 3, second: 2.5} else null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = switch (n) { case 1: {first: 3, second: 2.5}; case _: null; }; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = { n++; {first: 3, second: 2.5}; }; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = try {first: 3, second: 2.5} catch (e:Dynamic) null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents}; v = null ?? {first: 3, second: 2.5}; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = {x: 1}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = ({x: 1}); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = true ? {x: 1} : null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = if (n == 1) {x: 1} else null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = switch (n) { case 1: {x: 1}; case _: null; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = { n++; {x: 1}; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = try {x: 1} catch (e:Dynamic) null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = null ?? {x: 1}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = {x: 1, c: 2.5}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = ({x: 1, c: 2.5}); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = true ? {x: 1, c: 2.5} : null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = if (n == 1) {x: 1, c: 2.5} else null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = switch (n) { case 1: {x: 1, c: 2.5}; case _: null; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = { n++; {x: 1, c: 2.5}; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = try {x: 1, c: 2.5} catch (e:Dynamic) null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot; v = null ?? {x: 1, c: 2.5}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = [{x: 1}, {x: 2, c: 3}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = ([{x: 1}, {x: 2, c: 3}]); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = true ? [{x: 1}, {x: 2, c: 3}] : null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = if (n == 1) [{x: 1}, {x: 2, c: 3}] else null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = { n++; [{x: 1}, {x: 2, c: 3}]; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = null ?? [{x: 1}, {x: 2, c: 3}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = [for (i in 0...2) {x: i}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = ([for (i in 0...2) {x: i}]); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = true ? [for (i in 0...2) {x: i}] : null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = if (n == 1) [for (i in 0...2) {x: i}] else null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = { n++; [for (i in 0...2) {x: i}]; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = try [for (i in 0...2) {x: i}] catch (e:Dynamic) null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot>; v = null ?? [for (i in 0...2) {x: i}]; t.wheres(v); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = [[1], [2.5, 3]]; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = ([[1], [2.5, 3]]); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = true ? [[1], [2.5, 3]] : null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = if (n == 1) [[1], [2.5, 3]] else null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = switch (n) { case 1: [[1], [2.5, 3]]; case _: null; }; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = { n++; [[1], [2.5, 3]]; }; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = try [[1], [2.5, 3]] catch (e:Dynamic) null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = null ?? [[1], [2.5, 3]]; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = [for (i in 0...2) [i, 2.5]]; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = ([for (i in 0...2) [i, 2.5]]); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = true ? [for (i in 0...2) [i, 2.5]] : null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = if (n == 1) [for (i in 0...2) [i, 2.5]] else null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; }; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = { n++; [for (i in 0...2) [i, 2.5]]; }; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>>; v = null ?? [for (i in 0...2) [i, 2.5]]; v[1][0].show() + v[1][1].show(); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = On(2.5); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = (On(2.5)); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = true ? On(2.5) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = if (n == 1) On(2.5) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = switch (n) { case 1: On(2.5); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = { n++; On(2.5); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = try On(2.5) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = null ?? On(2.5); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = Many([1, 2.5]); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = (Many([1, 2.5])); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = true ? Many([1, 2.5]) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = if (n == 1) Many([1, 2.5]) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = switch (n) { case 1: Many([1, 2.5]); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = { n++; Many([1, 2.5]); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = try Many([1, 2.5]) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = null ?? Many([1, 2.5]); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = At({x: 3}); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = (At({x: 3})); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = true ? At({x: 3}) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = if (n == 1) At({x: 3}) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = switch (n) { case 1: At({x: 3}); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = { n++; At({x: 3}); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = try At({x: 3}) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = null ?? At({x: 3}); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = Off; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = (Off); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = true ? Off : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = if (n == 1) Off else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = switch (n) { case 1: Off; case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = { n++; Off; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = try Off catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind; v = null ?? Off; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = [Off, On(1)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = ([Off, On(1)]); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = true ? [Off, On(1)] : null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = if (n == 1) [Off, On(1)] else null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = switch (n) { case 1: [Off, On(1)]; case _: null; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = { n++; [Off, On(1)]; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = try [Off, On(1)] catch (e:Dynamic) null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = null ?? [Off, On(1)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = [for (i in 0...2) On(i)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = ([for (i in 0...2) On(i)]); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = true ? [for (i in 0...2) On(i)] : null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = if (n == 1) [for (i in 0...2) On(i)] else null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = { n++; [for (i in 0...2) On(i)]; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = try [for (i in 0...2) On(i)] catch (e:Dynamic) null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind>; v = null ?? [for (i in 0...2) On(i)]; [for (k in v) t.tell(k)].join(","); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = v -> v + 1; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = (v -> v + 1); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = true ? v -> v + 1 : null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = if (n == 1) v -> v + 1 else null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = switch (n) { case 1: v -> v + 1; case _: null; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = { n++; v -> v + 1; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = try v -> v + 1 catch (e:Dynamic) null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = null ?? v -> v + 1; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = function(v) return 2; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = (function(v) return 2); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = true ? function(v) return 2 : null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = if (n == 1) function(v) return 2 else null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = switch (n) { case 1: function(v) return 2; case _: null; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = { n++; function(v) return 2; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = try function(v) return 2 catch (e:Dynamic) null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents; v = null ?? function(v) return 2; v(2.5).show(); });
	}
}
