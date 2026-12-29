package cases;

import Conformance.World;

/** One method of `HostCalling` and ways to override it. */
private typedef Method = {
	name:String,

	/** The type of its parameter and of its result. */
	type:String,

	/** Another value of that type made of the parameter `v`. */
	changed:String,

	/** What the host answers when it gets back what it gave. */
	same:String,

	/** What it answers when it gets the changed value. */
	other:String
}

/**
 * Methods of the host overridden by a script and called by the host, for every kind of value, with every way of writing the
 * parameter's type and the result's down.
 *
 * The host hands its arguments over by its own types and reads the result by its own, whatever the script wrote. A compiled
 * script has to take them that way.
 */
class Overrides {
	static final METHODS:Array<Method> = [
		{name: 'whole', type: 'Int', changed: 'v + v', same: '8,-300001', other: '15,-600001'},
		{name: 'broken', type: 'Float', changed: 'v + 0.25', same: '5,1.5', other: '5.5,1.625'},
		{name: 'flag', type: 'Bool', changed: '!v', same: 'yes,no', other: 'no,yes'},
		{name: 'text', type: 'String', changed: 'v + "x"', same: '1b,true', other: '2bx,false'},
		{name: 'item', type: 'HostItem', changed: 'new HostItem(v.n + 1)', same: '8', other: '10'},
		{name: 'open', type: 'Dynamic', changed: '[v]', same: '1,1.5,true,t,null', other: '[1],[1.5],[true],[t],[null]'},
		{name: 'maybeWhole', type: 'Null<Int>', changed: 'v == null ? 3 : v + 1', same: '7,true', other: '8,false'},
		{name: 'maybeBroken', type: 'Null<Float>', changed: 'v == null ? 0.5 : v + 1', same: '7.5,true', other: '8.5,false'},
		{name: 'maybeFlag', type: 'Null<Bool>', changed: 'v == null ? true : !v', same: 'true,false,true', other: 'false,true,false'},
		{name: 'list', type: 'Array<Int>', changed: 'v.concat([5])', same: '10,3,3', other: '10,2,4'},
		{name: 'table', type: 'Map<String, Int>', changed: '["a" => v.get("a") + 1, "b" => 2]', same: '2,false', other: '3,true'},
		{name: 'work', type: 'Int->Int', changed: 'function(n:Int):Int return (v(n) : Int) * 3', same: '12', other: '36'},
		{name: 'shape', type: '{n:Int, f:Float}', changed: '{n: v.n + 1, f: v.f + 0.25}', same: '3,1', other: '4,1.5'},
		{name: 'axes', type: 'HostAxes', changed: 'v == HostAxes.X ? HostAxes.Y : HostAxes.X', same: '2', other: '17'},
		{name: 'vec', type: 'HostVec', changed: '(v : HostVec) * 2', same: '5', other: '10'}
	];

	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 */
	public static function run(world:World):Void {
		for (method in METHODS)
			for (takes in [method.type, '', 'Dynamic'])
				for (gives in [method.type, ''])
					if (takes != 'Dynamic' || method.type != 'Dynamic')
						world('${method.name}, parameter ${takes == '' ? 'without a type' : takes}, result ${gives == '' ? 'without a type' : gives}',
							[source(method, takes == '' ? '' : ':$takes', gives == '' ? '' : ':$gives')],
							'${method.same}|${method.same}|${method.other}');

		world('nothing given back', [
			'package world;
				class T { public static function answer():Dynamic { return [new Typed().ask("nothing"), new Untyped().ask("nothing"), new Above().ask("nothing")].join("|"); } }
				class Typed extends HostCalling { public function new() super(); override public function nothing(v:Float, n:Int):Void { trail.push("own" + v + n); } }
				class Untyped extends HostCalling { public function new() super(); override public function nothing(v, n) { trail.push("own" + v + n); } }
				class Above extends HostCalling { public function new() super(); override public function nothing(v, n) { super.nothing(v / 0.5, n + 1); trail.push("own" + v); } }'
		], 'own0.52|own0.52|host13 own0.5');

		mixed(world, 'all typed', ':Int', ':Float', ':Bool', ':String', ':HostItem', ':Float', ':Int', ':Dynamic', ':String');
		mixed(world, 'none typed', '', '', '', '', '', '', '', '', '');
		mixed(world, 'every other one typed', ':Int', '', ':Bool', '', ':HostItem', '', ':Int', '', ':String');
		mixed(world, 'the others typed', '', ':Float', '', ':String', '', ':Float', '', ':Dynamic', '');

		world('arguments the host leaves out, optional in the script', [
			'package world;
				class T { public static function answer():Dynamic { return new Own().ask("left") + "|" + new Bare().ask("left"); } }
				class Own extends HostCalling { public function new() super(); override public function left(?a:Int, ?b:Float, ?c:Bool, ?d:String, ?e:HostItem):String return a + "/" + b + "/" + c + "/" + d + "/" + (e == null); }
				class Bare extends HostCalling { public function new() super(); override public function left(?a, ?b, ?c, ?d, ?e) return super.left(a, b, c, d) + (e == null); }'
		],
			'null/null/null/null/true 1/null/null/null/true 1/2.5/false/null/true null/null/true/d/false|null,null,null,null,truetrue 1,null,null,null,truetrue 1,2.5,false,null,truetrue null,null,true,d,truefalse');
		world('arguments the host leaves out, with default values of the script', [
			'package world;
				class T { public static function answer():Dynamic { return new Own().ask("given") + "|" + new Bare().ask("given"); } }
				class Own extends HostCalling { public function new() super(); override public function given(a:Int = 4, b:Float = 0.5, c:Bool = false, d:String = "s"):String return a + "/" + b + "/" + c + "/" + d; }
				class Bare extends HostCalling { public function new() super(); override public function given(a = 4, b = 0.5, c = false, d = "s") return super.given(a) + super.given(a, b, c); }'
		],
			'4/0.5/false/s 5/0.5/false/s 5/2.5/false/s 6/1/true/z|4,1.5,true,d4,0.5,false,d 5,1.5,true,d5,0.5,false,d 5,1.5,true,d5,2.5,false,d 6,1.5,true,d6,1,true,d');
		world('arguments the host leaves out, of other types in the topmost version', [
			'package world;
				import HostRetyped;
				class T { public static function answer():Dynamic { var out = []; var all:Array<HostRetyped> = [new Own(), new Bare(), new Handed(), new Low()]; for (one in all) for (name in ["shades", "basics", "perhaps", "tight"]) out.push(one.ask(name)); return out.join("|"); } }
				class Own extends HostRetyped { public function new() super();
					override public function shades(n:Int, a:Int = 11, b:Float = 0.75, c:String = "own"):String return n + "/" + a + "/" + b + "/" + c;
					override public function basics(n:Int, a:HostShade = DARK, b:HostWeight = THICK, c:HostWord = LONG):String return n + "/" + a + "/" + b + "/" + c;
					override public function perhaps(n:Int, a:Null<HostShade> = DARK, b:Null<Float> = 0.75, c:Null<String> = "own"):String return n + "/" + a + "/" + b + "/" + c;
					override public function tight(n:Int, a:Dynamic = 11, b:Dynamic = 0.75, c:Dynamic = "own"):String return n + "/" + a + "/" + b + "/" + c; }
				class Bare extends HostRetyped { public function new() super();
					override public function shades(n, a = 11, b = 0.75, c = "own") return super.shades(n, a, b, c) + n;
					override public function basics(n, a = 12, b = 0.75, c = "own") return super.basics(n, a, b, c) + n; }
				class Handed extends HostRetyped { public function new() super(); }
				class Low extends HostRetypedLow { public function new() super();
					override public function shades(n:Int, a:HostShade = 11, b:HostWeight = 0.75, c:HostWord = "own"):String return super.shades(n, a, b, c) + n;
					override public function basics(n:Int, a:Int = 12, b:Float = 0.75, c:String = "own"):String return super.basics(n, a, b, c) + n; }'
		],
			'1/11/0.75/own 2/9/0.75/own 3/7/0.25/own 4/2/0.5/s|1/2/2.5/long 2/8/2.5/long 3/8/0.25/long 4/8/0.25/z|1/2/0.75/own 2/8/0.75/own 3/2/0.25/own 4/8/0.75/z|1/11/0.75/own 2/8/0.75/own 3/8/0.25/own 4/8/0.25/z|mid1,11,0.75,own1 mid2,9,0.75,own2 mid3,7,0.25,own3 mid4,2,0.5,s4|mid1,12,0.75,own1 mid2,8,0.75,own2 mid3,8,0.25,own3 mid4,8,0.25,z4|mid1,9,4.5,g mid2,8,4.5,g mid3,9,0.25,g mid4,8,4.5,z|mid1,5,5.5,f mid2,8,5.5,f mid3,8,0.25,f mid4,8,0.25,z|mid1,4,3.5,e mid2,9,3.5,e mid3,7,0.25,e mid4,2,0.5,s|mid1,9,0.5,s mid2,8,0.5,s mid3,8,0.25,s mid4,8,0.25,z|mid1,9,4.5,g mid2,8,4.5,g mid3,9,0.25,g mid4,8,4.5,z|mid1,5,5.5,f mid2,8,5.5,f mid3,8,0.25,f mid4,8,0.25,z|low1,11,0.75,own1 low2,9,0.75,own2 low3,7,0.25,own3 low4,2,0.5,s4|low1,12,0.75,own1 low2,8,0.75,own2 low3,8,0.25,own3 low4,8,0.25,z4|mid1,9,4.5,g mid2,8,4.5,g mid3,9,0.25,g mid4,8,4.5,z|mid1,5,5.5,f mid2,8,5.5,f mid3,8,0.25,f mid4,8,0.25,z');
		world('flags the host leaves out', [
			'package world;
				class T { public static function answer():Dynamic { return new Own().ask("flags") + "|" + new Bare().ask("flags"); } }
				class Own extends HostRetyped { public function new() super(); override public function flags(n:Int, a:Bool = true, b:Bool = false):String return n + "/" + a + "/" + b; }
				class Bare extends HostRetyped { public function new() super(); override public function flags(n, a = true, b = false) return super.flags(n, a, b) + n; }'
		],
			'1/true/false 2/false/false 3/true/true 4/false/false|mid1,true,false1 mid2,false,false2 mid3,true,true3 mid4,false,false4');
		world('super with arguments left out at the end', [
			'package world;
				class T extends HostCalling { public function new() super(); public function all():String { return [super.left(), super.left(1), super.left(1, 2.5), super.given(), super.given(9), super.given(9, 0.5, false), this.given(8), given()].join(" "); } public static function answer():Dynamic return new T().all(); }'
		], 'null,null,null,null,true 1,null,null,null,true 1,2.5,null,null,true 3,1.5,true,d 9,1.5,true,d 9,0.5,false,d 8,1.5,true,d 3,1.5,true,d');
		world('accessors of a property of the host', [
			'package world;
				class T { public static function answer():Dynamic { return new Own().ask("level") + "|" + new Bare().ask("level"); } }
				class Own extends HostCalling { public function new() super(); override function get_level():Int return super.get_level() * 10; override function set_level(v:Int):Int return super.set_level(v + 1); }
				class Bare extends HostCalling { public function new() super(); override function get_level() return held * 10; override function set_level(v) return held = v + 1; }'
		], '730,73|730,73');
		world('a function of the host with another one in its place', [
			'package world;
				class T { public static function answer():Dynamic { var typed = new HostCalling(); typed.done = function(v:Int, by:Float):Float return v + by; var bare = new HostCalling(); bare.done = (v, by) -> v - by; var own = new Own(); var kept = own.ask("done"); own.done = own.half; return [typed.ask("done"), bare.ask("done"), kept, own.ask("done")].join("|"); } }
				class Own extends HostCalling { public function new() super(); public function half(v:Int, by:Float):Float return v / 2; }'
		], '3.5|0.5|3|1');
		world('called by the script and by the host', [
			'package world;
				class T extends HostCalling { public function new() super(); override public function whole(v) return v + 1; override public function broken(v) return v + 0.5; override public function flag(v) return !v; override public function text(v) return v + "!";
					public function all():String { return [whole(1) + this.whole(2) + super.whole(3), broken(1) + this.broken(2) + super.broken(3)].join(",") + flag(true) + super.flag(true) + text("a") + super.text("b"); }
					public static function answer():Dynamic { var t = new T(); var d:Dynamic = t; return [t.all(), t.ask("whole"), t.ask("broken"), t.ask("flag"), t.ask("text"), d.whole(5), d.broken(5), d.flag(false), d.text("d")].join("|"); } }'
		], '8,7falsetruea!b|9,-300000|6,1.75|no,yes|2b!,false|6|5.5|true|d!');
		world('two classes deep, the lower one without some types', [
			'package world.base;
				class Mid extends HostCalling { public function new() super(); override public function whole(v:Int):Int return v + 10; override public function text(v) return "<" + v + ">"; }',
			'package world.game;
				class Leaf extends world.base.Mid { public function new() super(); override public function whole(v) return super.whole(v) * 2; override public function text(v:String):String return super.text(v) + v; override public function broken(v:Float) return v / 4;
					public static function answer():Dynamic { var l = new Leaf(); return [l.ask("whole"), l.ask("text"), l.ask("broken"), l.ask("flag")].join("|"); } }'
		], '35,-599981|4<b>b,false|1.25,0.375|yes,no');
		world('a base with a type parameter', [
			'package world;
				class T { public static function answer():Dynamic { var w = new Wholes(); w.add(3); w.add(9); w.add(5); var i = new Items(); i.add(new HostItem(2)); i.add(new HostItem(7)); var b = new Broken(); b.add(1.5); b.add(0.5); return (w.best() + 1) + "|" + w.trail.join(" ") + "|" + i.best().n + "|" + i.trail.join(" ") + "|" + (b.best() * 2) + "|" + b.trail.join(" "); } }
				class Wholes extends HostHolding<Int> { public function new() super(); override public function added(v:Int, at:Int):Void { super.added(v, at); trail.push("own" + (v + at)); } override public function better(a:Int, b:Int):Int return a > b ? a : b; }
				class Items extends HostHolding<HostItem> { public function new() super(); override public function added(v:HostItem, at:Int):Void { trail.push("own" + v.n + at); } override public function better(a:HostItem, b:HostItem):HostItem return a.n > b.n ? a : b; }
				class Broken extends HostHolding<Float> { public function new() super(); override public function added(v:Float, at:Int):Void { trail.push("own" + (v + at)); } override public function better(a:Float, b:Float) return a > b ? b : a; }'
		], '10|host0 own3 host1 own10 host2 own7|7|own20 own71|1|own1.5 own1.5');
		world('a base with a type parameter, without types', [
			'package world;
				class T { public static function answer():Dynamic { var w = new Wholes(); w.add(3); w.add(9); w.add(5); var i = new Items(); i.add(new HostItem(2)); i.add(new HostItem(7)); var b = new Broken(); b.add(1.5); b.add(0.5); return (w.best() + 1) + "|" + w.trail.join(" ") + "|" + i.best().n + "|" + i.trail.join(" ") + "|" + (b.best() * 2) + "|" + b.trail.join(" "); } }
				class Wholes extends HostHolding<Int> { public function new() super(); override public function added(v, at) { super.added(v, at); trail.push("own" + (v + at)); } override public function better(a, b) return a > b ? a : b; }
				class Items extends HostHolding<HostItem> { public function new() super(); override public function added(v, at) { trail.push("own" + v.n + at); } override public function better(a, b) return a.n > b.n ? a : b; }
				class Broken extends HostHolding<Float> { public function new() super(); override public function added(v, at) { trail.push("own" + (v + at)); } override public function better(a, b) return a > b ? b : a; }'
		], '10|host0 own3 host1 own10 host2 own7|7|own20 own71|1|own1.5 own1.5');
	}

