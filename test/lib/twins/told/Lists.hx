package twins.told;

import twins.told.Till.*;
import twins.told.Till;

/** Lists that begin without anything in them, given to an abstract that has to choose: Haxe tells what they hold by their first use. */
class Lists {
	static var b = true;

	public static function reckoned():Void {
		Say.that({ var l = []; l[0] * 2.5; list(l); });
		Say.that({ var l = []; 2.5 * l[0]; list(l); });
		Say.that({ var l = []; l[0] - 0.5; list(l); });
		Say.that({ var l = []; l[0] / 2; list(l); });
		Say.that({ var l = []; l[0] % 0.5; list(l); });
		Say.that({ var l = []; l[0] + 0.5; list(l); });
		Say.that({ var l = []; l[0] + 1; list(l); });
		Say.that({ var l = []; -l[0]; list(l); });
		Say.that({ var l = []; l[0] & 1; list(l); });
		Say.that({ var l = []; ~l[0]; list(l); });
		Say.that({ var l = []; l[0]++; list(l); });
		Say.that({ var l = []; l[0] += 0.5; list(l); });
		Say.that({ var l = []; l[0] += 1; list(l); });
		Say.that({ var l = []; (l[0]) * 0.5; list(l); });
		Say.that({ var l = []; l[0] + l[1]; list(l); });
		Say.that({ var l = []; l[0] * l[1]; list(l); });
		Say.that({ var l = []; l[0] | 1; list(l); });
	}

