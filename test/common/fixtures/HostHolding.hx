/** A base with a type parameter, whose own code hands its methods values of that type, as a group of sprites does. */
class HostHolding<T> {
	public var members:Array<T> = [];

	/** What ran, in order. */
	public var trail:Array<String> = [];

	public function new() {}

	public function add(v:T):T {
		members.push(v);
		added(v, members.length - 1);
		return v;
	}

	/** Called with each new member. */
	public function added(v:T, at:Int):Void {
		trail.push('host$at');
	}

	/** Picks one of two. */
	public function better(a:T, b:T):T {
		return a;
	}

	/** Answers the one `better` picks of all. */
	public function best():T {
		var out:T = members[0];
		for (member in members)
			out = better(out, member);
		return out;
	}
}
