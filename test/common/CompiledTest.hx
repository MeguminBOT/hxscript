import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * The step from source to compiled classes, on whichever back end the build has: what is refused, what
 * that costs the rest, and what the host sees of the result.
 *
 * What a compiled script answers is asked by the conformance list.
 */
class CompiledTest {
	/** Read by a script's static initialiser, which throws while this is set. */
	public static var armed:Bool = false;

	/** Read by a compiled script after the host has changed it. */
	public static var level:Int = 1;

	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;

		TestCase.ok('this build has a compiler', Compiler.available);

		refused();
		threw();
		reloaded();
		enumsAgain();
		homes();
		apart();
		unbridged();
		unstarted();
		once();
		added();
		held();
		made();
		safe();
		kept();
		errors();

		Sink.printing = wasPrinting;
	}

	/** Puts modules, each in package `p` and named after the class it starts with, into a world and starts it. */
	static function world(sources:Array<String>):Environment {
		var env:Environment = unborn(sources);
		env.start();
		return env;
	}

	/** Like `world`, without starting it. */
	static function unborn(sources:Array<String>):Environment {
		var env:Environment = new Environment();
		for (source in sources)
			env.addModule(module(source));
		return env;
	}

	/** @return A module in package `p` with the name of the class it starts with. */
	static function module(source:String):Module {
		var name:String = source.substr(source.indexOf('class ') + 6).split(' ')[0];
		return new Module('package p;\n' + source, name, ['p'], name + '.hx');
	}

	/** @return Which of some classes of package `p` are compiled. */
	static function compiledOf(report:Report, names:Array<String>):String {
		return names.filter(name -> report.compiled.indexOf('p.$name') >= 0).join(',');
	}

	/** Calls a static of a class of a world, through the class that stands in for it when there is one. */
	static function call(env:Environment, path:String, ?args:Array<Dynamic>):Dynamic {
		var native:Null<Dynamic> = Compiler.substitute(path);
		var fn:Null<Dynamic> = native == null ? null : Reflect.field(native, 'go');

		if (fn == null)
			fn = (cast env.resolve(path) : ScriptedClass).reflectGetField('go');

		return Reflect.callMethod(null, fn, args ?? []);
	}

	/** A module that has no compiled form is named with a reason and a line, and costs no other module. */
	static function refused():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Good {\n\tpublic static function go():Int return 41 + 1;\n}\n',
			'class Bad {\n\tpublic var v(nonesuch, never):Int = 1;\n\tpublic static function go():Int return 1;\n}\n'
		]);
		var report:Report = Compiler.compile(env);

		TestCase.eq('one module is refused', [for (skip in report.skipped) skip.name].join(','), 'Bad');
		TestCase.ok('it says why', report.skipped.length > 0 && report.skipped[0].reason != null && report.skipped[0].reason != '');
		TestCase.eq('it says where',
			report.skipped.length > 0 ? report.skipped[0].origin + ':' + report.skipped[0].line : '', 'Bad.hx:3');
		TestCase.ok('the one beside it is compiled', report.compiled.indexOf('p.Good') >= 0);
		TestCase.eq('both answer', call(env, 'p.Good') + ',' + call(env, 'p.Bad'), '42,1');
	}

	/** A first value that throws leaves its static unset and is told, and costs neither its class nor another one. */
	static function threw():Void {
		var sources:Array<String> = [
			'class Odd {\n\tstatic var v:Int = CompiledTest.armed ? throw "boot" : 1;\n\tstatic var after:Int = 3;\n\tpublic static function go():String return v + "," + after;\n}\n',
			'class Fine {\n\tpublic static function go():Int return 5;\n}\n'
		];

		for (isStarted in [false, true]) {
			var how:String = isStarted ? 'before the compile' : 'afterwards';
			Compiler.reset();
			armed = true;
			var env:Environment = isStarted ? world(sources) : unborn(sources);
			var report:Report = Compiler.compile(env);
			armed = false;

			TestCase.eq('both classes are compiled, a first value of one throws $how', compiledOf(report, ['Odd', 'Fine']), 'Odd,Fine');
			TestCase.eq('it stays unset, $how', call(env, 'p.Odd'), '0,3');
			TestCase.eq('its class says so, $how', (cast env.resolve('p.Odd') : ScriptedClass).staticFailure, 'v: boot');
			TestCase.eq('the other one answers, $how', call(env, 'p.Fine'), 5);
		}
	}

	/** The same names with other source: what was made before keeps its code, what is made now has the new. */
	static function reloaded():Void {
		for (isCleared in [true, false])
			reload(isCleared, isCleared ? 'after a reset' : 'without one');
	}

	static function reload(isCleared:Bool, how:String):Void {
		function source(text:String):Array<String> {
			return [
				'class Held {\n\tpublic static var made:Int = 0;\n\tpublic var n:Int;\n\tpublic function new() { n = ++made; }\n\tpublic function tell():String return "$text:" + n + ":" + made;\n}\n',
				'class Maker {\n\tpublic static function go():Dynamic return new Held();\n}\n'
			];
		}

		Compiler.reset();
		var before:Environment = world(source('one'));
		TestCase.eq('both classes of the first world are compiled, $how', compiledOf(Compiler.compile(before), ['Held', 'Maker']), 'Held,Maker');
		var first:Dynamic = call(before, 'p.Maker');
		var firstTells:Dynamic = Reflect.field(first, 'tell');

		TestCase.eq('an object of the first world, $how', Reflect.callMethod(first, firstTells, []), 'one:1:1');

		if (isCleared)
			Compiler.reset();
		var after:Environment = world(source('two'));
		TestCase.eq('and those of the second, $how', compiledOf(Compiler.compile(after), ['Held', 'Maker']), 'Held,Maker');
		call(after, 'p.Maker');
		var second:Dynamic = call(after, 'p.Maker');

		TestCase.eq('an object of the second, $how', Reflect.callMethod(second, Reflect.field(second, 'tell'), []),
			'two:2:2');
		TestCase.eq('the first keeps its code and its statics, $how',
			Reflect.callMethod(first, Reflect.field(first, 'tell'), []), 'one:1:1');
	}

	/** A project loaded twice in one process: values of its enum are taken in the second world as in the first, whichever module stays interpreted. */
	static function enumsAgain():Void {
		for (pack in ['', 'p'])
			for (left in ['', 'Tones', 'User'])
				for (isCleared in [true, false]) {
					var how:String = (pack == '' ? 'without a package' : 'in a package') + (left == '' ? '' : ', $left interpreted') + (isCleared ? ', after a reset' : '');
					var gap:String = '\tpublic var v(nonesuch, never):Int = 1;\n';
					Compiler.reset();

					for (time in ['once', 'twice']) {
						if (isCleared)
							Compiler.reset();

						var env:Environment = new Environment();
						var named:Array<String> = pack == '' ? [] : [pack];
						var head:String = pack == '' ? '' : 'package $pack;\n';
						env.addModule(new Module(head
							+ 'enum Tone {\n\tInk;\n\tFade(by:Float);\n}\nclass Tones {\n${left == 'Tones' ? gap : ''}'
							+ '\tpublic static function of(tone:Tone):String return switch (tone) {\n\t\tcase Ink: "ink ";\n\t\tcase Fade(by): "fade " + by + " ";\n\t}\n'
							+ '\tpublic static function ink():Tone return Ink;\n}\n', 'Tones', named, 'Tones.hx'));
						env.addModule(new Module(head + 'import ${pack == '' ? '' : '$pack.'}Tones;\nclass User {\n${left == 'User' ? gap : ''}'
							+ '\tpublic static function go():String {\n\t\tvar t:Tone = Tone.Fade(0.5);\n'
							+ '\t\treturn Tones.of(Tone.Fade(0.25)) + Tones.of(t) + Tones.of(Tone.Ink) + Tones.of(Tones.ink()) + (t == Tone.Ink) + (Tones.ink() == Tone.Ink);\n\t}\n}\n',
							'User', named, 'User.hx'));
						env.start();

						var report:Report = Compiler.compile(env);
						var path:String = pack == '' ? 'User' : '$pack.User';
						TestCase.eq('its user is compiled $time $how', report.compiled.contains(path), left == '');

						var got:String = try Std.string(call(env, path)) catch (e:Dynamic) 'threw ' + Std.string(e);
						TestCase.eq('an enum loaded $time $how', got, 'fade 0.25 fade 0.5 ink ink falsetrue');
					}
				}
	}

	/** A static has one home: the host, the compiled class and the scripted one read and write the same value. */
	static function homes():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Store {\n\tpublic static var n:Int = 1;\n\tpublic static function go(by:Int):Int { n += by; return n * CompiledTest.level; }\n}\n'
		]);
		TestCase.eq('the class is compiled', compiledOf(Compiler.compile(env), ['Store']), 'Store');

		var scripted:ScriptedClass = cast env.resolve('p.Store');

		TestCase.eq('compiled code writes its static', call(env, 'p.Store', [4]), 5);
		TestCase.eq('the scripted class reads it', scripted.reflectGetField('n'), 5);

		scripted.reflectSetField('n', 10);
		TestCase.eq('and what the scripted class was given, compiled code reads', call(env, 'p.Store', [1]), 11);

		level = 3;
		TestCase.eq('a static of the host is read when it is used', call(env, 'p.Store', [0]), 33);
		level = 1;
	}

	/** A name that is something else in each module is read where the method is written. */
	static function apart():Void {
		for (name in ['module', 'who']) {
			Compiler.reset();

			var want:String = name == 'who' ? 'WhoWhoWho' : 'BaseBaseNext';
			for (isCompiled in [false, true]) {
				var env:Environment = unborn([
					'class Base {\n\tpublic function new() {}\n\tpublic function tell():String return $name.name;\n}\n',
					'class Next extends Base {\n\tpublic static function go():String return new Next().tell() + new Base().tell() + $name.name;\n}\n'
				]);
				env.variables.set('who', {name: 'Who'});
				if (isCompiled)
					TestCase.eq('which it is', compiledOf(Compiler.compile(env), ['Base', 'Next']), 'Base,Next');
				else
					env.start();
				TestCase.eq('"$name" read by a base, ${isCompiled ? 'compiled' : 'interpreted'}', call(env, 'p.Next'), want);
			}
		}
	}

	/** A class over one of the host that no bridge was made for: interpreted it says so, compiled it needs none. */
	static function unbridged():Void {
		var source:String = 'class Twice extends HostItem {\n\tpublic function new(n:Int) {\n\t\tsuper(n + 1);\n\t\ttag = "own";\n\t}\n'
			+ '\toverride public function twice():Int return super.twice() * 10;\n'
			+ '\tpublic static function go():String {\n\t\tvar one:HostItem = new Twice(1);\n\t\treturn one.twice() + one.tag;\n\t}\n}\n';

		Compiler.reset();
		var said:String = try Std.string(call(world([source]), 'p.Twice')) catch (e:Dynamic) Std.string(e);
		TestCase.ok('a base without a bridge says so, interpreted', said.indexOf('HostItem can\'t be extended for scripting') >= 0);

		Compiler.reset();
		var env:Environment = unborn([source]);
		TestCase.eq('a class over it is compiled', compiledOf(Compiler.compile(env), ['Twice']), 'Twice');
		TestCase.eq('and answers', call(env, 'p.Twice'), '40own');
	}

	/** A world that is compiled before the host starts it. */
	static function unstarted():Void {
		Compiler.reset();

		var env:Environment = new Environment();
		env.addModule(new Module('package p;\nclass Early {\n\tstatic var n:Int = 6;\n\tpublic static function go():Int return n * 7;\n}\n', 'Early', ['p'], 'Early.hx'));
		var report:Report = Compiler.compile(env);

		TestCase.ok('a world that has not started is compiled', report.compiled.indexOf('p.Early') >= 0);
		TestCase.eq('and answers', call(env, 'p.Early'), 42);
	}

	/** Every first value is worked out once for a world, whoever starts it, and a static keeps what it holds when its class is compiled later. */
	static function once():Void {
		var sources:Array<String> = [
			'class Owner {\n\tpublic static var n:Int = HostSeen.note("once", "n");\n\tstatic var list:Array<Int> = [HostSeen.note("once", "list")];\n\tstatic function __init__() HostSeen.note("once", "init");\n'
			+ '\tpublic static var add:Int->Void = v -> {\n\t\tn += v;\n\t\tlist.push(v);\n\t};\n\tpublic static function go():String return n + ":" + list.join("-") + ":" + HostSeen.told("once");\n}\n',
			'class Reader {\n\tstatic var seen:Int = Owner.n + 1;\n\tpublic static function go():String return seen + " " + Owner.go();\n}\n'
		];
		function told():String {
			var said:String = HostSeen.told('once');
			HostSeen.forget('once');
			return said;
		}

		Compiler.reset();
		told();
		var env:Environment = unborn(sources);
		TestCase.eq('compiled before anything runs', compiledOf(Compiler.compile(env), ['Owner', 'Reader']), 'Owner,Reader');
		TestCase.eq('its first values are worked out once', call(env, 'p.Reader'), '3 2:3:init n list');

		TestCase.eq('compiled once more', compiledOf(Compiler.compile(env), ['Owner', 'Reader']), 'Owner,Reader');
		TestCase.eq('nothing is worked out again', call(env, 'p.Reader'), '3 2:3:init n list');

		told();
		var next:Environment = unborn(sources);
		TestCase.eq('a second world gets the classes', compiledOf(Compiler.compile(next), ['Owner', 'Reader']), 'Owner,Reader');
		TestCase.eq('and first values of its own, once', call(next, 'p.Reader'), '3 2:3:init n list');

		Compiler.reset();
		told();
		var early:Environment = world(sources);
		var owner:ScriptedClass = cast early.resolve('p.Owner');
		var add:Dynamic = owner.reflectGetField('add');
		Reflect.callMethod(null, add, [5]);
		TestCase.eq('started by the host first', compiledOf(Compiler.compile(early), ['Owner', 'Reader']), 'Owner,Reader');
		TestCase.eq('its statics go on with what they hold', call(early, 'p.Reader'), '3 7:3-5:init n list');
		Reflect.callMethod(null, add, [6]);
		TestCase.eq('a function from before changes them too', call(early, 'p.Reader'), '3 13:3-5-6:init n list');
		Reflect.callMethod(null, owner.reflectGetField('add'), [7]);
		TestCase.eq('as does the one they hold', call(early, 'p.Reader'), '3 20:3-5-6-7:init n list');

		Compiler.reset();
		TestCase.eq('compiled from its source again', compiledOf(Compiler.compile(early), ['Owner', 'Reader']), 'Owner,Reader');
		TestCase.eq('they go on as well', call(early, 'p.Reader'), '3 20:3-5-6-7:init n list');
		Reflect.callMethod(null, add, [8]);
		TestCase.eq('also for the function from before', call(early, 'p.Reader'), '3 28:3-5-6-7-8:init n list');
		told();
	}

	/** Modules that are added to a world that runs are started by the compile, once, with what is there already. */
	static function added():Void {
		Compiler.reset();
		HostSeen.forget('added');

		var env:Environment = unborn(['class First {\n\tpublic static var n:Int = HostSeen.note("added", "first");\n\tpublic static function go():Int return n;\n}\n']);
		Compiler.compile(env);
		var modules:Array<Module> = [
			module('class Second {\n\tstatic var n:Int = HostSeen.note("added", "second") + First.n + Third.n;\n\tpublic static function go():String return n + " " + HostSeen.told("added");\n}\n'),
			module('class Third {\n\tpublic static var n:Int = HostSeen.note("added", "third");\n}\n')
		];
		for (one in modules)
			env.addModule(one);
		var report:Report = Compiler.compile(env, modules);
		TestCase.eq('one that names no class from before is compiled', compiledOf(report, ['Third']), 'Third');
		TestCase.eq('and all of them get their first values once', call(env, 'p.Second'), '6 first third second');
		HostSeen.forget('added');
	}

	/** What a static of an interpreted class holds is of the compiled class, and a class of which there is an object stays interpreted. */
	static function held():Void {
		for (isStarted in [false, true]) {
			var how:String = isStarted ? 'started by the host' : 'started by the compile';
			Compiler.reset();
			level = 1;

			var sources:Array<String> = [
				'class Kept {\n\tpublic static var all:Array<Kept> = [new Kept(1)];\n\tpublic var n:Int;\n\tpublic function new(n:Int) this.n = n;\n\tpublic static function has(k:Kept):Bool return all.indexOf(k) >= 0;\n\tpublic static function sum(k:Kept):Int return k.n + 1;\n}\n',
				'class Keeper {\n\tstatic var v(nonesuch, never):Int = 1;\n\tstatic var one:Kept = new Kept(4);\n\tstatic var same:Array<Kept> = Kept.all;\n\tstatic var count:Int = CompiledTest.level++;\n'
				+ '\tpublic static function go():String return Kept.sum(one) + "," + Kept.has(same[0]) + "," + (Type.getClass(one) == Kept) + "," + count;\n}\n'
			];
			var env:Environment = isStarted ? world(sources) : unborn(sources);
			var report:Report = Compiler.compile(env);

			TestCase.eq('a class without an object is compiled, $how', compiledOf(report, ['Kept', 'Keeper']), isStarted ? '' : 'Kept');
			TestCase.eq('one that has no compiled form holds objects of it, $how', call(env, 'p.Keeper'), '5,true,true,1');
			TestCase.eq('and is started once, $how', level, 2);
			if (isStarted)
				TestCase.ok('it says why', Lambda.exists(report.skipped, skip -> skip.name == 'Kept' && skip.reason.indexOf('an object of p.Kept was made') == 0));
		}
		level = 1;
	}

	/** What the host makes, reads and calls through the class a script declares is of the compiled one, unless it made an object before. */
	static function made():Void {
		for (isEarly in [false, true]) {
			var how:String = isEarly ? 'with an object from before' : 'compiled';
			Compiler.reset();

			var env:Environment = world([
				'class Unit extends HostBase {\n\tpublic static var all:Array<Unit> = [];\n\tpublic static var last:Unit = null;\n\tpublic static var isOn:Bool = true;\n\tpublic var n:Int;\n'
				+ '\tpublic function new(n:Int = 3) {\n\t\tsuper();\n\t\tthis.n = n;\n\t\tall.push(this);\n\t\tlast = this;\n\t}\n'
				+ '\toverride public function tell():Int return n * 10 + all.length;\n\tpublic static function named(?by:Int, tag:String):String return by + tag;\n}\n',
				'class Census {\n\tpublic static function go(u:Unit):String return u.n + "," + (Unit.last == u) + "," + (u is Unit) + "," + (Type.getClass(u) == Unit) + "," + Unit.isOn;\n}\n'
			]);
			var type:ScriptedClass = cast env.resolve('p.Unit');
			var early:Null<HostBase> = isEarly ? type.typeCreateInstance([8]) : null;
			var before:Int = isEarly ? 1 : 0;
			var report:Report = Compiler.compile(env);

			TestCase.eq('which classes are compiled, $how', compiledOf(report, ['Unit', 'Census']), isEarly ? '' : 'Unit,Census');
			var one:HostBase = type.typeCreateInstance([]);
			TestCase.eq('an object the host makes runs, $how', one.tell(), 31 + before);
			TestCase.eq('it is one for a script, $how', call(env, 'p.Census', [one]), '3,true,true,true,true');
			TestCase.eq('the host gives an argument, $how', (cast type.typeCreateInstance([5]) : HostBase).tell(), 52 + before);
			TestCase.eq('and reads what the script wrote, $how', (type.reflectGetField('all') : Array<Dynamic>).length, 2 + before);
			TestCase.ok('a condition is one, $how', type.reflectGetField('isOn') == true);
			type.reflectSetField('isOn', false);
			TestCase.eq('the script reads what the host wrote, $how', call(env, 'p.Census', [one]), '3,false,true,true,false');
			TestCase.eq('a function with an argument left out, $how', Reflect.callMethod(null, type.reflectGetField('named'), ['a']), 'nulla');
			TestCase.ok('an object made without its constructor, $how', Std.isOfType(type.typeCreateEmptyInstance(), HostBase));
			if (isEarly)
				TestCase.eq('the one from before is one of them', call(env, 'p.Census', [early]) + ' ' + early.tell(), '8,false,true,true,false 83');
		}
	}

	/** What a class marked `@:safe` throws at the host is reported, compiled as interpreted. */
	static function safe():Void {
		for (isCompiled in [false, true]) {
			var how:String = isCompiled ? 'compiled' : 'interpreted';
			Compiler.reset();

			var env:Environment = world([
				'class Loud extends HostBase {\n\toverride public function tell():Int throw "loud";\n\tpublic function own():Int throw "own";\n}\n',
				'@:safe class Quiet extends Loud {\n\tpublic function new(breaks:Bool) {\n\t\tsuper();\n\t\tkept = 4;\n\t\tif (breaks)\n\t\t\tthrow "new";\n\t}\n}\n'
			]);
			var type:ScriptedClass = cast env.resolve('p.Quiet');
			var hooked:Array<String> = [];
			var isThrown:Bool = true;
			type.onInstanceError = function(error:Dynamic, name:String, ?instance:Dynamic):Void {
				hooked.push(name + ':' + error);
				isThrown = isThrown && error is String;
			};
			if (isCompiled)
				TestCase.eq('the classes are compiled', Compiler.compile(env).compiled.length, 2);

			var quiet:HostBase = type.typeCreateInstance([false]);
			var got:String = try 'answers ' + quiet.tell() catch (e:Dynamic) 'threw $e';
			TestCase.eq('an override of a safe class that throws, $how', got, 'answers 0');
			TestCase.eq('its class is told, $how', hooked[0], 'tell:loud');
			hooked = [];
			var half:HostBase = type.typeCreateInstance([true]);
			TestCase.eq('its constructor throws, $how', hooked.join(',') + ' ' + half.kept, 'new:new 4');
			TestCase.ok('it is told what was thrown, $how', isThrown);

			var loud:HostBase = (cast env.resolve('p.Loud') : ScriptedClass).typeCreateInstance([]);
			got = try 'answers ' + loud.tell() catch (e:Dynamic) 'threw $e';
			TestCase.eq('one of the class above it, which is not, $how', got, 'threw loud');
		}
	}

	/** A static marked `@:snapshot` goes on in the next world, whichever way each of them runs. */
	static function kept():Void {
		var score:String = 'class Score {\n\t@:snapshot public static var n:Int = 1;\n\t@:snapshot static var plain = 1;\n\t@:snapshot static var half:Float;\n\t@:snapshot static var list:Array<Int> = [1];\n'
			+ '\t@:snapshot static var mood:Mood = Calm;\n\t@:snapshot static var moods:Map<String, Mood> = ["a" => Calm];\n\t@:snapshot static var points:Points = 3;\n\t@:snapshot static var kind:Class<Dynamic> = null;\n'
			+ '\t@:snapshot @:isVar static var shown(get, set):Int = 5;\n\tstatic var lost:Int = 1;\n\tstatic var after:Int = n + 1;\n\tstatic function get_shown():Int return shown * 10;\n\tstatic function set_shown(v:Int):Int return shown = v + 1;\n'
			+ '\tpublic static function go(change:Bool):String {\n\t\tif (change) {\n\t\t\tn = 7;\n\t\t\tplain = 8;\n\t\t\thalf = 2.5;\n\t\t\tlist.push(8);\n\t\t\tmood = Wild(4);\n\t\t\tmoods.set("b", Wild(1));\n\t\t\tpoints = 6;\n\t\t\tkind = Score;\n\t\t\tshown = 20;\n\t\t\tlost = 2;\n\t\t}\n'
			+ '\t\tvar told:String = switch (mood) {\n\t\t\tcase Calm: "calm";\n\t\t\tcase Wild(k): "wild" + k;\n\t\t}\n'
			+ '\t\treturn [n, plain, half, list.join("-"), told, moods["b"].getName(), mood is Mood, points.twice(), kind == Score, shown, lost, after].join(",");\n\t}\n}\n'
			+ 'enum Mood { Calm; Wild(n:Int); }\nabstract Points(Int) from Int {\n\tpublic function twice():Int return this * 2;\n}\n';
		var sources:Array<String> = [
			score,
			'class Owner {\n\t@:snapshot static var one:Piece = new Piece(1);\n\tpublic static function go(change:Bool):String {\n\t\tif (change)\n\t\t\tone = new Piece(5);\n\t\treturn one.tell();\n\t}\n}\n',
			'class Piece {\n\tvar n:Int;\n\tpublic function new(n:Int) this.n = n;\n\tpublic function tell():String return "piece" + n;\n}\n'
		];

		for (from in [false, true])
			for (to in [false, true]) {
				var how:String = (from ? 'compiled' : 'interpreted') + ' to ' + (to ? 'compiled' : 'interpreted');
				Compiler.reset();
				Module.snapshots.clear();

				var before:Environment = world(sources);
				if (from)
					Compiler.compile(before);
				call(before, 'p.Score', [true]);
				call(before, 'p.Owner', [true]);
				before.snapshot();

				Compiler.reset();
				var after:Environment = world(sources);
				var report:Null<Report> = to ? Compiler.compile(after) : null;
				TestCase.eq('statics that are kept, $how', call(after, 'p.Score', [false]), '7,8,2.5,1-8,wild4,Wild,true,12,true,210,1,8');
				TestCase.eq('one that holds an object of a script, $how', call(after, 'p.Owner', [false]), 'piece5');
				if (to) {
					TestCase.ok('the first is compiled, $how', report.compiled.indexOf('p.Score') >= 0);
					TestCase.eq('the other is not, $how', [for (skip in report.skipped) skip.name].join(','), 'Owner');
				}
			}
		Module.snapshots.clear();
	}

	/** An error in compiled code reaches the host, which goes on, and so does the script. */
	static function errors():Void {
		Compiler.reset();

		var env:Environment = world(['class Fails {\n\tpublic static function go(how:Int):String {\n'
			+
			'\t\tswitch (how) {\n\t\t\tcase 0: throw "thrown";\n\t\t\tcase 1: var o:Fails = null; o.tell();\n\t\t\tcase 2: var a:Array<Int> = null; a.push(1);\n'
			+
			'\t\t\tcase 3: var o:Fails = null; o.n = 1;\n\t\t\tcase 4: CompiledTest.fail();\n\t\t\tcase _:\n\t\t}\n\t\treturn "went on";\n\t}\n'
			+ '\tpublic var n:Int;\n\tpublic function new() {}\n\tpublic function tell():Void {}\n}\n']);
		var report:Report = Compiler.compile(env);

		TestCase.ok('it is compiled', report.compiled.indexOf('p.Fails') >= 0);

		for (how => what in [
			{name: 'a thrown text', says: 'thrown'},
			{name: 'a method called through null', says: #if cpp 'Null Object Reference' #else 'Null access to field tell' #end},
			{name: 'a method of an array called through null', says: #if cpp 'Null Object Reference' #else 'Null access to field push' #end},
			{name: 'a field written through null', says: #if cpp 'Null Object Reference' #else 'Null access to field n' #end},
			{name: 'an error of the host', says: 'of the host'}
		]) {
			var got:String = 'no error';
			try {
				call(env, 'p.Fails', [how]);
			} catch (e:Dynamic) {
				got = Std.string(e);
			}

			TestCase.eq('${what.name} reaches the host and says what', got, what.says);
			TestCase.eq('and the class answers afterwards', call(env, 'p.Fails', [9]), 'went on');
		}
	}

	/** Called by a compiled script. */
	public static function fail():Void {
		throw new haxe.Exception('of the host');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
