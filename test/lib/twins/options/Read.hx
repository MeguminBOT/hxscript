package twins.options;

import haxe.ds.Either;
import haxe.ds.Option;
import twins.options.Till;

/** `Option` read where no type is written. */
class Read {
	public static function matched():Void {
		Say.that({ Till.reset(); switch (Some(Cents.make(1.5))) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Some(Cents.make(1.5))) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Some(new Cents(150))) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Some(new Cents(150))) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Some((1.5 : Cents))) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Some((1.5 : Cents))) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opt) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opt) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opts[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opts[0]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opts[2]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opts[2]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.byName["a"]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.byName["a"]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.told) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.told) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (new Till().own) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (new Till().own) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.give(true)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.give(true)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.give(false)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.give(false)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.giveb(true)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.giveb(true)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.given(true)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.given(true)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.given(false)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.given(false)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.list()[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.list()[0]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.list()[1]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.list()[1]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.some(Cents.make(1.5))) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.some(Cents.make(1.5))) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.map(Till.opt, v -> v)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.map(Till.opt, v -> v)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.map(Till.opt, v -> v + v)) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.map(Till.opt, v -> v + v)) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.map(Some(1.5), v -> Cents.make(v))) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.map(Some(1.5), v -> Cents.make(v))) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opts.pop()) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opts.pop()) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opts.copy()[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opts.copy()[0]) { case Some(_.show() => t): t; case None: "none"; } });
		Say.that({ Till.reset(); switch (Till.opts.filter(o -> o != None)[1]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); switch (Till.opts.filter(o -> o != None)[1]) { case Some(_.show() => t): t; case None: "none"; } });
	}

	public static function variables():Void {
		Say.that({ Till.reset(); var o = Some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Some(new Cents(150)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Some((1.5 : Cents)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opt; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts[0]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts[2]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.byName["a"]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.told; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = new Till().own; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.give(true); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.give(false); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.giveb(true); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.given(true); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.given(false); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.list()[0]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.list()[1]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.some(Cents.make(1.5)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v + v); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Some(1.5), v -> Cents.make(v)); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.pop(); switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.copy()[0]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.filter(o -> o != None)[1]; switch (o) { case Some(v): v.show(); case None: "none"; }; });
	}

	public static function copied():Void {
		Say.that({ Till.reset(); var o = Some(Cents.make(1.5)); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Some(new Cents(150)); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Some((1.5 : Cents)); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opt; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts[0]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts[2]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.byName["a"]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.told; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = new Till().own; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.give(true); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.give(false); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.giveb(true); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.given(true); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.given(false); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.list()[0]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.list()[1]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.some(Cents.make(1.5)); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v + v); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.map(Some(1.5), v -> Cents.make(v)); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.pop(); var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.copy()[0]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var o = Till.opts.filter(o -> o != None)[1]; var p = o; switch (p) { case Some(v): v.show(); case None: "none"; }; });
	}

	public static function listed():Void {
		Say.that({ Till.reset(); var l = [Some(Cents.make(1.5))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Some(new Cents(150))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Some((1.5 : Cents))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opt]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opts[0]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opts[2]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.byName["a"]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.told]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [new Till().own]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.give(true)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.give(false)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.giveb(true)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.given(true)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.given(false)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.list()[0]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.list()[1]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.some(Cents.make(1.5))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.map(Till.opt, v -> v)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.map(Till.opt, v -> v + v)]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.map(Some(1.5), v -> Cents.make(v))]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opts.pop()]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opts.copy()[0]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var l = [Till.opts.filter(o -> o != None)[1]]; switch (l[0]) { case Some(v): v.show(); case None: "none"; }; });
	}

	public static function structured():Void {
		Say.that({ Till.reset(); var s = {o: Some(Cents.make(1.5))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Some(new Cents(150))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Some((1.5 : Cents))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opt}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opts[0]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opts[2]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.byName["a"]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.told}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: new Till().own}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.give(true)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.give(false)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.giveb(true)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.given(true)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.given(false)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.list()[0]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.list()[1]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.some(Cents.make(1.5))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.map(Till.opt, v -> v)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.map(Till.opt, v -> v + v)}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.map(Some(1.5), v -> Cents.make(v))}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opts.pop()}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opts.copy()[0]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
		Say.that({ Till.reset(); var s = {o: Till.opts.filter(o -> o != None)[1]}; switch (s.o) { case Some(v): v.show(); case None: "none"; }; });
	}

	public static function handed():Void {
		Say.that({ Till.reset(); Till.get(Some(Cents.make(1.5))); });
		Say.that({ Till.reset(); Till.or(Some(Cents.make(1.5)), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Some(new Cents(150))); });
		Say.that({ Till.reset(); Till.or(Some(new Cents(150)), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Some((1.5 : Cents))); });
		Say.that({ Till.reset(); Till.or(Some((1.5 : Cents)), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opt); });
		Say.that({ Till.reset(); Till.or(Till.opt, Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opts[0]); });
		Say.that({ Till.reset(); Till.or(Till.opts[0], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opts[2]); });
		Say.that({ Till.reset(); Till.or(Till.opts[2], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.byName["a"]); });
		Say.that({ Till.reset(); Till.or(Till.byName["a"], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.told); });
		Say.that({ Till.reset(); Till.or(Till.told, Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(new Till().own); });
		Say.that({ Till.reset(); Till.or(new Till().own, Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.give(true)); });
		Say.that({ Till.reset(); Till.or(Till.give(true), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.give(false)); });
		Say.that({ Till.reset(); Till.or(Till.give(false), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.giveb(true)); });
		Say.that({ Till.reset(); Till.or(Till.giveb(true), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.given(true)); });
		Say.that({ Till.reset(); Till.or(Till.given(true), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.given(false)); });
		Say.that({ Till.reset(); Till.or(Till.given(false), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.list()[0]); });
		Say.that({ Till.reset(); Till.or(Till.list()[0], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.list()[1]); });
		Say.that({ Till.reset(); Till.or(Till.list()[1], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.some(Cents.make(1.5))); });
		Say.that({ Till.reset(); Till.or(Till.some(Cents.make(1.5)), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.map(Till.opt, v -> v)); });
		Say.that({ Till.reset(); Till.or(Till.map(Till.opt, v -> v), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.map(Till.opt, v -> v + v)); });
		Say.that({ Till.reset(); Till.or(Till.map(Till.opt, v -> v + v), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.map(Some(1.5), v -> Cents.make(v))); });
		Say.that({ Till.reset(); Till.or(Till.map(Some(1.5), v -> Cents.make(v)), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opts.pop()); });
		Say.that({ Till.reset(); Till.or(Till.opts.pop(), Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opts.copy()[0]); });
		Say.that({ Till.reset(); Till.or(Till.opts.copy()[0], Cents.make(9)).show(); });
		Say.that({ Till.reset(); Till.get(Till.opts.filter(o -> o != None)[1]); });
		Say.that({ Till.reset(); Till.or(Till.opts.filter(o -> o != None)[1], Cents.make(9)).show(); });
		Say.that(Till.get(Some(1.5)));
		Say.that(Till.or((Some(1.5) : Option<Cents>), new Cents(9)).show());
		Say.that(Till.get(None));
		Say.that(Till.or(None, new Cents(9)).show());
		Say.that(Till.get(Some(Cents.make(2.5))));
		Say.that(Till.or(Some(Cents.make(2.5)), new Cents(9)).show());
	}

	public static function captured():Void {
		Say.that({ Till.reset(); var o = Some(Cents.make(1.5)); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Some(new Cents(150)); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Some((1.5 : Cents)); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opt; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opts[0]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opts[2]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.byName["a"]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.told; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = new Till().own; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.give(true); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.give(false); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.giveb(true); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.given(true); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.given(false); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.list()[0]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.list()[1]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.some(Cents.make(1.5)); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.map(Till.opt, v -> v + v); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.map(Some(1.5), v -> Cents.make(v)); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opts.pop(); var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opts.copy()[0]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
		Say.that({ Till.reset(); var o = Till.opts.filter(o -> o != None)[1]; var g = () -> switch (o) { case Some(v): v.show(); case None: "none"; }; g(); });
	}

	public static function assigned():Void {
		Say.that({ Till.reset(); var r = "-"; switch (Some(Cents.make(1.5))) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Some(new Cents(150))) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Some((1.5 : Cents))) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opt) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opts[0]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opts[2]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.byName["a"]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.told) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (new Till().own) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.give(true)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.give(false)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.giveb(true)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.given(true)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.given(false)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.list()[0]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.list()[1]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.some(Cents.make(1.5))) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.map(Till.opt, v -> v)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.map(Till.opt, v -> v + v)) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.map(Some(1.5), v -> Cents.make(v))) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opts.pop()) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opts.copy()[0]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
		Say.that({ Till.reset(); var r = "-"; switch (Till.opts.filter(o -> o != None)[1]) { case Some(v): r = v.show(); case None: r = "none"; } r; });
	}
}
