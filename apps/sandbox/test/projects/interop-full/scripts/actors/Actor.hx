package actors;

import flixel.FlxSprite;
import flixel.math.FlxMath;
import tools.Numbers;

class Actor extends FlxSprite {
	public static var label:String = 'base';
	public static var made:Int = 0;

	public var hp(default, null):Int = 10;
	public var log:Array<String> = [];
	public var onHit:Int->Void;

	public function new(x:Float, y:Float) {
		super(x, y, null);
		made++;
		setup();
	}

	function setup():Void {
		log.push('actor');
	}

	public function clamp(v:Float):Float {
		return FlxMath.bound(v, 0, Numbers.limit());
	}

	public function hit(amount:Int):Int {
		this.hp = hp - amount;

		if (onHit != null)
			onHit(hp);

		changed();
		return hp;
	}

	function changed():Void {
		log.push('changed ' + hp);
	}

	public function describe():String {
		return label + ':' + kind();
	}

	function kind():String {
		return 'actor';
	}

	public function risky(hp:Int):Int {
		if (hp < 0)
			throw 'negative';

		return hp;
	}

	public function sizes():Array<Float> {
		return [x, y, 0.5];
	}

	override public function updateHitbox():Void {
		log.push('hitbox');
		super.updateHitbox();
	}

	public function refit():Int {
		var before:Int = log.length;
		updateHitbox();
		return log.length - before;
	}
}
