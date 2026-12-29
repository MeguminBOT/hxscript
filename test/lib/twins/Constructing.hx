package twins;

/** How objects are made: constructors that take any number of values, are taken as values, or run one nobody asked for. */
class Constructing {
	public static function anyNumber():Void {
		Say.that(new Bundle('a').told());
		Say.that(new Bundle('a', 1).told());
		Say.that(new Bundle('a', 1, 2, 3).told());
		Say.that(new Bundle('a', ...[4, 5]).told());
		Say.that(new Bundle('a', ...[]).told());
		var more = [6, 7, 8];
		Say.that(new Bundle('b', ...more).told());
	}

	public static function anyNumberAbove():Void {
		Say.that(new Parcel(2).told());
		Say.that(new Crate('c', 9, 10).told());
		Say.that(new Handed(1, 2).told());
	}

	public static function anyNumberByReflection():Void {
		Say.that(Type.createInstance(Parcel, [3]).told());
	}

	public static function asValues():Void {
		var make = Lone.new;
		Say.that(make(3).told());
		Say.that([1, 2, 3].map(Lone.new).map(one -> one.told()));
		var twice = (maker:Int->Lone, v:Int) -> maker(v).told() + maker(v + 1).told();
		Say.that(twice(Lone.new, 5));
		var bound = Lone.new.bind(7);
		Say.that(bound().told());
		var dress:Int->Dress = Dress.new;
		Say.that(dress(4).told());
	}

	public static function nobodyAskedFor():Void {
		Say.that(new Upper().told());
		Say.that(new Topmost().told());
		Say.that(new Between().told());
	}

	public static function firstValues():Void {
		Say.that(new Counted().told());
		Say.that(new Recounted(5).told());
		Say.that(new Recounted(6).told());
		Counted.made = 0;
	}

	public static function leftOut():Void {
		Say.that(new Choice().told());
		Say.that(new Choice(1).told());
		Say.that(new Choice('text').told());
		Say.that(new Choice(true).told());
		Say.that(new Choice(2, 'two').told());
		Say.that(new Choice(3, 'three', false).told());
	}
}

class Bundle {
	var name:String;
	var parts:Array<Int>;

	public function new(name:String, ...parts:Int) {
		this.name = name;
		this.parts = parts.toArray();
	}

	public function told():String
		return name + parts.join('+') + ':' + parts.length;
}

class Parcel extends Bundle {
	public function new(size:Int)
		super('parcel', size, size * 2);
}

class Crate extends Bundle {}

class Handed extends Bundle {
	public function new(...all:Int)
		super('handed', ...all);
}

class Lone {
	var v:Int;

	public function new(v:Int)
		this.v = v;

	public function told():String
		return 'lone ' + v;
}

abstract Dress(Int) {
	public function new(v:Int)
		this = v * 2;

	public function told():String
		return 'dress ' + this;
}

class Lower {
	public var steps:Array<String> = ['lower'];
}

class Upper extends Lower {
	public function new()
		steps.push('upper');

	public function told():String
		return steps.join(' ');
}

class Middle extends Lower {
	public var more:Int = 4;
}

class Topmost extends Middle {
	var own:Int = 3;

	public function new() {
		steps.push('topmost');
		own += more;
	}

	public function told():String
		return steps.join(' ') + own;
}

class Between extends Middle {
	public function new() {}

	public function told():String
		return steps.join(' ') + more;
}

class Counted {
	public static var made:Int = 0;

	public var at:Int = ++made;
	public var twice:Int = made * 2;

	public function new()
		twice += at;

	public function told():String
		return at + '/' + twice;
}

class Recounted extends Counted {
	var given:Int;

	public function new(given:Int) {
		this.given = given;
		super();
		twice += given;
	}
}

class Choice {
	var text:String;

	public function new(?at:Int, ?name:String, ?isSo:Bool)
		text = at + ',' + name + ',' + isSo;

	public function told():String
		return text;
}
