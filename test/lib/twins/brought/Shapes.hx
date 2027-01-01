package twins.brought;

interface Shape {
	var side:Float;
	function area():Float;
}

interface Solid extends Shape {
	function volume():Float;
}

class Square implements Solid {
	public var side:Float = 1;

	public function new() {}

	public function area():Float return 1;

	public function volume():Float return 1;
}

/** Has functions without a written result that end with one its declaration brings. */
@:using(twins.brought.Shapes.Along)
class Thing {
	public function new() {}

	public function go() return this.weigh();

	public function goes() return [this.weigh()];
}

@:using(twins.brought.Shapes.Along)
enum Tone {
	Low;
	High(by:Float);
}

class Along {
	public static function weigh(t:Thing):Float return 1;

	public static function loud(t:Tone):Float return 1;
}
