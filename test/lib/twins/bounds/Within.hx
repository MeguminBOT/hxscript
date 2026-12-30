package twins.bounds;

import twins.bounds.Shelves;

/** What is done with values of a type parameter that has a bound, whose members are those of the bound. */
class Within {
	static function filled<B:Shelf>(b:B):B {
		b.put(5);
		b.put("x", 2);
		return b;
	}

	static function read<B:Shelf>(b:B):String return b.first().show() + b.last.show() + b.count + b.tag.show() + b.marks[1].size;

	static function changed<B:Shelf>(b:B):String {
		b.last = 3;
		b.tag = "new";
		b.tag += 4;
		b.marks[0] = 9;
		b.marks.push("pushed");
		return [for (m in b.marks) m.show()].join("") + b.tag.show();
	}

	static function reckoned<B:Shelf>(b:B):Array<Float> {
		b.scale = 3;
		var by:Float = b.tag;
		return [b.scaled(2), b.scale / 2, by, b.scaled(b.tag)];
	}

	public static function byClass():Void {
		var s = filled(new Shelf());
		Say.that(s.marks.length);
		Say.that(read(s));
		Say.that(changed(s));
		Say.that(reckoned(s));
	}

	public static function byAnotherClass():Void {
		var w = filled(new Wide());
		Say.that(w.marks.length);
		Say.that(w.wide.show());
		Say.that(read(w));
		Say.that(changed(w));
	}

	static function told<I:IShown>(i:I):String {
		i.tag = 6;
		return i.shown(1) + i.shown("a", 2) + i.tag.show();
	}

	static function both<I:IShown & INamed>(i:I):String return i.shown(i.named()) + i.named(3).show() + i.tag.size;

	public static function byInterface():Void {
		Say.that(told(new Shelf()));
		Say.that(both(new Shelf()));
	}

	static function ofStructure<S:{var mark:Mark; var n:Float;}>(s:S):String {
		var before = s.mark.show();
		s.mark = 5;
		s.n = 7;
		return before + s.mark.show() + s.n / 2;
	}

	public static function byStructure():Void {
		var s = {mark: ("a" : Mark), n: 1.5, more: 2};
		Say.that(ofStructure(s));
		Say.that(s.mark.show() + s.n + s.more);
	}

	static function ofList<A:Array<Mark>>(a:A):String {
		a.push(5);
		a[0] = "first";
		return [for (m in a) m.show()].join("") + a[1].size;
	}

	public static function byList():Void {
		var list:Array<Mark> = [1, "b"];
		Say.that(ofList(list));
		Say.that(list[2].show());
	}

	static function ofBox<T, B:Box<T>>(b:B, v:T):T return b.set(v).get();

	static function markOf<B:Box<Mark>>(b:B):String return b.set(4).value.show() + b.get().size;

	public static function byGeneric():Void {
		Say.that(ofBox(new Box<Mark>("a"), 5).show());
		Say.that(ofBox(new Box(1), 2));
		Say.that(markOf(new Box<Mark>("a")));
	}

	static function ofAlias<B:Shelfish>(b:B):String return b.put(5).put("c").last.show() + b.named(2).show();

	public static function byAlias():Void {
		Say.that(ofAlias(new Shelf()));
		Say.that(ofAlias(new Wide()));
	}

	public static function inAClass():Void {
		var k = new Keeper(new Shelf());
		Say.that(k.fill());
		Say.that(k.told());
		Say.that(k.same().first().show());
		var w = new Keeper(new Wide());
		Say.that(w.fill());
		Say.that(w.same().wide.show());
	}

	static function sum<N:Float>(a:N, b:N):Float return a + b * 2;

	static function whole<N:Int>(a:N, b:N):Int return (a << 1) + b;

	static function text<S:String>(s:S):String return s.toUpperCase() + s.length + s.charAt(1) + s;

	public static function byNumbersAndTexts():Void {
		Say.that([sum(1, 2), sum(1.5, 2)]);
		Say.that(whole(3, 4));
		Say.that(text("abc"));
	}

	static function nameOf<E:EnumValue>(e:E):String return e.getName() + e.getIndex() + e.getParameters();

	public static function byEnum():Void {
		Say.that([nameOf(Left), nameOf(Right(2))]);
	}

	static function handed<B:Shelf>(b:B):String {
		var seen:Array<String> = [];
		b.each(m -> seen.push(m.show()));
		var put = b.put;
		put("held", 3);
		return seen.join("") + b.marks.length + b.all(1, "b", 3);
	}

	public static function functions():Void {
		Say.that(handed(filled(new Shelf())));
	}

	static function isNone<B:Shelf>(b:B):Bool return b.isNone();

	static function stateOf<B:Shelf>(b:B):String return b.state.show();

	static function orOther<B:Shelf>(b:Null<B>, other:B):B return b == null ? other : b;

	public static function absent():Void {
		Say.that([isNone((null : Shelf)), isNone(new Shelf())]);
		Say.that([stateOf((null : Shelf)), stateOf(new Shelf())]);
		Say.that(orOther(null, new Shelf()).tag.show());
		Say.that(orOther(new Wide(), new Wide()).wide.show());
	}

	static function within<B:Shelf>(list:Array<B>):String {
		var out = "";
		for (b in list)
			out += b.put(2).first().show() + b.last.size;
		list[0].tag = 1;
		return out + list[0].tag.show() + list.map(b -> b.tag.show()).join("");
	}

	public static function inLists():Void {
		Say.that(within([new Shelf(), new Shelf()]));
	}

	static function most<T:IOrdered<T>>(list:Array<T>):T {
		var best = list[0];
		for (one in list)
			best = best.better(one);
		return best;
	}

	static function isSorted<T:IOrdered<T>>(list:Array<T>):Bool {
		for (i in 1...list.length)
			if (list[i].before(list[i - 1]))
				return false;
		return true;
	}

	static function lengthOf<T:Link<T>>(l:T):Int {
		var n = 0;
		while (l != null) {
			l.mark = 3;
			l = l.next;
			n++;
		}
		return n;
	}

	public static function byItself():Void {
		var list = [new Num(3), new Num(8), new Num(5)];
		Say.that(most(list).n.show());
		Say.that([isSorted(list), isSorted([new Num(1), new Num(2)])]);
		var ring = new Ring();
		Say.that(ring.then(new Ring()).then(new Ring()).own.show());
		Say.that(ring.marks());
		Say.that(lengthOf(ring));
		Say.that(ring.marks() + ring.next.next.own.size);
	}

	static function between<A:Shelf, B:A>(a:A, b:B):String {
		a.put(1);
		b.put(2);
		return a.first().show() + b.first().show() + b.last.size;
	}

	static function handedOn<B:Shelf>(b:B):String return read(filled(b)) + told(b) + heldIn({shelf: b});

	static function heldIn<B:Shelf>(o:{shelf:B}):String return o.shelf.put(6).last.show() + o.shelf.tag.show();

	public static function betweenEachOther():Void {
		Say.that(between(new Shelf(), new Shelf()));
		Say.that(handedOn(new Shelf()));
		Say.that(handedOn(new Wide()));
	}

	static function closures<B:Shelf>(b:B):Array<String> {
		var show = (m:B) -> m.put(4).last.show();
		var ask = () -> b.tag.show();
		function count(by:Mark):Int {
			b.last = by;
			return b.count;
		}
		return [show(b), ask(), Std.string(count(5)), b.last.show()];
	}

	public static function inClosures():Void {
		Say.that(closures(new Shelf()));
	}
}
