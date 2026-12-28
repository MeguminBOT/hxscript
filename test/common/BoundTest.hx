import hxscript.Config;
import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.types.ScriptedClass;
import TestCase.eq;

/** A bare name that stands for a static of the host is that static: read when it is asked for, and written where it lives. */
class BoundTest {
	static final CODE:String = '
		package p;

		class Bound {
			public static var first = current;
			public var own = current;
			public function new() {}
			public static function read():String return current;
			public static function early():String return first;
			public static function change():Void current = "play";
			public static function add():Int return score += 2;
			public static function step():Int return score++ + ++score;
			public static function text():String return "" + score + current.toUpperCase();
			public static function later():Void->String return () -> current;
			public static function loud():Float return volume = 3;
			public static function quiet():Float return volume;
			public static function hidden(current:String):String return current;
			public static function made():String return new Bound().own;
		}
	';

	public static function run():Void {
		var before:Map<String, String> = Config.globalStatics;
		Config.globalStatics = ['current' => 'HostStage::current', 'score' => 'HostStage::score', 'volume' => 'HostStage::volume', 'gone' => 'HostNowhere::field'];
		HostStage.reset();

		var env:Environment = new Environment();
		env.addModule(new Module(CODE, 'Bound', ['p'], 'p/Bound.hx'));
		env.start();
		inModules(cast env.resolve('p.Bound'));

		HostStage.reset();
		loose();

		HostStage.reset();
		Config.globalStatics = before;
	}

	static function inModules(bound:ScriptedClass):Void {
		function ask(name:String, ?args:Array<Dynamic>):Dynamic
			return Reflect.callMethod(null, bound.reflectGetField(name), args ?? []);

		eq('a static of the host by its name', ask('read'), 'menu');
		HostStage.current = 'edit';
		eq('it is read when it is asked for', ask('read'), 'edit');
		eq('a function made before reads it too', ask('later')(), 'edit');
		eq('what was put into a variable stays', ask('early'), 'menu');
		eq('a variable of an instance takes it when that is made', ask('made'), 'edit');

		ask('change');
		eq('it is written where it lives', HostStage.current, 'play');
		eq('and read from there again', ask('read'), 'play');

		eq('a number is added to', ask('add'), 3);
		eq('which the host sees', HostStage.score, 3);
		eq('and counted up', ask('step'), 8);
		eq('in both forms', HostStage.score, 5);
		eq('and put into a text', ask('text'), '5PLAY');

		eq('its accessor is asked for a value', ask('quiet'), 0.5);
		eq('its setter decides what it becomes', ask('loud'), 1);
		eq('and both ran', HostStage.asked > 1 && HostStage.volume == 1, true);
		eq('a parameter of that name comes first', ask('hidden', ['mine']), 'mine');
	}

	static function loose():Void {
		var script:Script = new Script('function read() return current; function change() { current = "play"; score += 4; } read();', 'loose');
		eq('a loose script reads it', script.start(), 'menu');
		HostStage.current = 'edit';
		eq('whenever it asks', script.call('read'), 'edit');
		script.call('change');
		eq('and writes it', HostStage.current + HostStage.score, 'play5');

		script.interp.variables.set('current', 'given');
		eq('a value the host gives a script itself comes first', script.call('read'), 'given');
		eq('and leaves the static alone', HostStage.current, 'play');
	}

	static function main():Void {
		run();
		TestCase.finish();
	}
}
