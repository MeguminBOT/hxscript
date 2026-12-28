package twins.aliases;

import twins.aliases.Till;

/** Values given to something whose type is a typedef. */
class Typedefs {
	public static function listsAndMaps():Void {
		Say.that({ var t = new Till(); t.row = [1, 2.5]; t.puts(t.row); });
		Say.that({ var t = new Till(); t.row = [for (i in 0...3) i]; t.puts(t.row); });
		Say.that({ var r:Row = [1, 2.5]; new Till().puts(r); });
		Say.that({ var t = new Till(); t.bag = ["a" => 1]; t.bag["a"].show(); });
		Say.that({ var t = new Till(); t.bag["b"] = 2.5; t.bag["b"].show(); });
		Say.that({ var t = new Till(); t.bag.set("c", 3); t.bag.get("c").show(); });
		Say.that({ var t = new Till(); t.row.push(2.5); t.row[0].show(); });
		Say.that({ var t = new Till(); t.row = [1]; t.row[0] = 2.5; t.row.unshift(3); t.row.insert(1, 4); t.puts(t.row); });
	}

	public static function structures():Void {
		Say.that({ var t = new Till(); t.two = {first: 3, second: 2.5}; t.two.first.show() + t.two.second.show(); });
		Say.that({ var t = new Till(); t.two.first = 2.5; t.two.first.show(); });
		Say.that({ var t = new Till(); t.inner = {row: [1, 2.5]}; t.puts(t.inner.row); });
		Say.that({ var t = new Till(); t.inner = {row: [], more: {one: 2.5}}; t.inner.more.one.show(); });
		Say.that({ var t = new Till(); t.inner.row = [2.5]; t.puts(t.inner.row); });
		Say.that({ var t = new Till(); t.inner.row.push(3); t.puts(t.inner.row); });
		Say.that({ var t = new Till(); t.opt = {one: 2.5}; t.opt.one.show(); });
		Say.that({ var t = new Till(); t.opt = {list: [1, 2.5]}; t.puts(t.opt.list); });
		Say.that({ var t = new Till(); t.opt = {spot: {x: 3}}; t.opt.spot.text(); });
		Say.that({ var t = new Till(); t.opt = {turn: v -> v + 2}; t.opt.turn(1).show(); });
		Say.that({ var t = new Till(); t.opt.one = 4; t.opt.one.show(); });
		Say.that({ var t = new Till(); t.opt.spot = {x: 4}; t.opt.spot.text(); });
	}

	public static function functions():Void {
		Say.that({ var t = new Till(); t.turn = v -> v + 1; t.turn(2.5).show(); });
		Say.that({ var t = new Till(); t.turn = v -> 7; t.turn(2.5).show(); });
		Say.that({ var t = new Till(); t.made = () -> 2.5; t.made().show(); });
		Say.that({ var t = new Till(); t.makes = [() -> 1, () -> 2.5]; t.makes[1]().show(); });
		Say.that({ var t = new Till(); t.makes = [for (i in 0...3) () -> i]; t.makes[2]().show(); });
		Say.that(new Till().call(v -> v + 1, 2.5));
		Say.that(new Till().call(function(v) return 3, 2.5));
	}

	public static function nestedLists():Void {
		Say.that({ var t = new Till(); t.rows = [[1], [2.5]]; t.puts(t.rows[1]); });
		Say.that({ var t = new Till(); t.rows.push([1, 2]); t.puts(t.rows[0]); });
		Say.that({ var t = new Till(); t.spots = [{x: 1}]; t.wheres(t.spots); });
		Say.that({ var t = new Till(); t.spots.push({x: 2}); t.wheres(t.spots); });
	}

