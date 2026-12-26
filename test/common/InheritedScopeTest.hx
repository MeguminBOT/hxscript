import hxscript.Environment;
import hxscript.Module;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedClass;
import TestCase;

/**
 * What a method sees of names when a subclass in another module inherits it: those of the module that
 * declares it, as in Haxe, and not those of the subclass's module.
 *
 * An instance runs on an interpreter made for its own class, and the methods of its ancestors were
 * built on that same interpreter. A base whose module imports a helper the subclass's module does not
 * then threw `Unknown identifier` in its own method, and one the subclass's module imports another
 * class under the same name for ran that other class. Its package, its `using`s and its own name went
 * the same way.
 */
class InheritedScopeTest {
	static var LIB:String = 'package lib;
class Hub { public static function name():String { return "lib.Hub"; } }';

	static var OTHER:String = 'package other;
class Hub { public static function name():String { return "other.Hub"; } }';

	static var HELPER:String = 'package base;
class Helper { public static function name():String { return "base.Helper"; } }';

	static var BASE:String = 'package base;
import lib.Hub;
using Lambda;
class Base {
	public var made:String;
	public var tally:Int = 0;
	public function new() { made = Hub.name(); }
	public function hub():String { return Hub.name(); }
	public function sibling():String { return Helper.name(); }
	public function folded():Int { return [1, 2, 3].fold(function(x, total) return x + total, 0); }
	public function later():Void->String { return function() return Hub.name(); }
	public function count():Int { tally = tally + 1; return tally; }
}';

	static var BARE:String = 'package game;
import base.Base;
class Bare extends Base { public function new() { super(); } }';

	static var SHADOW:String = 'package game;
import base.Base;
import other.Hub;
class Shadow extends Base {
	public function new() { super(); }
	public function own():String { return Hub.name(); }
	override public function hub():String { return "shadow:" + super.hub(); }
	public function bumped():Int { tally = tally + 10; return tally; }
}';

	static var MIDDLE:String = 'package middle;
import base.Base;
import other.Hub;
class Middle extends Base {
	public function new() { super(); }
	public function own():String { return Hub.name(); }
}';

	static var LEAF:String = 'package leaf;
import middle.Middle;
class Leaf extends Middle { public function new() { super(); } }';

	static var GUARDED:String = 'package base;
class Guarded {
	public var state(default, null):Int = 0;
	public var first:Int = 5;
	public var second:Int = first + 1;
	public var name:String = "guarded";
	public function new() {}
	public function bump():Int { this.state = this.state + 1; return state; }
	public function rename(name:String):Void { if (name == "bad") throw "refused"; this.name = name; }
	public function named():String { return name; }
	public function lent():String { return Hub.name(); }
}';

	static var CAREFUL:String = 'package game;
import base.Guarded;
import other.Hub;
class Careful extends Guarded {
	public function new() { super(); }
	public function tried():String {
		rename("good");
		try rename("bad") catch (e:Dynamic) {}
		return named() + "," + Hub.name();
	}
}';

	public static function run():Void {
		var env:Environment = world();

		TestCase.section('a base method keeps the imports of its module');

		var base:Dynamic = make(env, 'base.Base');
		TestCase.eq('on the base itself', call(base, 'hub'), 'lib.Hub');

		var bare:Dynamic = make(env, 'game.Bare');
		TestCase.eq('on a subclass whose module imports nothing', call(bare, 'hub'), 'lib.Hub');
		TestCase.eq('and in the constructor it runs for it', call(bare, 'made'), 'lib.Hub');

		var shadow:Dynamic = make(env, 'game.Shadow');
		TestCase.eq('through super, from a subclass importing another Hub', call(shadow, 'hub'), 'shadow:lib.Hub');
		TestCase.eq('while the subclass\'s own method takes its own', call(shadow, 'own'), 'other.Hub');

		TestCase.section('and its package and usings');

		TestCase.eq('a type of its package, named without an import', call(bare, 'sibling'), 'base.Helper');
		TestCase.eq('a static extension its module uses, on the base', call(base, 'folded'), 6);
		TestCase.eq('and on a subclass whose module uses none', call(bare, 'folded'), 6);

		TestCase.section('and what it builds keeps them');

		var later:Void->String = call(bare, 'later');
		TestCase.eq('a closure it returns, called afterwards',
			try later() catch (e:Dynamic) 'threw: ' + Std.string(e), 'lib.Hub');

		TestCase.section('through every level');

		var leaf:Dynamic = make(env, 'leaf.Leaf');
		TestCase.eq('the grandparent\'s method takes the grandparent\'s', call(leaf, 'hub'), 'lib.Hub');
		TestCase.eq('the parent\'s takes the parent\'s', call(leaf, 'own'), 'other.Hub');

		TestCase.section('while the instance stays one');

		TestCase.eq('a base method writes a field', call(shadow, 'count'), 1);
		TestCase.eq('the subclass reads and writes the same one', call(shadow, 'bumped'), 11);
		TestCase.eq('and the base sees what it wrote', call(shadow, 'count'), 12);

		var careful:Dynamic = make(env, 'game.Careful');
		TestCase.eq('a field of the base reads the one declared before it', call(careful, 'second'), 6);
		TestCase.eq('a base method writes a property only its class may write', call(careful, 'bump'), 1);
		TestCase.eq('a base method that throws takes its argument with it', call(careful, 'tried'), 'good,other.Hub');
		TestCase.eq('a name only the subclass\'s module knows still answers, last', call(careful, 'lent'), 'other.Hub');
	}

	/** @return A world holding every module of this test, started. */
	static function world():Environment {
		var env:Environment = new Environment();
		env.addModule(new Module(LIB, 'Hub', ['lib']));
		env.addModule(new Module(OTHER, 'Hub', ['other']));
		env.addModule(new Module(HELPER, 'Helper', ['base']));
		env.addModule(new Module(BASE, 'Base', ['base']));
		env.addModule(new Module(BARE, 'Bare', ['game']));
		env.addModule(new Module(SHADOW, 'Shadow', ['game']));
		env.addModule(new Module(MIDDLE, 'Middle', ['middle']));
		env.addModule(new Module(LEAF, 'Leaf', ['leaf']));
		env.addModule(new Module(GUARDED, 'Guarded', ['base']));
		env.addModule(new Module(CAREFUL, 'Careful', ['game']));
		env.start();
		return env;
	}

	/** @return A new instance of the scripted class at `path`. */
	static function make(env:Environment, path:String):Dynamic {
		var cls:ScriptedClass = cast env.resolve(path);
		return cls.typeCreateInstance([]);
	}

	/**
	 * Calls a method, or reads a field, of a scripted instance through its own slots, the route the
	 * interpreter takes to one, since a class with no host base behind it has no native fields.
	 *
	 * @param instance A scripted instance.
	 * @param name The method or field.
	 * @return What the method answered, or threw as `threw: <error>`; or the field's value.
	 */
	static function call(instance:Dynamic, name:String):Dynamic {
		var slots:Map<String, hxscript.runtime.Variable> = @:privateAccess (cast instance : IScriptedInstance).__vars;
		var slot:hxscript.runtime.Variable = slots.get(name);
		if (slot == null)
			return 'no ' + name;
		if (!Reflect.isFunction(slot.r))
			return slot.r;
		try {
			return Reflect.callMethod(instance, slot.r, []);
		} catch (e:Dynamic) {
			return 'threw: ' + Std.string(e);
		}
	}
}
