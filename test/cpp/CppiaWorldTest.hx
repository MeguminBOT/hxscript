import hxscript.Environment;
import hxscript.Module;
import hxscript.cppia.Backend;
import hxscript.compile.Unit;
import hxscript.compile.Result;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.types.ScriptedClass;

/**
 * Checks a world of several modules, where only some of them may be compiled.
 *
 * `CppiaTest` compiles every module it is given, so it can never produce the arrangement that breaks
 * things: one class running compiled beside another running interpreted, sharing statics and types.
 * That arrangement is the whole risk, and it is what this exercises.
 *
 * Every case runs twice from the same sources, once with nothing compiled and once with whatever the case
 * asks for, and the two must agree. A world that cannot be compiled soundly is expected to fall back, not to
 * produce a different answer.
 */
class CppiaWorldTest {


	/**
	 * A helper the host hands every script under a bare name, standing in for the values an engine
	 * injects into each interpreter.
	 *
	 * The trailing optional is the point of it: a host static links by exact arity, so a call that
	 * leaves the optional off is the shape that breaks if these are reached the direct way.
	 */
	public static function bonus(n:Int, ?extra:Int):Int {
		return n + (extra == null ? 0 : extra);
	}

	/** A class holding static state, set up by one caller and read by another. */
	static var TABLES:String = 'package w;
class Tables {
	public static var ready:Bool = false;
	public static var scale:Int = 0;
	public static function init():Void {
		ready = true;
		scale = 7;
	}
	public static function set():Bool {
		return ready;
	}
}
';

	/** A class whose instance work depends on another class having been set up. */
	static var WORKER:String = 'package w;
import w.Tables;
class Worker {
	public var seen:Int = 0;
	public var live:Bool = true;
	public function new() {}
	public function run(n:Int):Int {
		if (!Tables.ready)
			return -1;
		seen = n * Tables.scale;
		return seen;
	}
	public function alive():Bool {
		return live;
	}
	public function maybe():Null<Bool> {
		return live;
	}
}
';

	/**
	 * The entry point, standing in for a class a host keeps interpreted.
	 *
	 * Reports the TYPE of every boolean it touches as well as its value, which is the only way the
	 * difference shows: cppia has no boolean and folds `Bool` into its integer type, so a compiled
	 * `alive()` handed back `1`, which prints as truthy, compares unequal to `true`, and fails a
	 * typed-mode `Bool` binding. `Null<Bool>` has no cppia spelling at all and read back as null
	 * whatever was returned.
	 */
	static var ENTRY:String = 'package w;
import w.Tables;
import w.Worker;
class Entry {
	public static var made:Dynamic = null;
	public static function go():Dynamic {
		Tables.init();
		var worker:Worker = new Worker();
		made = worker;

		var parts:Array<String> = [Std.string(worker.run(6) + bonus(1))];
		parts.push(tag(Tables.ready));
		parts.push(tag(Tables.set()));
		parts.push(tag(worker.live));
		parts.push(tag(worker.alive()));
		parts.push(tag(worker.maybe()));
		parts.push(worker.alive() == true ? "eq" : "ne");
		parts.push(tag(bound(worker)));
		return parts.join("/");
	}
	static function bound(worker:Worker):Bool {
		var held:Bool = worker.alive();
		return held;
	}
	static function tag(v:Dynamic):String {
		return Std.string(v) + ":" + Std.string(Type.typeof(v));
	}
}
';

	/** A module declaring an enum and an abstract, for the consumers below. */
	static var SHAPES:String = 'package w;
enum Colour { Red; Green; Shade(n:Int); }
abstract Metres(Float) from Float to Float {
	public function new(v:Float) this = v;
	@:op(A + B) public function plus(o:Metres):Metres return new Metres(this + (o : Float));
	public function describe():String return this + "m";
}
';

	static var SHAPES_ENTRY:String = 'package w;
import w.Colour;
import w.Metres;
class Judge {
	public function new() {}
	public function judge(c:Colour):String {
		return switch (c) { case Red: "r"; case Green: "g"; case Shade(n): "shade" + n; };
	}
	public function qualified(c:Colour):String {
		return switch (c) { case Colour.Red: "r"; case Colour.Green: "g"; default: "other"; };
	}
	public function make():Colour {
		return Shade(4);
	}
	public function add(a:Metres, b:Metres):String {
		return (a + b).describe();
	}
}
class ShapeEntry {
	public static var made:Dynamic = null;
	public static function go():Dynamic {
		var judge:Judge = new Judge();
		made = judge;

		var parts:Array<String> = [];
		parts.push(judge.judge(Shade(3)));
		parts.push(judge.judge(Red));
		parts.push(judge.judge(judge.make()));
		parts.push(judge.qualified(Green));
		parts.push(Std.string(judge.make()));
		parts.push(Std.string(Type.enumConstructor(judge.make())));
		parts.push(judge.add(new Metres(2), new Metres(3)));
		return parts.join("/");
	}
}
';