	public static function typeParameters():Void {
		Say.that({ var t = new Till(); t.gen = new Gen<Cents>(2.5); t.gen.v.show(); });
		Say.that({ var t = new Till(); t.gen = new Gen<Cents>(1, [2.5]); t.puts(t.gen.l); });
		Say.that({ var g = new Gen<Cents>(1); g.v = 2.5; g.v.show(); });
		Say.that({ var g = new Gen<Cents>(1); g.put(2.5).v.show(); });
		Say.that({ var g = new Gen<Cents>(1); g.puts([2.5, 1]); g.l[0].show(); });
		Say.that({ var g:Gen<Spot> = new Gen<Spot>({x: 1}); g.v.text(); });
		Say.that({ var g:Gen<Spot> = new Gen<Spot>({x: 1}, [{x: 2}]); g.l[0].text(); });
	}

	public static function arguments():Void {
		Say.that(new Till().many([1, 2.5], [3]));
		Say.that(new Till().opt2([1]));
		Say.that(new Till().opt2({first: 1, second: 2}));
		Say.that(new Till().opt2());
		Say.that(Till.read({first: 2.5}));
		Say.that(Till.read({first: 2.5, second: 1}));
		Say.that({ var o:{first:Cents, ?second:Cents} = {first: 2.5}; Till.read(o); });
	}

	public static function withoutTypedefs():Void {
		Say.that({ var l:Array<Cents> = []; for (i in 0...3) l.push(i); new Till().puts(l); });
		Say.that({ var l:List<Cents> = new List(); l.add(2.5); l.push(1); l.first().show() + l.last().show(); });
		Say.that({ var m:Map<Int, Array<Cents>> = [1 => [1, 2.5]]; new Till().puts(m[1]); });
		Say.that({ var m:Map<String, {one:Cents}> = ["a" => {one: 2.5}]; m["a"].one.show(); });
	}

	public static function localFunctions():Void {
		Say.that({ var f:Array<Cents>->String = l -> new Till().puts(l); f([1, 2.5]); });
		Say.that({ var f = function(l:Array<Cents>):String return new Till().puts(l); f([1, 2.5]); });
		Say.that({ var f = (l:Array<Cents>) -> l[0].show(); f([2.5]); });
		Say.that({ function f(?l:Array<Cents>, ?s:Spot):String return (l == null ? "" : l[0].show()) + (s == null ? "" : s.text()); f([2.5], {x: 1}); });
		Say.that({ function f(...l:Cents):String return [for (v in l) v.show()].join(","); f(1, 2.5); });
		Say.that({ function f(l:Array<Spot>):String return l[0].text(); f([{x: 1}]); });
		Say.that({ var fs:Array<Array<Cents>->String> = [l -> l[0].show()]; fs[0]([2.5]); });
		Say.that({ var o = {f: function(l:Array<Cents>) return l[0].show()}; o.f([2.5]); });
		Say.that({ function g():Array<Cents>->String return l -> l[0].show(); g()([2.5]); });
	}

	public static function choices():Void {
		Say.that({ var c:Cents = 1; c = true ? 2.5 : 1; c.show(); });
		Say.that({ var c:Cents = 1; c = switch (3) { case 3: 2.5; case _: 1.5; }; c.show(); });
		Say.that({ function f(b:Bool):Cents { if (b) return 2.5; return 1; } f(true).show() + f(false).show(); });
		Say.that({ function f(b:Bool):Array<Cents> { if (b) return [2.5]; return [for (i in 0...2) i]; } f(true)[0].show() + f(false)[1].show(); });
		Say.that({ function f(b:Bool):Spot { if (b) return {x: 1}; return {x: 2, c: 2.5}; } f(true).text() + f(false).text(); });
	}

	public static function listFunctions():Void {
		Say.that({ var l:Array<Cents> = [1, 2]; l = l.concat([2.5]); new Till().puts(l); });
		Say.that({ var l:Array<Cents> = [1, 2]; var k = l.map(c -> c + 1); k[0].show(); });
		Say.that({ var l:Array<Int> = [1, 2]; var k:Array<Cents> = l.map(function(i):Cents return i); k[1].show(); });
		Say.that({ var l:Array<Cents> = [3, 1, 2]; l.sort((a, b) -> a.raw() - b.raw()); new Till().puts(l); });
		Say.that({ var l:Array<Cents> = [3, 1, 2]; new Till().puts(l.filter(c -> c.raw() > 100)); });
	}
}
