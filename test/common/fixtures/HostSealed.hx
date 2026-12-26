/** A base whose constructor takes arguments, calls a method a script overrides, and cannot be rebuilt: it makes something private. */
class HostSealed {
	public var name:String;
	public var size:Int;

	/** What ran, in order. */
	public var trail:Array<String> = [];

	var own:Seal;

	public function new(name:String, ?first:HostItem, size:Int = 7) {
		own = new Seal(name);
		this.name = own.text;
		this.size = first == null ? size : size + first.n;
		trail.push('host');
		ready();
	}

	public function ready():Void {
		trail.push('host-ready');
	}
}

private class Seal {
	public var text:String;

	public function new(text:String) {
		this.text = text;
	}
}