	/** @return A module whose classes hand a value back, hand it to the base's method, and change it. */
	static function source(method:Method, takes:String, gives:String):String {
		var head:String = 'override public function ${method.name}(v$takes)$gives return';

		return 'package world;
			class T { public static function answer():Dynamic return [new Same().ask("${method.name}"), new Above().ask("${method.name}"), new Other().ask("${method.name}")].join("|"); }
			class Same extends HostCalling { public function new() super(); $head v; }
			class Above extends HostCalling { public function new() super(); $head super.${method.name}(v); }
			class Other extends HostCalling { public function new() super(); $head ${method.changed}; }';
	}

	/** A method with a parameter of every kind, some of them written down. */
	static function mixed(world:World, label:String, a:String, b:String, c:String, d:String, e:String, f:String, g:String, h:String, gives:String):Void {
		var head:String = 'override public function mixed(a$a, b$b, c$c, d$d, e$e, f$f, g$g, h$h)$gives return';

		world('parameters of every kind, $label', [
			'package world;
				class T { public static function answer():Dynamic return [new Own().ask("mixed"), new Above().ask("mixed")].join("|"); }
				class Own extends HostCalling { public function new() super(); $head (a + b) + "/" + !c + "/" + d + e.twice() + "/" + (f - g) + "/" + h; }
				class Above extends HostCalling { public function new() super(); $head super.mixed(a + g, b + f, !c, d + "+", new HostItem(e.n * 3), f / 4, g - 9, h); }'
		], '3.5/false/d10/-1/8.5|8,8.5,false,d+,15,1.5,-2,8.5');
	}
}
