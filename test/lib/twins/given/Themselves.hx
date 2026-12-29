package twins.given;

/** Structures that hold themselves and types that name themselves, given to places declared with their types. */
class Themselves {
	static var made:Int = 0;

	static function name(n:Node):String return n.name;

	static function wrapped(w:Wrap):String return w.tell();

	static function grow(depth:Int, up:Tree):Tree {
		var t:Tree = {name: "t" + made++, up: up};
		if (depth > 0) {
			t.left = grow(depth - 1, t);
			t.right = grow(depth - 1, t);
		}
		t.leaf = {v: made, of: t};
		return t;
	}

	static function count(t:Null<Tree>):Int return t == null ? 0 : 1 + count(t.left) + count(t.right);

	static function length<T>(c:Chain<T>):Int {
		return switch (c) {
			case Link(_, next): 1 + length(next);
			case End: 0;
		}
	}

	static function total(p:Part<Int>):Int {
		return switch (p) {
			case One(v): v;
			case Many(v, parts):
				for (part in parts)
					v += total(part);
				v;
		}
	}

	public static function rings():Void {
		var a:Node = {name: "a"};
		a.next = a;
		a.all = [a, a];
		var b:Node = a;
		var d:Dynamic = a;
		var c:Node = d;
		Say.that(name(a));
		Say.that(name(b));
		Say.that(name(c));
		Say.that(name({name: "c", next: a}));
		Say.that(name({name: "d", all: [a, b, {name: "e", next: c}]}));
		Say.that(a.next.next.all[1].next == a);
		var l:Array<Node> = [a, b];
		l.push(a);
		l.push({name: "f", next: a});
		Say.that([for (n in l) n.name + n.next.name]);
		var m:Map<String, Node> = ["g" => a];
		m["h"] = {name: "h", all: l};
		Say.that(m["h"].all[3].next.next.name);
	}

	public static function chains():Void {
		var first:Node = {name: "0"};
		var at = first;
		for (i in 1...300) {
			var n:Node = {name: "" + i};
			at.next = n;
			n.all = [at];
			at = n;
		}
		var n = 0;
		var one:Null<Node> = first;
		while (one != null) {
			n++;
			one = one.next;
		}
		Say.that(n);
		Say.that(at.all[0].name);
		Say.that(name(first));
		Say.that(wrapped(first));
	}

	public static function trees():Void {
		made = 0;
		var t = grow(4, null);
		Say.that(count(t));
		Say.that(t.left.right.up.name);
		Say.that(t.left.right.leaf.of.up.up == t);
		Say.that(t.leaf.v);
		var other:Tree = {name: "other", left: t, leaf: {v: 1, of: t}};
		Say.that(count(other));
		Say.that(other.leaf.of.left.up.name);
	}

	public static function wrapping():Void {
		var a:Node = {name: "a"};
		a.next = a;
		a.all = [a, a];
		var w:Wrap = a;
		Say.that(w.tell());
		Say.that(wrapped(a));
		Say.that(wrapped("b"));
		Say.that(wrapped({name: "c", next: a}));
		Say.that(wrapped({name: "d", all: [a, {name: "e"}]}));
		var n:Node = w;
		Say.that(n.next.name);
		var l:Array<Wrap> = [a, "f", w];
		Say.that([for (one in l) one.tell()]);
	}

	public static function openTypes():Void {
		var o:Open<Int> = {t: 1};
		o.x = o;
		var e:Closed<Int> = o;
		Say.that(e.held());
		var l:Array<Open<Int>> = [o, {t: 2, x: o}];
		Say.that([for (one in l) one.x.t]);
		var k:Array<Closed<Int>> = [o, {t: 3}];
		Say.that([for (one in k) one.held()]);
		var none:Array<Closed<Int>> = (null : Array<Closed<Int>>);
		Say.that(none == null);
	}

	public static function nested():Void {
		var c = Link(1, Link(2, Link(3, End)));
		Say.that(length(c));
		Say.that(Std.string(c));
		var t = Link("a", Link("b", End));
		Say.that(length(t));
		var p = Many(1, [Many(2, [Many(3, [One(1)]), Many(4, [One(2)])]), Many(5, [One(3)])]);
		Say.that(total(p));
		var l:Array<Part<Int>> = [p, One(5)];
		l.push(Many(6, l.copy()));
		Say.that([for (one in l) total(one)]);
		var w = Link((1.5 : Halved), Link((2.5 : Halved), End));
		Say.that(length(w));
		switch (w) {
			case Link(v, Link(u, _)):
				Say.that(v.show());
				Say.that(u.show());
			case _:
		}
	}
}

private typedef Node = {
	name:String,
	?next:Node,
	?all:Array<Node>
}

private typedef Leaf = {
	v:Int,
	?of:Tree
}

private typedef Tree = {
	name:String,
	?left:Tree,
	?right:Tree,
	?up:Tree,
	?leaf:Leaf
}

private typedef Open<T> = {
	?x:Open<T>,
	?t:T
}

private abstract Wrap(Node) from Node to Node {
	@:from static function named(s:String):Wrap return ({name: s} : Node);

	public function tell():String return this.name;
}

private abstract Closed<T>(Open<T>) from Open<T> to Open<T> {
	public function held():T return this.t;
}

private abstract Halved(Float) {
	inline function new(v:Float) this = v;

	@:from static function ofFloat(v:Float):Halved return new Halved(v / 2);

	public function show():String return "h" + this;
}

private enum Chain<T> {
	Link(v:T, next:Chain<T>);
	End;
}

private enum Part<T> {
	One(v:T);
	Many(v:T, parts:Array<Part<T>>);
}
