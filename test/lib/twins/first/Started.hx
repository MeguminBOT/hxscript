package twins.first;

import twins.first.Till;

/** The first values of statics, finals, properties, fields and variables of a module. */
class Started {
	public static function ofClasses():Void {
		Say.that(Till.cents.show());
		Say.that(Till.ncents.show());
		Say.that(Till.few.at(1).show());
		Say.that(Till.fewc[1].show());
		Say.that(Till.fmap.at("k").show());
		Say.that(Till.fstr.x.show());
		Say.that(Till.ffun.go(2.5));
		Say.that(Till.tcents.show());
		Say.that(Till.tlist[1].show());
		Say.that(Till.list[1].show());
		Say.that(Till.map["k"].show());
		Say.that(Till.str.x.show());
		Say.that(Till.fun(2.5));
		Say.that(Till.box.v.show());
		Say.that((switch (Till.opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(Till.lists[1].at(0).show());
		Say.that(Till.kind.name());
		Say.that(Till.kinds[1].name());
		Say.that(Till.made.show());
		Say.that(Till.ctor.show());
		Say.that(Till.call);
		Say.that(Till.sum.show());
		Say.that(Till.text);
		Say.that(Till.std);
		Say.that(Till.over.twice().show());
		Say.that(Till.dyn);
		Say.that(Till.from[1]);
		Say.that({ var was = Till.cents; Till.cents = 3.5; var now = Till.cents.show(); Till.cents = was; now; });
		Say.that({ var was = Till.list; Till.list = [3.5]; var now = Till.list[0].show(); Till.list = was; now; });
		Say.that({ var was = Till.fun; Till.fun = v -> v.show() + "!"; var now = Till.fun(1.5); Till.fun = was; now; });
	}

	public static function finals():Void {
		Say.that(Fin.cents.show());
		Say.that(Fin.ncents.show());
		Say.that(Fin.few.at(1).show());
		Say.that(Fin.fewc[1].show());
		Say.that(Fin.fmap.at("k").show());
		Say.that(Fin.fstr.x.show());
		Say.that(Fin.ffun.go(2.5));
		Say.that(Fin.tcents.show());
		Say.that(Fin.tlist[1].show());
		Say.that(Fin.list[1].show());
		Say.that(Fin.map["k"].show());
		Say.that(Fin.str.x.show());
		Say.that(Fin.fun(2.5));
		Say.that(Fin.box.v.show());
		Say.that((switch (Fin.opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(Fin.lists[1].at(0).show());
		Say.that(Fin.kind.name());
		Say.that(Fin.kinds[1].name());
		Say.that(Fin.made.show());
		Say.that(Fin.ctor.show());
		Say.that(Fin.call);
		Say.that(Fin.sum.show());
		Say.that(Fin.text);
		Say.that(Fin.std);
		Say.that(Fin.over.twice().show());
		Say.that(Fin.dyn);
		Say.that(Fin.from[1]);
	}

	public static function properties():Void {
		Say.that(Pro.cents.show());
		Say.that(Pro.ncents.show());
		Say.that(Pro.few.at(1).show());
		Say.that(Pro.fewc[1].show());
		Say.that(Pro.fmap.at("k").show());
		Say.that(Pro.fstr.x.show());
		Say.that(Pro.ffun.go(2.5));
		Say.that(Pro.tcents.show());
		Say.that(Pro.tlist[1].show());
		Say.that(Pro.list[1].show());
		Say.that(Pro.map["k"].show());
		Say.that(Pro.str.x.show());
		Say.that(Pro.fun(2.5));
		Say.that(Pro.box.v.show());
		Say.that((switch (Pro.opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(Pro.lists[1].at(0).show());
		Say.that(Pro.kind.name());
		Say.that(Pro.kinds[1].name());
		Say.that(Pro.made.show());
		Say.that(Pro.ctor.show());
		Say.that(Pro.call);
		Say.that(Pro.sum.show());
		Say.that(Pro.text);
		Say.that(Pro.std);
		Say.that(Pro.over.twice().show());
		Say.that(Pro.dyn);
		Say.that(Pro.from[1]);
	}

	public static function ofObjects():Void {
		Say.that(new Ins().cents.show());
		Say.that(new InsFin().cents.show());
		Say.that(new Ins().ncents.show());
		Say.that(new InsFin().ncents.show());
		Say.that(new Ins().few.at(1).show());
		Say.that(new InsFin().few.at(1).show());
		Say.that(new Ins().fewc[1].show());
		Say.that(new InsFin().fewc[1].show());
		Say.that(new Ins().fmap.at("k").show());
		Say.that(new InsFin().fmap.at("k").show());
		Say.that(new Ins().fstr.x.show());
		Say.that(new InsFin().fstr.x.show());
		Say.that(new Ins().ffun.go(2.5));
		Say.that(new InsFin().ffun.go(2.5));
		Say.that(new Ins().tcents.show());
		Say.that(new InsFin().tcents.show());
		Say.that(new Ins().tlist[1].show());
		Say.that(new InsFin().tlist[1].show());
		Say.that(new Ins().list[1].show());
		Say.that(new InsFin().list[1].show());
		Say.that(new Ins().map["k"].show());
		Say.that(new InsFin().map["k"].show());
		Say.that(new Ins().str.x.show());
		Say.that(new InsFin().str.x.show());
		Say.that(new Ins().fun(2.5));
		Say.that(new InsFin().fun(2.5));
		Say.that(new Ins().box.v.show());
		Say.that(new InsFin().box.v.show());
		Say.that((switch (new Ins().opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that((switch (new InsFin().opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(new Ins().lists[1].at(0).show());
		Say.that(new InsFin().lists[1].at(0).show());
		Say.that(new Ins().kind.name());
		Say.that(new InsFin().kind.name());
		Say.that(new Ins().kinds[1].name());
		Say.that(new InsFin().kinds[1].name());
		Say.that(new Ins().made.show());
		Say.that(new InsFin().made.show());
		Say.that(new Ins().ctor.show());
		Say.that(new InsFin().ctor.show());
		Say.that(new Ins().call);
		Say.that(new InsFin().call);
		Say.that(new Ins().sum.show());
		Say.that(new InsFin().sum.show());
		Say.that(new Ins().text);
		Say.that(new InsFin().text);
		Say.that(new Ins().std);
		Say.that(new InsFin().std);
		Say.that(new Ins().over.twice().show());
		Say.that(new InsFin().over.twice().show());
		Say.that(new Ins().dyn);
		Say.that(new InsFin().dyn);
		Say.that(new Ins().from[1]);
		Say.that(new InsFin().from[1]);
	}

	public static function ofDerived():Void {
		Say.that(new Sub().cents.show());
		Say.that(new Sub().ncents.show());
		Say.that(new Sub().few.at(1).show());
		Say.that(new Sub().fewc[1].show());
		Say.that(new Sub().fmap.at("k").show());
		Say.that(new Sub().fstr.x.show());
		Say.that(new Sub().ffun.go(2.5));
		Say.that(new Sub().tcents.show());
		Say.that(new Sub().tlist[1].show());
		Say.that(new Sub().list[1].show());
		Say.that(new Sub().map["k"].show());
		Say.that(new Sub().str.x.show());
		Say.that(new Sub().fun(2.5));
		Say.that(new Sub().box.v.show());
		Say.that((switch (new Sub().opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(new Sub().lists[1].at(0).show());
		Say.that(new Sub().kind.name());
		Say.that(new Sub().kinds[1].name());
		Say.that(new Sub().made.show());
		Say.that(new Sub().ctor.show());
		Say.that(new Sub().call);
		Say.that(new Sub().sum.show());
		Say.that(new Sub().text);
		Say.that(new Sub().std);
		Say.that(new Sub().over.twice().show());
		Say.that(new Sub().dyn);
		Say.that(new Sub().from[1]);
		Say.that(new Sub().more.show());
	}

	public static function ofTheModule():Void {
		Say.that(m_cents.show());
		Say.that(m_ncents.show());
		Say.that(m_few.at(1).show());
		Say.that(m_fewc[1].show());
		Say.that(m_fmap.at("k").show());
		Say.that(m_fstr.x.show());
		Say.that(m_ffun.go(2.5));
		Say.that(m_tcents.show());
		Say.that(m_tlist[1].show());
		Say.that(m_list[1].show());
		Say.that(m_map["k"].show());
		Say.that(m_str.x.show());
		Say.that(m_fun(2.5));
		Say.that(m_box.v.show());
		Say.that((switch (m_opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(m_lists[1].at(0).show());
		Say.that(m_kind.name());
		Say.that(m_kinds[1].name());
		Say.that(m_made.show());
		Say.that(m_ctor.show());
		Say.that(m_call);
		Say.that(m_sum.show());
		Say.that(m_text);
		Say.that(m_std);
		Say.that(m_over.twice().show());
		Say.that(m_dyn);
		Say.that(m_from[1]);
		Say.that({ var was = m_cents; m_cents = 3.5; var now = m_cents.show(); m_cents = was; now; });
		Say.that({ var was = m_few; m_few = [3.5]; var now = m_few.at(0).show(); m_few = was; now; });
	}

	public static function finalsOfTheModule():Void {
		Say.that(f_cents.show());
		Say.that(f_ncents.show());
		Say.that(f_few.at(1).show());
		Say.that(f_fewc[1].show());
		Say.that(f_fmap.at("k").show());
		Say.that(f_fstr.x.show());
		Say.that(f_ffun.go(2.5));
		Say.that(f_tcents.show());
		Say.that(f_tlist[1].show());
		Say.that(f_list[1].show());
		Say.that(f_map["k"].show());
		Say.that(f_str.x.show());
		Say.that(f_fun(2.5));
		Say.that(f_box.v.show());
		Say.that((switch (f_opt) { case Some(v): v.show(); case None: "none"; }));
		Say.that(f_lists[1].at(0).show());
		Say.that(f_kind.name());
		Say.that(f_kinds[1].name());
		Say.that(f_made.show());
		Say.that(f_ctor.show());
		Say.that(f_call);
		Say.that(f_sum.show());
		Say.that(f_text);
		Say.that(f_std);
		Say.that(f_over.twice().show());
		Say.that(f_dyn);
		Say.that(f_from[1]);
	}

	public static function results():Void {
		Say.that(Loc.r_cents().show());
		Say.that(Loc.r_ncents().show());
		Say.that(Loc.r_few().at(1).show());
		Say.that(Loc.r_fewc()[1].show());
		Say.that(Loc.r_fmap().at("k").show());
		Say.that(Loc.r_fstr().x.show());
		Say.that(Loc.r_ffun().go(2.5));
		Say.that(Loc.r_tcents().show());
		Say.that(Loc.r_tlist()[1].show());
		Say.that(Loc.r_list()[1].show());
		Say.that(Loc.r_map()["k"].show());
		Say.that(Loc.r_str().x.show());
		Say.that(Loc.r_fun()(2.5));
		Say.that(Loc.r_box().v.show());
		Say.that((switch (Loc.r_opt()) { case Some(v): v.show(); case None: "none"; }));
		Say.that(Loc.r_lists()[1].at(0).show());
		Say.that(Loc.r_kind().name());
		Say.that(Loc.r_kinds()[1].name());
		Say.that(Loc.r_made().show());
		Say.that(Loc.r_ctor().show());
		Say.that(Loc.r_call());
		Say.that(Loc.r_sum().show());
		Say.that(Loc.r_text());
		Say.that(Loc.r_std());
		Say.that(Loc.r_over().twice().show());
		Say.that(Loc.r_dyn());
		Say.that(Loc.r_from()[1]);
	}

	public static function inferred():Void {
		Say.that(Inf.made.show());
		Say.that(new Inf().i_made.show());
		Say.that(Inf.ctor.show());
		Say.that(new Inf().i_ctor.show());
		Say.that(Inf.sum.show());
		Say.that(new Inf().i_sum.show());
		Say.that(Inf.call);
		Say.that(new Inf().i_call);
		Say.that(Inf.text);
		Say.that(new Inf().i_text);
		Say.that(Inf.kind.name());
		Say.that(new Inf().i_kind.name());
	}

	public static function others():Void {
		Say.that(Gen.one.show());
		Say.that(Gen.some.at(0).show());
		Say.that(new Gen<Cents>(1.5).l[0].show());
		Say.that(Kind.first.name());
		Say.that(Kind.One.name());
		Say.that(Cents.unit.show());
	}
}