	/** @return A world after it was started, so that all of it is interpreted. */
	static function started(env:Environment):Environment {
		env.start();
		return env;
	}

	/** @return What the static `go` of each of some classes answers. */
	static function asked(env:Environment, paths:Array<String>):String {
		return [for (path in paths)
			try Std.string(Reflect.callMethod(null, (cast env.resolve(path) : ScriptedClass).reflectGetField('go'), [])) catch (e:Dynamic) 'threw: ' + e].join(',');
	}

	/**
	 * A bare type name is the module's own type, else an imported one, else one of its package, as in
	 * Haxe.
	 *
	 * Every type a batch declares was registered under its bare name, the last declared winning, and a
	 * module only re-registered its own types and imports before being written. A type of its package
	 * it names without an import was read as the last one of that name in the batch: `a.Main` built
	 * `b.Panel`. Two mods that each have a `Panel` beside their `Main` are in that position.
	 */
	static function samePackage():Void {
		function made():Environment {
			var env:Environment = new Environment();
			var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
				pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
			var panel = (tag:String) -> 'class Panel {\n\tpublic var tag:String;\n\tpublic function new() { tag = "' + tag + '"; }\n}\n';
			var main = (imports:String) -> imports
				+ 'class Main extends base.Mod {\n\tvar panel:Panel;\n\toverride public function init():Void {\n\t\tpanel = new Panel();\n\t}\n'
				+ '\toverride public function tag():String {\n\t\treturn panel.tag;\n\t}\n'
				+ '\tpublic static function go():String {\n\t\tvar main = new Main();\n\t\tmain.init();\n\t\treturn main.tag();\n\t}\n}\n';
			add('base', 'Mod', 'class Mod {\n\tpublic function new() {}\n\tpublic function init():Void {}\n\tpublic function tag():String { return ""; }\n}\n');
			// As a mod with its panel in a sub-package, then one with its panel beside its Main.
			add('p.ui', 'Panel', panel('p'));
			add('p', 'Main', main('import p.ui.Panel;\n'));
			add('q', 'Panel', panel('q'));
			add('q', 'Main', main(''));
			// An import still wins over the package.
			add('c', 'Panel', panel('c'));
			add('c', 'Main', main('import p.ui.Panel;\n'));
			return env;
		}

		var paths:Array<String> = ['p.Main', 'q.Main', 'c.Main'];
		TestCase.eq('same package: interpreted', asked(started(made()), paths), 'p,q,p');

		var env:Environment = made();
		var report = hxscript.compile.Compiler.compile(env);
		TestCase.ok('same package: every Main compiled', paths.filter(path -> report.compiled.indexOf(path) < 0).length == 0);
		TestCase.eq('same package: compiled', asked(env, paths), 'p,q,p');
	}

	/**
	 * A method a subclass inherits from a base in another module, the subclass left interpreted and the
	 * base offered to the compiler: a host whose mods extend a base class of its API, and a mod the
	 * compiler could not take. The base is left interpreted with it, since the object is of both.
	 *
	 * The inherited method ran on the subclass's interpreter, with the imports of the subclass's module,
	 * and threw `Unknown identifier` on the helper only the base's module imports. So a mod left
	 * interpreted failed in the base class before running a line of its own, whatever it did.
	 */
	static function inheritedAcrossModes():Void {
		var env:Environment = new Environment();
		var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
			pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
		add('api._internal', 'Hub', 'class Hub {\n\tpublic static var known:Int = 0;\n\tpublic static function know():Int { return ++known; }\n}\n');
		add('api', 'Mod', 'import api._internal.Hub;\nclass Mod {\n\tpublic function new() {}\n\tpublic function onInit():Int { return Hub.know(); }\n}\n');
		add('game', 'Main',
			'class Main extends api.Mod {\n\tpublic function new() { super(); }\n\tpublic static function go():Int { return new Main().onInit(); }\n}\n');
		env.start();

		var report = Compiler.compile(env, [for (module in env.modules) if (module.pack[0] != 'game') module]);
		TestCase.ok('inherited across modes: the base stays with the subclass, what it uses compiled', report.compiled.indexOf('api.Mod') < 0
			&& report.compiled.indexOf('api._internal.Hub') >= 0);
		TestCase.ok('inherited across modes: the subclass did not', report.compiled.indexOf('game.Main') < 0);

		var got:Dynamic = try Reflect.callMethod(null, (cast env.resolve('game.Main') : ScriptedClass).reflectGetField('go'), []) catch (e:Dynamic) 'threw: ' + e;
		TestCase.eq('inherited across modes: the base\'s method runs for the interpreted subclass', got, 1);
	}

