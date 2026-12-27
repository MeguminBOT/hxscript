package twins;

using Lambda;

/** Values of an abstract and of an enum abstract in the places where nobody writes their type. */
@:hosted
class AbstractPlaces {
	static function pass(v)
		return v;

	static function passMark(v)
		return v;

	static function giveRank()
		return Rank.High;

	static function giveMark()
		return new Mark(3);

	static function generic<T>(v:T):T
		return v;

	static function pick<T>(list:Array<T>, at:Int):T
		return list[at];

	static var rank = Rank.High;

	static var mark = new Mark(4);

	public static function throughFunctions():Void {
		Say.that(pass(Rank.High).label());
		Say.that(passMark(new Mark(2)).label());
		Say.that(giveRank().label());
		Say.that(giveMark().label());
		Say.that(generic(Rank.Low).label());
		Say.that(generic(new Mark(5)).label());
		Say.that(pick([Rank.Low, Rank.High], 1).label());
		var local = function() return Rank.High;
		Say.that(local().label());
		var arrow = () -> new Mark(6);
		Say.that(arrow().label());
		var given = (v:Rank) -> v;
		Say.that(given(Rank.Low).label());
		var bound = given.bind(Rank.High);
		Say.that(bound().label());
		var method = new Mark(7).label;
		Say.that(method());
	}

	public static function inVariables():Void {
		var a = Rank.High;
		Say.that(a.label());
		a = Rank.Low;
		Say.that(a.label());
		var b = null;
		b = Rank.High;
		Say.that(b.label());
		var c = new Mark(1);
		c = new Mark(2);
		Say.that(c.label());
		Say.that(rank.label());
		rank = Rank.Low;
		Say.that(rank.label());
		rank = Rank.High;
		Say.that(mark.label());
		mark = new Mark(8);
		Say.that(mark.label());
		mark = new Mark(4);
		final d = Rank.High;
		var e = d;
		Say.that(e.label());
		var holder = new PlaceHolder();
		Say.that(holder.rank.label());
		Say.that(holder.mark.label());
		holder.rank = Rank.Low;
		holder.mark = new Mark(9);
		Say.that(holder.rank.label());
		Say.that(holder.mark.label());
		Say.that(holder.better().label());
	}

	public static function inLists():Void {
		var list = [Rank.Low, Rank.High];
		Say.that(list[1].label());
		list[0] = Rank.High;
		Say.that(list[0].label());
		list.push(Rank.Low);
		Say.that(list[2].label());
		for (r in list)
			Say.that(r.label());
		Say.that(list.pop().label());
		Say.that(list.map(r -> r.label()));
		Say.that(list.map(r -> Rank.Low)[1].label());
		Say.that(list.filter(r -> r == Rank.High).length);
		var marks = [new Mark(1)];
		marks.push(new Mark(2));
		marks.unshift(new Mark(3));
		Say.that(marks[0].label());
		Say.that(marks[2].label());
		Say.that(marks.map(m -> m.label()).join(' '));
		Say.that(marks.fold((m, sum) -> sum + m.size(), 0));
		var nested = [[Rank.Low], [Rank.High]];
		Say.that(nested[1][0].label());
		var made = [for (i in 0...3) new Mark(i)];
		Say.that(made[2].label());
		var both = list.concat([Rank.Low]);
		Say.that(both[both.length - 1].label());
		Say.that(list.copy()[0].label());
		Say.that([Rank.Low, Rank.High].indexOf(Rank.High));
	}

	public static function inMapsAndStructures():Void {
		var map = ['a' => Rank.High];
		Say.that(map['a'].label());
		map['b'] = Rank.Low;
		Say.that(map['b'].label());
		map.set('c', Rank.High);
		Say.that(map.get('c').label());
		for (key => r in ['only' => Rank.High])
			Say.that(key + r.label());
		var keyed = [Rank.High => 'high', Rank.Low => 'low'];
		Say.that(keyed[Rank.High] + keyed[Rank.Low]);
		var o = {rank: Rank.High, mark: new Mark(3), more: {rank: Rank.Low}};
		Say.that(o.rank.label());
		Say.that(o.mark.label());
		Say.that(o.more.rank.label());
		o.rank = Rank.Low;
		o.mark = new Mark(4);
		Say.that(o.rank.label());
		Say.that(o.mark.label());
		var list = [{rank: Rank.High}];
		Say.that(list[0].rank.label());
	}

