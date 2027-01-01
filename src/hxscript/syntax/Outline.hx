package hxscript.syntax;

import hxscript.syntax.Expr;
import hxscript.syntax.Spot;

/**
 * Where everything stands in what is written for the members of a class, or in a script by itself: what is around each
 * expression, and where each name is. All of it is gone through once, when the first of that is asked for.
 */
class Outline {
	/** Whether an expression was found in two of them that count it differently, so that its number does not tell. */
	static var isShared:Bool = false;

	/** What is written for each member. */
	public final pieces:Array<Piece>;

	/** All expressions, each before those in it. */
	final exprs:Array<Expr> = [];

	/** The number of the one right around each, or -1 for a whole piece. */
	final outer:Array<Int> = [];

	/** The number behind the last one in each. */
	final ends:Array<Int> = [];

	/** The places that were asked for. */
	final spots:Array<Null<Spot>> = [];

	/** The numbers of those at which a name stands, by itself or as that of a member. */
	final names:Map<String, Array<Int>> = [];

	/** The numbers of those in each piece at which the name of a function of the class stands. */
	final functions:Array<Array<Int>> = [];

	/** The how manieth piece is written for the member of a name. */
	final named:Map<String, Int> = [];

	/** The how manieth piece it is that a number stands for. */
	final wholes:Map<Int, Int> = [];

	/** Whether all was gone through. */
	var isRead:Bool = false;

	/** When Haxe comes to what in it, once that was found out. */
	public var turns:Null<Turns> = null;

	/** The revision of the world that was found out at. */
	public var turnsSince:Int = -1;

	/** Whether a script puts values of several sorts into one place there, once that was found out. */
	public var isMixed:Bool = false;

	/** The revision of the world that was found out at. */
	public var mixedSince:Int = -1;

	/** @param pieces What is written for each member. */
	public function new(pieces:Array<Piece>) {
		this.pieces = pieces;
		for (i => piece in pieces)
			if (piece.name != null && !named.exists(piece.name))
				named.set(piece.name, i);
	}

	/** @return What is written for a member, or null. */
	public function pieceOf(name:String):Null<Piece> {
		var place:Null<Int> = named.get(name);
		return place == null ? null : pieces[place];
	}

	/** @return The name of the member a whole piece is written for, or null for one of another class or of none. */
	public function nameOf(root:Expr):Null<String> {
		var place:Null<Int> = wholes.get(numberOf(root));
		return place == null ? null : pieces[place].name;
	}

	/** @return The place of a whole piece. */
	public inline function whole(piece:Piece):Spot {
		return find(piece.root);
	}

	/** @return Where an expression stands, or null when it is in none of the pieces. */
	public function find(e:Expr):Null<Spot> {
		var number:Int = numberOf(e);
		return number < 0 ? null : spot(number);
	}

	/**
	 * @param part Something that stands right in an expression.
	 * @param by The place of that.
	 * @return Its place.
	 */
	public function within(part:Expr, by:Spot):Spot {
		var number:Int = numberOf(part);
		return number < 0 || outer[number] < 0 || exprs[outer[number]] != by.e ? new Spot(part, by) : spot(number);
	}

	/**
	 * Goes through the places where a name stands by itself.
	 *
	 * @param name The name.
	 * @param by In what they have to be.
	 * @param look Is called at each of them, and answers whether that was enough.
	 * @return Whether it was.
	 */
	public function visit(name:String, by:Spot, look:Spot->Bool):Bool {
		var from:Int = numberOf(by.e);
		if (from < 0)
			return by.visit(use -> use.isNamed(name) && look(use));

		var end:Int = ends[from];
		for (number in names.get(name) ?? [])
			if (number >= end)
				return false;
			else if (number >= from && exprs[number].e.match(EIdent(_)) && look(spot(number)))
				return true;
		return false;
	}

	/** @return The places where a name stands by itself or as that of a member, as they are written. */
	public function mentions(name:String):Array<Spot> {
		read();
		return [for (number in names.get(name) ?? []) spot(number)];
	}

	/** @return The places in a whole piece where the name of a function of the class stands, by itself or as that of a member, as they are written. */
	public function functionsIn(root:Expr):Array<Spot> {
		var place:Null<Int> = wholes.get(numberOf(root));
		return place == null ? [] : functions[place].map(spot);
	}

	/** @return The number of an expression, or -1 when it is in none of the pieces. */
	function numberOf(e:Expr):Int {
		read();
		var number:Int = e.number;
		return number >= 0 && number < exprs.length && exprs[number] == e ? number : isShared ? exprs.indexOf(e) : -1;
	}

	function spot(number:Int):Spot {
		var known:Null<Spot> = spots[number];
		return known ?? (spots[number] = new Spot(exprs[number], outer[number] < 0 ? null : spot(outer[number]), this));
	}

	function read():Void {
		if (isRead)
			return;

		isRead = true;
		for (i => piece in pieces) {
			wholes.set(exprs.length, i);
			functions.push([]);
			add(piece.root, -1);
		}
		spots.resize(exprs.length);
	}

	function add(e:Expr, by:Int):Void {
		var number:Int = exprs.length;
		if (e.number < 0 || e.number >= number || exprs[e.number] != e) {
			isShared = isShared || e.number >= 0 && e.number != number;
			e.number = number;
		}
		exprs.push(e);
		outer.push(by);
		ends.push(number);
		switch (e.e) {
			case EIdent(name) | EField(_, name, _):
				var at:Null<Array<Int>> = names.get(name);
				if (at == null)
					names.set(name, [number]);
				else
					at.push(number);
				if (pieceOf(name)?.root.e.match(EFunction(_, _, _, _, _)) == true)
					functions[functions.length - 1].push(number);
			case _:
		}
		ExprTools.iter(e, part -> add(part, number));
		ends[number] = exprs.length;
	}
}
