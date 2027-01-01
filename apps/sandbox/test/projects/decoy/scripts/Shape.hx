import openfl.display.Sprite;

/** Has a part that is somewhere else when it is a script. */
class Shape extends Sprite {
	public function new() {
		super();

		var part:Sprite = new Sprite();
		part.x = #if decoy 2 #else 1 #end;
		addChild(part);
	}
}
