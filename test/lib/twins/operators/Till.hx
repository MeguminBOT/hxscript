package twins.operators;

/** A value of every kind. */
class Till {
	public var i:Int = 7;
	public var j:Int = -3;
	public var z:Int = 0;
	public var g:Int = 2147483647;
	public var f:Float = 2.5;
	public var w:Float = 4.0;
	public var n:Null<Int> = 4;
	public var m:Null<Float> = 1.5;
	public var s:String = "ab";
	public var q:String = null;
	public var b:Bool = true;
	public var d:Dynamic = 3;
	public var e:Dynamic = 1.5;
	public var h:Dynamic = "c";
	public var c:Kind = Two(1);
	public var l:Array<Int> = [1];
	public function new() {}
}
enum Kind { One; Two(n:Int); }
