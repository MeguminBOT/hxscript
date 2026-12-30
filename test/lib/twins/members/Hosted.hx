package twins.members;

import HostPitched;

/** Members of a host class that are of an abstract, named bare in a class over it, through `this`, and from outside. */
class Hosted {
	public static function bare():Void {
		var one:Pitching = new Pitching();
		Say.that(one.readBare());
		Say.that(one.writtenBare());
		Say.that(one.steppedBare());
		Say.that(one.listedBare());
		Say.that(one.calledBare());
		Say.that(one.heldBare());
		Say.that(one.emptyBare());
	}

	public static function throughThis():Void {
		var one:Pitching = new Pitching();
		Say.that(one.readThis());
		Say.that(one.writtenThis());
		Say.that(one.steppedThis());
		Say.that(one.listedThis());
		Say.that(one.calledThis());
		Say.that(one.emptyThis());
	}

	public static function outside():Void {
		var one:Pitching = new Pitching();
		Say.that(one.pitch.said() + one.pitch.high + (one.pitch + 1).said());
		one.pitch = 9;
		one.tuned = 6;
		one.pitch += 2;
		Say.that(one.pitch.said() + one.tuned.said() + one.seen + one.worked.said());
		one.pitch.high = 80;
		Say.that(one.pitch.said());
		Say.that(one.row[0].said() + (one.row[1] + 1).said() + one.named["a"].high);
		Say.that(one.higher(3).said() + one.tune(one.pitch) + one.tune(3));
		Say.that(one.perhaps == null);
		one.perhaps = 3;
		Say.that(one.perhaps.said());
	}

	public static function parameters():Void {
		var one:PitchingFor = new PitchingFor();
		Say.that(one.bareBag());
		Say.that(one.thisBag());
		one.bag.put(new HostItem(3));
		Say.that(one.bag.put(new HostItem(4)) + " " + one.packed().put(new HostItem(5)) + " " + one.bags[0].put(new HostItem(6)));
		var other:PitchingOf<Int> = new PitchingOf<Int>(3);
		Say.that(other.filled(4) + other.filled(5));
		other.bag.put(6);
		Say.that(other.bag.all() + other.packed().all() + other.bags[0].all());
		var plain:HostPitchedFor<String> = new HostPitchedFor<String>("s");
		plain.bag.put("x");
		plain.packed().put("y");
		plain.bags[0].put("z");
		Say.that(plain.bag.all() + plain.bags[0].all());
	}

	public static function statics():Void {
		var before:HostPitch = HostPitched.base;
		Say.that(HostPitched.base.said() + (HostPitched.base + 1).said());
		HostPitched.base += 3;
		Say.that(HostPitched.base.said());
		HostPitched.base.high = 20;
		Say.that(HostPitched.base.said());
		HostPitched.base = before;
	}
}

class Pitching extends HostPitched {
	public function readBare():String {
		var p = pitch;
		return pitch.said() + pitch.high + (pitch + 1).said() + p.said() + (p + 2).said() + (pitch < 5) + (pitch < worked) + worked.said();
	}

	public function readThis():String {
		var p = this.pitch;
		return this.pitch.said() + this.pitch.high + (this.pitch + 1).said() + p.said() + (p + 2).said() + (this.pitch < 5) + (this.pitch < this.worked)
			+ this.worked.said();
	}

	public function writtenBare():String {
		pitch = 9;
		var out:String = pitch.said();
		tuned = 6;
		out += tuned.said() + tuned.high;
		pitch += 2;
		tuned += 1;
		out += pitch.said() + tuned.said();
		pitch.high = 50;
		tuned.high = 70;
		return out + pitch.said() + tuned.said() + seen;
	}

	public function writtenThis():String {
		this.pitch = 9;
		var out:String = this.pitch.said();
		this.tuned = 6;
		out += this.tuned.said() + this.tuned.high;
		this.pitch += 2;
		this.tuned += 1;
		out += this.pitch.said() + this.tuned.said();
		this.pitch.high = 50;
		this.tuned.high = 70;
		return out + this.pitch.said() + this.tuned.said() + this.seen;
	}

	public function steppedBare():String {
		pitch = 3;
		pitch = pitch + 1 + 1;
		pitch.high += 20;
		return pitch.said() + '$pitch' + (pitch.high - 1);
	}

	public function steppedThis():String {
		this.pitch = 3;
		this.pitch = this.pitch + 1 + 1;
		this.pitch.high += 20;
		return this.pitch.said() + '${this.pitch}' + (this.pitch.high - 1);
	}

	public function listedBare():String {
		row.push(8);
		row[0] += 1;
		var out:String = [for (one in row) one.said()].join(" ");
		named["b"] = 6;
		return out + (row[1] + 1).said() + row.map(one -> one.high).join(" ") + named["a"].said() + named.get("b").high;
	}

	public function listedThis():String {
		this.row.push(8);
		this.row[0] += 1;
		var out:String = [for (one in this.row) one.said()].join(" ");
		this.named["b"] = 6;
		return out + (this.row[1] + 1).said() + this.row.map(one -> one.high).join(" ") + this.named["a"].said() + this.named.get("b").high;
	}

	public function calledBare():String {
		return higher(2).said() + tune(pitch) + tune(2) + (higher(1) + 1).said();
	}

	public function calledThis():String {
		return this.higher(2).said() + this.tune(this.pitch) + this.tune(2) + (this.higher(1) + 1).said();
	}

	public function heldBare():String {
		var said:() -> String = () -> pitch.said() + (pitch + 1).said();
		function changed():String {
			pitch += 1;
			return pitch.said();
		}
		return said() + changed() + said();
	}

	public function emptyBare():String {
		var out:String = perhaps == null ? "none" : perhaps.said();
		perhaps = 4;
		out += perhaps.said() + (perhaps + 1).said();
		perhaps = null;
		return out + (perhaps ?? new HostPitch(1)).said();
	}

	public function emptyThis():String {
		var out:String = this.perhaps == null ? "none" : this.perhaps.said();
		this.perhaps = 4;
		out += this.perhaps.said() + (this.perhaps + 1).said();
		this.perhaps = null;
		return out + (this.perhaps ?? new HostPitch(1)).said();
	}
}

class PitchingFor extends HostPitchedFor<HostItem> {
	public function new() {
		super(new HostItem(2));
	}

	public function bareBag():String {
		return bag.put(held) + " " + packed().put(new HostItem(3)) + " " + bags[0].put(held) + " " + held.twice();
	}

	public function thisBag():String {
		return this.bag.put(this.held) + " " + this.packed().put(new HostItem(3)) + " " + this.bags[0].put(this.held) + " " + this.held.twice();
	}
}

class PitchingOf<K> extends HostPitchedFor<K> {
	public function filled(one:K):String {
		bag.put(one);
		this.bag.put(held);
		bags[0].put(one);
		return bag.all() + ";";
	}
}
