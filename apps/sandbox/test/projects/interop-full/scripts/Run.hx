import actors.Actor;
import actors.Hero;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxAngle;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import flixel.util.FlxSort;
import lime.system.System;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.KeyboardEvent;
import openfl.ui.Keyboard;
import openfl.ui.Multitouch;
import tools.Numbers;

class Run {
	static var bad:Int = 0;
	static var cases:Int = 0;
	static var seen:Void->Int;

	static function show(name:String, want:String, read:Void->Dynamic):Void {
		var got:String = null;

		try {
			got = Std.string(read());
		} catch (e:Dynamic) {
			got = 'threw ' + Std.string(e).split('\n')[0];
		}

		cases++;

		if (want == null) {
			Sys.println('info ' + name + ' = ' + got);
			return;
		}

		if (got == want) {
			Sys.println('ok   ' + name + ' = ' + got);
			return;
		}

		bad++;
		Sys.println('BAD  ' + name + ' = ' + got + '   (wants ' + want + ')');
	}

	static function main():Void {
		go();
	}

	static function go():Void {
		properties();
		constants();
		results();
		inherited();
		functions();
		identity();
		Sys.println('done ' + cases + ' cases, ' + bad + ' bad');
	}

	static function properties():Void {
		show('Lib.current', 'true', function() return Lib.current != null);
		show('Lib.current is a Sprite', 'true', function() return Std.isOfType(Lib.current, Sprite));
		show('Lib.current keeps a child', 'true', function() {
			var s:Sprite = new Sprite();
			s.name = 'mine';
			Lib.current.addChild(s);
			var found:Bool = Lib.current.getChildByName('mine') == s;
			Lib.current.removeChild(s);
			return found;
		});
		show('FlxAngle.TO_DEG', '57', function() return Math.round(FlxAngle.TO_DEG));
		show('FlxAngle.TO_RAD', '3142', function() return Math.round(FlxAngle.TO_RAD * 180 * 1000));
		show('FlxG.onMobile in a string', 'is false', function() return 'is ' + FlxG.onMobile);
		show('FlxG.onMobile held as Dynamic', 'true', function() {
			var d:Dynamic = FlxG.onMobile;
			return d == false;
		});
		show('Multitouch.supportsTouchEvents in a string', null, function() return 'is ' + Multitouch.supportsTouchEvents);
		show('System.allowScreenTimeout in a string', null, function() return 'is ' + System.allowScreenTimeout);
		show('System.platformName', null, function() return System.platformName);
	}

	static function constants():Void {
		show('Keyboard.A', '65', function() return Keyboard.A);
		show('Keyboard.ENTER + 1', '14', function() return Keyboard.ENTER + 1);
		show('Keyboard.ENTER as a case', 'enter', function() {
			return switch (13) {
				case Keyboard.ENTER: 'enter';
				default: 'other';
			}
		});
		show('KeyboardEvent.KEY_DOWN', 'keyDown', function() return KeyboardEvent.KEY_DOWN);
		show('a listener under Event.CHANGE', '1', function() {
			var n:Int = 0;
			var s:Sprite = new Sprite();
			s.addEventListener(Event.CHANGE, function(e:Event) n++);
			s.dispatchEvent(new Event(Event.CHANGE));
			return n;
		});
		show('FlxMath.MAX_VALUE_INT', '2147483647', function() return FlxMath.MAX_VALUE_INT);
		show('FlxMath.MIN_VALUE_INT, a negated constant', '-2147483647', function() return FlxMath.MIN_VALUE_INT);
		show('FlxSort.ASCENDING', '-1', function() return FlxSort.ASCENDING);
		show('sorted by FlxSort.DESCENDING', '9,5,1', function() {
			var xs:Array<Float> = [5, 9, 1];
			xs.sort(function(a:Float, b:Float) return FlxSort.byValues(FlxSort.DESCENDING, a, b));
			return xs.join(',');
		});
		show('FlxMath.SQUARE_ROOT_OF_TWO', '1.41421356237', function() return FlxMath.SQUARE_ROOT_OF_TWO);
		show('FlxMath.MAX_VALUE_FLOAT is large', 'true', function() return FlxMath.MAX_VALUE_FLOAT > 1e300);
		show('FlxMath.EPSILON is small', 'true', function() return FlxMath.EPSILON > 0 && FlxMath.EPSILON < 0.001);
		show('FlxColor.RED', '-65536', function() {
			var c:Int = FlxColor.RED;
			return c;
		});
	}

