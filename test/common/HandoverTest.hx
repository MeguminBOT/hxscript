import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.types.ScriptedClass;
import TestCase.eq;
import TestCase.ok;

/**
 * What the host gets when a script gives it a value of one of its own abstracts: what is underneath, as from Haxe. The
 * script itself goes on with the abstract.
 */
class HandoverTest {
	static final CODE:String = '
		package p;

		class Gives extends HostSwitchMethod {
			public static var level = Level.High;
			public static var counter = new Counter(3);
			public static var shown(get, never):Level;
			public static var kept:Array<Dynamic> = [];
			public var own = Level.High;
			public var ownShown(get, never):Level;

			public function new() super(0);

			override public function make() return Level.High;

			static function get_shown() return Level.High;
			function get_ownShown() return Level.High;

			public static function give() return Level.High;
			public static function count() return new Counter(4);
			public static function list() return [Level.Low, Level.High];
			public static function structure() return {level: Level.High, counter: new Counter(5)};
			public static function map() return ["a" => Level.High];
			public static function later() return function() return Level.High;
			public static function bound() return give.bind();
			public static function method() return new Counter(6).twice;
			public static function same(v) return v;

			public static function inside() {
				var out = [];
				out.push(level.label());
				out.push(counter.twice().label());
				out.push(give().label());
				out.push(new Gives().own.label());
				out.push([1, 2].map(n -> Level.High)[1].label());
				out.push(later()().label());
				out.push(bound()().label());
				out.push(same(Level.High).label());
				return out.join(" ");
			}
		}

		enum abstract Level(Int) to Int {
			var Low = 0;
			var High = 10;
			public function label() return "l" + this;
		}

		abstract Counter(Int) {
			public function new(v:Int) this = v;
			public function twice() return new Counter(this * 2);
			public function label() return "c" + this;
		}
	';

	public static function run():Void {
		var env:Environment = new Environment();
		env.addModule(new Module(CODE, 'Gives', ['p'], 'p/Gives.hx'));
		env.start();

		var gives:ScriptedClass = cast env.resolve('p.Gives');

		plain('a result', called(gives, 'give'), 10);
		plain('a result of another abstract', called(gives, 'count'), 4);
		plain('a static variable', gives.reflectGetField('level'), 10);
		plain('a static variable of another abstract', gives.reflectGetField('counter'), 3);
		plain('a static property', gives.reflectGetProperty('shown'), 10);
		plain('a result of a function a script made', call(called(gives, 'later')), 10);
		plain('a result of a function with its arguments given', call(called(gives, 'bound')), 10);
		plain('a result of a method of an abstract', call(called(gives, 'method')), 12);

		var list:Array<Dynamic> = called(gives, 'list');
		plain('an element of a list', list[1], 10);
		var structure:Dynamic = called(gives, 'structure');
		plain('a field of a structure', structure.level, 10);
		plain('another field of a structure', structure.counter, 5);
		var map:Map<String, Dynamic> = called(gives, 'map');
		plain('a value of a map', map.get('a'), 10);

		var made:Dynamic = hxscript.proxy.TypeProxy.createInstance(gives, []);
		var own:HostSwitchMethod = made;
		eq('what an override gives its base', own.a, 10);
		eq('what an override gives the host', own.make(), 10);
		plain('a variable of an instance', hxscript.proxy.ReflectProxy.field(made, 'own'), 10);
		plain('a property of an instance', hxscript.proxy.ReflectProxy.getProperty(made, 'ownShown'), 10);

		eq('what the script goes on with', called(gives, 'inside'), 'l10 c6 l10 l10 l10 l10 l10 l10');

		loose();
	}

	static function loose():Void {
		var script:Script = new Script('
			enum abstract Level(Int) to Int { var Low = 0; var High = 10; public function label() return "l" + this; }
			level = Level.High;
			function give() return Level.High;
			function inside() return level.label() + give().label();
		', 'loose');
		script.start();

		plain('a result of a loose script', script.call('give'), 10);
		plain('a variable of a loose script', script.variables.get('level'), 10);
		eq('what a loose script goes on with', script.call('inside'), 'l10l10');
	}

	static function called(type:ScriptedClass, name:String):Dynamic {
		return call(type.reflectGetField(name));
	}

	static function call(fun:Dynamic):Dynamic {
		return Reflect.callMethod(null, fun, []);
	}

	static function plain(name:String, got:Dynamic, want:Int):Void {
		ok('$name is a number', got is Int);
		eq(name, got, want);
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
