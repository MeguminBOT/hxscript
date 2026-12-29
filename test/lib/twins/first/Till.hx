package twins.first;

/** Values that variables of every kind start with, declared before the types they are of. */
class Till {
	public static var cents:Cents = 1.5;
	public static var ncents:Null<Cents> = 1.5;
	public static var few:Few<Cents> = [1.5, 2.5];
	public static var fewc:Fc = [1.5, 2.5];
	public static var fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
	public static var fstr:Sc = {x: 1.5};
	public static var ffun:Fn = v -> v.show();
	public static var tcents:TCents = 1.5;
	public static var tlist:TList = [1.5, 2.5];
	public static var list:Array<Cents> = [1.5, 2.5];
	public static var map:Map<String, Cents> = ["k" => 1.5];
	public static var str:{x:Cents} = {x: 1.5};
	public static var fun:Cents->String = v -> v.show();
	public static var box:Box<Cents> = new Box<Cents>(1.5);
	public static var opt:Opt<Cents> = Some(1.5);
	public static var lists:Array<Few<Cents>> = [[1.5], [2.5]];
	public static var kind:Kind = Kind.Two;
	public static var kinds:Array<Kind> = [One, Two];
	public static var made:Cents = Cents.make(1.5);
	public static var ctor:Cents = new Cents(150);
	public static var call:String = Cents.make(1.5).show();
	public static var sum:Cents = (1.5 : Cents) + 2.5;
	public static var text:String = (1.5 : Cents).show();
	public static var std:String = Std.string(Cents.unit);
	public static var over:Ov = 1.5;
	public static var dyn:Dynamic = (1.5 : Cents);
	public static var from:Array<Int> = new Few([1, 2]).list();
	public static function touch():Int return 1;
}
class Fin {
	public static final cents:Cents = 1.5;
	public static final ncents:Null<Cents> = 1.5;
	public static final few:Few<Cents> = [1.5, 2.5];
	public static final fewc:Fc = [1.5, 2.5];
	public static final fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
	public static final fstr:Sc = {x: 1.5};
	public static final ffun:Fn = v -> v.show();
	public static final tcents:TCents = 1.5;
	public static final tlist:TList = [1.5, 2.5];
	public static final list:Array<Cents> = [1.5, 2.5];
	public static final map:Map<String, Cents> = ["k" => 1.5];
	public static final str:{x:Cents} = {x: 1.5};
	public static final fun:Cents->String = v -> v.show();
	public static final box:Box<Cents> = new Box<Cents>(1.5);
	public static final opt:Opt<Cents> = Some(1.5);
	public static final lists:Array<Few<Cents>> = [[1.5], [2.5]];
	public static final kind:Kind = Kind.Two;
	public static final kinds:Array<Kind> = [One, Two];
	public static final made:Cents = Cents.make(1.5);
	public static final ctor:Cents = new Cents(150);
	public static final call:String = Cents.make(1.5).show();
	public static final sum:Cents = (1.5 : Cents) + 2.5;
	public static final text:String = (1.5 : Cents).show();
	public static final std:String = Std.string(Cents.unit);
	public static final over:Ov = 1.5;
	public static final dyn:Dynamic = (1.5 : Cents);
	public static final from:Array<Int> = new Few([1, 2]).list();
}
class Pro {
	public static var cents(default, null):Cents = 1.5;
	public static var ncents(default, null):Null<Cents> = 1.5;
	public static var few(default, null):Few<Cents> = [1.5, 2.5];
	public static var fewc(default, null):Fc = [1.5, 2.5];
	public static var fmap(default, null):Mc = (["k" => 1.5] : Map<String, Cents>);
	public static var fstr(default, null):Sc = {x: 1.5};
	public static var ffun(default, null):Fn = v -> v.show();
	public static var tcents(default, null):TCents = 1.5;
	public static var tlist(default, null):TList = [1.5, 2.5];
	public static var list(default, null):Array<Cents> = [1.5, 2.5];
	public static var map(default, null):Map<String, Cents> = ["k" => 1.5];
	public static var str(default, null):{x:Cents} = {x: 1.5};
	public static var fun(default, null):Cents->String = v -> v.show();
	public static var box(default, null):Box<Cents> = new Box<Cents>(1.5);
	public static var opt(default, null):Opt<Cents> = Some(1.5);
	public static var lists(default, null):Array<Few<Cents>> = [[1.5], [2.5]];
	public static var kind(default, null):Kind = Kind.Two;
	public static var kinds(default, null):Array<Kind> = [One, Two];
	public static var made(default, null):Cents = Cents.make(1.5);
	public static var ctor(default, null):Cents = new Cents(150);
	public static var call(default, null):String = Cents.make(1.5).show();
	public static var sum(default, null):Cents = (1.5 : Cents) + 2.5;
	public static var text(default, null):String = (1.5 : Cents).show();
	public static var std(default, null):String = Std.string(Cents.unit);
	public static var over(default, null):Ov = 1.5;
	public static var dyn(default, null):Dynamic = (1.5 : Cents);
	public static var from(default, null):Array<Int> = new Few([1, 2]).list();
}
class Ins {
	public var cents:Cents = 1.5;
	public var ncents:Null<Cents> = 1.5;
	public var few:Few<Cents> = [1.5, 2.5];
	public var fewc:Fc = [1.5, 2.5];
	public var fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
	public var fstr:Sc = {x: 1.5};
	public var ffun:Fn = v -> v.show();
	public var tcents:TCents = 1.5;
	public var tlist:TList = [1.5, 2.5];
	public var list:Array<Cents> = [1.5, 2.5];
	public var map:Map<String, Cents> = ["k" => 1.5];
	public var str:{x:Cents} = {x: 1.5};
	public var fun:Cents->String = v -> v.show();
	public var box:Box<Cents> = new Box<Cents>(1.5);
	public var opt:Opt<Cents> = Some(1.5);
	public var lists:Array<Few<Cents>> = [[1.5], [2.5]];
	public var kind:Kind = Kind.Two;
	public var kinds:Array<Kind> = [One, Two];
	public var made:Cents = Cents.make(1.5);
	public var ctor:Cents = new Cents(150);
	public var call:String = Cents.make(1.5).show();
	public var sum:Cents = (1.5 : Cents) + 2.5;
	public var text:String = (1.5 : Cents).show();
	public var std:String = Std.string(Cents.unit);
	public var over:Ov = 1.5;
	public var dyn:Dynamic = (1.5 : Cents);
	public var from:Array<Int> = new Few([1, 2]).list();
	public function new() {}
}
class InsFin {
	public final cents:Cents = 1.5;
	public final ncents:Null<Cents> = 1.5;
	public final few:Few<Cents> = [1.5, 2.5];
	public final fewc:Fc = [1.5, 2.5];
	public final fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
	public final fstr:Sc = {x: 1.5};
	public final ffun:Fn = v -> v.show();
	public final tcents:TCents = 1.5;
	public final tlist:TList = [1.5, 2.5];
	public final list:Array<Cents> = [1.5, 2.5];
	public final map:Map<String, Cents> = ["k" => 1.5];
	public final str:{x:Cents} = {x: 1.5};
	public final fun:Cents->String = v -> v.show();
	public final box:Box<Cents> = new Box<Cents>(1.5);
	public final opt:Opt<Cents> = Some(1.5);
	public final lists:Array<Few<Cents>> = [[1.5], [2.5]];
	public final kind:Kind = Kind.Two;
	public final kinds:Array<Kind> = [One, Two];
	public final made:Cents = Cents.make(1.5);
	public final ctor:Cents = new Cents(150);
	public final call:String = Cents.make(1.5).show();
	public final sum:Cents = (1.5 : Cents) + 2.5;
	public final text:String = (1.5 : Cents).show();
	public final std:String = Std.string(Cents.unit);
	public final over:Ov = 1.5;
	public final dyn:Dynamic = (1.5 : Cents);
	public final from:Array<Int> = new Few([1, 2]).list();
	public function new() {}
}
class Sub extends Ins { public var more:Cents = 2.5; }
class Inf {
	public static var kind = Kind.Two;
	public var i_kind = Kind.Two;
	public static var made = Cents.make(1.5);
	public var i_made = Cents.make(1.5);
	public static var ctor = new Cents(150);
	public var i_ctor = new Cents(150);
	public static var call = Cents.make(1.5).show();
	public var i_call = Cents.make(1.5).show();
	public static var sum = (1.5 : Cents) + 2.5;
	public var i_sum = (1.5 : Cents) + 2.5;
	public static var text = (1.5 : Cents).show();
	public var i_text = (1.5 : Cents).show();
	public function new() {}
}
class Loc {
	public static function r_cents():Cents { return 1.5; }
	public static function r_ncents():Null<Cents> { return 1.5; }
	public static function r_few():Few<Cents> { return [1.5, 2.5]; }
	public static function r_fewc():Fc { return [1.5, 2.5]; }
	public static function r_fmap():Mc { return (["k" => 1.5] : Map<String, Cents>); }
	public static function r_fstr():Sc { return {x: 1.5}; }
	public static function r_ffun():Fn { return v -> v.show(); }
	public static function r_tcents():TCents { return 1.5; }
	public static function r_tlist():TList { return [1.5, 2.5]; }
	public static function r_list():Array<Cents> { return [1.5, 2.5]; }
	public static function r_map():Map<String, Cents> { return ["k" => 1.5]; }
	public static function r_str():{x:Cents} { return {x: 1.5}; }
	public static function r_fun():Cents->String { return v -> v.show(); }
	public static function r_box():Box<Cents> { return new Box<Cents>(1.5); }
	public static function r_opt():Opt<Cents> { return Some(1.5); }
	public static function r_lists():Array<Few<Cents>> { return [[1.5], [2.5]]; }
	public static function r_kind():Kind { return Kind.Two; }
	public static function r_kinds():Array<Kind> { return [One, Two]; }
	public static function r_made():Cents { return Cents.make(1.5); }
	public static function r_ctor():Cents { return new Cents(150); }
	public static function r_call():String { return Cents.make(1.5).show(); }
	public static function r_sum():Cents { return (1.5 : Cents) + 2.5; }
	public static function r_text():String { return (1.5 : Cents).show(); }
	public static function r_std():String { return Std.string(Cents.unit); }
	public static function r_over():Ov { return 1.5; }
	public static function r_dyn():Dynamic { return (1.5 : Cents); }
	public static function r_from():Array<Int> { return new Few([1, 2]).list(); }
}
class Gen<T> { public static var one:Cents = 1.5; public static var some:Few<Cents> = [2.5]; public var v:T; public var l:Array<T> = []; public function new(v:T) { this.v = v; l.push(v); } }
var m_cents:Cents = 1.5;
var m_ncents:Null<Cents> = 1.5;
var m_few:Few<Cents> = [1.5, 2.5];
var m_fewc:Fc = [1.5, 2.5];
var m_fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
var m_fstr:Sc = {x: 1.5};
var m_ffun:Fn = v -> v.show();
var m_tcents:TCents = 1.5;
var m_tlist:TList = [1.5, 2.5];
var m_list:Array<Cents> = [1.5, 2.5];
var m_map:Map<String, Cents> = ["k" => 1.5];
var m_str:{x:Cents} = {x: 1.5};
var m_fun:Cents->String = v -> v.show();
var m_box:Box<Cents> = new Box<Cents>(1.5);
var m_opt:Opt<Cents> = Some(1.5);
var m_lists:Array<Few<Cents>> = [[1.5], [2.5]];
var m_kind:Kind = Kind.Two;
var m_kinds:Array<Kind> = [One, Two];
var m_made:Cents = Cents.make(1.5);
var m_ctor:Cents = new Cents(150);
var m_call:String = Cents.make(1.5).show();
var m_sum:Cents = (1.5 : Cents) + 2.5;
var m_text:String = (1.5 : Cents).show();
var m_std:String = Std.string(Cents.unit);
var m_over:Ov = 1.5;
var m_dyn:Dynamic = (1.5 : Cents);
var m_from:Array<Int> = new Few([1, 2]).list();
final f_cents:Cents = 1.5;
final f_ncents:Null<Cents> = 1.5;
final f_few:Few<Cents> = [1.5, 2.5];
final f_fewc:Fc = [1.5, 2.5];
final f_fmap:Mc = (["k" => 1.5] : Map<String, Cents>);
final f_fstr:Sc = {x: 1.5};
final f_ffun:Fn = v -> v.show();
final f_tcents:TCents = 1.5;
final f_tlist:TList = [1.5, 2.5];
final f_list:Array<Cents> = [1.5, 2.5];
final f_map:Map<String, Cents> = ["k" => 1.5];
final f_str:{x:Cents} = {x: 1.5};
final f_fun:Cents->String = v -> v.show();
final f_box:Box<Cents> = new Box<Cents>(1.5);
final f_opt:Opt<Cents> = Some(1.5);
final f_lists:Array<Few<Cents>> = [[1.5], [2.5]];
final f_kind:Kind = Kind.Two;
final f_kinds:Array<Kind> = [One, Two];
final f_made:Cents = Cents.make(1.5);
final f_ctor:Cents = new Cents(150);
final f_call:String = Cents.make(1.5).show();
final f_sum:Cents = (1.5 : Cents) + 2.5;
final f_text:String = (1.5 : Cents).show();
final f_std:String = Std.string(Cents.unit);
final f_over:Ov = 1.5;
final f_dyn:Dynamic = (1.5 : Cents);
final f_from:Array<Int> = new Few([1, 2]).list();
enum abstract Kind(Int) { var One = 1; var Two = 2; public static var first:Kind = One; public function name():String return this == 1 ? "one" : "two"; }
typedef TCents = Cents;
typedef TList = Array<Cents>;
enum Opt<T> { Some(v:T); None; }
class Box<T> { public var v:T; public function new(v:T) this.v = v; }
abstract Few<T>(Array<T>) from Array<T> { public inline function new(l:Array<T>) this = l; public function at(i:Int):T return this[i]; public function list():Array<T> return this; }
@:arrayAccess @:forward abstract Fc(Array<Cents>) from Array<Cents> {}
abstract Mc(Map<String, Cents>) from Map<String, Cents> { public function at(k:String):Cents return this[k]; }
@:forward abstract Sc({x:Cents}) from {x:Cents} {}
abstract Fn(Cents->String) from Cents->String { public function go(v:Cents):String return this(v); }
@:forward abstract Ov(Cents) from Cents { @:from static function ofFloat(v:Float):Ov return Cents.make(v); public function twice():Cents return this + this; }
abstract Cents(Int) {
	public static var unit:Cents = 1.0;
	public inline function new(v:Int) this = v;
	@:from public static function make(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
