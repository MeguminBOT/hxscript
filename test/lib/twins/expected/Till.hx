package twins.expected;

/** What a value has to become in the places its type is known from. */
class Till {
	public var one:Cents = 1;
	public var maybe:Null<Cents> = null;
	public var list:Array<Cents> = [];
	public var named:Map<String, Cents> = new Map();
	public var pair:{first:Cents, second:Cents} = {first: 1, second: 2};
	public var deep:Array<Array<Cents>> = [];
	public var kind:Kind = Off;
	public var kinds:Array<Kind> = [];
	public var spot:Spot = null;
	public var spots:Array<Spot> = [];
	public var byName:Map<String, Spot> = new Map();
	public var num:Float = 0;
	public var nums:Array<Float> = [];
	public var change:Cents->Cents = null;
	public var level:Level = LOW;
	public var levels:Array<Level> = [];
	public function new(?c:Cents, ?s:Spot, ?k:Kind, ?l:Array<Cents>) { if (c != null) one = c; if (s != null) spot = s; if (k != null) kind = k; if (l != null) list = l; }
	public function put(c:Cents):String return c.show();
	public function puts(c:Array<Cents>):String return [for (v in c) v.show()].join("|");
	public function tell(k:Kind):String return switch (k) { case Off: "off"; case On(c): "on" + c.show(); case Many(l): "many" + [for (v in l) v.show()].join("&"); case At(s): "at" + s.text(); };
	public function where(s:Spot):String return s.text();
	public function wheres(s:Array<Spot>):String return [for (v in s) v.text()].join("|");
	public function high(l:Level):String return l == HIGH ? "high" : "low";
	public static function half(v:Float):Float return v / 2;
	public static function halves(l:Array<Float>):Float { var n = 0.0; for (v in l) n += v / 2; return n; }
	public static function last(...c:Cents):String return c[c.length - 1].show();
}
enum Kind { Off; On(c:Cents); Many(l:Array<Cents>); At(s:Spot); }
enum abstract Level(Int) { var LOW = 1; var HIGH = 2; }
@:structInit class Spot { public var x:Int; public var c:Cents = 5; public function text():String return x + "/" + c.show(); }
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from static function ofFloat(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
