package unit;

/** The class Haxe's own tests extend, for scripts: the same functions, answered by `Verdict` in the host. */
class Test {
	public function new() {}

	function eq<T>(v:T, v2:T, ?pos:haxe.PosInfos) {
		Verdict.same(v, v2, pos);
	}

	function feq(v:Float, v2:Float, ?pos:haxe.PosInfos) {
		Verdict.near(v, v2, pos);
	}

	function aeq<T>(expected:Array<T>, actual:Array<T>, ?pos:haxe.PosInfos) {
		Verdict.alike(actual, expected, pos);
	}

	function t(v, ?pos:haxe.PosInfos) {
		Verdict.same(v, true, pos);
	}

	function f(v, ?pos:haxe.PosInfos) {
		Verdict.same(v, false, pos);
	}

	function assert(?message:String, ?pos:haxe.PosInfos) {
		Verdict.failed(message, pos);
	}

	function exc(f:() -> Void, ?pos:haxe.PosInfos) {
		Verdict.raises(f, pos);
	}

	function unspec(f:() -> Void, ?pos) {
		try {
			f();
		} catch (e:Dynamic) {}
		noAssert();
	}

	function allow<T>(v:T, values:Array<T>, ?pos) {
		Verdict.oneOf(v, values, pos);
	}

	function noAssert(?pos:haxe.PosInfos) {
		t(true, pos);
	}

	function hf(c:Class<Dynamic>, n:String, ?pos:haxe.PosInfos) {
		t(Lambda.has(Type.getInstanceFields(c), n), pos);
	}

	function nhf(c:Class<Dynamic>, n:String, ?pos:haxe.PosInfos) {
		f(Lambda.has(Type.getInstanceFields(c), n), pos);
	}

	function hsf(c:Class<Dynamic>, n:String, ?pos:haxe.PosInfos) {
		t(Lambda.has(Type.getClassFields(c), n), pos);
	}

	function nhsf(c:Class<Dynamic>, n:String, ?pos:haxe.PosInfos) {
		f(Lambda.has(Type.getClassFields(c), n), pos);
	}
}
