package actors;

import flixel.util.FlxColor;

class Hero extends Actor {
	public static var label:String = 'hero';

	public var count:Int = 0;
	public var ticks:Int = 0;

	public function new() {
		super(4, 5);
	}

	override function setup():Void {
		super.setup();
		log.push('hero');
	}

	override function kind():String {
		return 'hero';
	}

	override function changed():Void {
		super.changed();
		log.push('seen');
	}

	override public function kill():Void {
		count++;
		super.kill();
	}

	override public function update(elapsed:Float):Void {
		ticks++;
		super.update(elapsed);
	}

	public function fall():String {
		kill();
		return count + '/' + alive;
	}

	public function tone():Int {
		return FlxColor.RED;
	}
}
