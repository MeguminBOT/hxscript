import Corpus.Check;

/**
 * The edges: where an integer stops being one, what reflection sees, constructs a back end is likeliest to
 * refuse, and members of the library and of the host only some builds keep.
 *
 * These began as readings nobody had an answer for. Each has one now, and is judged like every other case.
 */
class Frontier {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one.
	 * @param section Told the name of each part as it starts.
	 */
	public static function run(check:Check, ?section:String -> Void):Void {
		var at:String -> Void = section == null ? function(_:String):Void {} : section;

		at('numbers');
		wholeNumbers(check);
		at('reflection');
		reflection(check);
		at('refusals');
		refusals(check);
		at('host');
		hostReach(check);
		at('stdlib');
		library(check);
		at('syntax');
		language(check);
		at('shapes');
		shapes(check);
	}

	/** Where an integer stops being one, which each backend answers differently. */
	static function wholeNumbers(check:Check):Void {
		check('int overflow, typed local', 'var n:Int = 2147483647; return Std.string(n + 1);', '-2147483648');
		check('int overflow, dynamic local', 'var n:Dynamic = 2147483647; return Std.string(n + 1);', '-2147483648');
		check('int overflow, untyped local', 'var n = 2147483647; return Std.string(n + 1);', '-2147483648');
		check('int overflow through a field', 'return Std.string(big + 1);', '-2147483648', 'static var big:Int = 2147483647;');
		check('int underflow', 'var n:Int = -2147483648; return Std.string(n - 1);', '2147483647');
		check('int multiply overflow', 'var n:Int = 100000; return Std.string(n * n);', '1410065408');
		check('float to int truncation', 'return Std.string(Std.int(-3.7));', '-3');
		check('integer division stays float', 'return Std.string(7 / 2);', '3.5');
		check('modulo of negatives', 'return Std.string(-7 % 3);', '-1');
		check('shift past the width', 'var n:Int = 1; return Std.string(n << 33);', '2');
	}

	/** What reflection sees, which is where a compiled value's representation shows through. */
	static function reflection(check:Check):Void {
		check('bool through Reflect on a structure', 'var o = {b: true}; return Std.string(Reflect.field(o, "b"));', 'true');
		check('bool through Reflect on an instance', 'return Std.string(Reflect.field(new T(), "flag"));', 'true', 'public var flag:Bool = true; public function new() {}');
		check('bool field read directly', 'return Std.string(new T().flag);', 'true', 'public var flag:Bool = true; public function new() {}');
		check('bool with no annotation', 'return Std.string(new T().loose);', 'true', 'public var loose = true; public function new() {}');
		check('Type.getClassName of a scripted class', 'return Type.getClassName(Type.getClass(new T()));', 'world.T', 'public function new() {}');
		check('Reflect.fields of a structure', 'var o = {a: 1, b: 2}; var f = Reflect.fields(o); f.sort(function(x, y) return x < y ? -1 : 1); return f.join(",");', 'a,b');
		check('Reflect.hasField', 'var o = {a: 1}; return Std.string(Reflect.hasField(o, "a")) + "/" + Std.string(Reflect.hasField(o, "z"));', 'true/false');
		check('Reflect.callMethod on a scripted static', 'return Std.string(Reflect.callMethod(null, twice, [21]));', '42', 'static function twice(n:Int):Int return n * 2;');
		check('a typed array of a scripted class', 'var all:Array<T> = [new T(), new T()]; all[1].v = 5; return Std.string(all[0].v + all[1].v);', '7',
			'public var v:Int = 2; public function new() {}');
		check('a typed array holding a null', 'var all:Array<T> = [null]; return Std.string(all[0]);', 'null',
			'public var v:Int = 0; public function new() {}');
		check('Reflect.fields of a scripted instance',
			'var f = Reflect.fields(new T()); f.sort(function(x, y) return x < y ? -1 : 1); return f.join(",");', 'a,b',
			'public var a:Int = 1; public var b:String = "x"; public function new() {} public function m():Int return 2;');
		check('Std.string of a scripted instance', 'return Std.string(new T()).length > 0 ? "something" : "nothing";', 'something', 'public function new() {}');
		check('a scripted toString is what renders it', 'return Std.string(new T());', 'T(3)',
			'public var n:Int = 3; public function new() {} public function toString():String return "T(" + n + ")";');
		check('Std.string of an enum value', 'return Std.string(One);', 'One', null, 'enum E { One; Two(n:Int); }');
	}

