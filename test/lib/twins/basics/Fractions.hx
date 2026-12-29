package twins.basics;

import twins.basics.Till;

/** Changes of a `Float`. */
class Fractions {
	public static function field():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f = 7); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f = 2.5); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f += 3); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f += 0.5); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f -= 1); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f *= 2); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f /= 2); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f /= 0); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f %= 1); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f *= -1.5); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f++); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.f); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.f--); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.f); r + "," + t.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w = 7); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w = 2.5); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w += 3); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w += 0.5); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w -= 1); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w *= 2); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w /= 2); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w /= 0); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w %= 1); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w *= -1.5); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w++); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.w); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.w--); r + "," + t.w + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.w); r + "," + t.w + "," + t.count; });
	}

	public static function ofClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf = 7); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf = 2.5); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf += 3); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf += 0.5); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf -= 1); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf *= 2); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf /= 2); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf /= 0); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf %= 1); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf *= -1.5); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf++); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.sf); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.sf--); r + "," + Till.sf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--Till.sf); r + "," + Till.sf + "," + t.count; });
	}

	public static function element():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] = 7); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] = 2.5); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] += 3); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] += 0.5); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] -= 1); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] *= 2); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] /= 2); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] /= 0); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] %= 1); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1] *= -1.5); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1]++); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.lf[1]); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[1]--); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.lf[1]); r + "," + t.lf[1] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] = 7); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] = 2.5); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] += 3); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] += 0.5); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] -= 1); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] *= 2); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] /= 2); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] /= 0); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] %= 1); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()] *= -1.5); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()]++); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.lf[t.at()]); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.lf[t.at()]--); r + "," + t.lf[t.at()] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.lf[t.at()]); r + "," + t.lf[t.at()] + "," + t.count; });
	}

	public static function mapped():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] = 7); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] = 2.5); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] += 3); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] += 0.5); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] -= 1); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] *= 2); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] /= 2); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] /= 0); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] %= 1); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"] *= -1.5); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"]++); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.mf["a"]); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.mf["a"]--); r + "," + t.mf["a"] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.mf["a"]); r + "," + t.mf["a"] + "," + t.count; });
	}

	public static function accessed():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf = 7); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf = 2.5); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf += 3); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf += 0.5); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf -= 1); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf *= 2); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf /= 2); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf /= 0); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf %= 1); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf *= -1.5); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf++); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.gf); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.gf--); r + "," + t.gf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.gf); r + "," + t.gf + "," + t.count; });
	}

	public static function watched():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf = 7); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf = 2.5); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf += 3); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf += 0.5); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf -= 1); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf *= 2); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf /= 2); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf /= 0); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf %= 1); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf *= -1.5); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf++); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.pf); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.pf--); r + "," + t.pf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.pf); r + "," + t.pf + "," + t.count; });
	}

	public static function accessedOfClass():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf = 7); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf = 2.5); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf += 3); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf += 0.5); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf -= 1); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf *= 2); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf /= 2); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf /= 0); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf %= 1); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf *= -1.5); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf++); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++Till.qf); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (Till.qf--); r + "," + Till.qf + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--Till.qf); r + "," + Till.qf + "," + t.count; });
	}

	public static function inside():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v = 7); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v = 2.5); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v += 3); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v += 0.5); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v -= 1); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v *= 2); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v /= 2); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v /= 0); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v %= 1); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v *= -1.5); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v++); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.hf.v); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.hf.v--); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.hf.v); r + "," + t.hf.v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f = 7); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f = 2.5); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f += 3); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f += 0.5); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f -= 1); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f *= 2); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f /= 2); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f /= 0); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f %= 1); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f *= -1.5); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f++); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.o.f); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.o.f--); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.o.f); r + "," + t.o.f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] = 7); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] = 2.5); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] += 3); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] += 0.5); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] -= 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] *= 2); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] /= 2); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] /= 0); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] %= 1); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0] *= -1.5); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0]++); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (++v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (v[0]--); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Array<Float> = [1.5, 1.5]; var r = (--v[0]); r + "," + v[0] + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a = 7); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a = 2.5); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a += 3); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a += 0.5); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a -= 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a *= 2); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a /= 2); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a /= 0); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a %= 1); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a *= -1.5); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a++); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (++v.a); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (v.a--); r + "," + v.a + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:{a:Float} = {a: 1.5}; var r = (--v.a); r + "," + v.a + "," + t.count; });
	}

	public static function chained():Void {
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f = 7); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f = 2.5); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f += 3); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f += 0.5); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f -= 1); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f *= 2); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f /= 2); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f /= 0); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f %= 1); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f *= -1.5); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f++); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (++t.me().f); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (t.me().f--); r + "," + t.me().f + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till();  var r = (--t.me().f); r + "," + t.me().f + "," + t.count; });
	}

	public static function local():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v = 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v = 2.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v += 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v += 0.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v -= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v *= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v /= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v /= 0); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v %= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v *= -1.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (v--); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var r = (--v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v = 7); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v = 2.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v += 3); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v += 0.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v -= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v *= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v /= 2); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v /= 0); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v %= 1); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v *= -1.5); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v++); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (++v); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (v--); r + "," + v + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v = 1.5; var r = (--v); r + "," + v + "," + t.count; });
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v = 7); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v = 2.5); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v += 3); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v += 0.5); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v -= 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v *= 2); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v /= 2); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v /= 0); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v %= 1); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v *= -1.5); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v++); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (++v); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (v--); r + "," + v + "," + f() + "," + t.count; });
		Say.that({ Till.reset(); var t = new Till(); var v:Float = 1.5; var f = () -> v; var r = (--v); r + "," + v + "," + f() + "," + t.count; });
	}
}
