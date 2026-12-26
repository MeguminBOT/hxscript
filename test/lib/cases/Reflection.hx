package cases;

import Corpus.Check;

/** `Reflect`, `Type` and metadata on what a script declares. */
class Reflection {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 */
	public static function run(check:Check):Void {
		check('fields of an object',
			'var f = Reflect.fields({b: 1, a: 2}); f.sort(Reflect.compare); return f.join(",");', 'a,b');
		check('field get set has delete',
			'var o:Dynamic = {a: 1}; Reflect.setField(o, "b", 2); var h = Reflect.hasField(o, "b"); var d = Reflect.deleteField(o, "a"); return [h, d, Reflect.hasField(o, "a"), Reflect.field(o, "b"), Reflect.field(o, "zz") == null].join(",");',
			'true,true,false,2,true');
		check('field of an instance',
			'var c = new C(); Reflect.setField(c, "n", 5); return Reflect.field(c, "n") + Reflect.callMethod(c, Reflect.field(c, "f"), [2]);',
			'15', '',
			'class C { public var n = 1; public function new() {} public function f(k:Int):Int return n * k; }');
		check('field of a class', 'return Reflect.field(C, "n") + Reflect.callMethod(C, Reflect.field(C, "f"), []);',
			'7', '', 'class C { public static var n = 3; public static function f():Int return 4; }');
		check('kinds of values',
			'return [Reflect.isFunction(function() {}), Reflect.isObject({}), Reflect.isObject(3), Reflect.isEnumValue(A), Reflect.isObject("s")].join(",");',
			'true,true,false,true,true', '', 'enum E { A; }');
		check('compare',
			'return [Reflect.compare(1, 2) < 0, Reflect.compare("b", "a") > 0].join(",") + Reflect.compare(3, 3);',
			'true,true0');
		check('class name and super class',
			'return Type.getClassName(B) + "," + Type.getClassName(Type.getSuperClass(B)) + "," + (Type.getSuperClass(A) == null);',
			'world.B,world.A,true', '', '
			class A { public function new() {} }
			class B extends A {}
		');
		check('instance fields', 'var f = Type.getInstanceFields(B); f.sort(Reflect.compare); return f.join(",");',
			'a,b,m', '', '
			class A { public var a:Int; public function new() {} public function m():Void {} }
			class B extends A { public var b:Int; }
		');
		check('class fields', 'var f = Type.getClassFields(A); f.sort(Reflect.compare); return f.join(",");', 'a,m',
			'', 'class A { public static var a = 1; public static function m():Void {} public var no:Int; }');
		check('resolve a class',
			'var k = Type.resolveClass("world.C"); return (k == C) + "," + (Type.resolveClass("world.Nope") == null);',
			'true,true', '', 'class C { public function new() {} }');
		check('resolve an enum',
			'var e = Type.resolveEnum("world.E"); return Type.getEnumName(e) + Type.getEnumConstructs(e).length;',
			'world.E2', '', 'enum E { A; B; }');
		check('create an instance', 'var c = Type.createInstance(C, [3, "x"]); return c.s + c.n;', 'x3', '',
			'class C { public var n:Int; public var s:String; public function new(n:Int, s:String) { this.n = n; this.s = s; } }');
		check('create an empty instance', 'var c = Type.createEmptyInstance(C); return c.f() + "," + (c.l == null);',
			'6,true', '',
			'class C { public var l:Array<Int>; public function new() { l = []; } public function f():Int return 6; }');
		check('typeof values',
			'function k(v:Dynamic):String return switch (Type.typeof(v)) { case TNull: "n"; case TInt: "i"; case TFloat: "f"; case TBool: "b"; case TObject: "o"; case TFunction: "u"; case TClass(c): "c " + Type.getClassName(c); case TEnum(e): "e " + Type.getEnumName(e); case TUnknown: "?"; }; return [k(null), k(1), k(1.5), k(true), k({}), k(function() {}), k("s"), k([1]), k(A), k(new C())].join(",");',
			'n,i,f,b,o,u,c String,c Array,e world.E,c world.C', '', '
			enum E { A; }
			class C { public function new() {} }
		');
		check('enum parameters by reflection',
			'var e = B(3, "x"); return Type.enumIndex(e) + Type.enumConstructor(e) + Type.enumParameters(e).join("");',
			'1B3x', '', 'enum E { A; B(n:Int, s:String); }');
		check('enum of a value', 'return Type.getEnumName(Type.getEnum(A));', 'world.E', '', 'enum E { A; }');
		check('is a class of something',
			'return [Std.isOfType("s", String), Std.isOfType([1], Array), Std.isOfType(3, Int), Std.isOfType(3.5, Int), Std.isOfType(null, String), Std.isOfType(new C(), C)].join(",");',
			'true,true,true,false,false,true', '', 'class C { public function new() {} }');
		check('metadata at runtime',
			'var m = haxe.rtti.Meta.getType(C); var f = haxe.rtti.Meta.getFields(C); return m.tag[0] + f.a.hot.length;',
			'x2', '', '@tag("x") class C { @hot(1, 2) public var a:Int; public function new() {} }');
	}
}
