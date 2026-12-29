package hostaim;

@:build(hxscript.macro.Abstract.build())
enum abstract Axes(Int) {
	var None = 0;
	var Flat = 1;
	var Upright = 2;
	var Both = 3;

	public var isFlat(get, never):Bool;

	function get_isFlat():Bool {
		return this & 1 == 1;
	}
}
