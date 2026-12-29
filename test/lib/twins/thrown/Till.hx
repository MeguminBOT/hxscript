package twins.thrown;

/** What throws, and types to throw. */
class Till {
	public static function fail(v:Dynamic):Dynamic throw v;
	public static function text(v:Dynamic):String {
		if (v is Err) return "Err" + (cast v : Err).n;
		if (v is haxe.Exception) return Type.getClassName(Type.getClass(v)).split(".").pop() + ":" + (cast v : haxe.Exception).message;
		return Std.string(v);
	}
	public var got(get, never):Int;
	function get_got():Int throw "getter";
	public var put(default, set):Int = 1;
	function set_put(v:Int):Int { if (v > 5) throw new Err(v); return put = v; }
	public function new(?v:Dynamic) if (v != null) throw v;
	public function method(v:Dynamic):Int { if (v != null) throw v; return 1; }
	public function each(l:Array<Int>, f:Int->Void):Int { var n = 0; for (i in l) { f(i); n++; } return n; }
	public static function rethrow(f:()->Void):String { try f() catch (e:Dynamic) throw e; return "none"; }
	public static function wrap(f:()->Void):String { try { f(); return "fine"; } catch (e:String) return "S" + e; }
	public static function last(f:()->Void):String { var s = ""; try { f(); s += "a"; } catch (e:Err) { s += "b" + e.n; } catch (e:haxe.Exception) { s += "c" + e.message; } return s; }
}
enum Kind { Blue; Mix(n:Int); }
interface Bad { public var n:Int; }
class Err implements Bad { public var n:Int; public function new(n:Int) this.n = n; public function toString():String return "Err" + n; }
class Sub extends Err { public function new(n:Int) super(n + 1); }
class MyEx extends haxe.Exception { public var code:Int; public function new(m:String, code:Int) { super(m); this.code = code; } }
