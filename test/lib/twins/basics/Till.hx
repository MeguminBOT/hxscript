package twins.basics;

/** Every basic type in every kind of place. */
class Till {
	public static var si:Int = 5;
	public var i:Int = 5;
	public var li:Array<Int> = [5, 5];
	public var mi:Map<String, Int> = ["a" => 5];
	public var gi(get, set):Int;
	var underi:Int = 5;
	function get_gi():Int return underi;
	function set_gi(v:Int):Int { underi = v; count++; return v; }
	public var pi(default, set):Int = 5;
	function set_pi(v:Int):Int { count++; return pi = v; }
	public static var qi(get, set):Int;
	static var belowi:Int = 5;
	static function get_qi():Int return belowi;
	static function set_qi(v:Int):Int return belowi = v;
	public var hi:Gen<Int> = new Gen<Int>(5);
	public static var sf:Float = 1.5;
	public var f:Float = 1.5;
	public var lf:Array<Float> = [1.5, 1.5];
	public var mf:Map<String, Float> = ["a" => 1.5];
	public var gf(get, set):Float;
	var underf:Float = 1.5;
	function get_gf():Float return underf;
	function set_gf(v:Float):Float { underf = v; count++; return v; }
	public var pf(default, set):Float = 1.5;
	function set_pf(v:Float):Float { count++; return pf = v; }
	public static var qf(get, set):Float;
	static var belowf:Float = 1.5;
	static function get_qf():Float return belowf;
	static function set_qf(v:Float):Float return belowf = v;
	public var hf:Gen<Float> = new Gen<Float>(1.5);
	public static var ss:String = "s";
	public var s:String = "s";
	public var ls:Array<String> = ["s", "s"];
	public var ms:Map<String, String> = ["a" => "s"];
	public var gs(get, set):String;
	var unders:String = "s";
	function get_gs():String return unders;
	function set_gs(v:String):String { unders = v; count++; return v; }
	public var ps(default, set):String = "s";
	function set_ps(v:String):String { count++; return ps = v; }
	public static var qs(get, set):String;
	static var belows:String = "s";
	static function get_qs():String return belows;
	static function set_qs(v:String):String return belows = v;
	public var hs:Gen<String> = new Gen<String>("s");
	public static var sb:Bool = true;
	public var b:Bool = true;
	public var lb:Array<Bool> = [true, true];
	public var mb:Map<String, Bool> = ["a" => true];
	public var gb(get, set):Bool;
	var underb:Bool = true;
	function get_gb():Bool return underb;
	function set_gb(v:Bool):Bool { underb = v; count++; return v; }
	public var pb(default, set):Bool = true;
	function set_pb(v:Bool):Bool { count++; return pb = v; }
	public static var qb(get, set):Bool;
	static var belowb:Bool = true;
	static function get_qb():Bool return belowb;
	static function set_qb(v:Bool):Bool return belowb = v;
	public var hb:Gen<Bool> = new Gen<Bool>(true);
	public static var sn:Null<Int> = 4;
	public var n:Null<Int> = 4;
	public var ln:Array<Null<Int>> = [4, 4];
	public var mn:Map<String, Null<Int>> = ["a" => 4];
	public var gn(get, set):Null<Int>;
	var undern:Null<Int> = 4;
	function get_gn():Null<Int> return undern;
	function set_gn(v:Null<Int>):Null<Int> { undern = v; count++; return v; }
	public var pn(default, set):Null<Int> = 4;
	function set_pn(v:Null<Int>):Null<Int> { count++; return pn = v; }
	public static var qn(get, set):Null<Int>;
	static var belown:Null<Int> = 4;
	static function get_qn():Null<Int> return belown;
	static function set_qn(v:Null<Int>):Null<Int> return belown = v;
	public var hn:Gen<Null<Int>> = new Gen<Null<Int>>(4);
	public static var sd:Dynamic = 5;
	public var d:Dynamic = 5;
	public var ld:Array<Dynamic> = [5, 5];
	public var md:Map<String, Dynamic> = ["a" => 5];
	public var gd(get, set):Dynamic;
	var underd:Dynamic = 5;
	function get_gd():Dynamic return underd;
	function set_gd(v:Dynamic):Dynamic { underd = v; count++; return v; }
	public var pd(default, set):Dynamic = 5;
	function set_pd(v:Dynamic):Dynamic { count++; return pd = v; }
	public static var qd(get, set):Dynamic;
	static var belowd:Dynamic = 5;
	static function get_qd():Dynamic return belowd;
	static function set_qd(v:Dynamic):Dynamic return belowd = v;
	public var hd:Gen<Dynamic> = new Gen<Dynamic>(5);
	public var o:{i:Int, f:Float, s:String, b:Bool, n:Null<Int>, d:Dynamic} = {i: 5, f: 1.5, s: "s", b: true, n: 4, d: 5};
	public var u = 5;
	public var w = 1.5;
	public var count:Int = 0;
	public function at():Int { count++; return 1; }
	public function me():Till { count++; return this; }
	public function new() {}
	@:aside public static function reset():Void { si = 5; sf = 1.5; ss = "s"; sb = true; sn = 4; sd = 5; belowi = 5; belowf = 1.5; belows = "s"; belowb = true; belown = 4; belowd = 5; }
}
class Gen<T> { public var v:T; public function new(v:T) this.v = v; }
