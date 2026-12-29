package twins.forwarded;

import twins.forwarded.Till;

/** What an abstract hands on, read, written, called and walked. */
class Forwarded {
	public static function genericLists():Void {
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.pop().show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.shift().show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { a.push(3.5); a.pop().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.map(v -> v.show()).join(","); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.filter(v -> v.raw() > 200)[0].show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.copy()[0].show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.concat([3.5])[2].show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.slice(1)[0].show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { a.unshift(0.5); a.first().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { a.insert(1, 0.5); a.map(v -> v.show()).join(","); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { a.reverse(); a.first().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.length; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; [for (v in a) v.show()].join(","); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; [for (i => v in a) i + v.show()].join(","); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.iterator().next().show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { var l:Array<Cents> = a; l[1].show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { var p = a.pop; p().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { var p = a.push; p(3.5); a.pop().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.first().show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { a.sort((a, b) -> b.raw() - a.raw()); a.first().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.splice(0, 1)[0].show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { var s = ""; for (v in a) s += v.show(); s; }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; { var it = a.iterator(); it.next(); it.next().show(); }; });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; (a.pop() + 1).show(); });
		Say.that({ var a:Lf<Cents> = [1.5, 2.5]; a.all(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.pop().show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.shift().show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { a.push(3.5); a.pop().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.map(v -> v.show()).join(","); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.filter(v -> v.raw() > 200)[0].show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.copy()[0].show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.concat([3.5])[2].show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.slice(1)[0].show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { a.unshift(0.5); a.first().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { a.insert(1, 0.5); a.map(v -> v.show()).join(","); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { a.reverse(); a.first().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.length; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); [for (v in a) v.show()].join(","); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); [for (i => v in a) i + v.show()].join(","); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.iterator().next().show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { var l:Array<Cents> = a; l[1].show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { var p = a.pop; p().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { var p = a.push; p(3.5); a.pop().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.first().show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { a.sort((a, b) -> b.raw() - a.raw()); a.first().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); a.splice(0, 1)[0].show(); });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { var s = ""; for (v in a) s += v.show(); s; }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); { var it = a.iterator(); it.next(); it.next().show(); }; });
		Say.that({ var a = new Lf<Cents>([1.5, 2.5]); (a.pop() + 1).show(); });
	}

	public static function lists():Void {
		Say.that({ var a:Lc = [1.5, 2.5]; a.pop().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.shift().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.push(3.5); a.pop().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; a.map(v -> v.show()).join(","); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.filter(v -> v.raw() > 200)[0].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.copy()[0].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.concat([3.5])[2].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.slice(1)[0].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.unshift(0.5); a.first().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.insert(1, 0.5); a.map(v -> v.show()).join(","); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.reverse(); a.first().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; a.length; });
		Say.that({ var a:Lc = [1.5, 2.5]; [for (v in a) v.show()].join(","); });
		Say.that({ var a:Lc = [1.5, 2.5]; [for (i => v in a) i + v.show()].join(","); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.iterator().next().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { var l:Array<Cents> = a; l[1].show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { var p = a.pop; p().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { var p = a.push; p(3.5); a.pop().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; a.first().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.sort((a, b) -> b.raw() - a.raw()); a.first().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; a.splice(0, 1)[0].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { var s = ""; for (v in a) s += v.show(); s; }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { var it = a.iterator(); it.next(); it.next().show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; (a.pop() + 1).show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a[1].show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { a[0] = 3.5; a[0].show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; a.sum().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.add(3.5).pop().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.texts().join(","); });
		Say.that({ var a:Lc = [1.5, 2.5]; a.top().show(); });
		Say.that({ var a:Lc = [1.5, 2.5]; { a.inc(); a[0].show(); }; });
		Say.that({ var a:Lc = [1.5, 2.5]; { a[0] += 1; a.first().show(); }; });
	}

	public static function overAnother():Void {
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.pop().show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.shift().show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); { a.push(3.5); a.pop().show(); }; });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.map(v -> v.show()).join(","); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.filter(v -> v.raw() > 200)[0].show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.copy()[0].show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.concat([3.5])[2].show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.slice(1)[0].show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); { a.unshift(0.5); a.first().show(); }; });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); { a.insert(1, 0.5); a.map(v -> v.show()).join(","); }; });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); { a.reverse(); a.first().show(); }; });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.length; });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); [for (v in a) v.show()].join(","); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); [for (i => v in a) i + v.show()].join(","); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.iterator().next().show(); });
		Say.that({ var a:Of<Cents> = ([1.5, 2.5] : Lf<Cents>); a.last().show(); });
	}

	public static function maps():Void {
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.get("a").show(); });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { a.set("c", 3.5); a.get("c").show(); }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); [for (v in a) v.show()].length; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var n = 0; for (k => v in a) n += v.raw(); n; }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.exists("a"); });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { a.remove("a"); a.exists("a"); }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.copy().get("a").show(); });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.first().show(); });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var it = a.iterator(); it.next().show().length; }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var m:Map<String, Cents> = a; m["a"].show(); }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var g = a.get; g("a").show(); }; });
		Say.that({ var a:Mf<Cents> = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var s = a.set; s("z", 2.5); a.get("z").show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.get("a").show(); });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { a.set("c", 3.5); a.get("c").show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); [for (v in a) v.show()].length; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var n = 0; for (k => v in a) n += v.raw(); n; }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.exists("a"); });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { a.remove("a"); a.exists("a"); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.copy().get("a").show(); });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var it = a.iterator(); it.next().show().length; }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var m:Map<String, Cents> = a; m["a"].show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var g = a.get; g("a").show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { var s = a.set; s("z", 2.5); a.get("z").show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.at("a").show(); });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); { a.add("c", 3.5); a.at("c").show(); }; });
		Say.that({ var a:Mc = (["a" => 1.5, "b" => 2.5] : Map<String, Cents>); a.texts().length; });
	}

	public static function structures():Void {
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; a.x.show(); });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; a.l[0].show(); });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { a.x = 3.5; a.x.show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { a.l.push(3.5); a.l[1].show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; a.both()[1].show(); });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; (a.x + 1).show(); });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { a.l[0] = 4.5; a.l[0].show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; a.l.map(v -> v.show())[0]; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { var x = a.x; x.show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { var l = a.l; l[0].show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; { a.x += 1; a.x.show(); }; });
		Say.that({ var a:Sf<Cents> = {x: 1.5, l: [2.5]}; [for (v in a.l) v.show()][0]; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; a.x.show(); });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; a.l[0].show(); });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.x = 3.5; a.x.show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.l.push(3.5); a.l[1].show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; a.both()[1].show(); });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; (a.x + 1).show(); });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.l[0] = 4.5; a.l[0].show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; a.l.map(v -> v.show())[0]; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { var x = a.x; x.show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { var l = a.l; l[0].show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.x += 1; a.x.show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; [for (v in a.l) v.show()][0]; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.up(); a.x.show() + a.l[1].show(); }; });
		Say.that({ var a:Sc = {x: 1.5, l: [2.5]}; { a.set(4.5); a.x.show(); }; });
	}

	public static function objects():Void {
		Say.that({ var a = new Cf<Cents>(1.5); a.v.show(); });
		Say.that({ var a = new Cf<Cents>(1.5); a.get().show(); });
		Say.that({ var a = new Cf<Cents>(1.5); a.list()[0].show(); });
		Say.that({ var a = new Cf<Cents>(1.5); a.l[0].show(); });
		Say.that({ var a = new Cf<Cents>(1.5); { a.v = 3.5; a.v.show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); { a.l.push(2.5); a.l[1].show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); a.map(v -> v.show()).get(); });
		Say.that({ var a = new Cf<Cents>(1.5); a.map(v -> v + 1).get().show(); });
		Say.that({ var a = new Cf<Cents>(1.5); { var g = a.get; g().show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); (a.v + 1).show(); });
		Say.that({ var a = new Cf<Cents>(1.5); { a.v += 1; a.v.show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); { var b:Box<Cents> = a; b.v.show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); { a.l = [4.5]; a.l[0].show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); a.twice()[1].show(); });
		Say.that({ var a = new Cf<Cents>(1.5); { a.put(3.5); a.v.show(); }; });
		Say.that({ var a = new Cf<Cents>(1.5); a.put(3.5).show(); });
		Say.that({ var a = new Cc(1.5); a.v.show(); });
		Say.that({ var a = new Cc(1.5); a.get().show(); });
		Say.that({ var a = new Cc(1.5); a.list()[0].show(); });
		Say.that({ var a = new Cc(1.5); a.l[0].show(); });
		Say.that({ var a = new Cc(1.5); { a.v = 3.5; a.v.show(); }; });
		Say.that({ var a = new Cc(1.5); { a.l.push(2.5); a.l[1].show(); }; });
		Say.that({ var a = new Cc(1.5); a.map(v -> v.show()).get(); });
		Say.that({ var a = new Cc(1.5); a.map(v -> v + 1).get().show(); });
		Say.that({ var a = new Cc(1.5); { var g = a.get; g().show(); }; });
		Say.that({ var a = new Cc(1.5); (a.v + 1).show(); });
		Say.that({ var a = new Cc(1.5); { a.v += 1; a.v.show(); }; });
		Say.that({ var a = new Cc(1.5); { var b:Box<Cents> = a; b.v.show(); }; });
		Say.that({ var a = new Cc(1.5); { a.l = [4.5]; a.l[0].show(); }; });
		Say.that({ var a = new Cc(1.5); a.up().show(); });
		Say.that({ var a = new Cc(1.5); { a.put(3.5); a.v.show(); }; });
	}

	public static function numbers():Void {
		Say.that({ var a = new Ov(1.5); a.show(); });
		Say.that({ var a = new Ov(1.5); a.twice().show(); });
		Say.that({ var a = new Ov(1.5); a.raw2(); });
		Say.that({ var a = new Ov(1.5); { var c:Cents = a; c.show(); }; });
		Say.that({ var a = new Ov(1.5); { var f = a.show; f(); }; });
		Say.that({ var a = new Ov(1.5); { var f = a.twice; f().show(); }; });
		Say.that({ var a = new Ov(1.5); [a][0].show(); });
		Say.that({ var a = new Ov(1.5); { var l:Array<Ov> = [new Ov(1.5)]; l[0].twice().show(); }; });
		Say.that({ var a = new Ov(1.5); { var b:Ov = (2.5 : Cents); b.show(); }; });
	}
}
