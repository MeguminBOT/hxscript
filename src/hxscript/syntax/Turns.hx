package hxscript.syntax;

import haxe.ds.ArraySort;
import haxe.ds.ObjectMap;
import hxscript.syntax.Expr;
import hxscript.syntax.Outline;
import hxscript.syntax.Spot;

/** When Haxe comes to what is written for a member. */
private typedef Turn = {
	/** What is written for the member that names it first, or null when its own turn comes before that. */
	var by:Null<Expr>;

	/** Where it is named in that, or the how manieth of its class it is. */
	var at:Int;

	/** How many others are on the way to it. */
	var depth:Int;
}

/**
 * When Haxe comes to the places in what is written for the members of a class. They come as they are written, but a function
 * already where it is named first.
 */
class Turns {
	/** Where everything stands in the class. */
	final outline:Outline;

	final turns:ObjectMap<Expr, Turn> = new ObjectMap();

	/** The places where a name stands, in that order, for the names that were asked for. */
	final sorted:Map<String, Array<Spot>> = [];

	/**
	 * @param outline Where everything stands in the class.
	 * @param isOwn Tells whether what has the name of a function of the class is that one.
	 */
	public function new(outline:Outline, isOwn:Spot->Bool) {
		this.outline = outline;
		for (i => piece in outline.pieces)
			reach(piece.root, {by: null, at: i, depth: 0}, isOwn);
	}

	function reach(root:Expr, turn:Turn, isOwn:Spot->Bool):Void {
		if (turns.exists(root))
			return;

		turns.set(root, turn);
		for (use in outline.functionsIn(root))
			if (isOwn(use))
				reach(outline.pieceOf(use.name()).root, {by: root, at: use.e.pos.pmin, depth: turn.depth + 1}, isOwn);
	}

	/** @return The places where a name stands by itself or as that of a member, in the order in which Haxe comes to them. */
	public function mentions(name:String):Array<Spot> {
		var all:Null<Array<Spot>> = sorted.get(name);
		if (all == null) {
			sorted.set(name, all = outline.mentions(name));
			if (all.length > 1 && all[0].root != all[all.length - 1].root)
				ArraySort.sort(all, compare);
		}
		return all;
	}

	function compare(a:Spot, b:Spot):Int {
		var at:Int = a.e.pos.pmin;
		var there:Int = b.e.pos.pmin;
		return a.root == b.root && at == there ? a.e.number - b.e.number : isLater(a.root, at, b.root, there) ? 1 : -1;
	}

	/**
	 * @param a What is written for a member.
	 * @param at A place in that.
	 * @param b The same for another one, or for the same.
	 * @param there A place in that.
	 * @return Whether Haxe comes to the first place behind the other one. What is in another class is never said to be.
	 */
	public function isLater(a:Expr, at:Int, b:Expr, there:Int):Bool {
		if (a == b)
			return at > there;

		var one:Null<Turn> = turns.get(a);
		var other:Null<Turn> = turns.get(b);
		if (one == null || other == null)
			return false;

		while (one.depth > other.depth) {
			at = one.at;
			one = turns.get(one.by);
		}
		var isAround:Bool = false;
		while (other.depth > one.depth) {
			there = other.at;
			other = turns.get(other.by);
			isAround = true;
		}
		if (one == other)
			return isAround ? at >= there : at > there;

		while (one != other) {
			at = one.at;
			there = other.at;
			if (one.by == null)
				break;
			one = turns.get(one.by);
			other = turns.get(other.by);
		}
		return at > there;
	}
}