	public static function reckonedAfterMade():Void {
		Say.that({ var l = new Array(); l[0] * 2.5; list(l); });
		Say.that({ var l = new Array(); 2.5 * l[0]; list(l); });
		Say.that({ var l = new Array(); l[0] - 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] / 2; list(l); });
		Say.that({ var l = new Array(); l[0] % 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] + 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] + 1; list(l); });
		Say.that({ var l = new Array(); -l[0]; list(l); });
		Say.that({ var l = new Array(); l[0] & 1; list(l); });
		Say.that({ var l = new Array(); ~l[0]; list(l); });
		Say.that({ var l = new Array(); l[0]++; list(l); });
		Say.that({ var l = new Array(); l[0] += 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] += 1; list(l); });
		Say.that({ var l = new Array(); (l[0]) * 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] + l[1]; list(l); });
		Say.that({ var l = new Array(); l[0] * l[1]; list(l); });
		Say.that({ var l = new Array(); l[0] | 1; list(l); });
	}

	public static function compared():Void {
		Say.that({ var l = []; l[0] < 0.5; list(l); });
		Say.that({ var l = []; l[0] > 1; list(l); });
		Say.that({ var l = []; l[0] == 0.5; list(l); });
		Say.that({ var l = []; l[0] == 1; list(l); });
		Say.that({ var l = []; l[0] == "a"; list(l); });
		Say.that({ var l = []; l[0] > l[1]; list(l); });
		Say.that({ var l = []; l[0] ?? 0.5; list(l); });
		Say.that({ var l = []; l[0] ?? "a"; list(l); });
		Say.that({ var l = []; l[0] && b; list(l); });
		Say.that({ var l = []; l[0] ? 1 : 2; list(l); });
		Say.that({ var l = []; !l[0]; list(l); });
		Say.that({ var l = []; switch (l[0]) { case "a": 1; case _: 2; }; list(l); });
		Say.that({ var l = []; switch (l[0]) { case 1: 1; case _: 2; }; list(l); });
		Say.that({ var l = []; if (l[0]) 1; list(l); });
	}

	public static function comparedAfterMade():Void {
		Say.that({ var l = new Array(); l[0] < 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] > 1; list(l); });
		Say.that({ var l = new Array(); l[0] == 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] == 1; list(l); });
		Say.that({ var l = new Array(); l[0] == "a"; list(l); });
		Say.that({ var l = new Array(); l[0] > l[1]; list(l); });
		Say.that({ var l = new Array(); l[0] ?? 0.5; list(l); });
		Say.that({ var l = new Array(); l[0] ?? "a"; list(l); });
		Say.that({ var l = new Array(); l[0] && b; list(l); });
		Say.that({ var l = new Array(); l[0] ? 1 : 2; list(l); });
		Say.that({ var l = new Array(); !l[0]; list(l); });
		Say.that({ var l = new Array(); switch (l[0]) { case "a": 1; case _: 2; }; list(l); });
		Say.that({ var l = new Array(); switch (l[0]) { case 1: 1; case _: 2; }; list(l); });
		Say.that({ var l = new Array(); if (l[0]) 1; list(l); });
	}

	public static function handed():Void {
		Say.that({ var l = []; names[l[0]]; list(l); });
		Say.that({ var l = []; whole(l[0]); list(l); });
		Say.that({ var l = []; part(l[0]); list(l); });
		Say.that({ var l = []; x = l[0]; list(l); });
		Say.that({ var l = []; n = l[0]; list(l); });
		Say.that({ var l = []; var y:Float = l[0]; list(l); });
		Say.that({ var l = []; truth(l[0]); list(l); });
		Say.that({ var l = []; for (i in 0...l[0]) i; list(l); });
		Say.that({ var l = []; (l[0] : Float); list(l); });
		Say.that({ var l = []; [l[0], 1.5]; list(l); });
		Say.that({ var l = []; [1, l[0]]; list(l); });
		Say.that({ var l = []; "" + l[0]; list(l); });
		Say.that({ var l = []; '${l[0]}'; list(l); });
	}

	public static function handedAfterMade():Void {
		Say.that({ var l = new Array(); names[l[0]]; list(l); });
		Say.that({ var l = new Array(); whole(l[0]); list(l); });
		Say.that({ var l = new Array(); part(l[0]); list(l); });
		Say.that({ var l = new Array(); x = l[0]; list(l); });
		Say.that({ var l = new Array(); n = l[0]; list(l); });
		Say.that({ var l = new Array(); var y:Float = l[0]; list(l); });
		Say.that({ var l = new Array(); truth(l[0]); list(l); });
		Say.that({ var l = new Array(); for (i in 0...l[0]) i; list(l); });
		Say.that({ var l = new Array(); (l[0] : Float); list(l); });
		Say.that({ var l = new Array(); [l[0], 1.5]; list(l); });
		Say.that({ var l = new Array(); [1, l[0]]; list(l); });
		Say.that({ var l = new Array(); "" + l[0]; list(l); });
		Say.that({ var l = new Array(); '${l[0]}'; list(l); });
	}

	public static function byThemselves():Void {
		Say.that({ var l = []; l.sort((a, b) -> l.length - a); list(l); });
		Say.that({ var l = []; l.map(q -> l.length + q); list(l); });
		Say.that({ var l = []; l.filter(q -> l.contains(q) && q > 1.5); list(l); });
		Say.that({ var l = []; l.push(l.length); list(l); });
		Say.that({ var l = []; l.push(l.length * 0.5); list(l); });
		Say.that({ var l = []; l.map(q -> { l.push(q); return q + 0.5; }); list(l); });
		Say.that({ var l = []; l.map(q -> l[0] + "a"); list(l); });
		Say.that({ var l = []; for (one in l) l.push(one + 0.5); list(l); });
		Say.that({ var l = []; l.push(l[0]) ; l.push(1.5); list(l); });
		Say.that({ var l = []; var m = l; m.push(1.5); list(l); });
		Say.that({ var l = []; var m = [l]; l.push("a"); list(l); });
		Say.that({ var l = []; function add(q) l.push(q); add(1.5); list(l); });
		Say.that({ var l = []; function add(q) { l.push(q); whole(q); }; list(l); });
		Say.that({ var l = []; var f = () -> l.push(true); f(); list(l); });
	}

	public static function byThemselvesAfterMade():Void {
		Say.that({ var l = new Array(); l.sort((a, b) -> l.length - a); list(l); });
		Say.that({ var l = new Array(); l.map(q -> l.length + q); list(l); });
		Say.that({ var l = new Array(); l.filter(q -> l.contains(q) && q > 1.5); list(l); });
		Say.that({ var l = new Array(); l.push(l.length); list(l); });
		Say.that({ var l = new Array(); l.push(l.length * 0.5); list(l); });
		Say.that({ var l = new Array(); l.map(q -> { l.push(q); return q + 0.5; }); list(l); });
		Say.that({ var l = new Array(); l.map(q -> l[0] + "a"); list(l); });
		Say.that({ var l = new Array(); for (one in l) l.push(one + 0.5); list(l); });
		Say.that({ var l = new Array(); l.push(l[0]) ; l.push(1.5); list(l); });
		Say.that({ var l = new Array(); var m = l; m.push(1.5); list(l); });
		Say.that({ var l = new Array(); var m = [l]; l.push("a"); list(l); });
		Say.that({ var l = new Array(); function add(q) l.push(q); add(1.5); list(l); });
		Say.that({ var l = new Array(); function add(q) { l.push(q); whole(q); }; list(l); });
		Say.that({ var l = new Array(); var f = () -> l.push(true); f(); list(l); });
	}

	public static function filled():Void {
		Say.that({ var l = []; l.push(1); list(l); });
		Say.that({ var l = []; l.push(1.5); list(l); });
		Say.that({ var l = []; l.push("a"); list(l); });
		Say.that({ var l = []; l.push(true); list(l); });
		Say.that({ var l = []; l[0] = 1; list(l); });
		Say.that({ var l = []; l[0] = 1.5; list(l); });
		Say.that({ var l = []; l[2] = "a"; list(l); });
		Say.that({ var l = []; l.unshift(1.5); list(l); });
		Say.that({ var l = []; l.insert(0, 1.5); list(l); });
		Say.that({ var l = []; l.remove(1.5); list(l); });
		Say.that({ var l = []; l.contains("a"); list(l); });
		Say.that({ var l = []; l.indexOf(1.5); list(l); });
		Say.that({ var l = []; l = [1.5]; list(l); });
		Say.that({ var l = []; l = l.concat([1.5]); list(l); });
		Say.that({ var l = []; l.push(names[0]); list(l); });
		Say.that({ var l = []; l.push(x); list(l); });
		Say.that({ var l = []; l.push(n * 0.5); list(l); });
		Say.that({ var l = []; wholes(l); list(l); });
		Say.that({ var l = []; parts(l); list(l); });
		Say.that({ var l = []; l.sort((a, b) -> a - b); list(l); });
		Say.that({ var l = []; l.sort((a, b) -> a > b ? 1 : -1); list(l); });
		Say.that({ var l = []; l.map(q -> q + 1); list(l); });
		Say.that({ var l = []; l.map(q -> q + 0.5); list(l); });
		Say.that({ var l = []; l.filter(q -> q == "a"); list(l); });
		Say.that({ var l = []; for (one in l) one + 0.5; list(l); });
		Say.that({ var l = []; for (one in l) whole(one); list(l); });
		Say.that({ var l = []; l.join(",")  ; l.push(1.5); list(l); });
	}

	public static function filledAfterMade():Void {
		Say.that({ var l = new Array(); l.push(1); list(l); });
		Say.that({ var l = new Array(); l.push(1.5); list(l); });
		Say.that({ var l = new Array(); l.push("a"); list(l); });
		Say.that({ var l = new Array(); l.push(true); list(l); });
		Say.that({ var l = new Array(); l[0] = 1; list(l); });
		Say.that({ var l = new Array(); l[0] = 1.5; list(l); });
		Say.that({ var l = new Array(); l[2] = "a"; list(l); });
		Say.that({ var l = new Array(); l.unshift(1.5); list(l); });
		Say.that({ var l = new Array(); l.insert(0, 1.5); list(l); });
		Say.that({ var l = new Array(); l.remove(1.5); list(l); });
		Say.that({ var l = new Array(); l.contains("a"); list(l); });
		Say.that({ var l = new Array(); l.indexOf(1.5); list(l); });
		Say.that({ var l = new Array(); l.push(names[0]); list(l); });
		Say.that({ var l = new Array(); l.push(x); list(l); });
		Say.that({ var l = new Array(); l.push(n * 0.5); list(l); });
		Say.that({ var l = new Array(); wholes(l); list(l); });
		Say.that({ var l = new Array(); parts(l); list(l); });
		Say.that({ var l = new Array(); l.sort((a, b) -> a - b); list(l); });
		Say.that({ var l = new Array(); l.sort((a, b) -> a > b ? 1 : -1); list(l); });
		Say.that({ var l = new Array(); l.map(q -> q + 1); list(l); });
		Say.that({ var l = new Array(); l.map(q -> q + 0.5); list(l); });
		Say.that({ var l = new Array(); l.filter(q -> q == "a"); list(l); });
		Say.that({ var l = new Array(); for (one in l) one + 0.5; list(l); });
		Say.that({ var l = new Array(); for (one in l) whole(one); list(l); });
		Say.that({ var l = new Array(); l.join(",")  ; l.push(1.5); list(l); });
	}
}