	/**
	 * A base offered to the compiler whose method calls by bare name a hook a subclass left interpreted
	 * overrides: a host whose mods extend a base class of its API, whose `onInit` calls the mod's `init`.
	 *
	 * The base's method ran on the table it was bound with, before the subclass bound its override, and
	 * called the base's empty hook: a mod left interpreted loaded and never ran its `init`.
	 */
	static function overrideAcrossModes():Void {
		var env:Environment = new Environment();
		var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
			pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
		add('api', 'Mod', 'class Mod {\n\tpublic function new() {}\n\tpublic function onInit():String { return init(); }\n'
			+ '\tpublic function init():String { return "base"; }\n}\n');
		add('game', 'Main', 'class Main extends api.Mod {\n\tpublic function new() { super(); }\n'
			+ '\toverride public function init():String { return "main"; }\n'
			+ '\tpublic static function go():String { return new Main().onInit(); }\n}\n');
		env.start();

		var report = Compiler.compile(env, [for (module in env.modules) if (module.pack[0] != 'game') module]);
		TestCase.ok('override across modes: the base stays with the subclass', report.compiled.indexOf('api.Mod') < 0);
		TestCase.ok('override across modes: the subclass did not', report.compiled.indexOf('game.Main') < 0);

		var got:Dynamic = try Reflect.callMethod(null, (cast env.resolve('game.Main') : ScriptedClass).reflectGetField('go'), []) catch (e:Dynamic) 'threw: ' + e;
		TestCase.eq('override across modes: the base\'s method calls the interpreted override', got, 'main');
	}

	/**
	 * A static of one module written and read by another through `Type.resolveClass`, both compiled: a
	 * mod asking another one, which it does not depend on, to hide something.
	 *
	 * `Type.resolveClass` answered with the scripted class, whose statics compiled code never reads. The
	 * write read back where it was made and the owner kept its own value, and a value the owner set was
	 * not the one reflection read.
	 */
	static function resolvedClassStatics():Void {
		function made():Environment {
			var env:Environment = new Environment();
			var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
				pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
			add('a', 'Holder', 'class Holder {\n\tpublic static var hidden:Bool = false;\n\tpublic static var count:Int = 0;\n'
				+ '\tpublic static function read():Bool { return hidden; }\n}\n');
			add('b', 'Setter', 'class Setter {\n\tpublic static function go():String {\n\t\ta.Holder.hidden = false;\n\t\ta.Holder.count = 0;\n'
				+ '\t\tvar holder:Dynamic = Type.resolveClass("a.Holder");\n\t\tReflect.setField(holder, "hidden", true);\n'
				+ '\t\tvar written:Bool = a.Holder.read();\n\t\ta.Holder.count = 7;\n'
				+ '\t\treturn written + "," + Reflect.field(holder, "count");\n\t}\n}\n');
			return env;
		}

		TestCase.eq('resolved class statics: interpreted', asked(started(made()), ['b.Setter']), 'true,7');

		var go = (cls:Dynamic) -> try Std.string(Reflect.callMethod(cls, Reflect.field(cls, 'go'), [])) catch (e:Dynamic) 'threw: ' + e;

		var report = Compiler.compile(made());
		TestCase.ok('resolved class statics: both compiled', ['a.Holder', 'b.Setter'].filter(path -> report.compiled.indexOf(path) < 0).length == 0);
		TestCase.eq('resolved class statics: compiled', go(Compiler.substitute('b.Setter')), 'true,7');
	}

