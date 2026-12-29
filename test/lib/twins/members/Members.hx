package twins.members;

import twins.members.Till;

/** What a module does with the types of another. */
class Members {
	public static function members():Void {
		Say.that(new Node(5).f);
		Say.that(new Node(5, 2.5).f);
		Say.that(new Leaf(5).f);
		Say.that(new Leaf(5).tell());
		Say.that(new Leaf(5).sum(2));
		Say.that((new Pt(3) + new Pt(4) : Int));
		Say.that({ Node.made = 0; new Node(1); new Leaf(2); Node.made; });
		Say.that([Nil, One(2), Two(3, "s")] + "");
		Say.that(new Node(5).prop);
		Say.that({ var n = new Node(5); n.prop = 4; n.prop++; n.list[2] += 5; n.prop + n.list.join(","); });
		Say.that((One(3)).match(One(_)));
		Say.that(switch (One(3)) { case Nil: 0; case One(n): n; case Two(a, _): a; });
	}
}
