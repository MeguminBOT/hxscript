import openfl.display.Sprite;

/** Puts something somewhere else when it is a script. */
class Layer extends Project {
	override public function start():Void {
		var part:Sprite = new Sprite();
		part.x = #if decoy 2 #else 1 #end;
		layer.addChild(part);
	}
}
