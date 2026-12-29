package twins.basics;

import twins.basics.Till;

/** Changes of an `Int`. */
class Whole {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i = 7); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i += 3); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i -= 8); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i *= 3); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i %= 3); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i &= 4); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i |= 3); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i ^= 7); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i <<= 2); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i >>= 1); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i >>>= 1); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i += 2147483647); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i *= 1000003); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i -= -2147483647); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i++); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.i); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.i--); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.i); r + "," + t.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u = 7); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u += 3); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u -= 8); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u *= 3); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u %= 3); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u &= 4); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u |= 3); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u ^= 7); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u <<= 2); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u >>= 1); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u >>>= 1); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u += 2147483647); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u *= 1000003); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u -= -2147483647); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u++); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.u); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.u--); r + "," + t.u + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.u); r + "," + t.u + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si = 7); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si += 3); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si -= 8); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si *= 3); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si %= 3); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si &= 4); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si |= 3); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si ^= 7); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si <<= 2); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si >>= 1); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si >>>= 1); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si += 2147483647); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si *= 1000003); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si -= -2147483647); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si++); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.si); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.si--); r + "," + Till.si + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--Till.si); r + "," + Till.si + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] = 7); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] += 3); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] -= 8); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] *= 3); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] %= 3); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] &= 4); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] |= 3); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] ^= 7); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] <<= 2); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] >>= 1); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] >>>= 1); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] += 2147483647); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] *= 1000003); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1] -= -2147483647); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1]++); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.li[1]); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[1]--); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.li[1]); r + "," + t.li[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] = 7); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] += 3); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] -= 8); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] *= 3); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] %= 3); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] &= 4); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] |= 3); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] ^= 7); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] <<= 2); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] >>= 1); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] >>>= 1); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] += 2147483647); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] *= 1000003); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()] -= -2147483647); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()]++); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.li[t.at()]); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.li[t.at()]--); r + "," + t.li[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.li[t.at()]); r + "," + t.li[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] = 7); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] += 3); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] -= 8); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] *= 3); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] %= 3); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] &= 4); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] |= 3); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] ^= 7); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] <<= 2); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] >>= 1); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] >>>= 1); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] += 2147483647); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] *= 1000003); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"] -= -2147483647); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"]++); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.mi["a"]); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mi["a"]--); r + "," + t.mi["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.mi["a"]); r + "," + t.mi["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi = 7); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi += 3); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi -= 8); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi *= 3); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi %= 3); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi &= 4); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi |= 3); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi ^= 7); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi <<= 2); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi >>= 1); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi >>>= 1); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi += 2147483647); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi *= 1000003); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi -= -2147483647); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi++); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.gi); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gi--); r + "," + t.gi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.gi); r + "," + t.gi + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi = 7); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi += 3); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi -= 8); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi *= 3); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi %= 3); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi &= 4); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi |= 3); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi ^= 7); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi <<= 2); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi >>= 1); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi >>>= 1); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi += 2147483647); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi *= 1000003); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi -= -2147483647); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi++); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.pi); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pi--); r + "," + t.pi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.pi); r + "," + t.pi + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi = 7); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi += 3); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi -= 8); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi *= 3); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi %= 3); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi &= 4); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi |= 3); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi ^= 7); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi <<= 2); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi >>= 1); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi >>>= 1); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi += 2147483647); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi *= 1000003); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi -= -2147483647); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi++); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.qi); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qi--); r + "," + Till.qi + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--Till.qi); r + "," + Till.qi + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v = 7); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v += 3); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v -= 8); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v *= 3); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v %= 3); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v &= 4); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v |= 3); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v ^= 7); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v <<= 2); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v >>= 1); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v >>>= 1); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v += 2147483647); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v *= 1000003); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v -= -2147483647); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v++); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.hi.v); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hi.v--); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.hi.v); r + "," + t.hi.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i = 7); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i += 3); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i -= 8); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i *= 3); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i %= 3); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i &= 4); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i |= 3); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i ^= 7); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i <<= 2); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i >>= 1); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i >>>= 1); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i *= 1000003); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i -= -2147483647); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i++); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.o.i); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i--); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.o.i); r + "," + t.o.i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] = 7); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] += 3); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] -= 8); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] *= 3); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] %= 3); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] &= 4); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] |= 3); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] ^= 7); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] <<= 2); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] >>= 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] >>>= 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] += 2147483647); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] *= 1000003); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0] -= -2147483647); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0]++); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (++v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (v[0]--); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Int> = [5, 5]; var r = (--v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a = 7); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a += 3); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a -= 8); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a *= 3); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a %= 3); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a &= 4); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a |= 3); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a ^= 7); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a <<= 2); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a >>= 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a >>>= 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a += 2147483647); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a *= 1000003); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a -= -2147483647); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a++); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (++v.a); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (v.a--); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Int} = {a: 5}; var r = (--v.a); r + "," + v.a + "," + t.count; });
	}

	@:judges(eval, hl)
	public static function insideElsewhere():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.i += 2147483647); r + "," + t.o.i + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i = 7); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i += 3); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i -= 8); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i *= 3); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i %= 3); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i &= 4); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i |= 3); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i ^= 7); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i <<= 2); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i >>= 1); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i >>>= 1); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i += 2147483647); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i *= 1000003); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i -= -2147483647); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i++); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.me().i); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().i--); r + "," + t.me().i + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.me().i); r + "," + t.me().i + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v = 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v += 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v -= 8); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v *= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v %= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v &= 4); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v |= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v ^= 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v <<= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v >>= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v >>>= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v += 2147483647); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v *= 1000003); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v -= -2147483647); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (v--); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var r = (--v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v = 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v += 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v -= 8); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v *= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v %= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v &= 4); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v |= 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v ^= 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v <<= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v >>= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v >>>= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v += 2147483647); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v *= 1000003); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v -= -2147483647); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (v--); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 5; var r = (--v); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v = 7); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v += 3); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v -= 8); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v *= 3); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v %= 3); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v &= 4); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v |= 3); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v ^= 7); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v <<= 2); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v >>= 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v >>>= 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v += 2147483647); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v *= 1000003); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v -= -2147483647); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v++); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (++v); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (v--); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Int = 5; var f = () -> v; var r = (--v); r + "," + v + "," + f() + "," + t.count; });
	}
}
