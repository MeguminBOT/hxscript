import flixel.FlxSprite;
import flixel.FlxState;

/** Has a sprite that is somewhere else when it is a script. */
class State extends FlxState {
	override public function create():Void {
		super.create();
		add(new FlxSprite(#if decoy 2 #else 1 #end, 0));
	}
}
