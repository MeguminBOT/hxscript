package cases;

import Conformance.World;

/** Script classes whose base is a class of the host. */
class HostClasses {
	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		world('host base: scripted middle in another module, host calls the override', [
			'package world.base;
				import hostnames.Util;
				class Mid extends HostActor { public var seen:String = ""; public function new() { super(); } override public function update(elapsed:Float):Void { super.update(elapsed); seen = Util.hi() + count; } }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); public static function answer():Dynamic { var l = new Leaf(); l.tick(); l.tick(); return l.seen + "|" + l.trail.join(","); } }'
		], 'host-util2|host-new,host-setup,host-update,host-update');
		world('base Haxe has to construct, without a constructor in the script', [
			'package world;
				class T { public static function answer():Dynamic { var a = new Own("a"); var b = new Own("b", new HostItem(1), 3); var c = new Lower("c", 5); return [a.name + a.size, b.name + b.size, c.name + c.size + c.k, a.trail.join("-")].join(","); } }
				class Own extends HostSealed {}
				class Lower extends Own { public var k:Int = 2; }'
		], 'a7,b4,c52,host-host-ready');
		world('base Haxe has to construct, two constructors in the script', [
			'package world.base;
				class Mid extends HostSealed { public var log:String = "m"; public function new(n:String) { var k = n + n; super("<" + k + ">", 4); log += k; trail.push("mid"); } }',
			'package world.game;
				class Own extends world.base.Mid { static var runs:Int = 0; public var seen:String = "v"; public function new() { runs++; var k = 2; k++; super("o" + k); trail.push("own" + k + runs); var later = function() return k++; later(); trail.push("k" + k); } override public function ready():Void { super.ready(); trail.push("ready" + seen); } public static function answer():Dynamic { var o = new Own(); return o.name + o.size + "|" + o.log + "|" + o.trail.join(","); } }'
		], '<o3o3>4|mo3o3|host,host-ready,readyv,mid,own31,k4');
		world('base Haxe has to construct, made inside the arguments of another', [
			'package world;
				class Own extends HostSealed { public function new(n:String, ?under:Own) { var mine = n; super(mine + (under == null ? "" : under.name), 1); trail.push(mine); } public static function answer():Dynamic { var o = new Own("a", new Own("b", new Own("c"))); return o.name + "|" + o.trail.join(","); } }'
		], 'abc|host,host-ready,a');
		world('host method, arguments left out in the middle', [
			'package world;
				class T { public static function answer():Dynamic { var p = new HostPlaced("n"); return [p.place("a"), p.place("a", "t"), p.place("a", true), p.place("a", 3, "t"), p.place("a", 3, true, "t")].join(" "); } }'
		], 'a:null:null:null a:null:null:t a:null:true:null a:3:null:t a:3:true:t');
		world('host static function, arguments left out before the one given', [
			'package world;
				class T { public static function answer():Dynamic { return [HostPlaced.spread(), HostPlaced.spread("x"), HostPlaced.spread(true), HostPlaced.spread(5, new HostItem(2)), HostPlaced.spread(new HostItem(3))].join(" "); } }'
		], '1bfalse 1xfalse 1btrue 5bfalseitem2 1bfalseitem3');
		world('host method, arguments left out by a subclass', [
			'package world;
				class Own extends HostPlaced { public function new() { super("own", "t"); } override public function place(name:String, ?size:Int, ?loud:Bool, ?tag:String):String { return "<" + super.place(name, tag) + ">"; } public function all():String { return made + " " + place("a", "x") + " " + super.place("b", true) + " " + this.place("c", false, "y"); } public static function answer():Dynamic { return new Own().all(); } }'
		], 'own:null:t:new <a:null:null:x> b:null:true:null <c:null:null:y>');
		world('host static function imported, arguments left out', [
			'package world;
				import HostPlaced.spread; import HostPlaced.where as asked; using HostPlaced;
				class T { public static function answer():Dynamic { return spread("x") + " " + asked() + " " + "a".tagged("t") + " " + "a".tagged(2) + " " + "a".tagged(2, "z"); } }'
		], '1xfalse world.T.answer:true anullt a2null a2z');
		world('position of a call of the host', [
			'package world;
				class T { public static function answer():Dynamic { var o = new Own(); return [o.made, o.ask(), new HostPlaced("n").made, new HostPlaced("n", "t").made, new HostPlaced("n", 2, "t", {fileName: "f", lineNumber: 1, className: "c", methodName: "m"}).made, HostPlaced.where()].join(" "); } }
				class Own extends HostPlaced { public function new() { super("own"); } public function ask():String { return here() + here(4) + super.here(5) + this.here(); } }'
		], 'own:null:null:new nullask4ask5asknullask n:null:null:answer n:null:t:answer n:2:t:m world.T.answer:true');
		world('text of the base overridden, the host asks for it', [
			'package world;
				class Own extends HostTold { public function new() super("a"); override public function toString():String return "own " + super.toString(); public static function answer():Dynamic { var o = new Own(); return o.tell() + "|" + o + "|" + Std.string(o) + "|" + o.toString(); } }'
		], 'own told a,own told a,own told a|own told a|own told a|own told a');
		world('text of the base overridden two classes down', [
			'package world.base;
				class Mid extends HostTold { public function new(n:String) super(n); }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super("b"); override public function toString():String return name + "!"; public static function answer():Dynamic { var l = new Leaf(); return l.tell() + "|" + l; } }'
		], 'b!,b!,b!|b!');
		world('text of the base left as it is', [
			'package world;
				class Own extends HostTold { public function new() super("a"); public static function answer():Dynamic { var o = new Own(); return o.tell() + "|" + o; } }'
		], 'told a,told a,told a|told a');
		world('host base fields named like the bridge\'s locals', [
			'package world.base;
				class Mid extends HostActor { public function new() { super(); } public function read():String return scope + copy + count; }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); public function own():String { scope = "s"; copy = 1; count = 5; return read(); } public static function answer():Dynamic return new Leaf().own(); }'
		], 's15');
		world('host base: field written by the host after construction, read in the middle class', [
			'package world.base;
				class Mid extends HostActor { public function new() { super(); } public function read():String return "" + count + members.length + nums.length; public function fill():Void { nums.push(3); members.push(new HostItem(1)); count += 2; } }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); public static function answer():Dynamic { var l = new Leaf(); l.tick(); l.fill(); return l.read(); } }'
		], '311');
		world('host base: scripted middle\'s bare call to its own method the leaf overrides', [
			'package world.base;
				class Mid extends HostActor { public function new() { super(); } public function run():String return hook(); public function hook():String return "mid"; }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); override public function hook():String return "leaf>" + super.hook(); public static function answer():Dynamic return new Leaf().run(); }'
		], 'leaf>mid');
		world('host base: middle calls bare a host method the leaf overrides', [
			'package world.base;
				class Mid extends HostActor { public function new() { super(); } public function run():String return describe(); }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); override public function describe():String return "leaf>" + super.describe(); public static function answer():Dynamic return new Leaf().run(); }'
		], 'leaf>host:0');
		world('host base: middle and leaf both override a host method, host calls it', [
			'package world.base;
				class Mid extends HostActor { public function new() { super(); } override public function update(elapsed:Float):Void { super.update(elapsed); trail.push("mid"); } public function kick():Void update(1.0); }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); override public function update(elapsed:Float):Void { super.update(elapsed); trail.push("leaf"); } public static function answer():Dynamic { var l = new Leaf(); l.tick(); l.kick(); return l.trail.join(","); } }'
		],
			'host-new,host-setup,host-update,mid,leaf,host-update,mid,leaf');
		world('host base: middle overrides, leaf overrides, middle calls it bare', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public function new() { super(); } override public function describe():String return "mid>" + super.describe(); public function ask():String return describe(); }',
			'package world.game;
				import world.base.Mid;
				class Leaf extends Mid { public function new() { super(); } override public function describe():String return "leaf>" + super.describe(); public static function answer():Dynamic return new Leaf().ask(); }'
		], 'leaf>mid>host:0');
		world('host base: middle calls bare a void host method the leaf overrides with super', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public function new() { super(); } public function step():Void { update(0.1); } }',
			'package world.game;
				import world.base.Mid;
				class Leaf extends Mid { public var seen:Int = 0; public function new() { super(); } override public function update(elapsed:Float):Void { seen++; super.update(elapsed); } public static function answer():Dynamic { var l = new Leaf(); l.step(); l.step(); return l.seen + ":" + l.count; } }'
		], '2:2');
		world('host base: the leaf overrides a host method, the host calls it', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public function new() { super(); } public function other():Int return 1; }',
			'package world.game;
				import world.base.Mid;
				class Leaf extends Mid { public var seen:Int = 0; public function new() { super(); } override public function update(elapsed:Float):Void { seen++; super.update(elapsed); } public static function answer():Dynamic { var l = new Leaf(); l.tick(); l.tick(); return l.seen + ":" + l.count; } }'
		], '2:2');
		world('host base: setup called by the host constructor and overridden in the leaf', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public function new() { super(); trail.push("mid-new"); } override public function setup():Void { trail.push("mid-setup"); super.setup(); } }',
			'package world.game;
				import world.base.Mid;
				class Leaf extends Mid { public function new() { super(); trail.push("leaf-new"); } override public function setup():Void { trail.push("leaf-setup"); super.setup(); } public static function answer():Dynamic return new Leaf().trail.join(","); }'
		],
			'host-new,leaf-setup,mid-setup,host-setup,mid-new,leaf-new');
		world('host base: one scripted class only, bare call to an overridden host method', [
			'package world;
				import HostActor;
				class Leaf extends HostActor { public var seen:Int = 0; public function new() { super(); } override public function update(elapsed:Float):Void { seen++; super.update(elapsed); } public function step():Void update(0.2); public static function answer():Dynamic { var l = new Leaf(); l.step(); l.tick(); return l.seen + ":" + l.count; } }'
		], '2:2');
		world('host base: private override called through this in the scripted middle', [
			'package world.base;
				import HostActor;
				class Mid extends HostActor { public function new() { super(); } function hook():String return "mid"; public function run():String return this.hook(); }',
			'package world.game;
				import world.base.Mid;
				class Leaf extends Mid { public function new() { super(); } override function hook():String return "leaf"; public static function answer():Dynamic return new Leaf().run(); }'
		], 'leaf');
		world('override throws out of a host call, then the host calls it again', [
			'package world;
				import HostActor;
				class T extends HostActor { public var n:Int = 0; public function new() { super(); } override public function update(elapsed:Float):Void { n++; if (n == 1) throw "x"; trail.push("own" + n); } public static function answer():Dynamic { var t = new T(); try t.tick() catch (e:Dynamic) t.trail.push("caught"); return t.tick() + ":" + t.n; } }'
		], 'host-new,host-setup,caught,own2:2');
		world('bare call of an override whose super throws, then the host calls it', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; return "own(" + super.load(path) + ")"; } public function attempt():String { try return load("") catch (e:Dynamic) return "caught " + e; } public static function answer():Dynamic { var t = new T(); return t.attempt() + "|" + t.ask("b") + "|" + t.load("c") + "|" + t.n; } }'
		], 'caught empty|own(host:b)|own(host:c)|3');
		world('call through this of an override whose super throws, then the host calls it', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; return "own(" + super.load(path) + ")"; } public function attempt():String { try return this.load("") catch (e:Dynamic) return "caught " + e; } public static function answer():Dynamic { var t = new T(); return t.attempt() + "|" + t.ask("b") + "|" + t.load("c") + "|" + t.n; } }'
		], 'caught empty|own(host:b)|own(host:c)|3');
		world('host call of an override whose super throws, then the host calls it again', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; return "own(" + super.load(path) + ")"; } public function attempt():String { try return ask("") catch (e:Dynamic) return "caught " + e; } public static function answer():Dynamic { var t = new T(); return t.attempt() + "|" + t.ask("b") + "|" + t.load("c") + "|" + t.n; } }'
		], 'caught empty|own(host:b)|own(host:c)|3');
		world('override catches its own super\'s throw', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; try return "own(" + super.load(path) + ")" catch (e:Dynamic) return "none"; } public static function answer():Dynamic { var t = new T(); var a = t.load(""); return a + "|" + t.ask("") + "|" + t.ask("b") + "|" + t.load("c") + "|" + t.n; } }'
		], 'none|none|own(host:b)|own(host:c)|4');
		world('bare call of an override that catches its own super\'s throw', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; try return "own(" + super.load(path) + ")" catch (e:Dynamic) return "none"; } public function twice():String return load("") + load("b"); public static function answer():Dynamic { var t = new T(); return t.twice() + "|" + t.ask("c") + "|" + t.n; } }'
		], 'noneown(host:b)|own(host:c)|3');
		world('super of another method, bare', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; return "own(" + super.load(path) + ")"; } public function plain():String return super.load("p") + super.ask("q"); public static function answer():Dynamic { var t = new T(); return t.plain() + "|" + t.n + "|" + t.load("r") + "|" + t.n; } }'
		], 'host:pown(host:q)|1|own(host:r)|2');
		world('super method that calls back into another override', [
			'package world;
				import HostActor;
				class T extends HostActor { public function new() { super(); } override public function update(elapsed:Float):Void { trail.push("own"); super.update(elapsed); } override public function tick():String { trail.push("tick"); return super.tick(); } public function go2():String return tick(); public static function answer():Dynamic { var t = new T(); return t.go2() + "|" + t.count; } }'
		], 'host-new,host-setup,tick,own,host-update|1');
		world('two scripted levels, the lower super throws, then again', [
			'package world.q;
				import HostLoader;
				class Mid extends HostLoader { public var m:Int = 0; public function new() { super(); } override public function load(path:String):String { m++; return "mid(" + super.load(path) + ")"; } }',
			'package world.p;
				import world.q.Mid;
				class T extends Mid { public var n:Int = 0; public function new() { super(); } override public function load(path:String):String { n++; return "own(" + super.load(path) + ")"; } public function attempt():String { try return load("") catch (e:Dynamic) return "caught " + e; } public static function answer():Dynamic { var t = new T(); return t.attempt() + "|" + t.ask("b") + "|" + t.load("c") + "|" + t.n + t.m; } }'
		], 'caught empty|own(mid(host:b))|own(mid(host:c))|33');
		world('recursion through super and back', [
			'package world;
				import HostLoader;
				class T extends HostLoader { public function new() { super(); } override public function load(path:String):String { if (path.length < 3) return load(path + "x"); return "own(" + super.load(path) + ")"; } public static function answer():Dynamic { var t = new T(); return t.load("a") + "|" + t.ask("b"); } }'
		], 'own(host:axx)|own(host:bxx)');
		world('field read, imported static of the same name', [
			'package world.q;
				class Lib { public static var count:Int = 77; public static function describe():String return "lib"; public static var scope:String = "lib-scope"; }',
			'package world.p;
				import world.q.Lib.count;
				class T extends HostActor { public function new() { super(); } public function read():Dynamic return count; public static function answer():Dynamic return new T().read(); }'
		], '0');
		world('field write, imported static of the same name', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib;
				import world.q.Lib.count;
				class T extends HostActor { public function new() { super(); } public function write():Dynamic { count = 5; return this.count + ":" + Lib.count; } public static function answer():Dynamic return new T().write(); }'
		], '5:77');
		world('field increment, imported static of the same name', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib;
				import world.q.Lib.count;
				class T extends HostActor { public function new() { super(); } public function write():Dynamic { count++; count += 2; return this.count + ":" + Lib.count; } public static function answer():Dynamic return new T().write(); }'
		], '3:77');
		world('method called, function of the module of the same name', [
			'package world;
				function describe():String return "module";
				class T extends HostActor { public function new() { super(); } public function say():Dynamic return describe(); public static function answer():Dynamic return new T().say(); }'
		], 'host:0');
		world('method called, imported static function of the same name', [
			'package world.q;
				class Lib { public static function describe():String return "lib"; }',
			'package world.p;
				import world.q.Lib.describe;
				class T extends HostActor { public function new() { super(); } public function say():Dynamic return describe(); public static function answer():Dynamic return new T().say(); }'
		], 'host:0');
		world('field read, variable of the module of the same name', [
			'package world;
				var scope:String = "module-scope";
				class T extends HostActor { public function new() { super(); } public function read():Dynamic return scope; public static function answer():Dynamic return new T().read(); }'
		], 'host-scope');
		world('field written, variable of the module of the same name', [
			'package world;
				var scope:String = "module-scope";
				class T extends HostActor { public function new() { super(); } public function write():Dynamic { scope = "new"; return this.scope; } public static function answer():Dynamic return new T().write(); }'
		], 'new');
		world('method as a value, function of the module of the same name', [
			'package world;
				function describe():String return "module";
				class T extends HostActor { public function new() { super(); } public function say():Dynamic { var f:Void->String = describe; return f(); } public static function answer():Dynamic return new T().say(); }'
		], 'host:0');
		world('static function reads the import', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				import world.q.Lib.count;
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return count; }'
		], '77');
		world('static function calls the function of the module', [
			'package world;
				function describe():String return "module";
				class T extends HostActor { public function new() { super(); } public static function answer():Dynamic return describe(); }'
		], 'module');
		world('field read two classes down, imported static of the same name', [
			'package world.q;
				class Lib { public static var count:Int = 77; }',
			'package world.p;
				class Mid extends HostActor { public function new() { super(); } }',
			'package world.p;
				import world.q.Lib.count;
				class T extends Mid { public function new() { super(); } public function read():Dynamic return count; public static function answer():Dynamic return new T().read(); }'
		], '0');
		world('no name in the way', [
			'package world;
				class T extends HostActor { public function new() { super(); } public function read():Dynamic { count = 4; return count + ":" + describe() + ":" + scope; } public static function answer():Dynamic return new T().read(); }'
		], '4:host:4:host-scope');
		world('in a closure, function of the module of the same name', [
			'package world;
				function describe():String return "module";
				class T extends HostActor { public function new() { super(); } public function say():Dynamic { var f = function():String return describe(); return f(); } public static function answer():Dynamic return new T().say(); }'
		], 'host:0');
		world('a safe class, an override that throws', [
			'package world;
				@:safe class Own extends HostActor { public function new() super(); override public function update(elapsed:Float):Void { trail.push("own"); throw "x"; } public static function answer():Dynamic { return new Own().tick() + "|" + new Other().ask("open"); } }
				@:safe class Other extends HostCalling { public function new() super(); override public function open(v:Dynamic):Dynamic { if (v == null) return "o"; throw "y"; } }'
		], 'host-new,host-setup,own|null,null,null,null,o', 'Own.update: x');
		world('a safe class, a constructor that throws', [
			'package world;
				@:safe class Own extends HostActor { public var n:Int = 1; public function new() { super(); n = 2; throw "x"; } public static function answer():Dynamic { var o = new Own(); return o.n + o.tick(); } }'
		], '2host-new,host-setup,host-update', 'Own.new: x');
		world('a safe class over one that is not, and one that is not over a safe one', [
			'package world;
				class Mid extends HostActor { public function new() super(); override public function update(elapsed:Float):Void throw "x"; }
				@:safe class Low extends Mid {}
				class Last extends Low {}',
			'package world; import world.Mid;
				class T { public static function answer():Dynamic { var low = new Low(); var last = new Last(); var mid = new Mid(); return HostActor.tries(function() low.tick()) + HostActor.tries(function() last.tick()) + HostActor.tries(function() mid.tick()); } }'
		], 'nonexx', 'Low.update: x');

		world('library base, an output', [
			'package world; import haxe.io.Output; import haxe.io.Bytes;
				class T { public static function answer():Dynamic { var t = new Text("m"); t.writeString("hello"); t.writeByte(33); var o:Output = t; o.writeString("?"); o.bigEndian = true; o.writeInt16(0x4142); return t.text() + "|" + Text.made + "|" + Text.first.text() + "|" + (o is Text) + "|" + (o is haxe.io.Input); } }
				class Text extends Output { public static var made:Int = 0; public static var first:Text = new Text("s"); public var held:Array<Int> = []; var mark:String; public function new(mark:String) { this.mark = mark; made++; }
					override public function writeByte(c:Int):Void held.push(c);
					override public function writeBytes(s:Bytes, pos:Int, len:Int):Int { for (i in 0...len) writeByte(s.get(pos + i)); return len; }
					public function text():String return mark + ":" + [for (c in held) String.fromCharCode(c)].join(""); }'
		], 'm:hello!?AB|2|s:|true|false');
		world('library base, an input', [
			'package world; import haxe.io.Eof;
				class T { public static function answer():Dynamic { var r = new Read("line\nrest"); var out = [r.readLine(), r.readLine()]; try r.readByte() catch (e:Eof) out.push("eof"); return out.join("|"); } }
				class Read extends haxe.io.Input { var at:Int = 0; var from:String; public function new(from:String) this.from = from; override public function readByte():Int { if (at >= from.length) throw new Eof(); return from.charCodeAt(at++); } }'
		], 'line|rest|eof');
		world('host base with a type parameter, used by another module', [
			'package world;
				class Hold extends HostHolding<Int> { public static var all:Int = 0; public function new() { super(); all++; } override public function added(v:Int, at:Int):Void { super.added(v, at); trail.push("own" + (v + at)); } override public function better(a:Int, b:Int):Int return a > b ? a : b; }',
			'package world.other; import world.Hold;
				class T { public static function answer():Dynamic { var h = new Hold(); h.add(3); h.add(9); h.add(5); h.trail.push("x"); var x:HostHolding<Int> = h; return h.best() + "|" + h.trail.join(" ") + "|" + x.members.length + "|" + Hold.all + "|" + (x is Hold); } }'
		], '9|host0 own3 host1 own10 host2 own7 x|3|1|true');
		world('abstract with a class for every type, by what functions take', [
			'package world;
				class T { public static function answer():Dynamic {
					var out = []; var n = 0; var log = "";
					var none = new HostMany<Void->Void>(); none.add(() -> n++); none.add(() -> n += 2); none.call(); out.push(n + ":" + none.count());
					var one = new HostMany<Int->Void>(); one.add(v -> n += v); one.call(5); out.push("" + n);
					var two = new HostMany<(String, Int)->Void>(); two.add((a, b) -> log += a + b); two.call("x", 3); out.push(log);
					var told:HostMany<Int->Void> = new HostMany(); told.add(v -> n -= v); told.call(4); out.push("" + n);
					return out.join(" ");
				} }'
		], '3:2 8 x3 4');
		world('abstract with a class for every type, by the type of the values', [
			'package world;
				import HostMany.HostRow;
				class T { public static function answer():Dynamic {
					var w = new HostRow<Int>(3); w[1] = 7;
					var f = new HostRow<Float>(2); var b = new HostRow<Bool>(1, [true]); var g = new HostRow<Void->Void>(); var q = new HostRow<String>(2, ["a"]);
					return [w.tell(), f.tell(), b.tell(), g.tell(), q.tell(), "" + w[0], "" + w[1], "" + f[0], "" + b[0], q[0], q[1], "" + w.length].join(",");
				} }'
		], 'wholes3,fractions2,flags1,functions0,objects2,0,7,0.5,true,a,null,3');
		world('abstract with a class for every type, in fields and through a typedef', [
			'package world;
				import HostMany.HostRow;
				class T { static var rung:Int = 0; static final bell:Bell = new Bell(); var own:HostMany<T->Void> = new HostMany<T->Void>(); function new() {}
					public static function answer():Dynamic {
						bell.add(() -> rung += 10); bell.call();
						var t = new T(); t.own.add(function(who:T) rung += who == t ? 1 : 100); t.own.call(t);
						var row:HostRow<T> = new HostRow<T>(2);
						return rung + row.tell() + (row[0] == null);
					} }
				typedef Bell = HostMany<Void->Void>;'
		], '11objects2true');
	}

	/**
	 * Offers the cases whose base is a class of the library with functions that Haxe puts in place on some targets, where
	 * nothing can override them.
	 *
	 * @param world What to do with one.
	 */
	public static function overLibrary(world:World):Void {
		world('library base, two classes over one', [
			'package world;
				class T { public static function answer():Dynamic { var b = new Sub(); b.add(1); b.addChar(65); b.addSub("xyz", 1, 1); var s:StringBuf = b; s.add(true); return b.toString() + "|" + b.count() + "|" + s.length + "|" + Std.string(s); } }
				class Sub extends Buf { public function new() { super(); add("sub"); } override public function toString():String return "[" + super.toString() + "]"; }
				class Buf extends StringBuf { var n:Int = 2; public function new() { super(); add("<"); } public function count():Int return ++n; }'
		], '[<sub1Aytrue]|3|11|[<sub1Aytrue]');
		world('library base, a map', [
			'package world;
				class T { public static function answer():Dynamic { var o = new Own(); var k = {a: 1}; o.set(k, 3); o.set(k, 4); o.set({a: 2}, 5); var m:haxe.ds.ObjectMap<Dynamic, Int> = o; return m.get(k) + "|" + o.sets + "|" + m.exists(k) + "|" + Lambda.count(o); } }
				class Own extends haxe.ds.ObjectMap<Dynamic, Int> { public var sets:Int = 0; override public function set(k:Dynamic, v:Int):Void { sets += v; super.set(k, v); } }'
		], '4|12|true|2');
	}
}
