package twins.expected;

import twins.expected.Till;

/** Values a variable starts with. */
class Locals {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Cents = 2.5; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents = (2.5); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents = { n++; 2.5; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = 2.5; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = (2.5); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = true ? 2.5 : null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = if (n == 1) 2.5 else null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = switch (n) { case 1: 2.5; case _: null; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = { n++; 2.5; }; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Null<Cents> = try 2.5 catch (e:Dynamic) null; v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = 3; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = (3); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = true ? 3 : 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = if (n == 1) 3 else 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = switch (n) { case 1: 3; case _: 0; }; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = { n++; 3; }; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Float = try 3 catch (e:Dynamic) 0; Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = HIGH; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = (HIGH); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = true ? HIGH : LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = if (n == 1) HIGH else LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = switch (n) { case 1: HIGH; case _: LOW; }; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = { n++; HIGH; }; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Level = try HIGH catch (e:Dynamic) LOW; t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = [LOW, HIGH]; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = ([LOW, HIGH]); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = true ? [LOW, HIGH] : null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = if (n == 1) [LOW, HIGH] else null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = switch (n) { case 1: [LOW, HIGH]; case _: null; }; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = { n++; [LOW, HIGH]; }; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = try [LOW, HIGH] catch (e:Dynamic) null; [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Level> = null ?? [LOW, HIGH]; [for (l in v) t.high(l)].join(","); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = [1, 2.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = ([1, 2.5]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = true ? [1, 2.5] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = if (n == 1) [1, 2.5] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = switch (n) { case 1: [1, 2.5]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = { n++; [1, 2.5]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = try [1, 2.5] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = null ?? [1, 2.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = [for (i in 0...3) i]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = ([for (i in 0...3) i]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = true ? [for (i in 0...3) i] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = if (n == 1) [for (i in 0...3) i] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = { n++; [for (i in 0...3) i]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = try [for (i in 0...3) i] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = null ?? [for (i in 0...3) i]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = ([for (i in 0...3) if (i != 1) i + 0.5]); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = true ? [for (i in 0...3) if (i != 1) i + 0.5] : null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = { n++; [for (i in 0...3) if (i != 1) i + 0.5]; }; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Cents> = null ?? [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = [1, 2]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = ([1, 2]); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = true ? [1, 2] : null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = if (n == 1) [1, 2] else null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = switch (n) { case 1: [1, 2]; case _: null; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = { n++; [1, 2]; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = try [1, 2] catch (e:Dynamic) null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = null ?? [1, 2]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = [for (i in 0...3) i]; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = ([for (i in 0...3) i]); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = true ? [for (i in 0...3) i] : null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = if (n == 1) [for (i in 0...3) i] else null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = { n++; [for (i in 0...3) i]; }; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = try [for (i in 0...3) i] catch (e:Dynamic) null; Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Float> = null ?? [for (i in 0...3) i]; Till.halves(v); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = ["a" => 1, "b" => 2.5]; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = (["a" => 1, "b" => 2.5]); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = true ? ["a" => 1, "b" => 2.5] : null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = if (n == 1) ["a" => 1, "b" => 2.5] else null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; }; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = { n++; ["a" => 1, "b" => 2.5]; }; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Cents> = null ?? ["a" => 1, "b" => 2.5]; v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = ["a" => {x: 1}]; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = (["a" => {x: 1}]); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = true ? ["a" => {x: 1}] : null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = if (n == 1) ["a" => {x: 1}] else null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = switch (n) { case 1: ["a" => {x: 1}]; case _: null; }; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = { n++; ["a" => {x: 1}]; }; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = try ["a" => {x: 1}] catch (e:Dynamic) null; v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v:Map<String, Spot> = null ?? ["a" => {x: 1}]; v["a"].text(); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = {first: 3, second: 2.5}; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = ({first: 3, second: 2.5}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = true ? {first: 3, second: 2.5} : null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = if (n == 1) {first: 3, second: 2.5} else null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = switch (n) { case 1: {first: 3, second: 2.5}; case _: null; }; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = { n++; {first: 3, second: 2.5}; }; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = try {first: 3, second: 2.5} catch (e:Dynamic) null; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:{first:Cents, second:Cents} = null ?? {first: 3, second: 2.5}; v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = {x: 1}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = ({x: 1}); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = true ? {x: 1} : null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = if (n == 1) {x: 1} else null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = switch (n) { case 1: {x: 1}; case _: null; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = { n++; {x: 1}; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = try {x: 1} catch (e:Dynamic) null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = null ?? {x: 1}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = {x: 1, c: 2.5}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = ({x: 1, c: 2.5}); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = true ? {x: 1, c: 2.5} : null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = if (n == 1) {x: 1, c: 2.5} else null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = switch (n) { case 1: {x: 1, c: 2.5}; case _: null; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = { n++; {x: 1, c: 2.5}; }; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = try {x: 1, c: 2.5} catch (e:Dynamic) null; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Spot = null ?? {x: 1, c: 2.5}; t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = [{x: 1}, {x: 2, c: 3}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = ([{x: 1}, {x: 2, c: 3}]); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = true ? [{x: 1}, {x: 2, c: 3}] : null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = if (n == 1) [{x: 1}, {x: 2, c: 3}] else null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = { n++; [{x: 1}, {x: 2, c: 3}]; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = null ?? [{x: 1}, {x: 2, c: 3}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = [for (i in 0...2) {x: i}]; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = ([for (i in 0...2) {x: i}]); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = true ? [for (i in 0...2) {x: i}] : null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = if (n == 1) [for (i in 0...2) {x: i}] else null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = { n++; [for (i in 0...2) {x: i}]; }; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = try [for (i in 0...2) {x: i}] catch (e:Dynamic) null; t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Spot> = null ?? [for (i in 0...2) {x: i}]; t.wheres(v); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = [[1], [2.5, 3]]; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = ([[1], [2.5, 3]]); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = true ? [[1], [2.5, 3]] : null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = if (n == 1) [[1], [2.5, 3]] else null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = switch (n) { case 1: [[1], [2.5, 3]]; case _: null; }; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = { n++; [[1], [2.5, 3]]; }; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = try [[1], [2.5, 3]] catch (e:Dynamic) null; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = null ?? [[1], [2.5, 3]]; v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = [for (i in 0...2) [i, 2.5]]; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = ([for (i in 0...2) [i, 2.5]]); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = true ? [for (i in 0...2) [i, 2.5]] : null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = if (n == 1) [for (i in 0...2) [i, 2.5]] else null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; }; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = { n++; [for (i in 0...2) [i, 2.5]]; }; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null; v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Array<Cents>> = null ?? [for (i in 0...2) [i, 2.5]]; v[1][0].show() + v[1][1].show(); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Kind = On(2.5); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = (On(2.5)); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = true ? On(2.5) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = if (n == 1) On(2.5) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = switch (n) { case 1: On(2.5); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = { n++; On(2.5); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = try On(2.5) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = null ?? On(2.5); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = Many([1, 2.5]); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = (Many([1, 2.5])); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = true ? Many([1, 2.5]) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = if (n == 1) Many([1, 2.5]) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = switch (n) { case 1: Many([1, 2.5]); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = { n++; Many([1, 2.5]); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = try Many([1, 2.5]) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = null ?? Many([1, 2.5]); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = At({x: 3}); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = (At({x: 3})); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = true ? At({x: 3}) : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = if (n == 1) At({x: 3}) else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = switch (n) { case 1: At({x: 3}); case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = { n++; At({x: 3}); }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = try At({x: 3}) catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = null ?? At({x: 3}); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = Off; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = (Off); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = true ? Off : null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = if (n == 1) Off else null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = switch (n) { case 1: Off; case _: null; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = { n++; Off; }; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = try Off catch (e:Dynamic) null; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Kind = null ?? Off; t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = [Off, On(1)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = ([Off, On(1)]); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = true ? [Off, On(1)] : null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = if (n == 1) [Off, On(1)] else null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = switch (n) { case 1: [Off, On(1)]; case _: null; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = { n++; [Off, On(1)]; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = try [Off, On(1)] catch (e:Dynamic) null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = null ?? [Off, On(1)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = [for (i in 0...2) On(i)]; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = ([for (i in 0...2) On(i)]); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = true ? [for (i in 0...2) On(i)] : null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = if (n == 1) [for (i in 0...2) On(i)] else null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = { n++; [for (i in 0...2) On(i)]; }; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = try [for (i in 0...2) On(i)] catch (e:Dynamic) null; [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v:Array<Kind> = null ?? [for (i in 0...2) On(i)]; [for (k in v) t.tell(k)].join(","); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = v -> v + 1; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = (v -> v + 1); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = true ? v -> v + 1 : null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = if (n == 1) v -> v + 1 else null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = switch (n) { case 1: v -> v + 1; case _: null; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = { n++; v -> v + 1; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = try v -> v + 1 catch (e:Dynamic) null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = null ?? v -> v + 1; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = function(v) return 2; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = (function(v) return 2); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = true ? function(v) return 2 : null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = if (n == 1) function(v) return 2 else null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = switch (n) { case 1: function(v) return 2; case _: null; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = { n++; function(v) return 2; }; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = try function(v) return 2 catch (e:Dynamic) null; v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v:Cents->Cents = null ?? function(v) return 2; v(2.5).show(); });
	}
}