	/** The constructs one backend or another is known to refuse. */
	static function refusals(check:Check):Void {
		check('inline type declaration', 'var v:{a:Int} = {a: 7}; return Std.string(v.a);', '7');
		check('local property accessor', 'var x(get, never):Int; function get_x() return 7; return Std.string(x);', '7');
		check('local property setter',
			'var x(default, set):Int = 1; var seen = 0; function set_x(n:Int) { seen = n * 2; return x = n; } x = 5; return Std.string(seen);', '10');
		check('local property both accessors',
			'var held = 3; var x(get, set):Int; function get_x() return held; function set_x(n:Int) return held = n; x = 8; return Std.string(x);', '8');
		check('local property compound assignment',
			'var held = 3; var x(get, set):Int; function get_x() return held; function set_x(n:Int) return held = n; x += 4; return Std.string(x);', '7');
		check('local property read is never', 'var x(never, default):Int; return Std.string(x);', 'threw This expression cannot be accessed for reading');
		check('local property write is never', 'var x(default, never):Int; x = 3; return Std.string(x);', 'threw This expression cannot be accessed for writing');
		check('local property accessor reads its own slot',
			'var x(get, never):Int = 5; function get_x() return x + 1; return Std.string(x);', '6');
		check('an argument shadowing a local property',
			'var x(get, never):Int; function get_x() return 7; function twice(x:Int) return x * 2; return Std.string(twice(4));', '8');
		check('a loop variable shadowing a local property',
			'var x(get, never):Int; function get_x() return 7; var n = 0; for (x in 1...4) n += x; return Std.string(n);', '6');
		check('a catch variable shadowing a local property',
			'var x(get, never):Int; function get_x() return 7; try { throw "boom"; } catch (x:String) { return x; } return "no";', 'boom');
		check('mixed array and map literal', 'var m = [1 => 2, 3]; return Std.string(m);', 'threw Invalid map key=>value expression');
		check('a property declared dynamic', 'return Std.string(v);', '7', 'public static var v(dynamic, never):Int; static function get_v() return 7;');
		check('a property declared null', 'return Std.string(new T().v);', '7', 'public var v(null, null):Int = 7; public function new() {}');
		check('a property declared null read through this', 'return Std.string(new T().mine());', '7',
			'public var v(null, null):Int = 7; public function new() {} public function mine():Int return v;');
		check('a property through Reflect.field', 'return Std.string(Reflect.field(new T(), "v"));', 'null',
			'public var v(get, never):Int; function get_v() return 7; public function new() {}');
		check('a get set property through Reflect.field', 'return Std.string(Reflect.field(new T(), "v"));', 'null',
			'public var v(get, set):Int; var held:Int = 3; function get_v() return held; function set_v(n:Int) return held = n; public function new() {}');
		check('a default null property through Reflect.field', 'return Std.string(Reflect.field(new T(), "v"));', '7',
			'public var v(default, null):Int = 7; public function new() {}');
		check('an isVar property through Reflect.field', 'return Std.string(Reflect.field(new T(), "v"));', '7',
			'@:isVar public var v(get, set):Int = 7; function get_v() return v; function set_v(n:Int) return v = n; public function new() {}');
		check('a property read inside its own class', 'return Std.string(new T().doubled());', '14',
			'public var v(get, never):Int; function get_v() return 7; public function doubled():Int return v * 2; public function new() {}');
		check('super as a value, not a call', 'return new Child().grab();', 'base', null,
			'class Base { public function new() {} public function speak():String return "base"; }\n'
			+ 'class Child extends Base { public function new() { super(); } '
			+ 'public function grab():String { var f = super.speak; return f(); } }');
		check('extends a host class', 'var v = new Sub(); return Std.string(v.doubled(4));', '15', null,
			'class Sub extends HostBase { public function new() { super(); } public function doubled(n:Int):Int return n * 2 + tell(); }');
		check('rest arguments', 'return Std.string(total(1, 2, 3));', '6', 'static function total(...rest:Int):Int { var n = 0; for (v in rest) n += v; return n; }');
		check('a static extension on an unknown receiver', 'var v:Dynamic = "ab"; return v.twice();', 'abab', null,
			'using Frontier.Ext;');
		check('a typed catch on a scripted class', 'try { throw new Boom(); } catch (e:Boom) { return "caught"; } return "no";', 'caught', null,
			'class Boom { public function new() {} }');
	}

