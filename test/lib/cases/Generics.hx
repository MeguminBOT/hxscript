package cases;

import Corpus.Check;

/** Type parameters and their constraints. */
class Generics {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('type parameter on a method', 'return new M().pick([1, 2], 1) + new M().pick(["a", "b"], 0);', '2a', '',
			'class M { public function new() {} public function pick<T>(a:Array<T>, i:Int):T return a[i]; }');
		check('two type parameters', 'return new P<Int, String>(1, "a").swap().a;', 'a', '', '
			class P<A, B> { public var a:A; public var b:B; public function new(a:A, b:B) { this.a = a; this.b = b; } public function swap():P<B, A> return new P(b, a); }
		');
		check('generic interface', 'var s:Store<Int> = new Mem(); s.put(4); return s.get();', '4', '', '
			interface Store<T> { function put(v:T):Void; function get():T; }
			class Mem implements Store<Int> { var v:Int; public function new() {} public function put(v:Int):Void this.v = v; public function get():Int return v; }
		');
		check('constraint of a structure', 'return longest([[1], [1, 2]]).length;', '2',
			'static function longest<T:{var length(default, null):Int;}>(a:Array<T>):T { var b = a[0]; for (v in a) if (v.length > b.length) b = v; return b; }');
		check('constraint of two types', 'return f(new C());', '6',
			'static function f<T:I & {n:Int}>(v:T):Int return v.a() + v.n;', '
			interface I { function a():Int; }
			class C implements I { public var n = 5; public function new() {} public function a():Int return 1; }
		');
		check('generic build of a class', 'var b = new G<String>("x"); return b.v;', 'x', '',
			'@:generic class G<T> { public var v:T; public function new(v:T) this.v = v; }');
		check('default type parameter', 'var b = new D("x"); return b.v;', 'x', '',
			'class D<T = String> { public var v:T; public function new(v:T) this.v = v; }');
		check('generic static with a class argument', 'return make(C).n;', '9',
			'static function make<T>(k:Class<T>):T return Type.createInstance(k, []);',
			'class C { public var n = 9; public function new() {} }');
	}
}
