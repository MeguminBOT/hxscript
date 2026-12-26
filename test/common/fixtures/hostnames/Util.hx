package hostnames;

/** Statics for a script to import, call by a short name and use as extensions. */
class Util {
	public static function hi():String {
		return 'host-util';
	}

	public static function shout(s:String):String {
		return s.toUpperCase() + '!';
	}

	public static function refuse(s:String):String {
		throw 'refused ' + s;
	}
}