	/** Reaching the host, which is where the two compilers differ most in mechanism. */
	static function hostReach(check:Check):Void {
		/*
			A host abstract with an `inline function new`, which is what every geometry type in a game
			framework is: `h3d.Vector`, `h3d.Matrix` and `h2d.col.Point` are all this shape, and between
			them they are what every position, transform and bounds test is written in.

			All of these pass interpreted, on all three interpreters. The constructor assigns to
			`this`, so it has nowhere to live as a method and Haxe emits it as a static `_new` on the
			implementation class, which is what the wrapper names and `AbstractTools` calls.

			Both compilers used to decline a module that constructs one, and no longer do. What was
			missing was never the construction: an abstract keeps everything it declares on that same
			implementation class, taking the value that would be `this` as a first argument, and asking
			the value itself for a member of that name finds nothing because the value is only whatever
			the abstract wraps. Both backends reach the implementation now, so a member declared on the
			abstract is a call to it and a member merely forwarded is left to the dispatch that already
			reached the boxed value.
		*/
		check('a host abstract constructed', 'var v = new HostVec(3, 4); return Std.string(v);', '3:4', null, 'import HostVec;');
		check('a host abstract property', 'var v = new HostVec(3, 4); return Std.string(v.length);', '5', null, 'import HostVec;');
		check('a host abstract field', 'var v = new HostVec(3, 4); return Std.string(v.x + v.y);', '7', null, 'import HostVec;');
		check('a host abstract operator', 'var v = new HostVec(2, 3); return Std.string(v * 2);', '4:6', null, 'import HostVec;');
		check('a host abstract in an array', 'var all = [new HostVec(1, 1), new HostVec(2, 2)]; return Std.string(all[1]);', '2:2', null,
			'import HostVec;');

		// An operator on a value bound as a parameter rather than declared as a local, which was put
		// down as a second gap behind the first and was not one: binding keeps the wrapper, so making
		// construction work made these work with it.
		check('an abstract operator on a parameter', 'return Std.string(twice(new HostVec(1, 2)));', '2:4',
			'static function twice(v:HostVec):HostVec { return v * 2; }', 'import HostVec;');
		check('an abstract method taking its own abstract', 'var a = new HostVec(1, 2); return Std.string(a.plus(a));', '2:4', null, 'import HostVec;');
		check('a field of an abstract bound as a parameter', 'return Std.string(first(new HostVec(3, 4)));', '3',
			'static function first(v:HostVec):Float { return v.x; }', 'import HostVec;');
		check('an abstract returned through a declared return type', 'return Std.string(make(2, 5));', '2:5',
			'static function make(x:Float, y:Float):HostVec { return new HostVec(x, y); }', 'import HostVec;');
		/*
			An own method called by bare name from inside a closure, which is what every event handler
			in an interface is: `hit.onClick = function(e) tapped();`. A lambda is emitted with no
			receiver, so a name that is a member of the class around it resolves to nothing and the
			module is refused. Written out because the sandbox's widgets template is refused for
			exactly this and it is the most ordinary line in it.
		*/
		check('an own method called from a closure', 'var t = new T(); var f = t.go(); f(); f(); return Std.string(t.count);', '2',
			'public var count:Int = 0;
public function new() {}
function bump():Void { count++; }
public function go():Dynamic { return function() { bump(); }; }');
		check('an own field read from a closure', 'var t = new T(); return Std.string(t.read()());', '7',
			'var held:Int = 7;
public function new() {}
public function read():Dynamic { return function() { return held; }; }');
		/*
			A host enum abstract's constructor, named three ways. The sandbox reads one of these as
			null on HashLink and the same constant written out in full as the constant, so what these
			separate is the naming rather than the type: bare after an import, through the type after
			an import, and through the type without one.
		*/
		/*
			An enum abstract's own accessor, read off a value. `HostAxes` declares `x` beside the constant
			`X`, which is `flixel.util.FlxAxes`'s shape and not a rare one.

			Compiled code used to read the wrapper by reflection and get null, and now runs the accessor
			where it lives. The interpreters used to throw on the line before it, since the annotation
			casts the value against the type it already is and that wrapped it a second time. Both are
			answered, and the shape is asserted in the corpus now; this stays as the reading that found
			them.
		*/
		check('an enum abstract accessor on a value', 'var a:HostAxes = HostAxes.XY; return Std.string(a.x);', 'true', null, 'import HostAxes;');

		check('an enum abstract constructor, bare', 'return Std.string(Add);', '1', null, 'import HostFlag;');
		check('an enum abstract constructor, through an import', 'return Std.string(HostFlag.Add);', '1', null, 'import HostFlag;');
		check('an enum abstract constructor, unimported', 'return Std.string(HostFlag.Add);', '1');
		/*
			The same table read a second way. An enum abstract's constant is not the only thing an
			import binds as a mirror rather than as a value: `import Pack.Type.field` binds one too,
			and so does every module-level field. These separate the two halves of what a backend has
			to do with one, because they are opposites: a constant may be taken once and kept, and a
			static something writes may not, and reading the mirror itself is wrong for both.
		*/
		check('a host static by bare name after a static import', 'return Std.string(step);', '3', null, 'import HostDial.step;');
		check('a host static written then read by bare name', 'HostDial.turns = 5; return Std.string(turns);', '5', null, 'import HostDial.turns;');
		check('a host static written then read qualified', 'HostDial.turns = 6; return Std.string(HostDial.turns);', '6');
		check('a host static read', 'return Std.string(Math.PI > 3);', 'true');
		check('a host static that changes', 'var a = Std.string(Date.now().getTime() > 0); return a;', 'true');
		check('a host method on a value', 'return "ab".toUpperCase();', 'AB');
		check('a host class constructed', 'var b = new StringBuf(); b.add("hi"); return b.toString();', 'hi');
		check('a host enum value', 'return Std.string(haxe.ds.Option.None);', 'None');
		/*
			The same enum named three shorter ways. The sandbox reads `BlendMode.Add` as null after
			importing it and the same constructor written out in full as the constructor, and
			`h2d.BlendMode` is an ordinary enum rather than the enum abstract it was first put down
			as, so what these ask about is a plain enum reached by a short name.
		*/
		check('a host enum through an import', 'return Std.string(Option.None);', 'None', null, 'import haxe.ds.Option;');
		check('a host enum constructor bare after an import', 'return Std.string(None);', 'None', null, 'import haxe.ds.Option;');
		check('a host enum constructor with arguments through an import', 'return Std.string(Option.Some(3));', 'Some(3)', null, 'import haxe.ds.Option;');
		check('a host enum matched', 'var o = haxe.ds.Option.Some(7); switch (o) { case Some(v): return Std.string(v); case None: return "none"; }', '7');
		check('an abstract Map through its alias', 'var m:Map<String, Int> = new Map(); m.set("a", 1); return Std.string(m.get("a"));', '1');
		check('Lambda over an array', 'return Std.string(Lambda.count([1, 2, 3]));', '3');
		check('haxe.Json round trip', 'return haxe.Json.stringify({a: 1});', '{"a":1}');
		check('StringTools through using', 'return StringTools.hex(255);', 'FF');
	}

	/** How far the standard library reaches from a script. */
	static function library(check:Check):Void {
		check('Math functions', 'return Std.string(Math.round(Math.abs(-3.6)));', '4');
		check('String.fromCharCode', 'return String.fromCharCode(65);', 'A');
		check('array sort with a closure', 'var a = [3, 1, 2]; a.sort(function(x, y) return x - y); return a.join(",");', '1,2,3');
		check('array filter and map', 'return [1, 2, 3, 4].filter(function(v) return v % 2 == 0).map(function(v) return v * 10).join(",");', '20,40');
		check('string split and join', 'return "a,b,c".split(",").join("-");', 'a-b-c');
		check('substring and indexOf', 'var s = "hello"; return s.substr(1, 3) + "/" + s.indexOf("l");', 'ell/2');
		check('an iterator by hand', 'var it = [1, 2, 3].iterator(); var n = 0; while (it.hasNext()) n += it.next(); return Std.string(n);', '6');
		check('a custom iterator', 'var n = 0; for (v in new Counter(3)) n += v; return Std.string(n);', '3', null,
			'class Counter { var at:Int = 0; var max:Int; public function new(max:Int) { this.max = max; } '
			+ 'public function hasNext():Bool return at < max; public function next():Int return at++; }');
		check('haxe.ds.StringMap directly', 'var m = new haxe.ds.StringMap(); m.set("k", 5); return Std.string(m.get("k"));', '5');
		check('Std.parseInt and parseFloat', 'return Std.string(Std.parseInt("42")) + "/" + Std.string(Std.parseFloat("1.5"));', '42/1.5');
	}

	/** Language features at the edge of what a tree-walking interpreter reaches. */
	static function language(check:Check):Void {
		check('a type parameter on a class', 'var b = new Box(7); return Std.string(b.get());', '7', null,
			'class Box<T> { var v:T; public function new(v:T) { this.v = v; } public function get():T return v; }');
		check('a type parameter on a method', 'return Std.string(pick(7));', '7', 'static function pick<T>(v:T):T return v;');
		check('an interface with a default method', 'return new Impl().name();', 'impl', null,
			'interface Named { public function name():String; }\n'
			+ 'class Impl implements Named { public function new() {} public function name():String return "impl"; }');
		check('an abstract over a class', 'var w = new Wrap(); return Std.string(w.n);', '7', null,
			'class Inner { public var n:Int = 7; public function new() {} }\n'
			+ 'abstract Wrap(Inner) { public function new() { this = new Inner(); } '
			+ 'public var n(get, never):Int; function get_n() return this.n; }');
		check('a static inline function', 'return Std.string(twice(21));', '42', 'static inline function twice(n:Int):Int return n * 2;');
		check('a final field written twice', 'var t = new T(); return Std.string(t.v);', '7', 'public final v:Int = 7; public function new() {}');
		check('an enum abstract declared in the script', 'return Std.string(Colour.Red);', 'red', null,
			'enum abstract Colour(String) { var Red = "red"; var Blue = "blue"; }');
		check('a recursive enum', 'var t = Node(Leaf, Leaf); return Std.string(depth(t));', '2', 'static function depth(t:Tree):Int { return switch (t) { case Leaf: 1; case Node(a, b): 1 + depth(a); } }',
			'enum Tree { Leaf; Node(a:Tree, b:Tree); }');
		check('a switch returning from every branch', 'var n = 2; switch (n) { case 1: return "a"; case 2: return "b"; default: return "c"; }', 'b');
		check('deeply nested closures', 'var a = function() return function() return function() return 7; return Std.string(a()()());', '7');
	}

	/** Shapes a real application produces that a small test rarely does. */
	static function shapes(check:Check):Void {
		check('a long if-else chain', 'var n = 7; if (n == 1) return "a"; else if (n == 2) return "b"; else if (n == 7) return "g"; else return "z";', 'g');
		check('a loop with two counters', 'var a = 0; var b = 0; for (i in 0...20) { a += i; if (i % 2 == 0) b += i; } return a + "/" + b;', '190/90');
		check('a method chain', 'return "  padded  ".split(" ").filter(function(s) return s.length > 0).join("|");', 'padded');
		check('a static holding state across calls', 'bump(); bump(); return Std.string(count);', '2', 'static var count:Int = 0; static function bump() count++;');
		check('an instance mutated in a loop', 'var t = new T(); for (i in 0...5) t.add(i); return Std.string(t.total);', '10',
			'public var total:Int = 0; public function new() {} public function add(n:Int) total += n;');
		check('an array of instances', 'var all = []; for (i in 0...3) all.push(new T(i)); var n = 0; for (t in all) n += t.v; return Std.string(n);', '3',
			'public var v:Int; public function new(v:Int = 1) { this.v = v; }');
		check('a null field read', 'var t = new T(); return t.maybe == null ? "null" : "set";', 'null', 'public var maybe:String; public function new() {}');
		check('a string built from many parts', 'var s = ""; for (i in 0...5) s += i + ":"; return s;', '0:1:2:3:4:');
		check('throwing across two frames', 'try { outer(); } catch (e:Dynamic) { return "caught " + Std.string(e); } return "no";', 'caught deep',
			'static function inner() { throw "deep"; } static function outer() { inner(); }');
		check('a closure stored on an instance', 'var t = new T(); t.fn = function(n:Int) return n * 3; return Std.string(t.fn(7));', '21',
			'public var fn:Int->Int; public function new() {}');
	}
}

/** A static extension, for the case that reaches one through a receiver of unknown type. */
@:keep
class Ext {
	public static function twice(s:String):String {
		return s + s;
	}
}