	/**
	 * The class `Type.resolveClass` answers is the one a module names, whichever of the two runs.
	 *
	 * Answered with the compiled class, it was no longer equal to the scripted one an interpreted module
	 * reaches by name, so `Type.resolveClass("m.Held") == m.Held` turned false there.
	 */
	static function resolvedClassNamed():Void {
		function made():Environment {
			var env:Environment = new Environment();
			var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
				pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
			add('m', 'Held', 'class Held {\n\tpublic function new() {}\n}\n');
			add('m', 'Other', 'class Other {\n\tpublic function new() {}\n}\n');
			add('n', 'Asker', 'class Asker {\n\tpublic static function go():String {\n\t\tvar held:Dynamic = Type.resolveClass("m.Held");\n'
				+ '\t\treturn (held == m.Held) + "," + (m.Held == held) + "," + (held != m.Held) + "," + (held == m.Other);\n\t}\n}\n');
			return env;
		}

		TestCase.eq('resolved class named: interpreted', asked(started(made()), ['n.Asker']), 'true,true,false,false');

		var env:Environment = made();
		var report = Compiler.compile(env, [for (module in env.modules) if (module.pack[0] == 'm') module]);
		TestCase.ok('resolved class named: the class compiled, the asker not', report.compiled.indexOf('m.Held') >= 0
			&& report.compiled.indexOf('n.Asker') < 0);
		TestCase.eq('resolved class named: asked by an interpreted module', asked(env, ['n.Asker']), 'true,true,false,false');
	}

	/**
	 * An interpreted module tests what it made of a compiled class against that class, its base and its
	 * interface, holds it as each, and catches one by its type.
	 *
	 * The names stand for the scripted types there and the instance is the compiled one, so every test
	 * was false, the one against its own class included.
	 */
	static function testedAgainstCompiled():Void {
		function made():Environment {
			var env:Environment = new Environment();
			var add = (pack:String, name:String, code:String) -> env.addModule(new Module('package ' + pack + ';\n' + code, name,
				pack.split('.'), pack.split('.').join('/') + '/' + name + '.hx'));
			add('k', 'Marked', 'interface Marked {}\n');
			add('k', 'Held', 'class Held implements k.Marked {\n\tpublic function new() {}\n}\n');
			add('k', 'Kept', 'class Kept extends k.Held {\n\tpublic function new() {\n\t\tsuper();\n\t}\n}\n');
			add('k', 'Other', 'class Other {\n\tpublic function new() {}\n}\n');
			add('l', 'Tester', 'import k.Kept;\nimport k.Held;\nimport k.Marked;\nimport k.Other;\nclass Tester {\n'
				+ '\tpublic static function go():String {\n\t\tvar kept:Dynamic = new Kept();\n\t\tvar held:Held = kept;\n\t\tvar marked:Marked = kept;\n'
				+ '\t\tvar caught:String = try throw kept catch (o:Other) "other" catch (h:Held) "held";\n'
				+ '\t\treturn [kept is Kept, kept is Held, Std.isOfType(kept, Marked), Std.downcast(kept, Held) == kept, kept is Other, "text" is Kept, held == kept, marked == kept].join(",") + "," + caught;\n\t}\n}\n');
			return env;
		}

		TestCase.eq('tested against compiled: interpreted', asked(started(made()), ['l.Tester']), 'true,true,true,true,false,false,true,true,held');

		var env:Environment = made();
		var report = Compiler.compile(env, [for (module in env.modules) if (module.pack[0] == 'k') module]);
		TestCase.ok('tested against compiled: the classes compiled, the tester not', report.compiled.indexOf('k.Kept') >= 0
			&& report.compiled.indexOf('l.Tester') < 0);
		TestCase.eq('tested against compiled: asked by an interpreted module', asked(env, ['l.Tester']), 'true,true,true,true,false,false,true,true,held');
	}

	public static function run():Void {
		cpp.cppia.Host.enableJit(Compiler.jit);
		samePackage();
		inheritedAcrossModes();
		overrideAcrossModes();
		resolvedClassStatics();
		resolvedClassNamed();
		testedAgainstCompiled();

		check('nothing compiled', [], false);
		check('everything compiled', ['w.Tables', 'w.Worker', 'w.Entry'], true);
		check('entry interpreted, rest compiled', ['w.Tables', 'w.Worker'], true);
		check('tables compiled, the rest interpreted', ['w.Tables'], false);
		check('worker compiled without the class it reads', ['w.Worker'], false, true);

		imports();
		borrowedImport();
		declared();
		borrowedDeclared();

		shapes('shapes: nothing compiled', [], false);
		shapes('shapes: everything compiled', ['w.Colour', 'w.ShapeEntry'], true);
		shapes('shapes: entry compiled, types interpreted falls back', ['w.ShapeEntry'], false, true);
		shapes('shapes: types compiled, entry interpreted', ['w.Colour'], false);

		sameName();
	}

