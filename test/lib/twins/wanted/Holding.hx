package twins.wanted;

/** Has a place of every kind for an enum this module does not import. */
class Holding {
	public static var held:haxe.ds.Option<Float>;
	public static var begun:haxe.ds.Option<Float> = Some(3.5);

	public var own:haxe.ds.Option<Float>;
	public var first:haxe.ds.Option<Float> = None;

	public function new(?o:haxe.ds.Option<Float>) own = o;

	public static function shown(o:haxe.ds.Option<Float>):String return '' + o;

	public static function shownBeside(i:Int, o:haxe.ds.Option<Float>):String return i + '' + o;

	public static function withDefault(?o:haxe.ds.Option<Float>):String {
		o = o ?? Some(2.5);
		return '' + o;
	}

	public static function gives():haxe.ds.Option<Float> return Some(1.5);
}
