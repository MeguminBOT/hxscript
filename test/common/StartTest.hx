import hxscript.Environment;
import hxscript.Module;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;
import TestCase;

/**
 * How the types of a world start: in the order they are declared and added, the same on every platform, one that is
 * needed sooner going first, and first values that need each other worked out once everything is there.
 */
class StartTest {
	static var NOTES:String = 'package start;
class Notes { public static var log:Array<String> = []; public static function note(s:String):String { log.push(s); return s; } }';

	static var ORDER:String = 'package start;
class Third { static var x:String = Notes.note("third"); static function __init__() Notes.note("init"); }
class First { static var x:String = Notes.note("first"); static var z:Int = Second.y; }
class Second { static var x:String = Notes.note("second"); public static var y:Int = 2; }
class Order { public static function answer():Dynamic return Notes.log.join(","); }';

	static var CIRCLE:String = 'package start;
class Left { public static var x:Int = Right.y + 1; public static var w:Int = x + 1; }
class Right { public static var y:Int = 5; public static var z:Int = Left.x + 1; public static var v:Int = Left.w + z; }
class Circle { public static function answer():Dynamic return [Left.x, Left.w, Right.y, Right.z, Right.v].join(","); }';

	static var BASE:String = 'package start;
class Base {
	public static var log:Array<String> = [];
	static var all:Array<Base> = [new Sub(), new Other(3)];
	public var name:String = "base";
	public function new() log.push(name);
	public static function answer():Dynamic return log.join("+") + "," + all.length;
}
class Sub extends Base { static var extra:String = "x"; public function new() { name = "sub" + extra; super(); } }
class Other extends Base { static var start:Int = 7; public function new(n:Int) { name = "other" + (start + n); super(); } }';

	static var FAILS:String = 'package start;
class Bad { public static var x:Int = 1; public static var y:Int = Bad.make(); static function make():Int throw "no value"; public static var z:Int = x + 1; }
class Fails { public static function answer():Dynamic return Bad.x + "," + Bad.z; }';

	static var EARLY:String = 'package start;
class Early { public static var x:Int = Late.y + 1; public static function answer():Dynamic return x; }';

	static var LATE:String = 'package start;
class Late { public static var y:Int = 6; }';

	/**
	 * @param sources The modules, in the order they are added.
	 * @param entry The class to ask.
	 * @return What it answers.
	 */
	static function world(sources:Array<String>, entry:String):Dynamic {
		var env:Environment = new Environment();
		for (source in sources)
			env.addModule(new Module(source, moduleName(source), ['start'], 'start/' + moduleName(source) + '.hx'));

		env.start();
		return ask(env, entry);
	}

	static function moduleName(source:String):String {
		var parts:Array<String> = source.split('\nclass ');
		return parts[parts.length - 1].split(' ')[0];
	}

	static function ask(env:Environment, entry:String):Dynamic {
		var type:ScriptedClass = cast env.resolve('start.' + entry);
		return Reflect.callMethod(null, type.reflectGetField('answer'), []);
	}

	public static function run():Void {
		TestCase.eq('types start in the order they are declared', world([NOTES, ORDER], 'Order'), 'init,third,first,second');
		TestCase.eq('types start in the order they are declared, whichever module comes first', world([ORDER, NOTES], 'Order'),
			'init,third,first,second');
		TestCase.eq('first values of two classes that need each other', world([CIRCLE], 'Circle'), '6,7,5,7,14');
		TestCase.eq('objects of two classes made by the first values of the one they extend', world([BASE], 'Base'), 'subx+other10,2');
		TestCase.eq('a first value of a class added before the one it needs', world([EARLY, LATE], 'Early'), 7);
		TestCase.eq('a first value of a class added after the one it needs', world([LATE, EARLY], 'Early'), 7);

		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;
		TestCase.eq('the values after one that threw', world([FAILS], 'Fails'), '1,2');
		Sink.printing = wasPrinting;

		var env:Environment = new Environment();
		env.addModule(new Module(LATE, 'Late', ['start'], 'start/Late.hx'));
		env.start();

		var module:Module = env.addModule(new Module(CIRCLE, 'Circle', ['start'], 'start/Circle.hx'));
		module.init(env);
		module.start(env);
		module.startTypes(env);
		TestCase.eq('a module started after the others', ask(env, 'Circle'), '6,7,5,7,14');

		var alone:Module = new Module(CIRCLE, 'Circle', ['start'], 'start/Circle.hx');
		alone.init();
		alone.start();
		alone.startTypes();
		var asked:ScriptedClass = cast alone.types.get('start.Circle');
		TestCase.eq('a module without a world', Reflect.callMethod(null, asked.reflectGetField('answer'), []), '6,7,5,7,14');
	}

	public static function main():Void {
		run();
		TestCase.finish();
	}
}
