package twins.wanted;

enum Shade {
	Dark;
	Grey(by:Float);
}

enum abstract Level(Int) {
	var Low = 1;
	var High = 2;
}

class Paint {
	public static function name(s:Shade):String return '' + s;

	public static function level(l:Level):String return 'level ' + l;

	public static function highest():Level return High;
}