	static function results():Void {
		show('ints()[1] + 1', '9', function() return Numbers.ints()[1] + 1);
		show('floats()[1]', '2.5', function() return Numbers.floats()[1]);
		show('floats()[0] + 0.5', '1.5', function() return Numbers.floats()[0] + 0.5);
		show('names()[1]', 'b', function() return Numbers.names()[1]);
		show('bools()[0] in a string', 'is true', function() return 'is ' + Numbers.bools()[0]);
		show('split()[1]', 'b', function() return 'a,b,c'.split(',')[1]);
		show('FlxColor.gradient()[1]', null, function() return FlxColor.gradient(0xFF000000, 0xFFFFFFFF, 3)[1]);
		show('optional String left out', 'none4', function() return Numbers.title());
		show('optional String given', 'ab2', function() return Numbers.title('ab'));
	}

	static function inherited():Void {
		var hero:Hero = new Hero();

		show('constructor calls the override', 'actor,hero', function() return hero.log.join(','));
		show('inherited method with names of its module', '100', function() return hero.clamp(150));
		show('inherited write of a (default, null) property', '7', function() return hero.hit(3));
		show('base method calls the override bare', 'actor,hero,changed 7,seen', function() return hero.log.join(','));
		show('static of the base beside one of the subclass', 'base:hero', function() return hero.describe());
		show('statics by class', 'base hero', function() return Actor.label + ' ' + Hero.label);
		show('field after its parameter namesake threw', '7', function() {
			try {
				hero.risky(-1);
			} catch (e:Dynamic) {}

			return hero.hp;
		});
		show('returned Array<Float> of an instance', '4 5 0.5', function() return hero.sizes()[0] + ' ' + hero.sizes()[1] + ' ' + hero.sizes()[2]);
		show('override of a host method, bare', '1/false', function() return hero.fall());
		show('override of a host method, bare from the base', '1', function() return hero.refit());
		show('host drives the override', '2 9', function() {
			var other:Hero = new Hero();
			var group:FlxTypedGroup<FlxSprite> = new FlxTypedGroup<FlxSprite>();
			other.velocity.x = 5;
			group.add(other);
			group.update(0.5);
			group.update(0.5);
			return other.ticks + ' ' + other.x;
		});
		show('static counted by the base', '2', function() return Actor.made);
		show('constant of the subclass module', '-65536', function() return hero.tone());
	}

	static function functions():Void {
		show('static function variable, written twice', '2', function() {
			seen = function() return 1;
			seen = function() return 2;
			return seen();
		});
		show('static function variable, cleared', 'true', function() {
			seen = null;
			return seen == null;
		});
		show('instance function variable, written twice', '80', function() {
			var hero:Hero = new Hero();
			var got:Int = 0;
			hero.onHit = function(v:Int) got = v;
			hero.hit(1);
			hero.onHit = function(v:Int) got = v * 10;
			hero.hit(1);
			return got;
		});
	}

	static function identity():Void {
		var hero:Hero = new Hero();

		show('Type.resolveClass is the class', 'true', function() return Type.resolveClass('actors.Hero') == Hero);
		show('Type.getClass is the class', 'true', function() return Type.getClass(hero) == Hero);
		show('Type.getClassName', 'actors.Hero', function() return Type.getClassName(Type.getClass(hero)));
		show('Std.isOfType of the scripted base', 'true', function() return Std.isOfType(hero, Actor));
		show('Std.isOfType of the host base', 'true', function() return Std.isOfType(hero, FlxSprite));
		show('Type.createInstance of a resolved class', '10', function() {
			var made:Hero = Type.createInstance(Type.resolveClass('actors.Hero'), []);
			return made.hp;
		});
	}
}
