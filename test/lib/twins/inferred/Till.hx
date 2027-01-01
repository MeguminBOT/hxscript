package twins.inferred;

/** Members of every kind that are declared without a type. */
class Till {
	public static var yes:Bool = true;
	public static var n:Int = 1;
	public function new() {}
	public static function take(c:Cents):String return c.show();
	public static function all(l:Array<Cents>):String return [for (c in l) c.show()].join("+");
	public static function same<T>(v:T):T return v;
	public static var v_cents = Cents.make(1.5);
	public var i_cents = Cents.make(1.5);
	public static function s_cents() return Cents.make(1.5);
	public function r_cents() { var made = Cents.make(1.5); return made; }
	public static var v_sum = Cents.make(1.5) + 2.5;
	public var i_sum = Cents.make(1.5) + 2.5;
	public static function s_sum() return Cents.make(1.5) + 2.5;
	public function r_sum() { var made = Cents.make(1.5) + 2.5; return made; }
	public static var v_wrote = (1.5 : Cents);
	public var i_wrote = (1.5 : Cents);
	public static function s_wrote() return (1.5 : Cents);
	public function r_wrote() { var made = (1.5 : Cents); return made; }
	public static var v_ctor = new Cents(7);
	public var i_ctor = new Cents(7);
	public static function s_ctor() return new Cents(7);
	public function r_ctor() { var made = new Cents(7); return made; }
	public static var v_twice = Cents.make(1.5).twice();
	public var i_twice = Cents.make(1.5).twice();
	public static function s_twice() return Cents.make(1.5).twice();
	public function r_twice() { var made = Cents.make(1.5).twice(); return made; }
	public static var v_same = Till.same(Cents.make(1.5));
	public var i_same = Till.same(Cents.make(1.5));
	public static function s_same() return Till.same(Cents.make(1.5));
	public function r_same() { var made = Till.same(Cents.make(1.5)); return made; }
	public static var v_cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
	public var i_cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
	public static function s_cond() return Till.yes ? Cents.make(1.5) : Cents.make(2.5);
	public function r_cond() { var made = Till.yes ? Cents.make(1.5) : Cents.make(2.5); return made; }
	public static var v_sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
	public var i_sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
	public static function s_sw() return switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
	public function r_sw() { var made = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); }; return made; }
	public static var v_nul = (null : Null<Cents>);
	public var i_nul = (null : Null<Cents>);
	public static function s_nul() return (null : Null<Cents>);
	public function r_nul() { var made = (null : Null<Cents>); return made; }
	public static var v_list = [Cents.make(1.5), Cents.make(2.5)];
	public var i_list = [Cents.make(1.5), Cents.make(2.5)];
	public static function s_list() return [Cents.make(1.5), Cents.make(2.5)];
	public function r_list() { var made = [Cents.make(1.5), Cents.make(2.5)]; return made; }
	public static var v_comp = [for (i in 0...2) Cents.make(i)];
	public var i_comp = [for (i in 0...2) Cents.make(i)];
	public static function s_comp() return [for (i in 0...2) Cents.make(i)];
	public function r_comp() { var made = [for (i in 0...2) Cents.make(i)]; return made; }
	public static var v_nest = [[Cents.make(1.5)]];
	public var i_nest = [[Cents.make(1.5)]];
	public static function s_nest() return [[Cents.make(1.5)]];
	public function r_nest() { var made = [[Cents.make(1.5)]]; return made; }
	public static var v_map = ["k" => Cents.make(1.5)];
	public var i_map = ["k" => Cents.make(1.5)];
	public static function s_map() return ["k" => Cents.make(1.5)];
	public function r_map() { var made = ["k" => Cents.make(1.5)]; return made; }
	public static var v_str = {x: Cents.make(1.5), n: 1};
	public var i_str = {x: Cents.make(1.5), n: 1};
	public static function s_str() return {x: Cents.make(1.5), n: 1};
	public function r_str() { var made = {x: Cents.make(1.5), n: 1}; return made; }
	public static var v_deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
	public var i_deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
	public static function s_deep() return {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
	public function r_deep() { var made = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}}; return made; }
	public static var v_fun = (v:Cents) -> v.show();
	public var i_fun = (v:Cents) -> v.show();
	public static function s_fun() return (v:Cents) -> v.show();
	public function r_fun() { var made = (v:Cents) -> v.show(); return made; }
	public static var v_fund = function(v:Float) return Cents.make(v);
	public var i_fund = function(v:Float) return Cents.make(v);
	public static function s_fund() return function(v:Float) return Cents.make(v);
	public function r_fund() { var made = function(v:Float) return Cents.make(v); return made; }
	public static var v_box = new Box<Cents>(1.5);
	public var i_box = new Box<Cents>(1.5);
	public static function s_box() return new Box<Cents>(1.5);
	public function r_box() { var made = new Box<Cents>(1.5); return made; }
	public static var v_boxd = new Box(Cents.make(1.5));
	public var i_boxd = new Box(Cents.make(1.5));
	public static function s_boxd() return new Box(Cents.make(1.5));
	public function r_boxd() { var made = new Box(Cents.make(1.5)); return made; }
	public static var v_opt = Opt.Some(Cents.make(1.5));
	public var i_opt = Opt.Some(Cents.make(1.5));
	public static function s_opt() return Opt.Some(Cents.make(1.5));
	public function r_opt() { var made = Opt.Some(Cents.make(1.5)); return made; }
	public static var v_kind = Kind.Two;
	public var i_kind = Kind.Two;
	public static function s_kind() return Kind.Two;
	public function r_kind() { var made = Kind.Two; return made; }
	public static var v_few = new Few([Cents.make(1.5)]);
	public var i_few = new Few([Cents.make(1.5)]);
	public static function s_few() return new Few([Cents.make(1.5)]);
	public function r_few() { var made = new Few([Cents.make(1.5)]); return made; }
	public static var v_obj = new Other();
	public var i_obj = new Other();
	public static function s_obj() return new Other();
	public function r_obj() { var made = new Other(); return made; }
	public static var v_num = 1;
	public var i_num = 1;
	public static function s_num() return 1;
	public function r_num() { var made = 1; return made; }
	public static var v_flt = 1.5;
	public var i_flt = 1.5;
	public static function s_flt() return 1.5;
	public function r_flt() { var made = 1.5; return made; }
	public static var v_txt = "a";
	public var i_txt = "a";
	public static function s_txt() return "a";
	public function r_txt() { var made = "a"; return made; }
	public static var v_ints = [1, 2];
	public var i_ints = [1, 2];
	public static function s_ints() return [1, 2];
	public function r_ints() { var made = [1, 2]; return made; }
	@:aside public static function reset():Void {
		v_cents = Cents.make(1.5);
		m_cents = Cents.make(1.5);
		v_sum = Cents.make(1.5) + 2.5;
		m_sum = Cents.make(1.5) + 2.5;
		v_wrote = (1.5 : Cents);
		m_wrote = (1.5 : Cents);
		v_ctor = new Cents(7);
		m_ctor = new Cents(7);
		v_twice = Cents.make(1.5).twice();
		m_twice = Cents.make(1.5).twice();
		v_same = Till.same(Cents.make(1.5));
		m_same = Till.same(Cents.make(1.5));
		v_cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
		m_cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
		v_sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
		m_sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
		v_nul = (null : Null<Cents>);
		m_nul = (null : Null<Cents>);
		v_list = [Cents.make(1.5), Cents.make(2.5)];
		m_list = [Cents.make(1.5), Cents.make(2.5)];
		v_comp = [for (i in 0...2) Cents.make(i)];
		m_comp = [for (i in 0...2) Cents.make(i)];
		v_nest = [[Cents.make(1.5)]];
		m_nest = [[Cents.make(1.5)]];
		v_map = ["k" => Cents.make(1.5)];
		m_map = ["k" => Cents.make(1.5)];
		v_str = {x: Cents.make(1.5), n: 1};
		m_str = {x: Cents.make(1.5), n: 1};
		v_deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
		m_deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
		v_fun = (v:Cents) -> v.show();
		m_fun = (v:Cents) -> v.show();
		v_fund = function(v:Float) return Cents.make(v);
		m_fund = function(v:Float) return Cents.make(v);
		v_box = new Box<Cents>(1.5);
		m_box = new Box<Cents>(1.5);
		v_boxd = new Box(Cents.make(1.5));
		m_boxd = new Box(Cents.make(1.5));
		v_opt = Opt.Some(Cents.make(1.5));
		m_opt = Opt.Some(Cents.make(1.5));
		v_kind = Kind.Two;
		m_kind = Kind.Two;
		v_few = new Few([Cents.make(1.5)]);
		m_few = new Few([Cents.make(1.5)]);
		v_obj = new Other();
		m_obj = new Other();
		v_num = 1;
		m_num = 1;
		v_flt = 1.5;
		m_flt = 1.5;
		v_txt = "a";
		m_txt = "a";
		v_ints = [1, 2];
		m_ints = [1, 2];
	}
}
class Fin {
	public static final cents = Cents.make(1.5);
	public static final sum = Cents.make(1.5) + 2.5;
	public static final wrote = (1.5 : Cents);
	public static final ctor = new Cents(7);
	public static final twice = Cents.make(1.5).twice();
	public static final same = Till.same(Cents.make(1.5));
	public static final cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
	public static final sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
	public static final nul = (null : Null<Cents>);
	public static final list = [Cents.make(1.5), Cents.make(2.5)];
	public static final comp = [for (i in 0...2) Cents.make(i)];
	public static final nest = [[Cents.make(1.5)]];
	public static final map = ["k" => Cents.make(1.5)];
	public static final str = {x: Cents.make(1.5), n: 1};
	public static final deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
	public static final fun = (v:Cents) -> v.show();
	public static final fund = function(v:Float) return Cents.make(v);
	public static final box = new Box<Cents>(1.5);
	public static final boxd = new Box(Cents.make(1.5));
	public static final opt = Opt.Some(Cents.make(1.5));
	public static final kind = Kind.Two;
	public static final few = new Few([Cents.make(1.5)]);
	public static final obj = new Other();
	public static final num = 1;
	public static final flt = 1.5;
	public static final txt = "a";
	public static final ints = [1, 2];
}
class Sub extends Till { public function new() super(); }
var m_cents = Cents.make(1.5);
var m_sum = Cents.make(1.5) + 2.5;
var m_wrote = (1.5 : Cents);
var m_ctor = new Cents(7);
var m_twice = Cents.make(1.5).twice();
var m_same = Till.same(Cents.make(1.5));
var m_cond = Till.yes ? Cents.make(1.5) : Cents.make(2.5);
var m_sw = switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); };
var m_nul = (null : Null<Cents>);
var m_list = [Cents.make(1.5), Cents.make(2.5)];
var m_comp = [for (i in 0...2) Cents.make(i)];
var m_nest = [[Cents.make(1.5)]];
var m_map = ["k" => Cents.make(1.5)];
var m_str = {x: Cents.make(1.5), n: 1};
var m_deep = {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}};
var m_fun = (v:Cents) -> v.show();
var m_fund = function(v:Float) return Cents.make(v);
var m_box = new Box<Cents>(1.5);
var m_boxd = new Box(Cents.make(1.5));
var m_opt = Opt.Some(Cents.make(1.5));
var m_kind = Kind.Two;
var m_few = new Few([Cents.make(1.5)]);
var m_obj = new Other();
var m_num = 1;
var m_flt = 1.5;
var m_txt = "a";
var m_ints = [1, 2];
function f_cents() { if (Till.yes) return Cents.make(1.5); return Cents.make(1.5); }
function f_sum() { if (Till.yes) return Cents.make(1.5) + 2.5; return Cents.make(1.5) + 2.5; }
function f_wrote() { if (Till.yes) return (1.5 : Cents); return (1.5 : Cents); }
function f_ctor() { if (Till.yes) return new Cents(7); return new Cents(7); }
function f_twice() { if (Till.yes) return Cents.make(1.5).twice(); return Cents.make(1.5).twice(); }
function f_same() { if (Till.yes) return Till.same(Cents.make(1.5)); return Till.same(Cents.make(1.5)); }
function f_cond() { if (Till.yes) return Till.yes ? Cents.make(1.5) : Cents.make(2.5); return Till.yes ? Cents.make(1.5) : Cents.make(2.5); }
function f_sw() { if (Till.yes) return switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); }; return switch (Till.n) { case 1: Cents.make(1.5); case _: Cents.make(2.5); }; }
function f_nul() { if (Till.yes) return (null : Null<Cents>); return (null : Null<Cents>); }
function f_list() { if (Till.yes) return [Cents.make(1.5), Cents.make(2.5)]; return [Cents.make(1.5), Cents.make(2.5)]; }
function f_comp() { if (Till.yes) return [for (i in 0...2) Cents.make(i)]; return [for (i in 0...2) Cents.make(i)]; }
function f_nest() { if (Till.yes) return [[Cents.make(1.5)]]; return [[Cents.make(1.5)]]; }
function f_map() { if (Till.yes) return ["k" => Cents.make(1.5)]; return ["k" => Cents.make(1.5)]; }
function f_str() { if (Till.yes) return {x: Cents.make(1.5), n: 1}; return {x: Cents.make(1.5), n: 1}; }
function f_deep() { if (Till.yes) return {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}}; return {a: [{x: Cents.make(1.5)}], b: {c: Cents.make(2.5)}}; }
function f_fun() { if (Till.yes) return (v:Cents) -> v.show(); return (v:Cents) -> v.show(); }
function f_fund() { if (Till.yes) return function(v:Float) return Cents.make(v); return function(v:Float) return Cents.make(v); }
function f_box() { if (Till.yes) return new Box<Cents>(1.5); return new Box<Cents>(1.5); }
function f_boxd() { if (Till.yes) return new Box(Cents.make(1.5)); return new Box(Cents.make(1.5)); }
function f_opt() { if (Till.yes) return Opt.Some(Cents.make(1.5)); return Opt.Some(Cents.make(1.5)); }
function f_kind() { if (Till.yes) return Kind.Two; return Kind.Two; }
function f_few() { if (Till.yes) return new Few([Cents.make(1.5)]); return new Few([Cents.make(1.5)]); }
function f_obj() { if (Till.yes) return new Other(); return new Other(); }
function f_num() { if (Till.yes) return 1; return 1; }
function f_flt() { if (Till.yes) return 1.5; return 1.5; }
function f_txt() { if (Till.yes) return "a"; return "a"; }
function f_ints() { if (Till.yes) return [1, 2]; return [1, 2]; }
enum abstract Kind(Int) { var One = 1; var Two = 2; public function name():String return this == 1 ? "one" : "two"; }
enum Opt<T> { Some(v:T); None; }
class Other { public var c = Cents.make(1.5); public var l = [Cents.make(1.5)]; public var next(get, never):Other; public function new() {} public function make() return c; function get_next() return new Other(); }
class Box<T> { public var v:T; public var l:Array<T> = []; public function new(v:T) { this.v = v; l.push(v); } public function get() return v; public function put(v:T) { this.v = v; return v; } }
abstract Few<T>(Array<T>) from Array<T> { public inline function new(l:Array<T>) this = l; public function at(i:Int) return this[i]; public function add(v:T) return this.push(v); public function list() return this; }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from public static function make(v:Float) return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents) return new Cents(a.raw() + b.raw());
	public function twice() return new Cents(this * 2);
	public function show() return "c" + this;
	public function raw() return this;
}
