package twins.expected;

import twins.expected.Till;

/** Values with their type written beside them. */
class Checks {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); var v = (2.5 : Cents); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((2.5) : Cents); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; 2.5; } : Cents); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (2.5 : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((2.5) : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? 2.5 : null : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) 2.5 else null : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: 2.5; case _: null; } : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; 2.5; } : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try 2.5 catch (e:Dynamic) null : Null<Cents>); v.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (3 : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((3) : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? 3 : 0 : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) 3 else 0 : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: 3; case _: 0; } : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; 3; } : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try 3 catch (e:Dynamic) 0 : Float); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (HIGH : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((HIGH) : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? HIGH : LOW : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) HIGH else LOW : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: HIGH; case _: LOW; } : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; HIGH; } : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try HIGH catch (e:Dynamic) LOW : Level); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([LOW, HIGH] : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (([LOW, HIGH]) : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [LOW, HIGH] : null : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [LOW, HIGH] else null : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [LOW, HIGH]; case _: null; } : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [LOW, HIGH]; } : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [LOW, HIGH] catch (e:Dynamic) null : Array<Level>); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [LOW, HIGH] : Array<Level>); [for (l in v) t.high(l)].join(","); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); var v = ([1, 2.5] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([1, 2.5]) : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [1, 2.5] : null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [1, 2.5] else null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [1, 2.5]; case _: null; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [1, 2.5]; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [1, 2.5] catch (e:Dynamic) null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [1, 2.5] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...3) i] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...3) i]) : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...3) i] : null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...3) i] else null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...3) i]; case _: null; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...3) i]; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...3) i] catch (e:Dynamic) null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...3) i] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...3) if (i != 1) i + 0.5] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...3) if (i != 1) i + 0.5]) : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...3) if (i != 1) i + 0.5] : null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...3) if (i != 1) i + 0.5]; } : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...3) if (i != 1) i + 0.5] : Array<Cents>); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([1, 2] : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([1, 2]) : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [1, 2] : null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [1, 2] else null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [1, 2]; case _: null; } : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [1, 2]; } : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [1, 2] catch (e:Dynamic) null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [1, 2] : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...3) i] : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...3) i]) : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...3) i] : null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...3) i] else null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...3) i]; case _: null; } : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...3) i]; } : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...3) i] catch (e:Dynamic) null : Array<Float>); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...3) i] : Array<Float>); Till.halves(v); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); var v = (["a" => 1, "b" => 2.5] : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((["a" => 1, "b" => 2.5]) : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? ["a" => 1, "b" => 2.5] : null : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) ["a" => 1, "b" => 2.5] else null : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; } : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; ["a" => 1, "b" => 2.5]; } : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? ["a" => 1, "b" => 2.5] : Map<String, Cents>); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (["a" => {x: 1}] : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((["a" => {x: 1}]) : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? ["a" => {x: 1}] : null : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) ["a" => {x: 1}] else null : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: ["a" => {x: 1}]; case _: null; } : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; ["a" => {x: 1}]; } : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try ["a" => {x: 1}] catch (e:Dynamic) null : Map<String, Spot>); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? ["a" => {x: 1}] : Map<String, Spot>); v["a"].text(); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); var v = ({first: 3, second: 2.5} : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (({first: 3, second: 2.5}) : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? {first: 3, second: 2.5} : null : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) {first: 3, second: 2.5} else null : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: {first: 3, second: 2.5}; case _: null; } : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; {first: 3, second: 2.5}; } : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try {first: 3, second: 2.5} catch (e:Dynamic) null : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? {first: 3, second: 2.5} : {first:Cents, second:Cents}); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({x: 1} : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (({x: 1}) : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? {x: 1} : null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) {x: 1} else null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: {x: 1}; case _: null; } : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; {x: 1}; } : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try {x: 1} catch (e:Dynamic) null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? {x: 1} : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({x: 1, c: 2.5} : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (({x: 1, c: 2.5}) : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? {x: 1, c: 2.5} : null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) {x: 1, c: 2.5} else null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: {x: 1, c: 2.5}; case _: null; } : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; {x: 1, c: 2.5}; } : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try {x: 1, c: 2.5} catch (e:Dynamic) null : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? {x: 1, c: 2.5} : Spot); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([{x: 1}, {x: 2, c: 3}] : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([{x: 1}, {x: 2, c: 3}]) : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [{x: 1}, {x: 2, c: 3}] : null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [{x: 1}, {x: 2, c: 3}] else null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; } : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [{x: 1}, {x: 2, c: 3}]; } : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [{x: 1}, {x: 2, c: 3}] : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...2) {x: i}] : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...2) {x: i}]) : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...2) {x: i}] : null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...2) {x: i}] else null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; } : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...2) {x: i}]; } : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...2) {x: i}] catch (e:Dynamic) null : Array<Spot>); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...2) {x: i}] : Array<Spot>); t.wheres(v); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); var v = ([[1], [2.5, 3]] : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (([[1], [2.5, 3]]) : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [[1], [2.5, 3]] : null : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [[1], [2.5, 3]] else null : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [[1], [2.5, 3]]; case _: null; } : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [[1], [2.5, 3]]; } : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [[1], [2.5, 3]] catch (e:Dynamic) null : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [[1], [2.5, 3]] : Array<Array<Cents>>); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...2) [i, 2.5]] : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...2) [i, 2.5]]) : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...2) [i, 2.5]] : null : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...2) [i, 2.5]] else null : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; } : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...2) [i, 2.5]]; } : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...2) [i, 2.5]] : Array<Array<Cents>>); v[1][0].show() + v[1][1].show(); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); var v = (On(2.5) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((On(2.5)) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? On(2.5) : null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) On(2.5) else null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: On(2.5); case _: null; } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; On(2.5); } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try On(2.5) catch (e:Dynamic) null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? On(2.5) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (Many([1, 2.5]) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((Many([1, 2.5])) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? Many([1, 2.5]) : null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) Many([1, 2.5]) else null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: Many([1, 2.5]); case _: null; } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; Many([1, 2.5]); } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try Many([1, 2.5]) catch (e:Dynamic) null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? Many([1, 2.5]) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (At({x: 3}) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((At({x: 3})) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? At({x: 3}) : null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) At({x: 3}) else null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: At({x: 3}); case _: null; } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; At({x: 3}); } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try At({x: 3}) catch (e:Dynamic) null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? At({x: 3}) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (Off : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ((Off) : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? Off : null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) Off else null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: Off; case _: null; } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; Off; } : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (try Off catch (e:Dynamic) null : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? Off : Kind); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); var v = ([Off, On(1)] : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (([Off, On(1)]) : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [Off, On(1)] : null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [Off, On(1)] else null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [Off, On(1)]; case _: null; } : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [Off, On(1)]; } : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [Off, On(1)] catch (e:Dynamic) null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [Off, On(1)] : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = ([for (i in 0...2) On(i)] : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (([for (i in 0...2) On(i)]) : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? [for (i in 0...2) On(i)] : null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) [for (i in 0...2) On(i)] else null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; } : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; [for (i in 0...2) On(i)]; } : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (try [for (i in 0...2) On(i)] catch (e:Dynamic) null : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? [for (i in 0...2) On(i)] : Array<Kind>); [for (k in v) t.tell(k)].join(","); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); var v = (v -> v + 1 : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((v -> v + 1) : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? v -> v + 1 : null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) v -> v + 1 else null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: v -> v + 1; case _: null; } : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; v -> v + 1; } : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try v -> v + 1 catch (e:Dynamic) null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? v -> v + 1 : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (function(v) return 2 : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ((function(v) return 2) : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (true ? function(v) return 2 : null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (if (n == 1) function(v) return 2 else null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (switch (n) { case 1: function(v) return 2; case _: null; } : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = ({ n++; function(v) return 2; } : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (try function(v) return 2 catch (e:Dynamic) null : Cents->Cents); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); var v = (null ?? function(v) return 2 : Cents->Cents); v(2.5).show(); });
	}
}
