package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.Spot;

/** The type of an expression, and whether that is the word null, which is taken for null whatever type it has. */
private typedef Typed = {
	var t:Joint;
	var ?isWord:Bool;
}

/**
 * A type while Haxe makes one of several: one that is known, one that is open until it is bound to another one, or another one with null on top.
 *
 * It tells apart no more than what null does to something open that stands in a choice, beside `??` or in a list. What becomes of that depends on
 * the order Haxe does things in, so this does the same things in the same order.
 */
class Joint {
	/** What null is on top of, or what an open one is bound to. */
	var other:Null<Joint>;

	/** Whether null is on top here, which a type it is bound to can have as well. */
	final isNull:Bool;

	final isKnown:Bool;

	function new(isKnown:Bool, isNull:Bool, other:Null<Joint>) {
		this.isKnown = isKnown;
		this.isNull = isNull;
		this.other = other;
	}

	/** @return A type nothing is known of, or that of a variable without a written one that has another type by now. */
	public static function open(?to:Joint):Joint {
		return new Joint(false, false, to);
	}

	/** @return A type that is known. */
	public static function known():Joint {
		return new Joint(true, false, null);
	}

	/** @return A type with null on top. */
	public static function nulled(of:Joint):Joint {
		return new Joint(false, true, of);
	}

	/** @return Whether null is on top. */
	public function isNulled():Bool {
		return bound().isNull;
	}

	/** @return Whether nothing is known of it but that it may be null. */
	public function isOpen():Bool {
		return !solid().isKnown;
	}

	/** @return What it is bound to in the end, or itself. */
	function bound():Joint {
		var out:Joint = this;
		while (!out.isNull && out.other != null)
			out = out.other;
		return out;
	}

	/** @return The same without null on top. */
	function solid():Joint {
		var out:Joint = bound();
		while (out.isNull)
			out = out.other.bound();
		return out;
	}

	/** @return It without the null that is on top here, and not in what it is bound to. */
	function bared():Joint {
		var out:Joint = this;
		while (out.isNull)
			out = out.other;
		return out;
	}

	/** @return Whether it is the very same type as another one by now. */
	public function isOne(with:Joint):Bool {
		return bound() == with.bound();
	}

	/** Has one type go where another one is wanted, which binds what is open. */
	public static function unify(a:Joint, b:Joint):Void {
		a = a.bound();
		b = b.bound();
		if (a == b || a.isKnown && b.isKnown)
			return;

		if (!a.isKnown && !a.isNull)
			a.bind(b);
		else if (!b.isKnown && !b.isNull)
			b.bind(a);
		else if (a.isNull)
			unify(a.other, b);
		else
			unify(a, b.other);
	}

	/** Binds an open type, but not to itself with null on top. */
	function bind(to:Joint):Void {
		if (to.solid() != this)
			other = to;
	}

	/** @return The one type of several things. Null that one of them has is in the type of those behind it. */
	static function least(all:Array<Typed>):Joint {
		if (all.length == 1)
			return all[0].t;

		var out:Joint = open();
		for (one in all) {
			if (one.isWord == true || one.t.isNulled())
				out = nulled(out);
			unify(one.t, out);
		}
		return out;
	}

	/** @return The same where a type is handed on to them: each of them becomes that one when it is known. */
	static function wanted(all:Array<Typed>, into:Null<Joint>):Joint {
		if (into == null || into.isOpen())
			return least(all);

		for (one in all)
			unify(one.t, into);
		return into;
	}

	/**
	 * @param at The place of a list as it is written.
	 * @param parts What is in it.
	 * @param leaf See `of`.
	 * @return The type of what it holds.
	 */
	public static function held(at:Spot, parts:Array<Expr>, leaf:Spot->Null<Joint>):Joint {
		return least([for (part in parts) typed(at.at(part), null, leaf)]);
	}

	/**
	 * @param at The place of a list a loop makes.
	 * @param parts What the loop puts into it, one after the other.
	 * @param leaf See `of`.
	 * @return The type of what it holds.
	 */
	public static function gathered(at:Spot, parts:Array<Expr>, leaf:Spot->Null<Joint>):Joint {
		var out:Joint = open();
		for (part in parts)
			of(at.at(part), out, leaf);
		return out;
	}

	/**
	 * @param at The place of an expression.
	 * @param into The type that is wanted there, or null where none is handed on.
	 * @param leaf Tells the type of what is no choice and not the word null, and null for what is looked into.
	 * @return Its type.
	 */
	public static function of(at:Spot, into:Null<Joint>, leaf:Spot->Null<Joint>):Joint {
		var out:Joint = typed(at, into, leaf).t;
		if (into != null)
			unify(out, into);
		return out;
	}

	static function typed(at:Spot, into:Null<Joint>, leaf:Spot->Null<Joint>):Typed {
		var own:Null<Joint> = leaf(at);
		if (own != null)
			return {t: own};

		inline function part(e:Expr, into:Null<Joint>):Typed {
			return typed(at.at(e), into, leaf);
		}

		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e):
				part(e, into);
			case EBlock(list):
				part(list[list.length - 1], into);
			case EIf(_, a, null):
				part(a, into);
			case ETernary(_, a, b) | EIf(_, a, b):
				var first:Typed = part(a, into);
				{t: wanted([first, part(b, into)], into)};
			case ESwitch(_, cases, other):
				var handed:Null<Joint> = into == null || into.isOpen() ? null : into;
				var all:Array<Typed> = [for (one in cases) part(one.expr, handed)];
				if (other != null)
					all.push(part(other, handed));
				var t:Joint = wanted(all, handed);
				if (into != null)
					unify(t, into);
				{t: t};
			case ETry(e, _, _, caught, more):
				var all:Array<Typed> = [part(e, into), part(caught, into)];
				for (one in more ?? [])
					all.push(part(one.expr, into));
				all.reverse();
				{t: wanted(all, into)};
			case EBinop('??', a, b):
				var first:Typed = part(a, into);
				var second:Typed = part(b, first.t);
				var both:Joint = least([first, second]);
				var there:Typed = {t: nulled(both)};
				{t: wanted([there, second], second.t.isNull ? both : both.bared())};
			case _:
				if (into == null)
					return {t: nulled(open()), isWord: true};
				if (!into.isNulled() && into.isOpen())
					into.solid().other = nulled(open());
				{t: into, isWord: true};
		}
	}
}
