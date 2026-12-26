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
	}
}
