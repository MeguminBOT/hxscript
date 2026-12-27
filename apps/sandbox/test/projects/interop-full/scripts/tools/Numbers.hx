package tools;

class Numbers {
	public static function limit():Int {
		return 100;
	}

	public static function ints():Array<Int> {
		return [7, 8, 9];
	}

	public static function floats():Array<Float> {
		return [1, 2.5, 3];
	}

	public static function names():Array<String> {
		return ['a', 'b'];
	}

	public static function bools():Array<Bool> {
		return [true, false];
	}

	public static function title(?name:String):String {
		if (name == null)
			name = 'none';

		return name + name.length;
	}
}
