package twins.given;

/** A structure with an optional field where one that has the field is wanted. */
class Structures {
	static var far:Far = {x: 1};
	static var farther:Far = {x: 1, y: 2};
	static var kept:Near = far;
	static var made:Near = back();
	static var held:Array<Near> = [far, farther];

	static function take(o:{x:Int, y:Null<Int>}):String return o.x + "," + o.y;
	static function near(o:Near):String return o.x + "," + o.y;
	static function back():Near return far;

	public static function locals():Void {
		Say.that({ var o:{x:Int, ?y:Int} = {x: 1}; var p:{x:Int, y:Null<Int>} = o; p.y; });
		Say.that({ var p:Near = far; p.y; });
		Say.that({ var p:Near = farther; p.y; });
		Say.that({ var p:Near; p = far; p.y; });
		Say.that({ var o:{at:Near} = {at: far}; o.at.y; });
		Say.that({ var o:{at:Near} = {at: farther}; o.at.y; });
		Say.that({ var list:Array<Near> = [far, farther]; [for (o in list) o.y]; });
		Say.that({ var map:Map<String, Near> = ["a" => far, "b" => farther]; [map["a"].y, map["b"].y]; });
	}

	public static function functions():Void {
		Say.that(take(far));
		Say.that(take(farther));
		Say.that(near(far));
		Say.that(near(farther));
		Say.that(back().y);
		Say.that(kept.x + "," + kept.y);
		Say.that(made.x + "," + made.y);
		Say.that([for (o in held) o.x + "," + o.y]);
		Say.that({ var f = function(o:Near):Null<Int> return o.y; f(far); });
		Say.that({ var f:Near->Null<Int> = o -> o.y; f(farther); });
	}

	public static function fields():Void {
		var m = new Holding(far);
		Say.that(m.own.x + "," + m.own.y);
		Say.that(m.more.x + "," + m.more.y);
		Say.that(m.given.x + "," + m.given.y);
	}

	public static function written():Void {
		Say.that({ var p:Near = far; p.y = 5; var was = far.y; far.y = null; was; });
		Say.that({ var p:Near = {x: 1, y: null}; var o:Far = p; o.y; });
		Say.that({ var o:Far = {x: 1}; o.y = 4; near(o); });
	}
}

class Holding {
	static var seen:Far = {x: 3};

	public var own:Near = seen;
	public var more:Near = Holding.seen;
	public var given:Near;

	public function new(o:Far) given = o;
}

typedef Far = {x:Int, ?y:Int}
typedef Near = {x:Int, y:Null<Int>}
