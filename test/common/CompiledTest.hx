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
		homes();
		apart();
		unstarted();
		renewed();
		made();
		safe();
		kept();
		errors();

		Sink.printing = wasPrinting;
	}

	/** Puts modules, each in package `p` and named after the class it starts with, into a world and starts it. */
	static function world(sources:Array<String>):Environment {
		var env:Environment = new Environment();

		for (source in sources) {
			var name:String = source.substr(source.indexOf('class ') + 6).split(' ')[0];
			env.addModule(new Module('package p;\n' + source, name, ['p'], name + '.hx'));
		}

		env.start();
		return env;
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

	/** A module whose static initialiser throws costs no other module, whenever it throws. */
	static function threw():Void {
		var sources:Array<String> = [
			'class Odd {\n\tstatic var v:Int = CompiledTest.armed ? throw "boot" : 1;\n\tpublic static function go():Int return v;\n}\n',
			'class Fine {\n\tpublic static function go():Int return 5;\n}\n'
		];

		Compiler.reset();
		armed = true;
		var env:Environment = world(sources);
		var report:Report = Compiler.compile(env);
		armed = false;

		TestCase.ok('thrown as the world starts, the one beside it is compiled',
			report.compiled.indexOf('p.Fine') >= 0);
		TestCase.eq('and answers', call(env, 'p.Fine'), 5);

		Compiler.reset();
		env = world(sources);
		armed = true;
		report = Compiler.compile(env);
		armed = false;

		TestCase.ok('thrown as the bytecode starts, the one beside it is compiled',
			report.compiled.indexOf('p.Fine') >= 0);
		TestCase.eq('and answers too', call(env, 'p.Fine'), 5);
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
		Compiler.compile(before);
		var first:Dynamic = call(before, 'p.Maker');
		var firstTells:Dynamic = Reflect.field(first, 'tell');

		TestCase.eq('an object of the first world, $how', Reflect.callMethod(first, firstTells, []), 'one:1:1');

		if (isCleared)
			Compiler.reset();
		var after:Environment = world(source('two'));
		Compiler.compile(after);
		call(after, 'p.Maker');
		var second:Dynamic = call(after, 'p.Maker');

		TestCase.eq('an object of the second, $how', Reflect.callMethod(second, Reflect.field(second, 'tell'), []),
			'two:2:2');
		TestCase.eq('the first keeps its code and its statics, $how',
			Reflect.callMethod(first, Reflect.field(first, 'tell'), []), 'one:1:1');
	}

	/** A static has one home: the host, the compiled class and the scripted one read and write the same value. */
	static function homes():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Store {\n\tpublic static var n:Int = 1;\n\tpublic static function go(by:Int):Int { n += by; return n * CompiledTest.level; }\n}\n'
		]);
		Compiler.compile(env);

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

			var env:Environment = new Environment();
			env.variables.set('who', {name: 'Who'});
			env.addModule(new Module('package p;\nclass Base {\n\tpublic function new() {}\n\tpublic function tell():String return $name.name;\n}\n', 'Base', ['p'], 'Base.hx'));
			env.addModule(new Module('package p;\nclass Next extends Base {\n\tpublic static function go():String return new Next().tell() + new Base().tell() + $name.name;\n}\n', 'Next', ['p'], 'Next.hx'));
			env.start();

			var want:String = name == 'who' ? 'WhoWhoWho' : 'BaseBaseNext';
			TestCase.eq('"$name" read by a base, interpreted', call(env, 'p.Next'), want);
			var report:Report = Compiler.compile(env);
			TestCase.eq('"$name" read by a base, once compiled', call(env, 'p.Next'), want);
			TestCase.ok('which it is', report.compiled.indexOf('p.Next') >= 0);
		}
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

	/** What a static of an interpreted class was given at the start is of the compiled class afterwards. */
	static function renewed():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Kept {\n\tpublic static var all:Array<Kept> = [new Kept(1)];\n\tpublic var n:Int;\n\tpublic function new(n:Int) this.n = n;\n\tpublic static function has(k:Kept):Bool return all.indexOf(k) >= 0;\n\tpublic static function sum(k:Kept):Int return k.n + 1;\n}\n',
			'class Keeper {\n\tstatic var v(nonesuch, never):Int = 1;\n\tstatic var one:Kept = new Kept(4);\n\tstatic var same:Array<Kept> = Kept.all;\n\tstatic var count:Int = CompiledTest.level++;\n'
			+ '\tpublic static function go():String return Kept.sum(one) + "," + Kept.has(same[0]) + "," + (Type.getClass(one) == Kept) + "," + count;\n}\n'
		]);
		var report:Report = Compiler.compile(env);

		TestCase.ok('one class is compiled', report.compiled.indexOf('p.Kept') >= 0);
		TestCase.eq('and the other is not', report.skipped.length, 1);
		TestCase.eq('whose statics hold what is of the compiled one', call(env, 'p.Keeper'), '5,true,true,1');
		TestCase.eq('while the others keep what they were given', level, 2);
		level = 1;
	}

	/** What the host makes, reads and calls through the class a script declares is of the compiled one. */
	static function made():Void {
		Compiler.reset();

		var env:Environment = world([
			'class Unit extends HostBase {\n\tpublic static var all:Array<Unit> = [];\n\tpublic static var last:Unit = null;\n\tpublic static var isOn:Bool = true;\n\tpublic var n:Int;\n'
			+ '\tpublic function new(n:Int = 3) {\n\t\tsuper();\n\t\tthis.n = n;\n\t\tall.push(this);\n\t\tlast = this;\n\t}\n'
			+ '\toverride public function tell():Int return n * 10 + all.length;\n\tpublic static function named(?by:Int, tag:String):String return by + tag;\n}\n',
			'class Census {\n\tpublic static function go(u:Unit):String return u.n + "," + (Unit.last == u) + "," + (u is Unit) + "," + (Type.getClass(u) == Unit) + "," + Unit.isOn;\n}\n'
		]);
		var type:ScriptedClass = cast env.resolve('p.Unit');
		var early:Dynamic = type.typeCreateInstance([8]);
		var report:Report = Compiler.compile(env);

		TestCase.eq('both classes are compiled', report.compiled.length, 2);
		var one:HostBase = type.typeCreateInstance([]);
		TestCase.eq('an object the host makes runs', one.tell(), 31);
		TestCase.eq('it is one for compiled code', call(env, 'p.Census', [one]), '3,true,true,true,true');
		TestCase.eq('the host gives an argument', (cast type.typeCreateInstance([5]) : HostBase).tell(), 52);
		TestCase.eq('and reads what compiled code wrote', (type.reflectGetField('all') : Array<Dynamic>).length, 2);
		TestCase.ok('a condition is one', type.reflectGetField('isOn') == true);
		type.reflectSetField('isOn', false);
		TestCase.eq('compiled code reads what the host wrote', call(env, 'p.Census', [one]), '3,false,true,true,false');
		TestCase.eq('a function with an argument left out', Reflect.callMethod(null, type.reflectGetField('named'), ['a']), 'nulla');
		TestCase.ok('an object made without its constructor', Std.isOfType(type.typeCreateEmptyInstance(), HostBase));

		var census:ScriptedClass = cast env.resolve('p.Census');
		var got:String = 'nothing';
		try {
			got = Std.string(Reflect.callMethod(null, census.reflectGetField('go'), [early]));
		} catch (e:Dynamic) {
			got = Std.string(e);
		}
		TestCase.ok('an object from before the compile is refused, not misread : $got', got.indexOf('made before its class was compiled') >= 0);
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
			'a thrown text',
			'a method called through null',
			'a method of an array called through null',
			'a field written through null',
			'an error of the host'
		]) {
			var got:String = 'no error';
			try {
				call(env, 'p.Fails', [how]);
			} catch (e:Dynamic) {
				got = 'an error';
			}

			TestCase.eq('$what reaches the host', got, 'an error');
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
