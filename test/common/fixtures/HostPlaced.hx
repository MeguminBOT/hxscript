/** A host class whose constructor and methods take arguments a call may leave out in the middle, or the position of the call. */
class HostPlaced {
	public var made:String;

	public function new(name:String, ?size:Int, ?tag:String, ?pos:haxe.PosInfos) {
		made = '$name:$size:$tag:' + (pos == null ? 'nowhere' : pos.methodName);
	}

	public function place(name:String, ?size:Int, ?loud:Bool, ?tag:String):String {
		return '$name:$size:$loud:$tag';
	}

	public function here(?size:Int, ?pos:haxe.PosInfos):String {
		return size + (pos == null ? 'nowhere' : pos.methodName);
	}

	public static function spread(a:Int = 1, b:String = 'b', c:Bool = false, ?item:HostItem):String {
		return a + b + c + (item == null ? '' : 'item' + item.n);
	}

	public static function where(?pos:haxe.PosInfos):String {
		return pos == null ? 'nowhere' : pos.className + '.' + pos.methodName + ':' + (pos.lineNumber > 0);
	}

	public static function tagged(text:String, ?times:Int, ?tag:String):String {
		return '$text$times$tag';
	}
}
