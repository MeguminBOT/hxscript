package cases;

import Corpus.Check;

/** Script classes: fields, constructors, inheritance and interfaces. */
class Classes {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('fields with initial values', 'var c = new C(); return c.a + c.b + c.l.length;', '5', '',
			'class C { public var a = 1; public var b:Int = 2; public var l = [1, 2]; public function new() {} }');
		check('initial values are per object',
			'var x = new C(); var y = new C(); x.l.push(1); return x.l.length * 10 + y.l.length;', '10', '',
			'class C { public var l:Array<Int> = []; public function new() {} }');
		check('unset fields', 'var c = new C(); return [c.s == null, c.l == null].join(",");', 'true,true', '',
			'class C { public var s:String; public var l:Array<Int>; public function new() {} }');
		check('unset number and flag fields', 'var c = new C(); return c.n + "," + c.f + "," + c.b;', '0,0,false', '',
			'class C { public var n:Int; public var f:Float; public var b:Bool; public function new() {} }');
		check('constructor with arguments', 'return new C(3, "x").show();', 'x3', '', '
			class C { var n:Int; var s:String; public function new(n:Int, ?s:String = "d") { this.n = n; this.s = s; } public function show():String return s + n; }
		');
		check('super constructor and method', 'return new B(2).show();', 'BA20', '', '
			class A { var n:Int; public function new(n:Int) this.n = n; public function show():String return "A" + n; }
			class B extends A { public function new(n:Int) { super(n * 10); } override public function show():String return "B" + super.show(); }
		');
		check('three levels', 'return new C().f() + ":" + new B().f();', 'abc:ab', '', '
			class A { public function new() {} public function f():String return "a"; }
			class B extends A { override function f():String return super.f() + "b"; }
			class C extends B { override function f():String return super.f() + "c"; }
		');
		check('inherited constructor', 'return new B(4).n;', '4', '', '
			class A { public var n:Int; public function new(n:Int) this.n = n; }
			class B extends A {}
		');
		check('base calls the override', 'return new B().run();', 'b!', '', '
			class A { public function new() {} public function run():String return name() + "!"; function name():String return "a"; }
			class B extends A { override function name():String return "b"; }
		');
		check('base constructor calls the override', 'return new B().log;', 'b', '', '
			class A { public var log = ""; public function new() { log += name(); } function name():String return "a"; }
			class B extends A { override function name():String return "b"; }
		');
		check('field initial values run before the super call', 'return new B().seen;', '7', '', '
			class A { public var seen = 0; public function new() { seen = peek(); } function peek():Int return -1; }
			class B extends A { var v = 7; override function peek():Int return v; }
		');
		check('code before the super call', 'return new B(3).n;', '8', '', '
			class A { public var n:Int; public function new(n:Int) this.n = n; }
			class B extends A { public function new(k:Int) { var t = k * 2; t++; super(t); n++; } }
		');
		check('statics', 'C.n = 4; C.n++; C.add(3); return C.n;', '8', '',
			'class C { public static var n:Int = 0; public static function add(v:Int):Void n += v; }');
		check('static initial values in order', 'return C.b + C.a;', '22', '',
			'class C { public static var a = 2; public static var b = a * 10; }');
		check('static read by an instance', 'new C(); new C(); return C.count;', '2', '',
			'class C { public static var count = 0; public function new() count++; }');
		check('static of a base from the subclass by name', 'A.n = 3; return B.read();', '3', '', '
			class A { public static var n = 0; }
			class B extends A { public static function read():Int return A.n; }
		');
		check('private member used inside', 'return new C().run();', '8', '',
			'class C { private var n = 4; public function new() {} private function dbl():Int return n * 2; public function run():Int return dbl(); }');
		check('final fields', 'return new C(4).n + C.K;', '14', '',
			'class C { public final n:Int; public static final K = 10; public function new(n:Int) this.n = n; }');
		check('this passed on', 'var l = []; new C(l); return l[0].n;', '6', '',
			'class C { public var n = 6; public function new(l:Array<C>) l.push(this); }');
		check('method chaining', 'return new B().add(1).add(2).n;', '3', '',
			'class B { public var n = 0; public function new() {} public function add(v:Int):B { n += v; return this; } }');
		check('same name for an argument and a field', 'var c = new C(); c.set(5); return c.n;', '5', '',
			'class C { public var n = 1; public function new() {} public function set(n:Int):Void { this.n = n; n = 9; } }');
		check('local hides a field', 'return new C().f();', '51', '',
			'class C { var n = 1; public function new() {} public function f():Int { var n = 5; return n * 10 + this.n; } }');
		check('class without a constructor has statics', 'return U.f(2);', '3', '',
			'class U { public static function f(n:Int):Int return n + 1; }');
		check('instance of a base type',
			'var a:A = new B(); return (a is B) + "," + (a is A) + "," + Std.isOfType(a, B) + "," + (new A() is B);',
			'true,true,true,false', '', '
			class A { public function new() {} }
			class B extends A {}
		');
		check('downcast',
			'var a:A = new B(); var b = Std.downcast(a, B); return b.k + "," + (Std.downcast(new A(), B) == null);',
			'3,true', '', '
			class A { public function new() {} }
			class B extends A { public var k = 3; }
		');
		check('safe cast',
			'var a:Dynamic = new B(); var r = cast(a, B).k; var t = try { cast(new A(), B); "no"; } catch (e:Dynamic) "threw"; return r + t;',
			'3threw', '', '
			class A { public function new() {} }
			class B extends A { public var k = 3; }
		');
		check('interface', 'var s:Shape = new Sq(3); return s.area() + (s is Shape ? 1 : 0);', '10', '', '
			interface Shape { function area():Int; }
			class Sq implements Shape { var n:Int; public function new(n:Int) this.n = n; public function area():Int return n * n; }
		');
		check('interface with a property', 'var h:Has = new C(); h.v = 5; return h.v;', '10', '', '
			interface Has { var v(get, set):Int; }
			class C implements Has { var k = 0; public var v(get, set):Int; public function new() {} function get_v():Int return k * 2; function set_v(n:Int):Int return k = n; }
		');
		check('interface that extends another',
			'var c:Dynamic = new C(); return [c is I1, c is I2].join(",") + (c : I2).a() + (c : I2).b();',
			'true,true12', '', '
			interface I1 { function a():Int; }
			interface I2 extends I1 { function b():Int; }
			class C implements I2 { public function new() {} public function a():Int return 1; public function b():Int return 2; }
		');
		check('two interfaces', 'var c = new C(); var x:X = c; var y:Y = c; return x.x() + y.y();', '11', '', '
			interface X { function x():Int; }
			interface Y { function y():Int; }
			class C implements X implements Y { public function new() {} public function x():Int return 1; public function y():Int return 10; }
		');
		check('abstract class', 'return new B().run();', '42', '', '
			abstract class A { public function new() {} abstract function v():Int; public function run():Int return v() * 2; }
			class B extends A { function v():Int return 21; }
		');
		check('generic class', 'var b = new Box<Int>(3); b.set(b.get() + 1); return b.get();', '4', '',
			'class Box<T> { var v:T; public function new(v:T) this.v = v; public function get():T return v; public function set(n:T):Void v = n; }');
		check('generic class with a constraint', 'return new Top<Named>([new Named("a"), new Named("b")]).last();',
			'b', '', '
			class Named { public var name:String; public function new(n:String) name = n; }
			class Top<T:Named> { var l:Array<T>; public function new(l:Array<T>) this.l = l; public function last():String return l[l.length - 1].name; }
		');
		check('generic subclass of a generic base', 'return new S().add("a").add("b").all.join("");', 'ab', '', '
			class L<T> { public var all:Array<T> = []; public function new() {} public function add(v:T):L<T> { all.push(v); return this; } }
			class S extends L<String> {}
		');
		check('objects that refer to each other',
			'var a = new N("a"); var b = new N("b"); a.next = b; b.next = a; return a.next.next.name;', 'a', '',
			'class N { public var name:String; public var next:N; public function new(n:String) name = n; }');
		check('linked list',
			'var h:N = null; for (i in 0...4) h = new N(i, h); var s = ""; while (h != null) { s += h.v; h = h.next; } return s;',
			'3210', '',
			'class N { public var v:Int; public var next:N; public function new(v:Int, next:N) { this.v = v; this.next = next; } }');
		check('operator methods through inheritance chain',
			'var l:Array<A> = [new A(), new B(), new C()]; return [for (x in l) x.id()].join("");', '122', '', '
			class A { public function new() {} public function id():Int return 1; }
			class B extends A { override public function id():Int return 2; }
			class C extends B {}
		');
		check('super call with a different method', 'return new B().g();', '12', '', '
			class A { public function new() {} public function f():Int return 1; }
			class B extends A { override public function f():Int return 2; public function g():Int return super.f() * 10 + f(); }
		');
		check('method with the name of a keyword like thing', 'return new C().get() + new C().set();', '3', '',
			'class C { public function new() {} public function get():Int return 1; public function set():Int return 2; }');
		check('static and instance with other names', 'return C.make(4).n;', '5', '',
			'class C { public var n:Int; function new(n:Int) this.n = n; public static function make(n:Int):C return new C(n + 1); }');
		check('class name of an object', 'return Type.getClassName(Type.getClass(new C()));', 'world.C', '',
			'class C { public function new() {} }');
		check('class held in a variable', 'var k:Class<C> = C; var c = Type.createInstance(k, [5]); return c.n;', '5',
			'', 'class C { public var n:Int; public function new(n:Int) this.n = n; }');
		check('static through a class held in a variable', 'var k:Dynamic = C; return k.n + k.f();', '7', '',
			'class C { public static var n = 3; public static function f():Int return 4; }');
		check('toString used by trace and text', 'var c = new C(); return "<" + c + ">" + \'$$c\';', '<me>me', '',
			'class C { public function new() {} public function toString():String return "me"; }');
		check('final class', 'return new C().f();', '4', '',
			'final class C { public function new() {} public function f():Int return 4; }');
		check('final method', 'return new B().f() + B.g();', '7', '', '
			class A { public function new() {} public final function f():Int return 4; }
			class B extends A { public static function g():Int return 3; }
		');
		check('property of the class above through super', 'return new B().both();', '10,22', '', '
			class A { public var store:Int = 5; public var v(get, set):Int; public function new() {} function get_v():Int return store * 2; function set_v(n:Int):Int return store = n + 1; }
			class B extends A { override function get_v():Int return 0; override function set_v(n:Int):Int return n; public function both():String { var first = super.v; super.v = 10; return first + "," + super.v; } }
		');
	}
}
