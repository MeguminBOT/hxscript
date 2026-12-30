package twins.lent;

import HostLending;

/** Hands classes on to the host that it knows only by what it is given. */
class Lenders {
	public static function made(type:Class<HostBase>):HostBase {
		return HostLending.made(type, []);
	}

	public static function straight(type:Class<HostBase>):HostBase {
		return Type.createInstance(type, []);
	}

	public static function kept(type:Class<HostBase>):HostLending {
		var one:HostLending = new HostLending();
		one.type = type;
		return one;
	}

	public static function isOf(o:Dynamic, type:Class<Dynamic>):Bool {
		return HostLending.isOf(o, type) && Std.isOfType(o, type);
	}

	public static function named(type:Class<Dynamic>):String {
		return Type.getClassName(type) + " " + HostLending.line(type);
	}

	public static function same<T>(type:Class<T>):Class<T> {
		return HostLending.same(type);
	}

	public static function isSame(a:Class<Dynamic>, b:Class<Dynamic>):Bool {
		return a == b;
	}

	public static function all(types:Array<Class<HostBase>>):Array<HostBase> {
		return [for (type in types) HostLending.made(type, [])];
	}

	public static function pooled(type:Class<HostBase>):HostBase {
		var pool:HostPool<HostBase> = new HostPool<HostBase>();
		return pool.take(type);
	}
}
