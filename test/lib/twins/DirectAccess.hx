package twins;

/** Which access `@:bypassAccessor` is about: one for each time it is written, in the order the accesses are made. */
class DirectAccess {
	public static function reading():Void {
		var item = new Direct();
		item.reads();
	}

	public static function writing():Void {
		var item = new Direct();
		item.writes();
	}

	public static function changing():Void {
		var item = new Direct();
		item.changes();
	}

	public static function fromOutside():Void {
		var item = new Direct();
		item.told();
		Say.that(@:bypassAccessor item.n);
		Say.that(item.told());
		@:bypassAccessor item.n = 9;
		Say.that(item.told());
		@:bypassAccessor item.n += item.n;
		Say.that(item.told());
		Say.that(@:bypassAccessor @:bypassAccessor item.c.n);
		Say.that(item.told());
		Say.that(@:bypassAccessor item.itself().n);
		Say.that(item.told());
		Say.that(@:bypassAccessor (item).n);
		Say.that(item.told());
	}

	public static function ofStatics():Void {
		Direct.told2();
		Say.that(@:bypassAccessor Direct.shared);
		Say.that(Direct.told2());
		Say.that(@:bypassAccessor Direct.one.n);
		Say.that(Direct.told2());
		@:bypassAccessor Direct.shared = 5;
		Say.that(Direct.told2());
		@:bypassAccessor Direct.shared++;
		Say.that(Direct.told2());
		Say.that(Direct.shared);
		@:bypassAccessor Direct.shared = 1;
	}
}

class Direct {
	static var log:Array<String> = [];

	@:isVar public var c(get, set):Direct;

	@:isVar public var n(get, set):Int = 5;

	@:isVar public static var shared(get, set):Int = 1;

	public static var one = new Direct();

	public function new() {
		@:bypassAccessor c = this;
	}

	function get_c():Direct {
		log.push('get_c');
		return c;
	}

	function set_c(v:Direct):Direct {
		log.push('set_c');
		return c = v;
	}

	function get_n():Int {
		log.push('get_n');
		return n;
	}

	function set_n(v:Int):Int {
		log.push('set_n');
		return n = v;
	}

	static function get_shared():Int {
		log.push('get_shared');
		return shared;
	}

	static function set_shared(v:Int):Int {
		log.push('set_shared');
		return shared = v;
	}

	public function itself():Direct
		return this;

	public static function told2():String {
		var text = log.join(' ');
		log = [];
		return text;
	}

	public function told():String
		return told2();

	public function reads():Void {
		told();
		Say.that(@:bypassAccessor c.n);
		Say.that(told());
		Say.that(@:bypassAccessor @:bypassAccessor c.n);
		Say.that(told());
		Say.that(@:bypassAccessor this.c.n);
		Say.that(told());
		Say.that(@:bypassAccessor (c).n);
		Say.that(told());
		Say.that(@:bypassAccessor (@:bypassAccessor c).n);
		Say.that(told());
		Say.that((@:bypassAccessor c) == this);
		Say.that(told());
		Say.that(@:bypassAccessor c.c.n);
		Say.that(told());
		Say.that(@:bypassAccessor n + n);
		Say.that(told());
		Say.that([@:bypassAccessor n, n].length);
		Say.that(told());
	}

	public function writes():Void {
		told();
		@:bypassAccessor c.n = 3;
		Say.that(told());
		@:bypassAccessor @:bypassAccessor c.n = 4;
		Say.that(told());
		@:bypassAccessor c.n = n + 1;
		Say.that(told());
		@:bypassAccessor n = n + n;
		Say.that(told());
		@:bypassAccessor this.n = c.n;
		Say.that(told());
		var held = this;
		@:bypassAccessor held.n = 12;
		Say.that(told());
		n = @:bypassAccessor n + 1;
		Say.that(told());
		Say.that(n);
	}

	public function changes():Void {
		told();
		@:bypassAccessor n += n;
		Say.that(told());
		@:bypassAccessor n++;
		Say.that(told());
		@:bypassAccessor @:bypassAccessor n++;
		Say.that(told());
		@:bypassAccessor c.n++;
		Say.that(told());
		@:bypassAccessor --this.n;
		Say.that(told());
		Say.that(@:bypassAccessor n++);
		Say.that(told());
		Say.that(n);
	}
}
