import hxscript.Environment;
import hxscript.Module;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedClass;
import TestCase;

/**
 * A base method calling by bare name a method a subclass overrides: in Haxe, `init()` there is
 * `this.init()`, and runs the override.
 *
 * A base's methods run on a table of names taken when the base is bound, before its subclasses bind
 * their overrides, so a bare call reached the base's own method while `this.init()` reached the
 * override. A template method, a base whose hook does nothing and whose subclass fills it in, never
 * ran the subclass's hook. The same table is what `super` reads, and that has to keep the base's.
 */
class OverrideCallTest {
	static var BASE:String = 'package base;
class Base {
	public function new() {}
	public function bare():String { return init(); }
	public function viaThis():String { return this.init(); }
	public function init():String { return "base"; }
	public function chain():String { return step(); }
	public function step():String { return "base step"; }
}';

	static var NEAR:String = 'package base;
class Near extends Base {
	public function new() { super(); }
	override public function init():String { return "near"; }
}';

	static var FAR:String = 'package game;
class Far extends base.Base {
	public function new() { super(); }
	override public function init():String { return "far>" + super.init(); }
	public function viaSuper():String { return super.bare(); }
}';

	static var MID:String = 'package mid;
class Mid extends base.Base {
	public function new() { super(); }
	override public function step():String { return "mid step"; }
	override public function init():String { return "mid"; }
}';

	static var LEAF:String = 'package leaf;
class Leaf extends mid.Mid {
	public function new() { super(); }
	override public function init():String { return "leaf>" + super.init(); }
}';

	static var COUNTED:String = 'package base;
class Counted {
	static function label():String { return "static"; }
	public function new() {}
	public function read():String { return label(); }
}';

	static var LABELLED:String = 'package game;
class Labelled extends base.Counted {
	public function new() { super(); }
	public function label():String { return "member"; }
}';

	public static function run():Void {
		var env:Environment = new Environment();
		env.addModule(new Module(BASE, 'Base', ['base']));
		env.addModule(new Module(NEAR, 'Near', ['base']));
		env.addModule(new Module(FAR, 'Far', ['game']));
		env.addModule(new Module(MID, 'Mid', ['mid']));
		env.addModule(new Module(LEAF, 'Leaf', ['leaf']));
		env.addModule(new Module(COUNTED, 'Counted', ['base']));
		env.addModule(new Module(LABELLED, 'Labelled', ['game']));
		env.start();

		TestCase.section('a base method calling an override by bare name');

		var base:Dynamic = make(env, 'base.Base');
		TestCase.eq('on the base itself, its own', call(base, 'bare'), 'base');

		var near:Dynamic = make(env, 'base.Near');
		TestCase.eq('a subclass in its module: the override', call(near, 'bare'), 'near');
		TestCase.eq('as through this', call(near, 'viaThis'), 'near');

		var far:Dynamic = make(env, 'game.Far');
		TestCase.eq('a subclass in another module: the override, whose super stays the base\'s', call(far, 'bare'),
			'far>base');

		TestCase.section('through every level');

		var leaf:Dynamic = make(env, 'leaf.Leaf');
		TestCase.eq('the most derived override, its super the parent\'s', call(leaf, 'bare'), 'leaf>mid');
		TestCase.eq('one only the parent overrides: the parent\'s', call(leaf, 'chain'), 'mid step');

		TestCase.section('and through super');

		TestCase.eq('a base method reached through super still calls the override', call(far, 'viaSuper'), 'far>base');

		TestCase.section('while a static of the base is no hook');

		TestCase.eq('one a subclass has a method of the same name as: the static', call(make(env, 'game.Labelled'), 'read'), 'static');
	}

	/** @return A new instance of the scripted class at `path`. */
	static function make(env:Environment, path:String):Dynamic {
		var cls:ScriptedClass = cast env.resolve(path);
		return cls.typeCreateInstance([]);
	}

	/**
	 * Calls a method of a scripted instance through its own slots, the route the interpreter takes to
	 * one, since a class with no host base behind it has no native fields.
	 *
	 * @param instance A scripted instance.
	 * @param name The method.
	 * @return What it answered, or `threw: <error>`.
	 */
	static function call(instance:Dynamic, name:String):Dynamic {
		var scripted:IScriptedInstance = cast instance;
		var slots:Map<String, hxscript.runtime.Variable> = @:privateAccess scripted.__vars;
		try {
			return Reflect.callMethod(instance, slots.get(name).r, []);
		} catch (e:Dynamic) {
			return 'threw: ' + Std.string(e);
		}
	}
}
