/** Static properties of every kind and type, whose accessors do more than store. */
class HostAccessors {
	public static var answer(get, never):Int;
	public static var scaled(get, set):Int;
	public static var plain:Int = 5;
	public static var flag(get, set):Bool;
	public static var ratio(get, never):Float;
	public static var label(get, set):String;
	public static var list(get, never):Array<Int>;
	public static var objs(get, never):Array<HostItem>;
	public static var obj(get, never):HostItem;
	public static var fn(get, never):Int->Int;
	public static var nothing(get, never):Null<Int>;

	/** Has storage and both accessors. */
	@:isVar public static var stored(get, set):Int = 3;

	public static var ro(default, null):Int = 11;
	public static var setOnly(default, set):Int = 1;
	public static var dyn(get, set):Dynamic;

	static var realScaled:Int = 0;
	static var realFlag:Bool = true;
	static var realLabel:String = 'lab';
	static var realList:Array<Int> = [1, 2, 3];
	static var realObjs:Array<HostItem> = [new HostItem(1), new HostItem(2)];
	static var realObj:HostItem = new HostItem(7);
	static var realDyn:Dynamic = null;

	/** Puts every property back to what a case expects to find. */
	public static function reset():Void {
		plain = 5;
		realScaled = 0;
		realFlag = true;
		realLabel = 'lab';
		realList = [1, 2, 3];
		realObjs = [new HostItem(1), new HostItem(2)];
		realObj = new HostItem(7);
		realDyn = null;
		@:bypassAccessor stored = 3;
		@:bypassAccessor setOnly = 1;
	}

	static function get_answer():Int {
		return 42;
	}

	static function get_scaled():Int {
		return realScaled;
	}

	static function set_scaled(v:Int):Int {
		realScaled = v * 2;
		return realScaled;
	}

	static function get_flag():Bool {
		return realFlag;
	}

	static function set_flag(v:Bool):Bool {
		realFlag = v;
		return v;
	}

	static function get_ratio():Float {
		return 2.5;
	}

	static function get_label():String {
		return realLabel;
	}

	static function set_label(v:String):String {
		realLabel = v + '!';
		return realLabel;
	}

	static function get_list():Array<Int> {
		return realList;
	}

	static function get_objs():Array<HostItem> {
		return realObjs;
	}

	static function get_obj():HostItem {
		return realObj;
	}

	static function get_fn():Int->Int {
		return function(n:Int):Int return n + 1;
	}

	static function get_nothing():Null<Int> {
		return null;
	}

	static function get_stored():Int {
		return stored + 100;
	}

	static function set_stored(v:Int):Int {
		stored = v * 10;
		return stored;
	}

	static function set_setOnly(v:Int):Int {
		setOnly = v * 3;
		return setOnly;
	}

	static function get_dyn():Dynamic {
		return realDyn;
	}

	static function set_dyn(v:Dynamic):Dynamic {
		realDyn = v;
		return v;
	}

	/** Named like a getter, without a property. */
	public static function get_loose():Int {
		return 77;
	}

	public static function isOn():Bool {
		return realFlag;
	}
}
