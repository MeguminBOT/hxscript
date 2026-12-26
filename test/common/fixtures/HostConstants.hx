/** A host class with inline constants of every type beside ordinary statics. */
class HostConstants {
	public static inline var U:Int = 85;
	public static inline var NAME:String = 'keys';
	public static inline final MAX:Float = 1.5;
	public static inline var ON:Bool = true;
	public static final FIN:Int = 6;
	public static var plain:Int = 7;
	public static var empty:String = null;

	public static inline function twice(n:Int):Int {
		return n * 2;
	}
}
