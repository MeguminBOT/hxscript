/** A base for scripts to extend that has a text of its own, which the host asks for. */
class HostTold {
	public var name:String;

	public function new(name:String) {
		this.name = name;
	}

	public function toString():String {
		return 'told ' + name;
	}

	/** Answers its text, asked for in each way Haxe has. */
	public function tell():String {
		return this + ',' + Std.string(this) + ',' + toString();
	}
}
