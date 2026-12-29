package twins.expected;

import twins.expected.Till;

/** Values a function hands back. */
class Results {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Cents return 2.5; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents return (2.5); var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents return { n++; 2.5; }; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return 2.5; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return (2.5); var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return true ? 2.5 : null; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return if (n == 1) 2.5 else null; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return switch (n) { case 1: 2.5; case _: null; }; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return { n++; 2.5; }; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Null<Cents> return try 2.5 catch (e:Dynamic) null; var v = f(); v.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return 3; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return (3); var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return true ? 3 : 0; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return if (n == 1) 3 else 0; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return switch (n) { case 1: 3; case _: 0; }; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return { n++; 3; }; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Float return try 3 catch (e:Dynamic) 0; var v = f(); Till.half(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return HIGH; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return (HIGH); var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return true ? HIGH : LOW; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return if (n == 1) HIGH else LOW; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return switch (n) { case 1: HIGH; case _: LOW; }; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return { n++; HIGH; }; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Level return try HIGH catch (e:Dynamic) LOW; var v = f(); t.high(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return [LOW, HIGH]; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return ([LOW, HIGH]); var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return true ? [LOW, HIGH] : null; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return if (n == 1) [LOW, HIGH] else null; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return switch (n) { case 1: [LOW, HIGH]; case _: null; }; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return { n++; [LOW, HIGH]; }; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return try [LOW, HIGH] catch (e:Dynamic) null; var v = f(); [for (l in v) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Level> return null ?? [LOW, HIGH]; var v = f(); [for (l in v) t.high(l)].join(","); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return [1, 2.5]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return ([1, 2.5]); var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return true ? [1, 2.5] : null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return if (n == 1) [1, 2.5] else null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return switch (n) { case 1: [1, 2.5]; case _: null; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return { n++; [1, 2.5]; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return try [1, 2.5] catch (e:Dynamic) null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return null ?? [1, 2.5]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return [for (i in 0...3) i]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return ([for (i in 0...3) i]); var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return true ? [for (i in 0...3) i] : null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return if (n == 1) [for (i in 0...3) i] else null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return { n++; [for (i in 0...3) i]; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return try [for (i in 0...3) i] catch (e:Dynamic) null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return null ?? [for (i in 0...3) i]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return [for (i in 0...3) if (i != 1) i + 0.5]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return ([for (i in 0...3) if (i != 1) i + 0.5]); var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return true ? [for (i in 0...3) if (i != 1) i + 0.5] : null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return { n++; [for (i in 0...3) if (i != 1) i + 0.5]; }; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Cents> return null ?? [for (i in 0...3) if (i != 1) i + 0.5]; var v = f(); t.puts(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return [1, 2]; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return ([1, 2]); var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return true ? [1, 2] : null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return if (n == 1) [1, 2] else null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return switch (n) { case 1: [1, 2]; case _: null; }; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return { n++; [1, 2]; }; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return try [1, 2] catch (e:Dynamic) null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return null ?? [1, 2]; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return [for (i in 0...3) i]; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return ([for (i in 0...3) i]); var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return true ? [for (i in 0...3) i] : null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return if (n == 1) [for (i in 0...3) i] else null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return { n++; [for (i in 0...3) i]; }; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return try [for (i in 0...3) i] catch (e:Dynamic) null; var v = f(); Till.halves(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Float> return null ?? [for (i in 0...3) i]; var v = f(); Till.halves(v); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return ["a" => 1, "b" => 2.5]; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return (["a" => 1, "b" => 2.5]); var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return true ? ["a" => 1, "b" => 2.5] : null; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return if (n == 1) ["a" => 1, "b" => 2.5] else null; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; }; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return { n++; ["a" => 1, "b" => 2.5]; }; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Cents> return null ?? ["a" => 1, "b" => 2.5]; var v = f(); v["b"].show() + v["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return ["a" => {x: 1}]; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return (["a" => {x: 1}]); var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return true ? ["a" => {x: 1}] : null; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return if (n == 1) ["a" => {x: 1}] else null; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return switch (n) { case 1: ["a" => {x: 1}]; case _: null; }; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return { n++; ["a" => {x: 1}]; }; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return try ["a" => {x: 1}] catch (e:Dynamic) null; var v = f(); v["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); function f():Map<String, Spot> return null ?? ["a" => {x: 1}]; var v = f(); v["a"].text(); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return {first: 3, second: 2.5}; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return ({first: 3, second: 2.5}); var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return true ? {first: 3, second: 2.5} : null; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return if (n == 1) {first: 3, second: 2.5} else null; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return switch (n) { case 1: {first: 3, second: 2.5}; case _: null; }; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return { n++; {first: 3, second: 2.5}; }; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return try {first: 3, second: 2.5} catch (e:Dynamic) null; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():{first:Cents, second:Cents} return null ?? {first: 3, second: 2.5}; var v = f(); v.first.show() + v.second.show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return {x: 1}; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return ({x: 1}); var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return true ? {x: 1} : null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return if (n == 1) {x: 1} else null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return switch (n) { case 1: {x: 1}; case _: null; }; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return { n++; {x: 1}; }; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return try {x: 1} catch (e:Dynamic) null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return null ?? {x: 1}; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return {x: 1, c: 2.5}; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return ({x: 1, c: 2.5}); var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return true ? {x: 1, c: 2.5} : null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return if (n == 1) {x: 1, c: 2.5} else null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return switch (n) { case 1: {x: 1, c: 2.5}; case _: null; }; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return { n++; {x: 1, c: 2.5}; }; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return try {x: 1, c: 2.5} catch (e:Dynamic) null; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Spot return null ?? {x: 1, c: 2.5}; var v = f(); t.where(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return [{x: 1}, {x: 2, c: 3}]; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return ([{x: 1}, {x: 2, c: 3}]); var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return true ? [{x: 1}, {x: 2, c: 3}] : null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return if (n == 1) [{x: 1}, {x: 2, c: 3}] else null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; }; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return { n++; [{x: 1}, {x: 2, c: 3}]; }; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return null ?? [{x: 1}, {x: 2, c: 3}]; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return [for (i in 0...2) {x: i}]; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return ([for (i in 0...2) {x: i}]); var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return true ? [for (i in 0...2) {x: i}] : null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return if (n == 1) [for (i in 0...2) {x: i}] else null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; }; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return { n++; [for (i in 0...2) {x: i}]; }; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return try [for (i in 0...2) {x: i}] catch (e:Dynamic) null; var v = f(); t.wheres(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Spot> return null ?? [for (i in 0...2) {x: i}]; var v = f(); t.wheres(v); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return [[1], [2.5, 3]]; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return ([[1], [2.5, 3]]); var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return true ? [[1], [2.5, 3]] : null; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return if (n == 1) [[1], [2.5, 3]] else null; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return switch (n) { case 1: [[1], [2.5, 3]]; case _: null; }; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return { n++; [[1], [2.5, 3]]; }; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return try [[1], [2.5, 3]] catch (e:Dynamic) null; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return null ?? [[1], [2.5, 3]]; var v = f(); v[1][0].show() + v[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return [for (i in 0...2) [i, 2.5]]; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return ([for (i in 0...2) [i, 2.5]]); var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return true ? [for (i in 0...2) [i, 2.5]] : null; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return if (n == 1) [for (i in 0...2) [i, 2.5]] else null; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; }; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return { n++; [for (i in 0...2) [i, 2.5]]; }; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null; var v = f(); v[1][0].show() + v[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Array<Cents>> return null ?? [for (i in 0...2) [i, 2.5]]; var v = f(); v[1][0].show() + v[1][1].show(); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Kind return On(2.5); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return (On(2.5)); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return true ? On(2.5) : null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return if (n == 1) On(2.5) else null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return switch (n) { case 1: On(2.5); case _: null; }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return { n++; On(2.5); }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return try On(2.5) catch (e:Dynamic) null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return null ?? On(2.5); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return Many([1, 2.5]); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return (Many([1, 2.5])); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return true ? Many([1, 2.5]) : null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return if (n == 1) Many([1, 2.5]) else null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return switch (n) { case 1: Many([1, 2.5]); case _: null; }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return { n++; Many([1, 2.5]); }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return try Many([1, 2.5]) catch (e:Dynamic) null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return null ?? Many([1, 2.5]); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return At({x: 3}); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return (At({x: 3})); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return true ? At({x: 3}) : null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return if (n == 1) At({x: 3}) else null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return switch (n) { case 1: At({x: 3}); case _: null; }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return { n++; At({x: 3}); }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return try At({x: 3}) catch (e:Dynamic) null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return null ?? At({x: 3}); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return Off; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return (Off); var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return true ? Off : null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return if (n == 1) Off else null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return switch (n) { case 1: Off; case _: null; }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return { n++; Off; }; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return try Off catch (e:Dynamic) null; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Kind return null ?? Off; var v = f(); t.tell(v); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return [Off, On(1)]; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return ([Off, On(1)]); var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return true ? [Off, On(1)] : null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return if (n == 1) [Off, On(1)] else null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return switch (n) { case 1: [Off, On(1)]; case _: null; }; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return { n++; [Off, On(1)]; }; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return try [Off, On(1)] catch (e:Dynamic) null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return null ?? [Off, On(1)]; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return [for (i in 0...2) On(i)]; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return ([for (i in 0...2) On(i)]); var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return true ? [for (i in 0...2) On(i)] : null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return if (n == 1) [for (i in 0...2) On(i)] else null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; }; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return { n++; [for (i in 0...2) On(i)]; }; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return try [for (i in 0...2) On(i)] catch (e:Dynamic) null; var v = f(); [for (k in v) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); function f():Array<Kind> return null ?? [for (i in 0...2) On(i)]; var v = f(); [for (k in v) t.tell(k)].join(","); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return v -> v + 1; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return (v -> v + 1); var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return true ? v -> v + 1 : null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return if (n == 1) v -> v + 1 else null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return switch (n) { case 1: v -> v + 1; case _: null; }; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return { n++; v -> v + 1; }; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return try v -> v + 1 catch (e:Dynamic) null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return null ?? v -> v + 1; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return function(v) return 2; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return (function(v) return 2); var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return true ? function(v) return 2 : null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return if (n == 1) function(v) return 2 else null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return switch (n) { case 1: function(v) return 2; case _: null; }; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return { n++; function(v) return 2; }; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return try function(v) return 2 catch (e:Dynamic) null; var v = f(); v(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); function f():Cents->Cents return null ?? function(v) return 2; var v = f(); v(2.5).show(); });
	}
}