	public static function fromExpressions():Void {
		var yes = Say != null;
		var a = yes ? Rank.High : Rank.Low;
		Say.that(a.label());
		var b = if (yes) new Mark(1) else new Mark(2);
		Say.that(b.label());
		var c = switch (a) {
			case High: Rank.Low;
			case _: Rank.High;
		};
		Say.that(c.label());
		var d = try Rank.High catch (e:Dynamic) Rank.Low;
		Say.that(d.label());
		var e = {
			var inner = new Mark(5);
			inner;
		};
		Say.that(e.label());
		var none:Null<Rank> = null;
		var f = none ?? Rank.High;
		Say.that(f.label());
		var g = (Rank.High);
		Say.that(g.label());
		var h = a = Rank.Low;
		Say.that(h.label());
		Say.that((yes ? Rank.High : Rank.Low).label());
	}

	public static function inEnumsAndTypes():Void {
		var held = Ranked(Rank.High, new Mark(2));
		switch (held) {
			case Ranked(r, m):
				Say.that(r.label());
				Say.that(m.label());
			case Unranked:
				Say.that('none');
		}
		var box = new PlaceBox(Rank.High);
		Say.that(box.held.label());
		Say.that(box.get().label());
		var other = new PlaceBox(new Mark(6));
		Say.that(other.get().label());
		Say.that(other.with(m -> m.label()));
	}

	public static function asPlainValues():Void {
		var d:Dynamic = Rank.High;
		Say.that(d);
		d = new Mark(3);
		Say.that(d);
		Say.that(Std.string(Rank.High));
		Say.that('${Rank.High}');
		Say.that('' + new Mark(3));
		var list:Array<Dynamic> = [Rank.High, new Mark(4)];
		Say.that(list);
		Say.that({rank: Rank.High});
		Say.that(haxe.Json.stringify({rank: Rank.High}));
		Say.that(haxe.Json.stringify({list: [Rank.Low]}));
		Say.that(Std.isOfType(d, Int));
		Say.that(Rank.High == Rank.Low);
		Say.that(Rank.High == cast 10);
		Say.that((Rank.High : Int) + 1);
		Say.that(Math.max(Rank.High, 3));
		Say.that(Std.int(Rank.High / 4));
		Say.that([10, 20].indexOf(Rank.High));
		Say.that([1, 2, 3][(cast Rank.Low : Int)]);
	}

	public static function changing():Void {
		var a = new Mark(1);
		a.grow();
		Say.that(a.label());
		var list = [new Mark(1)];
		list[0].grow();
		Say.that(list[0].label());
		var o = {mark: new Mark(1)};
		o.mark.grow();
		Say.that(o.mark.label());
		var holder = new PlaceHolder();
		holder.mark.grow();
		Say.that(holder.mark.label());
		mark.grow();
		Say.that(mark.label());
		mark = new Mark(4);
		var b = a;
		b.grow();
		Say.that(a.label() + b.label());
	}
}

enum abstract Rank(Int) to Int {
	var Low = 0;
	var High = 10;

	public function label():String
		return 'rank$this';
}

abstract Mark(Int) {
	public function new(v:Int)
		this = v;

	public function label():String
		return 'mark$this';

	public function size():Int
		return this;

	public inline function grow():Void
		this = this + 1;
}

enum PlaceRanked {
	Ranked(rank:Rank, mark:Mark);
	Unranked;
}

class PlaceHolder {
	public var rank = Rank.High;

	public var mark = new Mark(5);

	public function new() {}

	public function better()
		return rank == Rank.High ? Rank.Low : Rank.High;
}

class PlaceBox<T> {
	public var held:T;

	public function new(held:T)
		this.held = held;

	public function get():T
		return held;

	public function with<R>(f:T->R):R
		return f(held);
}
