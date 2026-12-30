package hxscript.compile;

/** What gives one static its first value in compiled form. */
@:structInit
class Step {
	/** What a step is called that lets a static go on with what it held before, behind the name of the static. */
	public static inline var KEPT:String = '@kept';

	/** The step of `static function __init__`. */
	public static inline var START:String = 'start@ed';

	/** What the class is called in the bytecode. */
	public var path:String;

	/** The name of the static. */
	public var name:String;

	/** Works the value out and stores it. */
	public var run:Void->Void;
}
