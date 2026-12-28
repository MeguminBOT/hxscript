package twins.expected;

import twins.expected.Till;

/** Values given to a field. */
class Fields {
	public static function values():Void {
		Say.that({ var n = 1; var t = new Till(); t.one = 2.5; t.one.show(); });
		Say.that({ var n = 1; var t = new Till(); t.one = (2.5); t.one.show(); });
		Say.that({ var n = 1; var t = new Till(); t.one = { n++; 2.5; }; t.one.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = 2.5; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = (2.5); t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = true ? 2.5 : null; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = if (n == 1) 2.5 else null; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = switch (n) { case 1: 2.5; case _: null; }; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = { n++; 2.5; }; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.maybe = try 2.5 catch (e:Dynamic) null; t.maybe.show(); });
		Say.that({ var n = 1; var t = new Till(); t.num = 3; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = (3); Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = true ? 3 : 0; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = if (n == 1) 3 else 0; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = switch (n) { case 1: 3; case _: 0; }; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = { n++; 3; }; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.num = try 3 catch (e:Dynamic) 0; Till.half(t.num); });
		Say.that({ var n = 1; var t = new Till(); t.level = HIGH; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = (HIGH); t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = true ? HIGH : LOW; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = if (n == 1) HIGH else LOW; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = switch (n) { case 1: HIGH; case _: LOW; }; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = { n++; HIGH; }; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.level = try HIGH catch (e:Dynamic) LOW; t.high(t.level); });
		Say.that({ var n = 1; var t = new Till(); t.levels = [LOW, HIGH]; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = ([LOW, HIGH]); [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = true ? [LOW, HIGH] : null; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = if (n == 1) [LOW, HIGH] else null; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = switch (n) { case 1: [LOW, HIGH]; case _: null; }; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = { n++; [LOW, HIGH]; }; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = try [LOW, HIGH] catch (e:Dynamic) null; [for (l in t.levels) t.high(l)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.levels = null ?? [LOW, HIGH]; [for (l in t.levels) t.high(l)].join(","); });
	}

	public static function lists():Void {
		Say.that({ var n = 1; var t = new Till(); t.list = [1, 2.5]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = ([1, 2.5]); t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = true ? [1, 2.5] : null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = if (n == 1) [1, 2.5] else null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = switch (n) { case 1: [1, 2.5]; case _: null; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = { n++; [1, 2.5]; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = try [1, 2.5] catch (e:Dynamic) null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = null ?? [1, 2.5]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = [for (i in 0...3) i]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = ([for (i in 0...3) i]); t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = true ? [for (i in 0...3) i] : null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = if (n == 1) [for (i in 0...3) i] else null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = { n++; [for (i in 0...3) i]; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = try [for (i in 0...3) i] catch (e:Dynamic) null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = null ?? [for (i in 0...3) i]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = ([for (i in 0...3) if (i != 1) i + 0.5]); t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = true ? [for (i in 0...3) if (i != 1) i + 0.5] : null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = if (n == 1) [for (i in 0...3) if (i != 1) i + 0.5] else null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = switch (n) { case 1: [for (i in 0...3) if (i != 1) i + 0.5]; case _: null; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = { n++; [for (i in 0...3) if (i != 1) i + 0.5]; }; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = try [for (i in 0...3) if (i != 1) i + 0.5] catch (e:Dynamic) null; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.list = null ?? [for (i in 0...3) if (i != 1) i + 0.5]; t.puts(t.list); });
		Say.that({ var n = 1; var t = new Till(); t.nums = [1, 2]; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = ([1, 2]); Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = true ? [1, 2] : null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = if (n == 1) [1, 2] else null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = switch (n) { case 1: [1, 2]; case _: null; }; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = { n++; [1, 2]; }; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = try [1, 2] catch (e:Dynamic) null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = null ?? [1, 2]; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = [for (i in 0...3) i]; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = ([for (i in 0...3) i]); Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = true ? [for (i in 0...3) i] : null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = if (n == 1) [for (i in 0...3) i] else null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = switch (n) { case 1: [for (i in 0...3) i]; case _: null; }; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = { n++; [for (i in 0...3) i]; }; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = try [for (i in 0...3) i] catch (e:Dynamic) null; Till.halves(t.nums); });
		Say.that({ var n = 1; var t = new Till(); t.nums = null ?? [for (i in 0...3) i]; Till.halves(t.nums); });
	}

	public static function maps():Void {
		Say.that({ var n = 1; var t = new Till(); t.named = ["a" => 1, "b" => 2.5]; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = (["a" => 1, "b" => 2.5]); t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = true ? ["a" => 1, "b" => 2.5] : null; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = if (n == 1) ["a" => 1, "b" => 2.5] else null; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = switch (n) { case 1: ["a" => 1, "b" => 2.5]; case _: null; }; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = { n++; ["a" => 1, "b" => 2.5]; }; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = try ["a" => 1, "b" => 2.5] catch (e:Dynamic) null; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.named = null ?? ["a" => 1, "b" => 2.5]; t.named["b"].show() + t.named["a"].show(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = ["a" => {x: 1}]; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = (["a" => {x: 1}]); t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = true ? ["a" => {x: 1}] : null; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = if (n == 1) ["a" => {x: 1}] else null; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = switch (n) { case 1: ["a" => {x: 1}]; case _: null; }; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = { n++; ["a" => {x: 1}]; }; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = try ["a" => {x: 1}] catch (e:Dynamic) null; t.byName["a"].text(); });
		Say.that({ var n = 1; var t = new Till(); t.byName = null ?? ["a" => {x: 1}]; t.byName["a"].text(); });
	}

	public static function structures():Void {
		Say.that({ var n = 1; var t = new Till(); t.pair = {first: 3, second: 2.5}; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = ({first: 3, second: 2.5}); t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = true ? {first: 3, second: 2.5} : null; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = if (n == 1) {first: 3, second: 2.5} else null; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = switch (n) { case 1: {first: 3, second: 2.5}; case _: null; }; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = { n++; {first: 3, second: 2.5}; }; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = try {first: 3, second: 2.5} catch (e:Dynamic) null; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.pair = null ?? {first: 3, second: 2.5}; t.pair.first.show() + t.pair.second.show(); });
		Say.that({ var n = 1; var t = new Till(); t.spot = {x: 1}; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = ({x: 1}); t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = true ? {x: 1} : null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = if (n == 1) {x: 1} else null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = switch (n) { case 1: {x: 1}; case _: null; }; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = { n++; {x: 1}; }; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = try {x: 1} catch (e:Dynamic) null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = null ?? {x: 1}; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = {x: 1, c: 2.5}; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = ({x: 1, c: 2.5}); t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = true ? {x: 1, c: 2.5} : null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = if (n == 1) {x: 1, c: 2.5} else null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = switch (n) { case 1: {x: 1, c: 2.5}; case _: null; }; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = { n++; {x: 1, c: 2.5}; }; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = try {x: 1, c: 2.5} catch (e:Dynamic) null; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spot = null ?? {x: 1, c: 2.5}; t.where(t.spot); });
		Say.that({ var n = 1; var t = new Till(); t.spots = [{x: 1}, {x: 2, c: 3}]; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = ([{x: 1}, {x: 2, c: 3}]); t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = true ? [{x: 1}, {x: 2, c: 3}] : null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = if (n == 1) [{x: 1}, {x: 2, c: 3}] else null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = switch (n) { case 1: [{x: 1}, {x: 2, c: 3}]; case _: null; }; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = { n++; [{x: 1}, {x: 2, c: 3}]; }; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = try [{x: 1}, {x: 2, c: 3}] catch (e:Dynamic) null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = null ?? [{x: 1}, {x: 2, c: 3}]; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = [for (i in 0...2) {x: i}]; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = ([for (i in 0...2) {x: i}]); t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = true ? [for (i in 0...2) {x: i}] : null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = if (n == 1) [for (i in 0...2) {x: i}] else null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = switch (n) { case 1: [for (i in 0...2) {x: i}]; case _: null; }; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = { n++; [for (i in 0...2) {x: i}]; }; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = try [for (i in 0...2) {x: i}] catch (e:Dynamic) null; t.wheres(t.spots); });
		Say.that({ var n = 1; var t = new Till(); t.spots = null ?? [for (i in 0...2) {x: i}]; t.wheres(t.spots); });
	}

	public static function nested():Void {
		Say.that({ var n = 1; var t = new Till(); t.deep = [[1], [2.5, 3]]; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = ([[1], [2.5, 3]]); t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = true ? [[1], [2.5, 3]] : null; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = if (n == 1) [[1], [2.5, 3]] else null; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = switch (n) { case 1: [[1], [2.5, 3]]; case _: null; }; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = { n++; [[1], [2.5, 3]]; }; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = try [[1], [2.5, 3]] catch (e:Dynamic) null; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = null ?? [[1], [2.5, 3]]; t.deep[1][0].show() + t.deep[0][0].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = [for (i in 0...2) [i, 2.5]]; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = ([for (i in 0...2) [i, 2.5]]); t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = true ? [for (i in 0...2) [i, 2.5]] : null; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = if (n == 1) [for (i in 0...2) [i, 2.5]] else null; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = switch (n) { case 1: [for (i in 0...2) [i, 2.5]]; case _: null; }; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = { n++; [for (i in 0...2) [i, 2.5]]; }; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = try [for (i in 0...2) [i, 2.5]] catch (e:Dynamic) null; t.deep[1][0].show() + t.deep[1][1].show(); });
		Say.that({ var n = 1; var t = new Till(); t.deep = null ?? [for (i in 0...2) [i, 2.5]]; t.deep[1][0].show() + t.deep[1][1].show(); });
	}

	public static function enums():Void {
		Say.that({ var n = 1; var t = new Till(); t.kind = On(2.5); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = (On(2.5)); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = true ? On(2.5) : null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = if (n == 1) On(2.5) else null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = switch (n) { case 1: On(2.5); case _: null; }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = { n++; On(2.5); }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = try On(2.5) catch (e:Dynamic) null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = null ?? On(2.5); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = Many([1, 2.5]); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = (Many([1, 2.5])); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = true ? Many([1, 2.5]) : null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = if (n == 1) Many([1, 2.5]) else null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = switch (n) { case 1: Many([1, 2.5]); case _: null; }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = { n++; Many([1, 2.5]); }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = try Many([1, 2.5]) catch (e:Dynamic) null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = null ?? Many([1, 2.5]); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = At({x: 3}); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = (At({x: 3})); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = true ? At({x: 3}) : null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = if (n == 1) At({x: 3}) else null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = switch (n) { case 1: At({x: 3}); case _: null; }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = { n++; At({x: 3}); }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = try At({x: 3}) catch (e:Dynamic) null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = null ?? At({x: 3}); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = Off; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = (Off); t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = true ? Off : null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = if (n == 1) Off else null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = switch (n) { case 1: Off; case _: null; }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = { n++; Off; }; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = try Off catch (e:Dynamic) null; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kind = null ?? Off; t.tell(t.kind); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = [Off, On(1)]; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = ([Off, On(1)]); [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = true ? [Off, On(1)] : null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = if (n == 1) [Off, On(1)] else null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = switch (n) { case 1: [Off, On(1)]; case _: null; }; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = { n++; [Off, On(1)]; }; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = try [Off, On(1)] catch (e:Dynamic) null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = null ?? [Off, On(1)]; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = [for (i in 0...2) On(i)]; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = ([for (i in 0...2) On(i)]); [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = true ? [for (i in 0...2) On(i)] : null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = if (n == 1) [for (i in 0...2) On(i)] else null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = switch (n) { case 1: [for (i in 0...2) On(i)]; case _: null; }; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = { n++; [for (i in 0...2) On(i)]; }; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = try [for (i in 0...2) On(i)] catch (e:Dynamic) null; [for (k in t.kinds) t.tell(k)].join(","); });
		Say.that({ var n = 1; var t = new Till(); t.kinds = null ?? [for (i in 0...2) On(i)]; [for (k in t.kinds) t.tell(k)].join(","); });
	}

	public static function functions():Void {
		Say.that({ var n = 1; var t = new Till(); t.change = v -> v + 1; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = (v -> v + 1); t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = true ? v -> v + 1 : null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = if (n == 1) v -> v + 1 else null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = switch (n) { case 1: v -> v + 1; case _: null; }; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = { n++; v -> v + 1; }; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = try v -> v + 1 catch (e:Dynamic) null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = null ?? v -> v + 1; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = function(v) return 2; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = (function(v) return 2); t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = true ? function(v) return 2 : null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = if (n == 1) function(v) return 2 else null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = switch (n) { case 1: function(v) return 2; case _: null; }; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = { n++; function(v) return 2; }; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = try function(v) return 2 catch (e:Dynamic) null; t.change(2.5).show(); });
		Say.that({ var n = 1; var t = new Till(); t.change = null ?? function(v) return 2; t.change(2.5).show(); });
	}
}