	/**
	 * Two modules with the same name in two packages are two modules.
	 *
	 * A batch told them apart by name, so what one `Main` used was read as the other's: `a.Main` was
	 * left interpreted for a class only `d.Main` names, or `d.Main` was written naming a class that
	 * stayed interpreted and the loader refused the whole batch. Every mod of a host that gives each
	 * one a `Main` is in that position.
	 */
	static function sameName():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('package a;\nclass Hub {\n\tpublic static function two():Int { return 2; }\n}\n', 'Hub', ['a'], 'a/Hub.hx'));
		env.addModule(new Module('package a;\nclass Main {\n\tpublic static function go():Int { return Hub.two(); }\n}\n', 'Main', ['a'], 'a/Main.hx'));
		env.addModule(new Module('package d;\nclass H {\n\tpublic static var item:Int = 7;\n\tpublic static var interpreted(nonesuch, never):Int;\n}\n',
			'H', ['d'], 'd/H.hx'));
		env.addModule(new Module('package d;\nclass Main {\n\tpublic static function go():Int { return H.item; }\n}\n', 'Main', ['d'], 'd/Main.hx'));
		env.start();

		var report:Report = Compiler.compile(env);

		TestCase.ok('same name: the loader refused nothing', report.failed.length == 0);
		TestCase.ok('same name: the Main that uses nothing interpreted compiled', report.compiled.indexOf('a.Main') >= 0);
		TestCase.ok('same name: the Main that reads an interpreted class did not', report.compiled.indexOf('d.Main') < 0);

		var answers:Array<Dynamic> = [for (path in ['a.Main', 'd.Main']) try Reflect.callMethod(null, (cast env.resolve(path) : ScriptedClass).reflectGetField('go'), []) catch (e:Dynamic) 'threw: ' + e];
		if (answers[0] != 2 || answers[1] != 7)
			TestCase.bad('same name', 'answered ' + answers + ', expected [2,7]');
		else
			TestCase.ok('same name: both answer   ' + answers, true);
	}

	/**
	 * Runs the world twice and compares.
	 *
	 * Agreeing while nothing was substituted proves nothing, which is how a compiled path can look
	 * correct for the whole time it is not being used, so what was compiled and what ran is checked as well as the answer.
	 *
	 * @param label How to name the case.
	 * @param compile Paths the host is asked to compile; the rest stay interpreted.
	 * @param expectSubstituted Whether the compiled classes should have been the ones that ran.
	 * @param isRefused Whether none of them can be compiled.
	 */
	static function check(label:String, compile:Array<String>, expectSubstituted:Bool = false, isRefused:Bool = false):Void {
		var want:String = build([]);
		substituted = false;
		TestCase.eq('$label: interpreted', want, '43/true:TBool/true:TBool/true:TBool/true:TBool/true:TBool/eq/true:TBool');
		judge(label, want, build(compile), compile, expectSubstituted, isRefused);
	}

	/**
	 * @param want What the world answered interpreted.
	 * @param got What it answered with some of it compiled.
	 */
	static function judge(label:String, want:String, got:String, compile:Array<String>, expectSubstituted:Bool, isRefused:Bool):Void {
		TestCase.eq('$label: what is compiled', built, isRefused ? '' : compile.join(','));
		TestCase.eq('$label: whether it is what ran', substituted, expectSubstituted);
		TestCase.eq(label, got, want);
	}

	/**
	 * The enum-and-abstract world, run interpreted and compiled and compared.
	 *
	 * @param label How to name the case.
	 * @param compile Paths the host is asked to compile.
	 * @param expectSubstituted Whether the compiled classes should have been the ones that ran.
	 * @param isRefused Whether none of them can be compiled.
	 */
	static function shapes(label:String, compile:Array<String>, expectSubstituted:Bool = false, isRefused:Bool = false):Void {
		var sources:Array<{name:String, pack:Array<String>, code:String}> = [
			{name: 'Colour', pack: ['w'], code: SHAPES},
			{name: 'ShapeEntry', pack: ['w'], code: SHAPES_ENTRY}
		];

		var want:String = buildWorld(sources, 'w.ShapeEntry', []);
		substituted = false;
		TestCase.eq('$label: interpreted', want, 'shade3/r/shade4/g/Shade(4)/Shade/5m');
		judge(label, want, buildWorld(sources, 'w.ShapeEntry', compile), compile, expectSubstituted, isRefused);
	}

	/** Whether the last run actually built a compiled class rather than a scripted one. */
	static var substituted:Bool = false;

	/** Which of the paths the last run was asked to compile are in its bytecode. */
	static var built:String = '';

	/**
	 * Builds the world, compiles the named classes into it, and runs its entry point.
	 *
	 * @param compile Scripted paths to compile.
	 * @return The result, or the failure that stopped it.
	 */
	static function build(compile:Array<String>):String {
		return buildWorld([
			{name: 'Tables', pack: ['w'], code: TABLES},
			{name: 'Worker', pack: ['w'], code: WORKER},
			{name: 'Entry', pack: ['w'], code: ENTRY}
		], 'w.Entry', compile);
	}

	/**
	 * Builds a world from sources, compiles the named classes into it, and runs its entry's `go`.
	 *
	 * @param sources The modules the world holds.
	 * @param entryPath The class whose static `go` is the entry, and whose `made` reports what ran.
	 * @param compile Scripted paths to compile.
	 * @return The result, or the failure that stopped it.
	 */
	static function buildWorld(sources:Array<{name:String, pack:Array<String>, code:String}>, entryPath:String, compile:Array<String>):String {
		try {
			var env:Environment = new Environment();

			var modules:Array<Module> = [];
			for (source in sources) {
				var module:Module = new Module(source.code, source.name, source.pack, source.name);
				env.addModule(module);
				modules.push(module);
			}

			env.variables.set('bonus', bonus);

			for (module in modules)
				module.init(env);
			for (module in modules)
				module.start(env);
			for (module in modules)
				module.startTypes(env);

			built = '';
			if (compile.length > 0)
				compileInto(env, sources, compile);

			var cls:ScriptedClass = cast env.resolve(entryPath);
			var result:String = Std.string(Reflect.callMethod(null, cls.reflectGetField('go'), []));

			var made:Dynamic = cls.reflectGetField('made');
			substituted = made != null && !(made is hxscript.types.IScriptedInstance);

			return result;
		} catch (e:Dynamic) {
			return 'threw: ' + e;
		}
	}

	/**
	 * Compiles the named classes and registers them with the world.
	 *
	 * @param env The world.
	 * @param sources Every module in it.
	 * @param wanted The scripted paths to compile.
	 */
	static function compileInto(env:Environment, sources:Array<{name:String, pack:Array<String>, code:String}>, wanted:Array<String>):Void {
		var inputs:Array<Unit> = [];
		var outside:Array<String> = [];

		for (source in sources) {
			var path:String = source.pack.join('.') + '.' + source.name;
			var decls = new hxscript.syntax.Parser().parseModule(source.code, source.name, 0, source.pack);

			if (wanted.indexOf(path) >= 0) {
				inputs.push({name: source.name, decls: decls});
				continue;
			}

			for (declared in Backend.declaredPaths(decls, source.name))
				outside.push(declared);
		}

		var result:Result = Backend.compile(inputs, null, outside, ['bonus=CppiaWorldTest::bonus']);
		if (result.bytes == null)
			return;

		built = wanted.filter(path -> result.compiled.contains(path.substr(path.lastIndexOf('.') + 1))).join(',');
		var loaded = cpp.cppia.Module.fromData(result.bytes.getData());
		loaded.boot();

		#if hxscript_cppia
		for (input in inputs)
			for (path in Backend.declaredPaths(input.decls, input.name)) {
				var cls:Class<Dynamic> = loaded.resolveClass(path);
				if (cls != null)
					env.compiled.set(path, cls);
			}

		env.substituting = env.compiled.keys().hasNext();
		#end
	}

	/**
	 * An import names a type in the module that wrote it, and in no other.
	 *
	 * The names of a batch are one table, and every module's imports went into it for good: after a
	 * module importing a host class named `Map`, `Map` was that class in every module written after
	 * it, and one that builds a standard map built the host's class, then failed with `Null Function`
	 * at its first `set`. One mod importing a game's own `Map` did that to every other mod.
	 *
	 * And in the module that imports it, the name is that class: interpreted, `new Map()` there
	 * built a standard map, the name being taken for the standard one before the import was looked at.
	 */
	static function imports():Void {
		// Compiled in, since nothing else names it.
		var kept:Class<Dynamic> = hostnames.Map;

		// The work is in instance methods: a static called from outside stays interpreted.
		var user = (pack:String) -> 'package ' + pack + ';\nclass User {\n\tvar seen:Map<String, Int> = new Map();\n\tpublic function new() {}\n'
			+ '\tpublic function run():Int {\n\t\tvar local:Map<String, Int> = new Map();\n\t\tseen.set("a", 1);\n\t\tlocal.set("b", 2);\n'
			+ '\t\treturn seen.exists("a") ? seen.get("a") + local.get("b") : -1;\n\t}\n'
			+ '\tpublic static function go():Int {\n\t\treturn new User().run();\n\t}\n}\n';

		function made():Environment {
			var env:Environment = new Environment();
			// A user declared before the module with the import, and one after.
			env.addModule(new Module(user('before'), 'User', ['before'], 'before/User.hx'));
			env.addModule(new Module('package host;\nimport hostnames.Map;\nclass Holder {\n\tpublic function new() {}\n'
				+ '\tpublic function run():Int {\n\t\tvar held = new Map();\n\t\theld.add("a");\n\t\theld.add("b");\n\t\treturn held.size();\n\t}\n'
				+ '\tpublic static function go():Int {\n\t\treturn new Holder().run();\n\t}\n}\n', 'Holder', ['host'], 'host/Holder.hx'));
			env.addModule(new Module(user('after'), 'User', ['after'], 'after/User.hx'));
			return env;
		}

		var paths:Array<String> = ['before.User', 'host.Holder', 'after.User'];
		TestCase.eq('imports: interpreted', asked(started(made()), paths), '3,2,3');

		var env:Environment = made();
		var report = hxscript.compile.Compiler.compile(env);
		TestCase.ok('imports: every module compiled', paths.filter(path -> report.compiled.indexOf(path) < 0).length == 0);
		TestCase.eq('imports: compiled', asked(env, paths), '3,2,3');
	}

	/**
	 * A bare name another module imported, which means nothing in the module using it, still names
	 * what that module imported, compiled, as it did when the batch's names were one table.
	 *
	 * It is not valid Haxe, and the interpreter refuses it, but on an hxcpp host it compiled and ran,
	 * and taking imports back out of the table must not refuse a module that compiles today. The
	 * module using it is read before the one importing it.
	 */
	static function borrowedImport():Void {
		var kept:Class<Dynamic> = hostnames.Map;

		var env:Environment = new Environment();
		env.addModule(new Module('package borrow;\nclass Borrower {\n\tpublic function new() {}\n'
			+ '\tpublic function run():Int {\n\t\tvar bag = new Bag();\n\t\tbag.add("a");\n\t\treturn bag.size();\n\t}\n'
			+ '\tpublic static function go():Int {\n\t\treturn new Borrower().run();\n\t}\n}\n', 'Borrower', ['borrow'], 'borrow/Borrower.hx'));
		env.addModule(new Module('package lend;\nimport hostnames.Map as Bag;\nclass Lender {\n\tpublic function new() {}\n'
			+ '\tpublic function run():Int {\n\t\tvar bag = new Bag();\n\t\tbag.add("a");\n\t\tbag.add("b");\n\t\treturn bag.size();\n\t}\n'
			+ '\tpublic static function go():Int {\n\t\treturn new Lender().run();\n\t}\n}\n', 'Lender', ['lend'], 'lend/Lender.hx'));
		env.start();

		var report = hxscript.compile.Compiler.compile(env);
		TestCase.ok('borrowed import: the module using it compiled', report.compiled.indexOf('borrow.Borrower') >= 0);

		var answer:Dynamic = try Reflect.callMethod(null, (cast env.resolve('borrow.Borrower') : ScriptedClass).reflectGetField('go'), [])
			catch (e:Dynamic) 'threw: ' + e;
		TestCase.eq('borrowed import: compiled', Std.string(answer), '1');
	}

	/**
	 * A type a module declares is named bare in its package, and in no other.
	 *
	 * Every type of a batch was in the one table under its bare name, for every module: after a
	 * module declaring a class named `Map`, `Map` was that class in the modules of other packages,
	 * which built it where they wrote a standard map. One mod with a `Map` of its own did that to
	 * every other mod.
	 */
	static function declared():Void {
		// The work is in instance methods: a static called from outside stays interpreted.
		var user = (pack:String) -> 'package ' + pack + ';\nclass User {\n\tvar seen:Map<String, Int> = new Map();\n\tpublic function new() {}\n'
			+ '\tpublic function run():Int {\n\t\tvar local:Map<String, Int> = new Map();\n\t\tseen.set("a", 1);\n\t\tlocal.set("b", 2);\n'
			+ '\t\treturn seen.exists("a") ? seen.get("a") + local.get("b") : -1;\n\t}\n'
			+ '\tpublic static function go():Int {\n\t\treturn new User().run();\n\t}\n}\n';
		var holder = (pack:String) -> 'package ' + pack + ';\nclass Holder {\n\tpublic function new() {}\n'
			+ '\tpublic function run():Int {\n\t\tvar held = new Map();\n\t\theld.add("a");\n\t\theld.add("b");\n\t\treturn held.size() + Rooted.one();\n\t}\n'
			+ '\tpublic static function go():Int {\n\t\treturn new Holder().run();\n\t}\n}\n';

		function made():Environment {
			var env:Environment = new Environment();
			var add = (pack:String, name:String, code:String) -> env.addModule(new Module(code, name, pack.length == 0 ? [] : pack.split('.'),
				(pack.length == 0 ? '' : pack.split('.').join('/') + '/') + name + '.hx'));
			// A user declared before the module with the class, and one after.
			add('first', 'User', user('first'));
			add('own', 'Map', 'package own;\nclass Map {\n\tvar keys:Array<String> = [];\n\tpublic function new() {}\n'
				+ '\tpublic function add(key:String):Void { keys.push(key); }\n\tpublic function size():Int { return keys.length; }\n}\n');
			// Its package names it bare, and a package under it, as a type of the root package is everywhere.
			add('own', 'Holder', holder('own'));
			add('own.deep', 'Holder', holder('own.deep'));
			add('', 'Rooted', 'class Rooted {\n\tpublic static function one():Int { return 1; }\n}\n');
			add('last', 'User', user('last'));
			return env;
		}

		// Interpreted, a module does not look in the packages above its own.
		TestCase.eq('declared: interpreted', asked(started(made()), ['first.User', 'own.Holder', 'last.User']), '3,3,3');

		var env:Environment = made();
		var paths:Array<String> = ['first.User', 'own.Holder', 'own.deep.Holder', 'last.User'];
		var report = hxscript.compile.Compiler.compile(env);
		TestCase.ok('declared: every module compiled', paths.concat(['own.Map', 'Rooted']).filter(path -> report.compiled.indexOf(path) < 0).length == 0);
		TestCase.eq('declared: compiled', asked(env, paths), '3,3,3,3');
	}

	/**
	 * A bare name another package declared, which means nothing in the module using it, still names
	 * that type, compiled, as it did when the batch's names were one table.
	 *
	 * It is not valid Haxe, and the interpreter refuses it, but on an hxcpp host it compiled and ran,
	 * and keeping a declared name to its package must not refuse a module that compiles today.
	 */
	static function borrowedDeclared():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('package mods.a;\nclass User {\n\tpublic function new() {}\n'
			+ '\tpublic function run():String {\n\t\treturn new Helper().hi();\n\t}\n'
			+ '\tpublic static function go():String {\n\t\treturn new User().run();\n\t}\n}\n', 'User', ['mods', 'a'], 'mods/a/User.hx'));
		env.addModule(new Module('package mods.b;\nclass Helper {\n\tpublic function new() {}\n'
			+ '\tpublic function hi():String {\n\t\treturn "helper";\n\t}\n}\n', 'Helper', ['mods', 'b'], 'mods/b/Helper.hx'));
		env.start();

		var report = hxscript.compile.Compiler.compile(env);
		TestCase.ok('borrowed declaration: the module using it compiled', report.compiled.indexOf('mods.a.User') >= 0);

		var answer:Dynamic = try Reflect.callMethod(null, (cast env.resolve('mods.a.User') : ScriptedClass).reflectGetField('go'), [])
			catch (e:Dynamic) 'threw: ' + e;
		TestCase.eq('borrowed declaration: compiled', Std.string(answer), 'helper');
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
