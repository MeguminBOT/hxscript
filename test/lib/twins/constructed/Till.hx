package twins.constructed;

import haxe.Constraints.Constructible;

/** Functions and classes that make values of what is given for their type parameters. */
class Till {
	public var n:Int = 3;

	public function new() {}

	@:generic public static function of<A:Constructible<String->Void>>(a:A):A { var c = new A("foo"); return c; }
	@:generic public static function none<A:Constructible<()->Void>>():A return new A();
	@:generic public static function listed<A:Constructible<()->Void>>(n:Int):Array<A> return [for (i in 0...n) new A()];
	@:generic public static function pushed<A:Constructible<String->Void>, B:Array<A>>(a:A, b:B):B { b.push(new A("foo")); return b; }
	#if cpp
	@:generic public static function handOn<A:Constructible<()->Void>>(a:A):A return other(a);
	#end
	@:generic public static function other<B:Constructible<()->Void>>(b:B):B return new B();
	@:generic public static function chain<S, T:Constructible<Int->?String->Void>>(s:S, t:T):String { var o = new T(3); return Std.string(s) + o; }
	@:generic public static function inLocal<A:Constructible<()->Void>>(a:A):A { function make():A return new A(); return make(); }
	@:generic public static function inner<A:Constructible<String->Void>>(list:Array<A>):A return new A("list" + list.length);
	@:generic public static function answered<A:Constructible<String->Void>>(f:()->A):A return new A(Std.string(f()));
	@:generic public static function twoOf<A:Constructible<()->Void>, B:Constructible<String->Void>>(a:A, b:B):String return new A() + "+" + new B("b");
	@:generic public static function late<A:Constructible<()->Void>>(a:A):()->A return () -> new A();
	@:generic public static function each<A:Constructible<()->Void>>(list:Array<A>):Array<A> return list.map(_ -> new A());
	@:generic public static function nested<A:Constructible<()->Void>>(list:Array<Array<A>>):A return new A();
	@:generic public static function rest<A:Constructible<()->Void>>(...list:A):String return new A() + "" + list.length;
	@:generic public static function mapped<K, A:Constructible<()->Void>>(m:Map<String, A>, k:K):String return new A() + "" + k;
	@:generic public static function shaped<A:Constructible<()->Void>>(o:{a:A}):A return new A();
	@:generic public static function nullable<A:Constructible<()->Void>>(?a:A):A return a == null ? new A() : a;
	@:generic public function member<A:Constructible<String->Void>>(a:A, ?b:Int = 2):A return new A("m" + n + b);
}

class Foo {
	public var n:Int;
	public function new() n = 7;
	public function toString():String return 'Foo$n';
}

class Sub extends Foo {
	public function new() { super(); n = 8; }
}

class Bar {
	public var s:String;
	public function new(s:String) this.s = "bar " + s;
	public function toString():String return s;
}

class Baz extends Bar {
	public function new(s:String) super("baz " + s);
}

class Two {
	public var a:Int;
	public var b:String;
	public function new(a:Int, ?b:String) { this.a = a; this.b = b; }
	public function toString():String return a + "/" + b;
}

class Item {
	public function new() {}
	public function toString():String return "Item";
}

class Thing {
	public function new() {}
	public function toString():String return "Thing";
}

@:generic class Deep<T:Constructible<()->Void>> {
	public var held:T;
	public function new() held = new T();
	public function again():T { var o = new T(); return o; }
	public function many(n:Int):Array<T> return [for (i in 0...n) new T()];
	public function late():()->T return () -> new T();
}

@:generic class Under<T:Constructible<()->Void>> extends Deep<T> {
	public var own:T;
	public function new() { super(); own = new T(); }
	override public function again():T return super.again();
}

@:generic class Mid<A:Constructible<()->Void>, B:Constructible<()->Void>> extends Deep<B> {
	public var first:A;
	public function new() { super(); first = new A(); }
	public function both():String return new A() + "/" + again();
}

class Low extends Mid<Item, Thing> {
	public var more:Int = 4;
	public function new() { super(); more++; }
}

class Fixed extends Deep<Item> {
	public function new() super();
}

@:generic class Keep<K:Constructible<String->Void>, V:Constructible<()->Void>> {
	public var k:K;
	public var v:V;
	public var name:String = "keep";
	public function new(s:String) { k = new K(s); v = new V(); }
	public function other(s:String):K return new K(s);
}

@:generic class Pair<A:Constructible<()->Void>, B:Constructible<()->Void>> {
	public function new() {}
	public function text():String return new A() + "+" + new B();
}

@:generic class Holding<T:Constructible<()->Void>> {
	public var inner:Deep<T>;
	public function new() inner = new Deep<T>();
}

@:generic class Firsts<T:Constructible<()->Void>> {
	public var a:T = new T();
	public var list:Array<T> = [new T(), new T()];
	public function new() {}
}

@:generic class Told<T:Constructible<()->Void>> {
	public var a:T;
	public var b:T;
	public function new(a:T) { this.a = a; b = new T(); }
}

@:generic class ToldBy<K:Constructible<()->Void>, V> {
	public var k:K;
	public var got:V;
	public function new(list:Array<K>, f:K->V) { k = new K(); got = f(k); }
}

typedef Of = Firsts<Item>;
typedef Swap = Pair<Thing, Item>;
typedef Twice = Swap;

@:generic class Size<@:const N:Int, @:const S:String> {
	public var n:Int = N;
	public function new() {}
	public function text():String return S + N;
	public function sum(by:Int):Int { var all = 0; for (i in 0...N) all += by; return all; }
	public function isBig():Bool return N > 10;
	public function half():Float return N / 2;
	public function at(i:Int):String return switch (i) { case 0: S; case _ if (i == N): "last"; case _: "none"; }
	public function closed():()->Int return () -> N + 1;
}

class Wide extends Size<6, "wide"> {
	public function new() super();
	public function twice():Int return n * 2;
}

class Three extends Size<3, "three"> {}

@:generic class Rows<@:const N:Int> {
	public function new() {}
	public function size():Int return N;
}

@:generic class Named<@:const S:String> {
	public var at:String = S;
	public function new() {}
	public function text():String return "<" + S + ">";
}
