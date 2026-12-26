/**
 * How a runner is handed one case.
 *
 * @param label How to name it in the report.
 * @param body The method body to run.
 * @param want What it should produce, rendered.
 * @param extra Extra members of the class the body sits in.
 * @param before Declarations preceding that class.
 */
typedef Check = (label:String, body:String, want:String, ?extra:String, ?before:String) -> Void;

/**
 * Every construct a compiled backend is meant to express, as one list every backend runs.
 *
 * The backends are asked the same question so their answers can be compared. A list per backend
 * cannot say which one is behind, because a construct missing from a list reads exactly like a
 * construct that list's backend handles. This is the list, and a backend's coverage is what it does
 * with it.
 *
 * Cases needing a fixture only one target can build stay in that target's own test rather than
 * here, so nothing in this file is unrunnable anywhere.
 */
class Corpus {
	/**
	 * Offers every case to a runner.
	 *
	 * @param check What to do with one. Whether a case is run interpreted, compiled, or both is the
	 *        runner's business; this only says what the cases are.
	 */
	public static function run(check:Check, ?section:String->Void):Void {
		var at:String->Void = section == null ? function(_:String):Void {} : section;

		at('basics');
		check('int literal', 'return 7;', '7');
		check('arithmetic', 'return 6 * 7 - 2;', '40');
		check('local var', 'var a = 3; var b = 4; return a * b;', '12');
		check('if else', 'var a = 5; if (a > 3) return "big"; else return "small";', 'big');
		check('while loop', 'var i = 0; var n = 0; while (i < 10) { n += i; i++; } return n;', '45');
		check('for loop', 'var n = 0; for (i in 0...10) n += i; return n;', '45');
		check('array', 'var a = [1, 2, 3]; return a[0] + a[2];', '4');
		check('array push', 'var a = []; a.push(5); a.push(6); return a[1];', '6');
		check('string ops', 'var s = "hello"; return s.length;', '5');
		check('nested calls', 'return Std.string(Math.floor(3.7));', '3');
		check('ternary', 'var a = 4; return a > 2 ? "y" : "n";', 'y');
		check('switch',
			'var a = 2; switch (a) { case 1: return "one"; case 2: return "two"; default: return "other"; }', 'two');
		check('do while', 'var i = 0; do { i++; } while (i < 5); return i;', '5');
		check('try catch', 'try { throw "boom"; } catch (e:Dynamic) { return "caught"; } return "no";', 'caught');
		check('object literal', 'var o = {a: 1, b: 2}; return o.a + o.b;', '3');
		check('recursion via static', 'return fact(5);', '120', '
			static function fact(n:Int):Int {
				if (n <= 1) return 1;
				return n * fact(n - 1);
			}
		');
		check('static field', 'count = 9; return count;', '9', 'static var count:Int = 0;');
		check('bitwise', 'return (12 & 10) | (1 << 3);', '8');

		// An integral operator answers with an integer whatever it is being asked for, so a
		// destination of another width has to be converted into rather than written straight to.
		// Every case above lands one in an `Int`, which is the one destination needing no conversion.
		check('bitwise into a float', 'var f:Float = (255 >> 4) & 0xF; return f;', '15');
		check('bitwise into a dynamic', 'var d:Dynamic = 12 & 10; return d;', '8');
		check('a masked byte as a fraction',
			'var a:Float = ((0xC0FFEE >> 16) & 0xFF) / 255; return Math.round(a * 100);', '75');
		check('modulo and division', 'return Std.string(17 % 5) + Std.string(Std.int(17 / 5));', '23');
		check('string compare', 'return "abc" == "abc" ? "eq" : "ne";', 'eq');

		at('closures');
		check('function value', 'var f = function(a:Int) { return a * 2; }; return f(21);', '42');
		check('closure captures local', 'var n = 10; var f = function(a:Int) { return a + n; }; return f(5);', '15');
		check('closure sees later writes', 'var n = 1; var f = function() { return n; }; n = 99; return f();', '99');
		check('closure writes outward', 'var n = 0; var f = function() { n = 7; }; f(); return n;', '7');
		check('named local recursion',
			'function fib(n:Int):Int { if (n < 2) return n; return fib(n - 1) + fib(n - 2); } return fib(10);', '55');
		check('closure over arg', 'return make(4)();', '16', '
			static function make(k:Int):Dynamic {
				return function() { return k * k; };
			}
		');
		check('nested closures',
			'var a = 1; var f = function() { var b = 2; var g = function() { return a + b; }; return g(); }; return f();',
			'3');
		check('closure in loop',
			'var fs = []; for (i in 0...3) { fs.push(function() { return i; }); } return fs[0]() + fs[1]() + fs[2]();',
			'3');
		check('array map with closure', 'var a = [1, 2, 3]; var t = 0; for (v in a) t += v * 2; return t;', '12');

		var colour:String = 'enum Colour { Red; Green; Rgb(r:Int, g:Int, b:Int); }';
		at('enums');
		check('enum no-arg constructor', 'var c = Colour.Red; return Type.enumConstructor(c);', 'Red', '', colour);
		check('enum equality', 'var c = Colour.Green; return c == Colour.Green ? "eq" : "ne";', 'eq', '', colour);
		check('enum inequality', 'return Colour.Red == Colour.Green ? "eq" : "ne";', 'ne', '', colour);
		check('enum index', 'return Std.string(Type.enumIndex(Colour.Green));', '1', '', colour);
		check('enum with args', 'var c = Colour.Rgb(1, 2, 3); return Type.enumConstructor(c);', 'Rgb', '', colour);
		check('enum parameters', 'var c = Colour.Rgb(1, 2, 3); return Std.string(Type.enumParameters(c)[1]);', '2',
			'', colour);
		check('enum in array', 'var a = [Colour.Red, Colour.Green]; return Type.enumConstructor(a[1]);', 'Green', '',
			colour);
		check('enum returned from method', 'return Type.enumConstructor(pick(true));', 'Red', '
			static function pick(b:Bool):Colour {
				return b ? Colour.Red : Colour.Green;
			}
		', colour);
		check('enum switch',
			'var c = Colour.Green; switch (c) { case Colour.Red: return "r"; case Colour.Green: return "g"; default: return "?"; }',
			'g', '', colour);
		check('enum switch falls to default',
			'var c = Colour.Rgb(1, 2, 3); switch (c) { case Colour.Red: return "r"; default: return "d"; }', 'd', '',
			colour);
		check('enum-typed argument', 'return tag(Colour.Green);', 'Green', '
			static function tag(c:Colour):String {
				return Type.enumConstructor(c);
			}
		', colour);
		check('enum-typed argument, dynamic', 'return tag(Colour.Green);', 'Green', '
			static function tag(c:Dynamic):String {
				return Type.enumConstructor(c);
			}
		', colour);
		check('enum destructure binds parameters',
			'var c = Colour.Rgb(1, 2, 3); switch (c) { case Rgb(r, g, b): return Std.string(r + g + b); default: return "no"; }',
			'6', '', colour);
		check('enum destructure picks the right constructor',
			'var c = Colour.Green; switch (c) { case Rgb(r, g, b): return "rgb"; case Colour.Green: return "green"; default: return "?"; }',
			'green', '', colour);
		check('enum destructure skips wildcards',
			'var c = Colour.Rgb(4, 5, 6); switch (c) { case Rgb(_, g, _): return Std.string(g); default: return "no"; }',
			'5', '', colour);
		check('enum destructure with guard',
			'var c = Colour.Rgb(1, 2, 3); switch (c) { case Rgb(r, g, b) if (r > 9): return "big"; case Rgb(r, g, b): return "small"; default: return "?"; }',
			'small', '', colour);
		check('bare ident case captures, not compares',
			'var k = 99; var a = 2; switch (a) { case k: return "captured"; default: return "compared"; }', 'captured');
		check('bare ident case rebinds the name',
			'var k = 99; var a = 2; switch (a) { case k: return Std.string(k); default: return "no"; }', '2');
		check('capture with guard that fails',
			'var a = 2; switch (a) { case v if (v > 5): return "big"; default: return "small"; }', 'small');
		check('capture after a literal case',
			'var a = 7; switch (a) { case 1: return "one"; case v: return Std.string(v * 2); }', '14');
		check('switch multi value',
			'var a = 3; switch (a) { case 1, 2: return "low"; case 3, 4: return "high"; default: return "?"; }',
			'high');
		check('switch on string',
			'var s = "b"; switch (s) { case "a": return "A"; case "b": return "B"; default: return "?"; }', 'B');

		var metres:String = 'abstract Metres(Float) from Float to Float {
			public function new(v:Float) this = v;
			@:op(A + B) public function plus(o:Metres):Metres return new Metres(this + (o : Float) + 100);
			@:op(A * B) public function times(n:Float):Metres return new Metres(this * n);
			public function describe():String return this + "m";
		}';
		at('abstracts');
		check('scripted abstract method, annotated', 'var a:Metres = new Metres(2); return a.describe();', '2m', '',
			metres);
		check('scripted abstract method, inferred', 'var a = new Metres(2); return a.describe();', '2m', '', metres);
		check('scripted abstract method on a fresh value', 'return new Metres(2).describe();', '2m', '', metres);
		check('scripted abstract operator runs its body',
			'var a:Metres = new Metres(2); var b:Metres = new Metres(3); return (a + b).describe();', '105m', '',
			metres);
		check('scripted abstract operator, inferred operands',
			'var a = new Metres(2); var b = new Metres(3); return (a + b).describe();', '105m', '', metres);
		check('scripted abstract operator with a plain operand',
			'var a:Metres = new Metres(2); return (a * 3).describe();', '6m', '', metres);
		check('scripted abstract compound assignment',
			'var a:Metres = new Metres(2); a += new Metres(3); return a.describe();', '105m', '', metres);
		check('scripted abstract opens to its declared target',
			'var a:Metres = new Metres(2); var f:Float = a; return Std.string(f + 1);', '3', '', metres);
		check('scripted abstract cast to its declared target',
			'var a:Metres = new Metres(2); return Std.string((a : Float));', '2', '', metres);
		check('scripted abstract in an array', 'var a:Array<Metres> = [new Metres(2)]; return a[0].describe();', '2m',
			'', metres);
		check('scripted abstract returned from a method', 'return grow(new Metres(1)).describe();', '102m', '
			static function grow(m:Metres):Metres {
				return m + new Metres(1);
			}
		', metres);

		/**
		 * A host abstract's surface beyond its constants. An abstract has no runtime form, so every
		 * one of these is a static of a companion class taking the value that would be `this` first,
		 * and reaching them that way is what makes `flixel.util.FlxColor` usable from compiled code
		 * rather than only from the interpreter.
		 */
		at('host');
		var colour:String = 'import OpColor;';
		check('a host abstract constant', 'var c:OpColor = OpColor.RED; return Std.string(c.red);', '255', '', colour);
		check('a host abstract constant, read-only accessor',
			'var c:OpColor = OpColor.BLUE; return Std.string(c.alpha);', '255', '', colour);
		check('a host abstract method on a value', 'var c:OpColor = OpColor.RED; return c.toHexString();', 'FFFF0000',
			'', colour);
		check('a host abstract constant compared',
			'var c:OpColor = OpColor.RED; return c == OpColor.RED ? "eq" : "ne";', 'eq', '', colour);
		check('a static method of a host abstract', 'return OpBlend.additive("add") ? "y" : "n";', 'y', '',
			'import OpBlend;');
		check('a static of a host abstract that is not a constant', 'var z:Int = OpVec.ZERO; return Std.string(z);',
			'0', '', 'import OpVec;');

		/** A value annotated with the abstract it already is, which the cast used to wrap a second time. */
		check('an enum abstract annotated with its own type', 'var a:HostAxes = HostAxes.XY; return Std.string(a.x);',
			'true', '', 'import HostAxes;');
		check('an enum abstract annotated, an accessor that is false',
			'var a:HostAxes = HostAxes.X; return Std.string(a.y);', 'false', '', 'import HostAxes;');

		// A host base's properties written by bare name in a subclass, as a class over a display object
		// sets its own `visible`: a store by name went past the setter, and to a property with no
		// storage of its own, such as `hidden`, it threw.
		check('host property setter, bare in a subclass', 'return new Sub().set();', '1', null,
			'import HostBase;\nclass Sub extends HostBase { public function set():Int { scaled = 5; return writes; } }');
		check('host property without storage, bare in a subclass', 'return new Sub().hide();', 'true', null,
			'import HostBase;\nclass Sub extends HostBase { public function hide():Bool { hidden = true; return hidden; } }');
		check('host property setter, bare compound in a subclass', 'return new Sub().add();', '4/1', null,
			'import HostBase;\nclass Sub extends HostBase { public function add():String { scaled += 2; return scaled + "/" + writes; } }');
		check('host property setter, bare increment in a subclass', 'return new Sub().bump();', '2/1', null,
			'import HostBase;\nclass Sub extends HostBase { public function bump():String { scaled++; return scaled + "/" + writes; } }');
		// Called by its bare name rather than through the instance, an override of a host method ran a
		// second time before its `super` reached the host.
		check('override of a host method, called bare', 'return new Sub().ask();', '8/1', null,
			'import HostBase;\nclass Sub extends HostBase { public var ran:Int = 0; public function new() { super(); } '
			+ 'override public function tell():Int { ran++; return super.tell() + 1; } public function ask():String { var v = tell(); return v + "/" + ran; } }');
		check('override of a host method whose super throws, called from outside after',
			'var s = new Sub(); s.attempt(); var once = s.ran; try s.refuse() catch (e:Dynamic) {} return once + "/" + s.ran;', '1/2', null,
			'import HostBase;\nclass Sub extends HostBase { public var ran:Int = 0; public function new() { super(); } '
			+ 'override public function refuse():Int { ran++; return super.refuse(); } '
			+ 'public function attempt():Void { try refuse() catch (e:Dynamic) {} } }');
		check('host property without storage, bare in a constructor', 'return new Sub().hidden;', 'true', null,
			'import HostBase;\nclass Sub extends HostBase { public function new() { super(); hidden = true; } }');

		// A static property of a host class with no storage goes through its accessors, and a `Bool` they
		// answer stays one where it is read as an object.
		check('host static property, Bool in a string', 'HostStaticProp.on = true; return "" + HostStaticProp.on;', 'true', null,
			'import HostStaticProp;');
		check('host static property, Bool held as Dynamic',
			'HostStaticProp.on = true; var d:Dynamic = HostStaticProp.on; return Std.string(d) + (d == true);', 'truetrue', null,
			'import HostStaticProp;');
		check('host static property, Bool written and read back',
			'HostStaticProp.on = true; var set:Dynamic = HostStaticProp.on = false; return set + ":" + HostStaticProp.on;', 'false:false',
			null, 'import HostStaticProp;');

		// A member a script base declares is what its name means in a subclass, before an import and a
		// function of the module. A static function has no instance, and keeps the import.
		check('inherited field named as an imported static', 'return new Sub().read();', 'own', null,
			'import HostStaticProp.plain;\nclass Base { public var plain:String = "own"; public function new() {} public function label():String { return "own"; } }\n'
			+ 'class Sub extends Base { public function new() { super(); } public function read():String { return plain; } }');
		check('inherited field named as an imported static, written', 'var s = new Sub(); s.write(); return s.plain;', 'new', null,
			'import HostStaticProp.plain;\nclass Base { public var plain:String = "own"; public function new() {} public function label():String { return "own"; } }\n'
			+ 'class Sub extends Base { public function new() { super(); } public function write():Void { plain = "new"; } }');
		check('inherited method named as a function of the module', 'return new Sub().read();', 'own', null,
			'function label():String { return "module"; }\nclass Base { public var plain:String = "own"; public function new() {} public function label():String { return "own"; } }\n'
			+ 'class Sub extends Base { public function new() { super(); } public function read():String { return label(); } }');
		check('imported static in a static function of a class that inherits the name', 'return Sub.read();', '5', null,
			'import HostStaticProp.plain;\nclass Base { public var plain:String = "own"; public function new() {} public function label():String { return "own"; } }\n'
			+ 'class Sub extends Base { public function new() { super(); } public static function read():String { return "" + plain; } }');

		// A variable that holds a function is still a variable, and was taken for a method once it did.
		check('static variable of a function type, written twice',
			'seen = function() return 1; seen = function() return 2; return seen();', '2', 'static var seen:Void->Int;');
		check('static variable of a function type, cleared', 'seen = function() return 1; seen = null; return seen == null;', 'true',
			'static var seen:Void->Int;');
		check('instance variable of a function type, written twice',
			'var t = new T(); t.seen = function() return 1; t.set(); return t.seen();', '2',
			'public var seen:Void->Int = null; public function new() {} public function set():Void { seen = function() return 2; }');

		// hxcpp leaves a `static inline` constant out of what a read by name finds, so an interpreted
		// script got null for a key code of the host's.
		var keys:String = 'import HostKeys;';
		check('host inline constants', 'return "" + HostKeys.U + HostKeys.LABEL + HostKeys.RATE + HostKeys.HELD;', '85keys1.5true',
			null, keys);
		check('host inline constant in arithmetic', 'var n:Int = HostKeys.U + 1; return n;', '86', null, keys);
		check('host inline constant as a case', 'return switch (85) { case HostKeys.U: "u"; case _: "other"; }', 'u', null, keys);
		check('host inline constant imported by name', 'return U + 1;', '86', null, 'import HostKeys.U;');
		check('host static that holds null beside inline constants', 'return HostKeys.unset == null;', 'true', null, keys);

		check('trace', 'trace("t"); return 1;', '1');
		check('trace of several values', 'trace("a", 1, true); return 2;', '2');
		check('trace in a loop', 'var n = 0; for (i in 0...2) { trace(i); n += i; } return n;', '1');
		check('a local named trace wins', 'var trace = function(v) return v; return trace("x");', 'x');
		check('a static named trace wins', 'return trace("y");', 'y',
			'static function trace(v:Dynamic):Dynamic return v;');

		at('modules');
		check('interval as a value', 'var it = 0...3; var t = 0; while (it.hasNext()) t += it.next(); return t;', '3');
		check('interval bound to a local then looped', 'var it = 1...4; var t = 0; for (v in it) t += v; return t;',
			'6');

		check('module-level function', 'return helper(6);', '12', '', 'function helper(n:Int):Int return n * 2;');
		check('module-level var', 'return offset;', '9', '', 'var offset:Int = 9;');
		check('module-level var is writable', 'offset = 4; return offset;', '4', '', 'var offset:Int = 0;');
		check('module-level function calls another', 'return outer(3);', '9', '', '
			function inner(n:Int):Int return n * 3;
			function outer(n:Int):Int return inner(n);
		');

		at('fields');
		check('member field initialiser', 'var t = new T(); return t.raw;', '7', '
			public var raw:Int = 7;
			public function new() {}
		');
		check('static field initialiser', 'return T.base;', '5', 'public static var base:Int = 5;');
		check('constructor assigns field', 'var t = new T(); return t.raw;', '3', '
			public var raw:Int = 0;
			public function new() { raw = 3; }
		');

		check('property getter', 'var t = new T(); return t.doubled;', '14', '
			public var raw:Int = 7;
			public var doubled(get, never):Int;
			function get_doubled():Int return raw * 2;
			public function new() {}
		');
		check('property setter', 'var t = new T(); t.half = 10; return t.raw;', '5', '
			public var raw:Int = 0;
			public var half(never, set):Int;
			function set_half(v:Int):Int { raw = Std.int(v / 2); return v; }
			public function new() {}
		');
		check('property get and set', 'var t = new T(); t.value = 4; return t.value;', '8', '
			public var store:Int = 0;
			public var value(get, set):Int;
			function get_value():Int return store;
			function set_value(v:Int):Int { store = v * 2; return v; }
			public function new() {}
		');
		// A plain field is reached by offset while a property on the SAME class must still go through
		// its accessor. Getting that wrong reads the storage behind the property and silently skips
		// the doubling, so the two are exercised together and the answer separates them.
		check('plain field and property together', 'var t = new T(); t.raw = 3; t.value = 4; return t.raw + t.value;',
			'11', '
			public var raw:Int = 0;
			public var store:Int = 0;
			public var value(get, set):Int;
			function get_value():Int return store;
			function set_value(v:Int):Int { store = v * 2; return v; }
			public function new() {}
		');
		check('field through a typed local', 'var t:T = new T(); t.raw = 6; var u:T = t; return u.raw;', '6', '
			public var raw:Int = 0;
			public function new() {}
		');

		// A property of a class the HOST compiled, which is a different mechanism from a property of a
		// scripted one: the storage is a real field at a real offset and nothing on the receiver says
		// an accessor stands in front of it. A backend reaching that offset writes the right number
		// past the setter, so the field reads back correctly and the object is never told it changed.
		// That is not hypothetical: it is what left every sprite of a heaps project sitting still.
		// The import used to be load-bearing: cppia placed a host name through what the module
		// imported rather than through what the world can resolve, so a case naming a host type
		// without importing it was refused there and the row said nothing about properties. It no
		// longer is, and `Frontier` names `HostFlag` and `HostDial` with no import to keep that
		// honest. Kept here because it is how the case would be written anyway.
		var host:String = 'import HostBase;';

		check('host property setter', 'var h = new HostBase(); h.scaled = 5; return h.scaled;', '10', null, host);
		check('host property setter ran', 'var h = new HostBase(); h.scaled = 5; return h.writes;', '1', null, host);
		check('host property setter twice', 'var h = new HostBase(); h.scaled = 1; h.scaled = 3; return h.writes;',
			'2', null, host);
		check('host property getter', 'var h = new HostBase(); h.shown = 4; return h.shown;', '5', null, host);
		check('host plain field beside a property',
			'var h = new HostBase(); h.kept = 2; h.scaled = 3; return h.kept + h.scaled;', '8', null, host);

		// A field of a null host object. By default a read answers null in every mode, which scripts
		// rely on, so it stays that way; `Config.strictNullAccess` makes reads and writes raise, and
		// compiled code then stops where interpreted code stops instead of reading null or writing
		// nowhere. `HostNullAccess` switches the flag from inside the case, so every mode runs it alike.
		check('host field of a null object reads null',
			'var h:HostBase = null; return Std.string(h.kept);', 'null', null, host);
		check('host property of a null object reads null',
			'var h:HostBase = null; return Std.string(h.scaled);', 'null', null, host);

		var strict:String->String = function(body:String):String {
			return 'var h:HostBase = null; var r = "none"; var was = HostNullAccess.strict(true); '
				+ 'try { $body } catch (e:Dynamic) { r = Std.string(e); } '
				+ 'HostNullAccess.strict(was); return r;';
		}
		check('strict: host field of a null object raises', strict('r = Std.string(h.kept);'), 'Null access to field kept', null,
			host);
		check('strict: host property of a null object raises', strict('r = Std.string(h.scaled);'), 'Null access to field scaled',
			null, host);
		check('strict: host field write on a null object raises', strict('h.kept = 1; r = "wrote";'), 'Null access to field kept',
			null, host);
		check('strict: ?. on a null object still reads null', strict('r = Std.string(h?.kept);'), 'null', null, host);

		// A static of a host class that holds null. On hxcpp a class answers `is Enum` as well, and the
		// read went on to build an enum value out of the class's statics, so the script got a function
		// and `== null` said the static was set. Read through an import and through the type index.
		var nulls:String = 'import HostNullAccess;';
		check('host static holding null reads null', 'return Std.string(HostNullAccess.unset);', 'null', null, nulls);
		check('host static holding null equals null', 'return HostNullAccess.unset == null;', 'true', null, nulls);
		check('host static holding null equals null unimported', 'return HostNullAccess.unset == null;', 'true');

		// An array literal has nothing in it to say what it holds, so it used to be built loose while an
		// annotation promised a specific kind. Reading it back through that annotation reinterprets the
		// memory, which crashes rather than misbehaves, so these index one after the round trip.
		at('collections');
		check('typed array local, literal init', 'var d:Array<Float> = [1.5, 2.5]; return d[1];', '2.5');
		check('typed int array local', 'var d:Array<Int> = [4, 5, 6]; return d[2];', '6');
		check('typed array field, indexed back', 'var t = new T(); t.data = [7.5]; return t.data[0];', '7.5', '
			public var data:Array<Float>;
			public function new() {}
		');
		check('typed array field, initialised in place', 'var t = new T(); return t.data[1];', '9', '
			public var data:Array<Int> = [8, 9];
			public function new() {}
		');

		// A nested literal has the same hazard one level down: the outer array carried its declared
		// element type but cleared it before emitting the items, so the inner literals were built
		// loose while every read of one went through the declared spelling.
		check('nested array local', 'var d:Array<Array<Int>> = [[1, 2], [3, 4]]; return d[1][0];', '3');
		check('nested array static, read in class', 'return pick(0, 2);', '87', '
			public static var TABLE:Array<Array<Int>> = [[0, 52, 87], [1, 2, 3]];
			public static function pick(a:Int, b:Int):Int {
				var row:Array<Int> = TABLE[a];
				return row[b];
			}
		');
		check('nested array static, read outside', 'return T.TABLE[1][2];', '3', '
			public static var TABLE:Array<Array<Int>> = [[0, 52, 87], [1, 2, 3]];
		');
		check('nested array static, summed', 'return total();', '145', '
			public static var TABLE:Array<Array<Int>> = [[0, 52, 87], [1, 2, 3]];
			public static function total():Int {
				var n:Int = 0;
				for (row in TABLE) for (v in row) n += v;
				return n;
			}
		');
		check('nested array field', 'var t = new T(); return t.grid[1][1];', '4', '
			public var grid:Array<Array<Int>> = [[1, 2], [3, 4]];
			public function new() {}
		');
		check('triple nested array', 'var d:Array<Array<Array<Int>>> = [[[5, 6]]]; return d[0][0][1];', '6');
		check('nested float array', 'var d:Array<Array<Float>> = [[1.5], [2.5]]; return d[1][0];', '2.5');
		check('nested string array', 'var d:Array<Array<String>> = [["a"], ["b"]]; return d[1][0];', 'b');

		// An element read straight off a call is read as the array the function declares, which an
		// untyped literal it returns is not: it is converted first, and the process ended before.
		check('read of a returned int literal', 'return ints()[1] + 1;', '21', 'static function ints():Array<Int> return [10, 20];');
		check('read of a returned float literal', 'return floats()[1];', '2.5', 'static function floats():Array<Float> return [1.5, 2.5];');
		check('read of a returned string literal', 'return names()[0];', 'x', 'static function names():Array<String> return ["x"];');
		check('read of a returned object literal', 'return make()[1].n;', '2',
			'public var n:Int; public function new(n:Int) { this.n = n; } static function make():Array<T> return [new T(1), new T(2)];');
		check('read of a returned typed array', 'return ints()[1];', '2',
			'static function ints():Array<Int> { var a:Array<Int> = [1, 2]; return a; }');
		check('read of a returned array holding more than it declares', 'return ints()[1];', '2.5',
			'static function ints():Array<Int> { var a:Array<Dynamic> = [1, 2.5]; return cast a; }');
		check('read of a returned array holding a null', 'return "" + ints()[1];', 'null',
			'static function ints():Array<Int> { var a:Array<Dynamic> = [1, null]; return cast a; }');
		// An argument is handed over as the array its parameter declares: a literal is built as one,
		// anything else is converted, as Haxe's own cppia does. Handed over as it was, a Dynamic array
		// was read and written by the method's typed builtins, and the process ended. A conversion
		// keeps the array shared, so what the method pushes the caller sees.
		var push:String = 'static function push(a:Array<Float>):Float { a.push(1.5); return a[0]; } ';
		check('array literal argument', 'return push([]);', '1.5', push);
		check('filled array literal argument', 'return push([2.5]);', '2.5', push);
		check('array literal as an int argument', 'return push([]);', '3',
			'static function push(a:Array<Int>):Int { a.push(3); return a[0]; } ');
		check('array literal as a string argument', 'return push([]);', 'x',
			'static function push(a:Array<String>):String { a.push("x"); return a[0]; } ');
		check('array literal to an instance method', 'return new T().push([]);', '1.5',
			'public function new() {} public function push(a:Array<Float>):Float { a.push(1.5); return a[0]; }');
		check('new Array() argument', 'return push(new Array());', '1.5', push);
		check('Dynamic array argument', 'var d:Dynamic = [2]; return push(d);', '2', push);
		check('Dynamic empty array argument', 'var d:Dynamic = []; return push(d);', '1.5', push);
		check('Dynamic array as an int argument', 'var d:Dynamic = [1]; return add(d);', '6',
			'static function add(a:Array<Int>):Int { a.push(5); return a[0] + a[1]; } ');
		check('Dynamic array as a string argument', 'var d:Dynamic = ["x"]; return add(d);', 'xy',
			'static function add(a:Array<String>):String { a.push("y"); return a[0] + a[1]; } ');
		check('Dynamic array to an instance method', 'var d:Dynamic = [2]; return new T().push(d);', '2',
			'public function new() {} public function push(a:Array<Float>):Float { a.push(1.5); return a[0]; }');
		check('Dynamic array to a constructor', 'var d:Dynamic = [2]; return new T(d).first;', '2',
			'public var first:Float; public function new(a:Array<Float>) { a.push(1.5); first = a[0]; }');
		check('parsed array argument', 'return push(haxe.Json.parse("[3]"));', '3', push);
		check('untyped local argument, shared', 'var a = []; push(a); return a.length;', '1', push);
		check('untyped local argument kept, shared', 'var a = []; keep(a); a.push(2.5); return kept.length;', '1',
			'static var kept:Array<Float>; static function keep(a:Array<Float>):Void { kept = a; }');
		check('Null<Array> local argument', 'var a:Null<Array<Float>> = null; a = []; return push(a);', '1.5', push);
		check('type-checked literal argument', 'return push(([] : Array<Float>));', '1.5', push);
		check('new Array<T>() local argument', 'var a = new Array<Float>(); return push(a);', '1.5', push);
		check('returned literal argument', 'return push(make());', '1.5',
			'static function make():Array<Float> return []; ' + push);
		check('returned untyped array argument', 'return push(make());', '1.5',
			'static function make():Array<Float> { var a = []; a.push(1.5); return a; } ' + push);
		check('map value argument, shared', 'var m = new Map<String, Array<Float>>(); m.set("a", []); push(m.get("a")); return m.get("a").length;',
			'1', push);
		check('map entry made on first use, argument',
			'var a = times.get("k"); if (a == null) { a = []; times.set("k", a); } push(a); return times.get("k").length;', '1',
			'static var times:Map<String, Array<Float>> = new Map(); ' + push);
		// So is a value stored where a local, a field or a static declares a typed array, or in a local
		// known as one from its initialiser: the loader stores the object as it is, and the typed reads
		// that followed took the elements of a Dynamic array for the declared ones and ended the process.
		// A returned array is left as it is until it is stored so.
		check('Dynamic array into a typed local', 'var d = ["x"]; var a:Array<String> = d; var s:String = a[0]; return s;',
			'x');
		check('Dynamic array assigned to a typed local',
			'var d = ["x"]; var a:Array<String> = []; a = d; var s:String = a[0]; return s;', 'x');
		check('Dynamic array into a field', 'var d = ["x"]; var t = new T(); t.names = d; var s:String = t.names[0]; return s;',
			'x', 'public var names:Array<String> = []; public function new() {}');
		check('Dynamic array into a field of its own class', 'return new T().fill();', 'xy',
			'var names:Array<String> = []; public function new() {} '
			+ 'public function fill():String { var d = ["x"]; names = d.concat(["y"]); var s:String = names[0] + names[1]; return s; }');
		check('Dynamic array into a static', 'var d = [2.5]; values = d; var f:Float = values[0]; return f;', '2.5',
			'static var values:Array<Float> = [];');
		check('Dynamic array into an int static', 'var d = [3]; ints = d; ints.push(4); var i:Int = ints[0] + ints[1]; return i;',
			'7', 'static var ints:Array<Int> = [];');
		check('Dynamic array into a static initialiser', 'var s:String = names[0]; return s;', 'x',
			'static var source:Dynamic = ["x"]; static var names:Array<String> = source;');
		check('Dynamic array into a typed local, shared', 'var d:Dynamic = [2]; var a:Array<Float> = d; a.push(1.5); return d[1];',
			'1.5');
		var make:String = 'static function make():Array<Float> { var a = []; a.push(1.5); return a; } ';
		check('returned Dynamic array into a local', 'var a = make(); var f:Float = a[0]; return f;', '1.5', make);
		check('returned Dynamic array into a typed local', 'var a:Array<Float> = make(); a.push(2.5); return a[0] + a[1];',
			'4', make);
		check('returned literal into a local', 'var a = make(); a.push(2.5); var f:Float = a[0]; return f;', '2.5',
			'static function make():Array<Float> return [];');
		check('returned Dynamic string array into a local', 'var a = names(); var s:String = a[0]; return s;', 'x',
			'static function names():Array<String> { var d = []; d.push("x"); return d; }');
		check('returned literal held as Array<Dynamic>', 'var d:Array<Dynamic> = make(); d.push("x"); return d[0];', 'x',
			'static function make():Array<Float> return [];');
		// A declared type is a script's word for what it was handed. An array of the host's that is of
		// another kind stays the host's, and one that holds more than the type says keeps what it holds.
		check('host array of another kind into a typed local, shared',
			'var a:Array<Int> = cast HostCounts.fresh(); a.push(3); return HostCounts.held.length;', '3', null, 'import HostCounts;');
		check('host array of another kind as an argument, shared', 'add(cast HostCounts.fresh()); return HostCounts.held.length;', '3',
			'static function add(a:Array<Int>):Void { a.push(3); }', 'import HostCounts;');
		check('Dynamic array holding more than the typed local says', 'var d:Dynamic = [1, 2.5]; var a:Array<Int> = d; return d[a.length - 1];',
			'2.5');
		// An array of objects too, which libhxcpp's JIT reads in place: a Dynamic array is not laid out
		// as one, and reading its elements so ended the process.
		var box:String = 'public var n:Int; public function new(n:Int) { this.n = n; } ';
		check('object array: returned literal into a local', 'var a = make(); return a[1].n;', '2',
			box + 'static function make():Array<T> return [new T(1), new T(2)];');
		check('object array: returned untyped local into a local', 'var a = make(); return a[1].n;', '2',
			box + 'static function make():Array<T> { var a = [new T(1), new T(2)]; return a; }');
		check('object array: Dynamic array argument', 'var d:Dynamic = [new T(1), new T(2)]; return second(d);', '2',
			box + 'static function second(a:Array<T>):Int return a[1].n;');
		check('object array: Dynamic array into a static', 'var d = [new T(3)]; boxes = d; return boxes[0].n;', '3',
			box + 'static var boxes:Array<T> = [];');
		check('object array: returned array into a local, shared', 'var a = make(); a.push(new T(5)); return kept.length;', '2',
			box + 'static var kept:Dynamic; static function make():Array<T> { var a = [new T(1)]; kept = a; return a; }');

		at('modules');
		check('static property', 'return T.only;', '42', '
			public static var only(get, never):Int;
			static function get_only():Int return 42;
		');
		check('static property setter', 'T.scaled = 5; return T.store;', '15', '
			public static var store:Int = 0;
			public static var scaled(never, set):Int;
			static function set_scaled(v:Int):Int { store = v * 3; return v; }
		');
		check('static property unqualified', 'return readIt();', '42', '
			public static var only(get, never):Int;
			static function get_only():Int return 42;
			static function readIt():Int return only;
		');

		at('stdlib');
		check('regex match', 'var r = ~/[0-9]+/; return r.match("abc123") ? "yes" : "no";', 'yes');
		check('regex no match', 'var r = ~/^[0-9]+$/; return r.match("abc") ? "yes" : "no";', 'no');
		check('regex matched group', 'var r = ~/([a-z]+)([0-9]+)/; r.match("abc123"); return r.matched(2);', '123');
		check('regex with flags', 'var r = ~/ABC/i; return r.match("xxabcxx") ? "yes" : "no";', 'yes');
		check('regex replace', 'var r = ~/[0-9]/g; return r.replace("a1b2", "#");', 'a#b#');

		at('matching');
		check('case guard taken',
			'var a = 5; switch (a) { case v if (v > 3): return "big"; default: return "small"; }', 'big');
		check('case guard falls through to later case',
			'var a = 2; switch (a) { case 2 if (false): return "no"; case 2: return "yes"; default: return "?"; }',
			'yes');
		check('case guard falls to default',
			'var a = 1; switch (a) { case 1 if (false): return "no"; default: return "d"; }', 'd');
		check('case guard with multi value',
			'var a = 3; switch (a) { case 1, 3 if (a > 2): return "hit"; default: return "miss"; }', 'hit');
		// A bare name that is a static of the class is its value, not a capture: Haxe matches an inline
		// or read-only static as a constant, and the interpreter compares it.
		check('case on a static inline constant', 'return which(5) + "," + which(119) + "," + which(120);', 'other,f8,f9',
			'static inline final F8 = 119; static inline final F9 = 120; '
			+ 'static function which(k:Int):String { switch (k) { case F8: return "f8"; case F9: return "f9"; default: return "other"; } }');
		check('case on a static final', 'return which(5) + "," + which(121);', 'other,f10',
			'static final F10 = 121; static function which(k:Int):String { switch (k) { case F10: return "f10"; default: return "other"; } }');
		check('case on a static constant, as a value', 'return which(5) + "," + which(119);', 'other,f8',
			'static inline final F8 = 119; static function which(k:Int):String return switch (k) { case F8: "f8"; default: "other"; }');
		// A plain lower-case `static var` is not a constant to Haxe, so a bare name there is still a
		// capture that takes every value, and the case body reads the capture.
		check('case on a plain static var captures', 'var out = []; for (v in [1, 3, 5]) switch (v) { case mode: out.push(mode); } return out.join(",");',
			'1,3,5', 'static var mode:Int = 3;');
		check('case on a lower-case static final compares', 'return which(1) + "," + which(3);', '-,fin',
			'static final fin:Int = 3; static function which(k:Int):String { switch (k) { case fin: return "fin"; default: return "-"; } }');
		check('typed catch selects clause',
			'try { throw "boom"; } catch (e:Int) { return "int"; } catch (e:String) { return "str"; }', 'str');
		check('typed catch first match wins',
			'try { throw 7; } catch (e:Int) { return "int"; } catch (e:String) { return "str"; }', 'int');
		check('typed catch falls to dynamic',
			'try { throw 1.5; } catch (e:Int) { return "int"; } catch (e:Dynamic) { return "dyn"; }', 'dyn');
		check('catch binds the value', 'try { throw "x"; } catch (e:String) { return e + "!"; }', 'x!');

		// A trap is a live entry on the VM's own stack, given back by falling out of the `try` that
		// opened it. `break` and `continue` do neither: they jump past that, and the entry is left
		// pointing into a frame that has moved on. Nothing goes wrong where it was written. It goes
		// wrong in whatever the function returned into, which is why the values below matter less
		// than the fact that the process is still there to report them.
		at('controlflow');
		check('continue out of a try',
			'var n = 0; for (i in 0...4) { try { if (i == 1) continue; n += i; } catch (e:Dynamic) {} } return n;',
			'5');
		check('break out of a try',
			'var n = 0; for (i in 0...4) { try { if (i == 2) break; n += i; } catch (e:Dynamic) {} } return n;', '1');
		check('continue out of a try, many times',
			'var n = 0; for (i in 0...200) { try { if (i % 2 == 0) continue; n += 1; } catch (e:Dynamic) {} } return n;',
			'100');
		check('continue out of a try in a while',
			'var n = 0; var i = 0; while (i < 4) { i++; try { if (i == 2) continue; n += i; } catch (e:Dynamic) {} } return n;',
			'8');
		check('continue out of two nested trys',
			'var n = 0; for (i in 0...3) { try { try { if (i == 1) continue; n += 1; } catch (e:Dynamic) {} } catch (e:Dynamic) {} } return n;',
			'2');
		// The other half of the same question: a jump out of a loop must not give back a trap that
		// belongs to something the loop is inside, or the `catch` below never runs.
		check('continue keeps a try around the loop',
			'var n = 0; try { for (i in 0...3) { try { if (i == 1) continue; n += i; } catch (e:Dynamic) {} } throw "boom"; } catch (e:Dynamic) { n += 100; } return n;',
			'102');
		check('break keeps a try around the loop',
			'var n = 0; try { for (i in 0...4) { try { if (i == 2) break; n += i; } catch (e:Dynamic) {} } throw "boom"; } catch (e:Dynamic) { n += 100; } return n;',
			'101');
		// A clause runs with the trap already given back, so leaving one gives back nothing.
		check('continue from inside a catch',
			'var n = 0; for (i in 0...4) { try { if (i == 1) throw "x"; n += i; } catch (e:Dynamic) { continue; } } return n;',
			'5');

		check('null-safe field, present', 'var o = {a: 5}; return o?.a;', '5');
		check('null-safe field, null', 'var o:Dynamic = null; return o?.a;', 'null');
		check('null-safe call, present', 'var s = "hi"; return s?.toUpperCase();', 'HI');
		check('null-safe call, null', 'var s:Dynamic = null; return s?.toUpperCase();', 'null');
		check('null-safe evaluates subject once', 'var n = 0; var a = [{v: 1}]; return bump(a)?.v;', '1', '
			static var calls:Int = 0;
			static function bump(a:Array<Dynamic>):Dynamic {
				calls++;
				return a[0];
			}
		');

		at('collections');
		check('map literal, string keys', "var m = ['a' => 1, 'b' => 2]; return m.get('a') + m.get('b');", '3');
		check('map literal, int keys', 'var m = [1 => "x", 2 => "y"]; return m.get(2);', 'y');
		check('map literal, exists', "var m = ['a' => 1]; return m.exists('a') && !m.exists('b') ? 'ok' : 'no';", 'ok');
		check('map literal, empty then set', "var m = ['a' => 1]; m.set('c', 9); return Std.string(m.get('c'));", '9');
		// A map entry is read and written through calls: written straight, the loader refused the
		// module, and a map made with `new Map<K, V>()` was indexed as an array, reading null.
		var made:String = 'var m:Map<String, Int> = new haxe.ds.StringMap(); ';
		check('map entry written', made + 'm["a"] = 3; return m.get("a");', '3');
		check('map entry written, as a value', made + 'var v = (m["a"] = 7); return v;', '7');
		check('map entry added to', made + 'm["a"] = 3; m["a"] += 2; return m["a"];', '5');
		check('map entry incremented',
			made + 'm["a"] = 3; var old = m["a"]++; var now = ++m["a"]; return old + "," + now;', '3,5');
		check('map field entry written', 'return new T().write();', '5', '
			var m:Map<String, Int> = new haxe.ds.StringMap();
			public function new() {}
			public function write():Int { m["a"] = 4; m["a"] += 1; return m.get("a"); }
		');
		check('map made with its types, indexed', 'var m = new Map<String, Int>(); m["a"] = 3; return m["a"];', '3');
		check('map made with int keys, indexed', 'var m = new Map<Int, String>(); m[2] = "x"; return m[2];', 'x');

		// A text key reads an entry by its key whatever the receiver was declared as: no array takes
		// one, and written as an array's the read answered null or threw and the write threw.
		var held:String = 'var d:Dynamic = ["a" => 1]; ';
		check('untyped map entry read by a text key', held + 'return d["a"];', '1');
		check('untyped map entry written by a text key', held + 'd["b"] = 2; return d.get("b");', '2');
		check('untyped map entry by a key held in a local', held + 'var k:String = "a"; d[k] += 4; return d[k];', '5');
		check('untyped array still read by its position', 'var d:Dynamic = [5, 6]; var i:Int = 1; return d[i] + d[0];', '11');
		check('key-value for over map',
			"var m = ['a' => 1, 'b' => 2]; var t = 0; for (k => v in m) t += v; return t;", '3');
		check('key-value for keys', "var m = ['a' => 1]; var s = ''; for (k => v in m) s += k; return s;", 'a');
		check('key-value for over array', 'var a = [10, 20, 30]; var t = 0; for (i => v in a) t += i * v; return t;',
			'80');

		// hxcpp cannot tell a whole Float from an Int inside a Dynamic, so a running total declared
		// Float used to be added as an Int and wrapped at two billion. These accumulate past that.
		at('numbers');
		check('float total past the int limit',
			'var t:Float = 0; var i:Int = 0; while (i < 100) { t = t + 100000000; i++; } return t;', '10000000000');
		check('float total, compound assign',
			'var t:Float = 0; var i:Int = 0; while (i < 100) { t += 100000000; i++; } return t;', '10000000000');
		check('float total, subtracting',
			'var t:Float = 0; var i:Int = 0; while (i < 100) { t -= 100000000; i++; } return t;', '-10000000000');
		check('int multiply still wraps', 'var s:Int = 123456789; s = s * 1103515245; return s & 1073741823;',
			'231782385');

		// The same total through a field of a class the HOST compiled, which is the shape a script
		// reaches for far more often than a local: an engine object's own counter. Nothing at runtime
		// says what a host field holds, so this used to wrap where every compiled mode did not, and
		// the benchmark that caught it reported -1455759936 against 1999999000000.
		check('float total through a host field',
			'var h = new HostBase(); var i:Int = 0; while (i < 100) { h.tally = h.tally + 100000000; i++; } return h.tally;',
			'10000000000', null, 'import HostBase;');
		check('float total through a host field, compound assign',
			'var h = new HostBase(); var i:Int = 0; while (i < 100) { h.tally += 100000000; i++; } return h.tally;',
			'10000000000', null, 'import HostBase;');
		check('int static still wraps', 'return step();', '-2147483648', 'static var edge:Int = 2147483647;
			static function step():Int { edge = edge + 1; return edge; }');

		at('stdlib');
		check('string interpolation, ident', "var n = 5; return 'n is $n';", 'n is 5');
		check('string interpolation, expr', "var a = 2; var b = 3; return 'sum ${a + b}';", 'sum 5');
		check('string interpolation, escaped', "var n = 1; return 'cost $$5 for $n';", "cost $5 for 1");
		check('double quotes do not interpolate', "var n = 5; return \"n is $n\";", "n is $n");

		check('key-value for', 'var m = ["a" => 1]; var t = ""; for (k => v in m) t += k + v; return t;', 'a1');
		check('map value for', 'var m = ["a" => 2]; var t = 0; for (v in m) t += v; return t;', '2');
		check('array comprehension', 'var a = [for (i in 0...4) i * 2]; return a.join(",");', '0,2,4,6');
		check('filtered comprehension', 'var a = [for (i in 0...5) if (i % 2 == 0) i]; return a.join(",");', '0,2,4');
		check('unary not', 'var b = false; return !b ? "y" : "n";', 'y');
		check('unary negate', 'var i = 5; return -i;', '-5');
		check('unary complement', 'return ~5;', '-6');
		check('prefix increment', 'var i = 1; return ++i;', '2');
		check('postfix increment', 'var i = 1; i++; return i;', '2');
		check('prefix decrement', 'var i = 3; return --i;', '2');
		check('postfix decrement', 'var i = 3; i--; return i;', '2');
		check('unsigned shift', 'return -8 >>> 28;', '15');
		check('compound shift', 'var i = 1; i <<= 3; return i;', '8');
		check('compound xor', 'var i = 12; i ^= 10; return i;', '6');
		at('syntax');
		check('compound modulo', 'var i = 17; i %= 5; return i;', '2');
		check('block in value position', 'var x = { var t = 5; t * 2; }; return x;', '10');
		check('null coalesce', 'var a:Dynamic = null; return a ?? 5;', '5');
		check('null coalesce keeps value', 'var a:Dynamic = 3; return a ?? 5;', '3');
		check('null coalesce on a call', 'return first() ?? 9;', '9', 'static function first():Dynamic return null;');

		// The three above all hold their left side in a `Dynamic`, and a backend that keeps one in a
		// register able to hold null gets them right without ever testing the interesting case. These
		// put the result somewhere that CANNOT hold null, which is where HashLink wrote the null in as
		// 0 and then found nothing to test, answering 0 where every interpreter answers 5.
		check('null coalesce into an int', 'var a:Null<Int> = null; var b:Int = a ?? 5; return b;', '5');
		check('null coalesce into an int, kept', 'var a:Null<Int> = 3; var b:Int = a ?? 5; return b;', '3');
		check('null coalesce into a float', 'var a:Null<Float> = null; var b:Float = a ?? 2.5; return b;', '2.5');

		// An enum abstract whose constants collide with its own accessors, which forces the wrapper to
		// build them eagerly while the class is still booting. Reaching one used to end the process
		// before anything ran, so the value here matters less than the case existing at all.
		check('an enum abstract whose constant collides with an accessor', 'return Std.string(HostAxes.XY);', '17',
			null, 'import HostAxes;');
		check('safe navigation', 'var o:Dynamic = null; return Std.string(o?.x);', 'null');
		check('arrow function', 'var f = x -> x * 2; return f(4);', '8');
		check('closure capture', 'var n = 3; var f = function() return n * 2; return f();', '6');
		check('switch on string',
			'var s = "b"; switch (s) { case "a": return 1; case "b": return 2; default: return 0; }', '2');
		check('switch or-pattern', 'var i = 3; switch (i) { case 1 | 3: return "odd"; default: return "even"; }',
			'odd');
		check('switch with guard',
			'var i = 7; switch (i) { case n if (n > 5): return "big"; default: return "small"; }', 'big');
		check('string interpolation', "var n = 5; return 'n is ${n}';", 'n is 5');
		check('nested function', 'function inner(a:Int) return a + 1; return inner(4);', '5');
		check('final local', 'final n = 4; return n * 2;', '8');

		// An initialiser runs before its variable exists, so a name it shares with the variable is
		// whatever that name meant before the declaration. Compiled code bound the new local first:
		// the call read the local, still null, and the outer local read as its own default.
		check('a local named after the method its initialiser calls', 'var value = value(); return value;', '7',
			'static function value():Int return 7;');
		check('a local named after the instance method its initialiser calls', 'return new T().go();', '7',
			'public function new() {}\n\tfunction value():Int return 7;\n\tpublic function go():Int { var value = value(); return value; }');
		check('a local initialised from the outer local it shadows', 'var a = 1; { var a = a + 1; return a; }', '2');
		// A `null` setter lets only its own class write, and the interpreter tells who is writing by
		// tracking which one is running, which starts once some accessor is noted. An instance field's
		// never was, so unless a static or a local declared one first, its own class was refused.
		check('a null setter written by its own class', 'return new Box().bump();', '9', null,
			'class Box { public function new() {} public var shown(default, null):Int = 0; '
			+ 'public function bump():Int { shown = 9; return shown; } }');

		// `@:allow` lets another class past `private` and past a `null` accessor, as `@:privateAccess`
		// does at one access. Neither was read: a private member stayed refused to the class the meta
		// names, and a `null` setter refused every other class whatever the access carried.
		check('a private static reached through a class @:allow', 'Box.secret = 5; return Box.secret;', '5', null,
			'@:allow(world.T) class Box { private static var secret:Int = 0; }');
		check('a private static reached through a member @:allow', 'return Box.secret;', '3', null,
			'class Box { @:allow(world.T) private static var secret:Int = 3; }');
		check('a private static reached through an @:allow without the package', 'return Box.secret;', '3', null,
			'class Box { @:allow(T) private static var secret:Int = 3; }');
		check('a null setter written through @:allow', 'var b = new Box(); b.shown = 4; return b.shown;', '4', null,
			'@:allow(world.T) class Box { public function new() {} public var shown(default, null):Int = 0; }');
		check('untyped passthrough', 'return untyped 5;', '5');

		// A meta written without parentheses has no argument list at all, and the compiler's closure
		// pass walked that list as if it were empty. It ended the whole batch on a null, every module
		// in it included, rather than the one module that carried the meta.
		check('a meta without arguments on a call', 'return @:privateAccess new Holder().secret();', '42', null,
			'class Holder { public function new() {} function secret():Int return 42; }');
		check('a meta without arguments on a host field', 'return @:privateAccess new HostBase().kept;', '0', null,
			'import HostBase;');
		check('multi catch', 'try { throw "x"; } catch (e:Int) { return "int"; } catch (e:String) { return "str"; }',
			'str');
		check('static extension', 'return "ab".startsWith("a") ? "y" : "n";', 'y', '', 'using StringTools;');
		check('instance field', 'var t = new T(); t.n = 6; return t.n;', '6',
			'public var n:Int = 0;\n\tpublic function new() {}');
		check('instance method', 'return new T().twice(4);', '8',
			'public function new() {}\n\tpublic function twice(a:Int) return a * 2;');
		check('property accessors', 'var t = new T(); t.v = 5; return t.v;', '10',
			'public var v(get, set):Int;\n\tvar raw:Int = 0;\n\tpublic function new() {}\n\tfunction get_v() return raw * 2;\n\tfunction set_v(x:Int) { raw = x; return x; }');

		check('switch array destructure',
			'var a = [1, 2]; switch (a) { case [x, y]: return x * 10 + y; default: return 0; }', '12');
		check('switch object pattern',
			'var o = {k: 3}; switch (o) { case {k: 3}: return "hit"; default: return "miss"; }', 'hit');
		check('switch nested array',
			'var a = [[1, 2]]; switch (a) { case [[x, y]]: return x + y; default: return 0; }', '3');

		at('closures');
		check('sibling closures share a name',
			'var out:Array<Dynamic> = [];'
			+ ' var a = function() return [for (i in 0...3) i].join(",");'
			+ ' var b = function() { var i = 0; while (i < 3) i++; return i; };'
			+ ' out.push(a()); out.push(b()); return out.join("/");',
			'0,1,2/3');

		check('sibling closures, for and for',
			'var a = function() { var t = 0; for (i in 0...4) t += i; return t; };' +
			' var b = function() { var i = 9; return i; };' + ' return a() + "/" + b();',
			'6/9');

		check('capture still boxes', 'var n = 1; var bump = function() n = n + 10; bump(); return n;', '11');

		check('capture boxes an argument', 'return taker(5);', '15',
			'static function taker(n:Int):Int { var bump = function() n = n + 10; bump(); return n; }');

		at('syntax');
		check('is operator', 'var s:Dynamic = "x"; return s is String;', 'true');
		check('is operator, false', 'var s:Dynamic = 5; return s is String;', 'false');
		check('is operator on a scripted class', 'var v:Dynamic = new T(); return v is T;', 'true',
			'public function new() {}');
		check('a dotted host type as a value', 'return Type.getClassName(haxe.ds.StringMap);', 'haxe.ds.StringMap');
		check('a dotted host type in isOfType', 'var m:Dynamic = new haxe.ds.StringMap<Int>(); return Std.isOfType(m, haxe.ds.StringMap);',
			'true');
		check('a dotted host type its module is not named for',
			'var m:Dynamic = new haxe.ds.StringMap<Int>(); return Type.getClassName(haxe.Constraints.IMap) + "," + Std.isOfType(m, haxe.Constraints.IMap) + "," + (m is haxe.Constraints.IMap);',
			'haxe.IMap,true,true');
		check('a dotted host type beside the one its module is named for',
			'var c:Dynamic = new other.Elsewhere.Ctx(); return Type.getClassName(other.Elsewhere.Ctx) + "," + Std.isOfType(c, other.Elsewhere.Ctx);',
			'other.Ctx,true');

		at('inheritance');
		check('super call', 'return new Child().speak();', 'base then child', null,
			'class Base { public function new() {} public function speak():String return "base"; }\n' +
			'class Child extends Base { public function new() { super(); } ' +
			'override public function speak():String return super.speak() + " then child"; }');

		check('super constructor with an argument', 'return new Child(7).total();', '9', null,
			'class Base { var n:Int; public function new(n:Int) { this.n = n; } public function total():Int return n; }\n' +
			'class Child extends Base { public function new(n:Int) { super(n + 2); } }');

		check('super field read', 'return new Child().borrowed();', 'held', null,
			'class Base { public var kept:String; public function new() { kept = "held"; } }\n' +
			'class Child extends Base { public function new() { super(); } ' +
			'public function borrowed():String return super.kept; }');

		// No constructor of its own, so the one Haxe would generate has to be written: without it the
		// base's constructor is inherited and every initialiser below it starts zeroed.
		check('member initialiser in a class that inherits its constructor', 'var c = new Child(7); return c.total() + c.extra;',
			'12', null,
			'class Base { var n:Int; public function new(n:Int) { this.n = n; } public function total():Int return n; }\n' +
			'class Child extends Base { public var extra:Int = 5; }');

		check('member initialisers two levels below the constructor',
			'var g = new Grand(1); return g.total() + g.extra + g.more.length;', '8', null,
			'class Base { var n:Int; public function new(n:Int) { this.n = n; } public function total():Int return n; }\n' +
			'class Child extends Base { public var extra:Int = 5; }\n' +
			'class Grand extends Child { public var more:Array<Int> = [1, 2]; }');

		var scriptBase:String = 'class Base { public var tag:String; public function new() { tag = "t"; } '
			+ 'public function hello():String return "hi"; }\n';
		check('a host type named bare under a script base', 'return new Child().named();', 'HostBase,hi,t', null,
			scriptBase + 'class Child extends Base { public function new() { super(); } '
			+ 'public function named():String return Type.getClassName(HostBase) + "," + hello() + "," + tag; }');
		check('a package named under a script base', 'return new Child().named();', 'haxe.ds.StringMap', null,
			scriptBase + 'class Child extends Base { public function new() { super(); } '
			+ 'public function named():String return Type.getClassName(haxe.ds.StringMap); }');

		check('member initialiser over a host base with no constructor of its own', 'return new Sub().extra + new Sub().kept;',
			'5', null, 'import HostBase;\nclass Sub extends HostBase { public var extra:Int = 5; }');

		// hxcpp hands a class without a constructor its base's only when that base is a script class.
		var hostMid:String = 'import HostBase;\nclass Mid extends HostBase {}\n';
		check('a class without a constructor over a host base, constructed', 'return new Mid().made;', 'host', null, hostMid);
		check('super() through a class without a constructor', 'return new Sub().made;', 'host', null,
			hostMid + 'class Sub extends Mid { public function new() { super(); } }');
		check('an implicit super() through a class without a constructor', 'var s = new Sub(); return s.made + s.extra;', 'host5',
			null, hostMid + 'class Sub extends Mid { public var extra:Int = 5; }');

		at('shapes');
		check('a do while', 'var i = 0; var n = 0; do { n += i; i++; } while (i < 5); return n;', '10');
		check('a nested function calling itself', 'return fact(5);', '120',
			'static function fact(n:Int):Int { return n <= 1 ? 1 : n * fact(n - 1); }');
		check('a function value in a local', 'var f = function(x:Int):Int return x * 3; return f(4);', '12');
		check('a function value passed along', 'return apply(function(x:Int):Int return x + 1, 41);', '42',
			'static function apply(f:Int->Int, v:Int):Int { return f(v); }');
		check('a typed catch', 'try { throw "boom"; } catch (e:String) { return "got " + e; } return "no";',
			'got boom');
		check('a rethrow',
			'try { try { throw "inner"; } catch (e:Dynamic) { throw e; } } catch (e:Dynamic) { return "out " + e; } return "no";',
			'out inner');
		check('a comprehension with a guard', 'return [for (i in 0...10) if (i % 3 == 0) i].join(",");', '0,3,6,9');
		check('a map literal read back', 'var m = ["a" => 1, "b" => 2]; return m["a"] + m["b"];', '3');
		check('a nested structure', 'var o = {a: {b: 7}}; return o.a.b;', '7');
		check('an array of arrays', 'var g = [[1, 2], [3, 4]]; return g[1][0] + g[0][1];', '5');
		check('a static calling a static', 'return outer(3);', '12',
			'static function inner(n:Int):Int { return n * 3; } static function outer(n:Int):Int { return inner(n) + 3; }');
		check('a string built in a loop', 'var s = ""; for (i in 0...4) s += i; return s;', '0123');
		check('a while with a break and a continue',
			'var i = 0; var n = 0; while (true) { i++; if (i > 8) break; if (i % 2 == 0) continue; n += i; } return n;',
			'16');
		check('a switch on a string',
			'var s = "b"; switch (s) { case "a": return 1; case "b": return 2; default: return 3; }', '2');
		check('a ternary chain', 'var n = 7; return n < 5 ? "low" : n < 10 ? "mid" : "high";', 'mid');
		check('an unsafe cast in parentheses', 'var d:Dynamic = 4; var n:Int = cast(d); return n + 1;', '5');
		check('an unsafe cast of a ternary chain in parentheses',
			'var n = 7; var s:String = cast(n < 5 ? "low" : n < 10 ? "mid" : "high"); return s;', 'mid');
		check('an unsafe cast in parentheses, then a field', 'var d:Dynamic = "abc"; return cast(d).length;', '3');

		at('arguments');
		check('an optional argument left out', 'return pad(3);', '13',
			'static function pad(n:Int, ?extra:Int):Int { return n + (extra == null ? 10 : extra); }');

		check('an optional argument given', 'return pad(3, 4);', '7',
			'static function pad(n:Int, ?extra:Int):Int { return n + (extra == null ? 10 : extra); }');

		check('a default argument taken', 'return step(3);', '10',
			'static function step(n:Int, k:Int = 7):Int { return n + k; }');

		check('a default argument overridden', 'return step(3, 1);', '4',
			'static function step(n:Int, k:Int = 7):Int { return n + k; }');

		check('two optionals, one given', 'return three(1, 2);', '1/2/9',
			'static function three(a:Int, ?b:Int, ?c:Int):String { return a + "/" + (b == null ? 8 : b) + "/" + (c == null ? 9 : c); }');

		check('an optional method argument', 'return new T().grow(2);', '12',
			'public function new() {} public function grow(n:Int, ?by:Int):Int { return n + (by == null ? 10 : by); }');

		// A call on `this` is typed by the method's header, which declares an optional `String` as a
		// `String`: the call writes one there, and the body has to read it as one.
		check('an optional String method argument given, called on this', 'return new T().g();', '(given)',
			'public function new() {} public function g():String return f("given"); '
			+ 'function f(?why:String):String return "(" + why + ")";');

		check('a default String method argument given, called on this', 'return new T().g();', 'given:(given) 5',
			'var kept = ""; public function new() {} public function g():String return f("given"); '
			+ 'function f(why:String = "pressed"):String { if (kept == "") kept = why; return kept + ":(" + why + ") " + why.length; }');

		check('a default String method argument left out, called on this', 'return new T().g();', '(pressed)',
			'public function new() {} public function g():String return f(); '
			+ 'function f(why:String = "pressed"):String return "(" + why + ")";');

		// Which optional a short call leaves out is decided by type, not by position, and the ones
		// above never show it because their optionals are all at the end. A constructor of the shape
		// every scene graph is built on, `(thing, ?options, ?parent)`, is where it shows: the call
		// writes two arguments meaning the first and the last, and a binding that goes in order puts
		// the parent in the options and the constructor fails on a type the script never mentioned.
		// Written against a host class on purpose. A script's own function is bound by a runtime that
		// has its parameter list in front of it, and a compiled one's is not: nothing at runtime
		// carries a constructor's signature, so this is the half that had to be recorded to be asked.
		var shaped:String = 'import HostShaped;';

		check('a host optional in the middle left out',
			'var p = new HostShaped("p"); return new HostShaped("c", p).shape();', 'c/-/p', null, shaped);

		check('a host optional in the middle given',
			'var p = new HostShaped("p"); return new HostShaped("c", new HostTint("red"), p).shape();', 'c/red/p',
			null, shaped);

		check('a host optional at the end left out', 'return new HostShaped("c", new HostTint("red")).shape();',
			'c/red/-', null, shaped);

		check('every host optional left out', 'return new HostShaped("c").shape();', 'c/-/-', null, shaped);

		// The same call written as a `super`, which reaches the base through a bridge rather than
		// through `new` and so is a separate path on every backend.
		check('a host optional in the middle left out of a super',
			'var p = new HostShaped("p"); return new Sub("c", p).shape();', 'c/-/p', null,
			shaped +
			'\nclass Sub extends HostShaped { public function new(label:String, ?held:HostShaped) { super(label, held); } }');

		// Placing an argument means looking at it, and what a script holds an abstract in is a wrapper
		// around the value rather than the value. Every other call unwraps one on the way through and
		// construction was the one that did not, so this is here to keep the two together.
		check('a boxed abstract handed to a constructor', 'return new T(new HostVec(3, 4)).seen;', '3',
			'public var seen:Float; public function new(v:HostVec) { seen = v.x; }', 'import HostVec;');

		at('inheritance');
		check('an override through a base reference', 'var v:Base = new Child(); return v.speak();', 'child', null,
			'class Base { public function new() {} public function speak():String return "base"; }\n' +
			'class Child extends Base { public function new() { super(); } ' +
			'override public function speak():String return "child"; }');

		check('a method calling another on this', 'return new T().outer();', '21',
			'public function new() {} public function inner():Int return 21; public function outer():Int return inner();');

		// With an argument, which is a different instruction's worth of bookkeeping: a method's shape
		// counts the instance whether or not the call passes one, so the arguments start after it.
		// Reached only through a call on `this`, which is why the case above never found this.
		check('a method calling another on this with an argument', 'return new T().outer(6);', '20',
			'public function new() {} public function inner(n:Int):Int return n * 3; public function outer(n:Int):Int return inner(n) + 2;');
		check('a method calling another on this with two arguments', 'return new T().outer();', '11',
			'public function new() {} public function inner(a:Int, b:Float):Int return a + Std.int(b); public function outer():Int return inner(4, 7.5);');

		check('a field set by the base and read by the child', 'return new Child().read();', '7', null,
			'class Base { public var kept:Int; public function new() { kept = 7; } }\n' +
			'class Child extends Base { public function new() { super(); } ' +
			'public function read():Int return kept; }');

		check('super two deep', 'return new C().name();', 'A/B/C', null,
			'class A { public function new() {} public function name():String return "A"; }\n'
			+ 'class B extends A { public function new() { super(); } '
			+ 'override public function name():String return super.name() + "/B"; }\n'
			+ 'class C extends B { public function new() { super(); } '
			+ 'override public function name():String return super.name() + "/C"; }');
	}
}
