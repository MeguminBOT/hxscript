package hxscript.syntax;

import hxscript.runtime.Interp;
import hxscript.syntax.Expr;

/** What declares a name inside of a function. */
enum Declared {
	/** A variable. */
	DVariable(at:Spot);

	/** A function with a name. */
	DFunction(at:Spot);

	/** An argument of the function that stands there. */
	DArgument(of:Argument, at:Spot);

	/** What a loop takes from what it goes over, its keys with `isKey`. */
	DStep(over:Spot, isKey:Bool);

	/** What a pattern takes out of what the `switch` that stands there looks at. */
	DTaken(by:Spot, pattern:Expr);

	/** What a `catch` has, with the type that is written for it. */
	DCaught(t:Null<CType>);
}

/** A member of a class, or a script by itself, as a piece of a script. */
typedef Piece = {
	/** The name of the member, or null. */
	var name:Null<String>;

	/** What is written: a function with its arguments, the declaration of a variable with its first value, or what a script runs. */
	var root:Expr;
}

/** A place in a piece of a script: an expression and all that stands around it. */
class Spot {
	/** The expression it is about. */
	public final e:Expr;

	/** The whole piece it is in. */
	public final root:Expr;

	/** The place of what stands right around it, or null for a whole piece. */
	final by:Null<Spot>;

	/** Where everything in its class stands, or null when that is not known. */
	final outline:Null<Outline>;

	/** What declares the name it is, once that was asked for. */
	var declared:Null<Declared> = null;

	/** Whether that was. */
	var isSought:Bool = false;

	/** Whether it is a whole piece. */
	public var isWhole(get, never):Bool;

	inline function get_isWhole():Bool {
		return by == null;
	}

	/**
	 * @param e The expression it is about.
	 * @param by The place of what stands right around that, or null for a whole piece.
	 * @param outline Where everything in its class stands, where it is not one that is made from another one.
	 */
	public function new(e:Expr, ?by:Spot, ?outline:Outline) {
		this.e = e;
		this.by = by;
		this.root = by == null ? e : by.root;
		this.outline = outline ?? by?.outline;
	}

	/** @return What is written for the members of a class. */
	public static function piecesOf(fields:Array<FieldDecl>):Array<Piece> {
		var pieces:Array<Piece> = [];
		for (field in fields)
			switch (field.kind) {
				case KFunction(fn) if (fn.expr != null):
					pieces.push({name: field.name, root: {e: EFunction(fn.args, fn.expr, null, fn.ret), pos: fn.expr.pos}});
				case KVar(v) if (v.expr != null):
					pieces.push({name: field.name, root: {e: EVar(field.name, v.type, v.expr), pos: v.expr.pos}});
				case _:
			}
		return pieces;
	}

	/** @return The place of something that stands right in the expression it is about. */
	public function at(part:Expr):Spot {
		return outline == null ? new Spot(part, this) : outline.within(part, this);
	}

	/** @return The place of the expression around it that is `count` steps out. */
	public function out(count:Int):Spot {
		var at:Spot = this;
		while (count-- > 0)
			at = at.by;
		return at;
	}

	/** @return The place of the whole piece it is in. */
	public function whole():Spot {
		var at:Spot = this;
		while (at.by != null)
			at = at.by;
		return at;
	}

	/** @return Whether it is that expression or stands in it. */
	public function isIn(e:Expr):Bool {
		var at:Null<Spot> = this;
		while (at != null && at.e != e)
			at = at.by;
		return at != null;
	}

	/** @return The name that stands there, by itself or as that of a member, or null for anything else. */
	public function name():Null<String> {
		return switch (e.e) {
			case EIdent(name) | EField(_, name, _): name;
			case _: null;
		}
	}

	/** @return Whether it is a name by itself, and that one. */
	public inline function isNamed(name:String):Bool {
		return e.e.match(EIdent(_ == name => true));
	}

	/**
	 * @param name A name.
	 * @return What declares it there, or null when nothing in this piece of a script does.
	 */
	public function declaration(name:String):Null<Declared> {
		if (!isNamed(name))
			return declaredAround(name);

		if (!isSought) {
			declared = declaredAround(name);
			isSought = true;
		}
		return declared;
	}

	function declaredAround(name:String):Null<Declared> {
		var part:Spot = this;
		while (part.by != null) {
			var found:Null<Declared> = part.by.declares(part.e, name);
			if (found != null)
				return found;
			part = part.by;
		}
		return null;
	}

	/** @return What it declares of a name for one of its parts. */
	function declares(part:Expr, name:String):Null<Declared> {
		switch (e.e) {
			case EBlock(list):
				var before:Int = list.indexOf(part);
				while (--before >= 0)
					switch (list[before].e) {
						case EVar(n, _, _, _, _, _, _) if (n == name): return DVariable(at(list[before]));
						case EFunction(_, _, n, _, _) if (n == name): return DFunction(at(list[before]));
						case _:
					}
			case EFor(n, over, body) if (part == body && n == name):
				return DStep(at(over), false);
			case EForGen(over, body) if (part == body):
				return ExprTools.getKeyIterator(over, (key, value, inner) -> key == name ? DStep(at(inner), true) : value == name ? DStep(at(inner), false) : null);
			case EFunction(args, body, n, _, _) if (part == body):
				for (arg in args)
					if (arg.name == name)
						return DArgument(arg, this);
				if (n == name)
					return DFunction(this);
			case ETry(_, n, t, caught, more):
				if (part == caught && n == name)
					return DCaught(t);
				for (one in more ?? [])
					if (part == one.expr && one.v == name)
						return DCaught(one.t);
			case ESwitch(_, cases, _):
				for (one in cases)
					if (part == one.expr || part == one.guard)
						for (value in one.values)
							if (names(value, name))
								return DTaken(this, value);
			case _:
		}
		return null;
	}

	/** @return Whether a name stands anywhere in an expression. */
	public static function names(e:Expr, name:String):Bool {
		switch (e.e) {
			case EIdent(id) if (id == name): return true;
			case EVar(n, _, _, _, _, _, _) if (n == name): return true;
			case _:
		}
		var isThere:Bool = false;
		ExprTools.iter(e, part -> isThere = isThere || names(part, name));
		return isThere;
	}

	/** @return Whether the word null is compared with it, and not it with the word, which Haxe takes for anything and learns nothing from. */
	function isBehindNothing():Bool {
		return switch (by?.e.e) {
			case EBinop('==' | '!=', a, b): b == e && isNothing(a);
			case _: false;
		}
	}

	/**
	 * Whether a script asks if what it reads there is null: by itself, or as what a variable or a function without a written
	 * type has from there.
	 *
	 * @param isResultAsked Tells it of what the function around all this answers, when no type is written for that.
	 * @return It.
	 */
	public function isAsked(isResultAsked:Void->Bool):Bool {
		return asks(isResultAsked, []);
	}

	function asks(isResultAsked:Void->Bool, seen:Array<Expr>):Bool {
		var around:Null<Spot> = by;
		if (around == null)
			return false;

		inline function asWell():Bool
			return around.asks(isResultAsked, seen);

		return switch (around.e.e) {
			case EParent(_): asWell();
			case EMeta(_, _, inner): inner == e && asWell();
			case EBinop('==' | '!=', a, b): isNothing(a == e ? b : a);
			case EBinop('??', _, _): asWell();
			case EBinop('=', target, _): target != e && (asWell() || isTakenAsked(around.at(target), isResultAsked, seen));
			case EBinop(op, target, _) if (op.length == 3 && StringTools.fastCodeAt(op, 0) == '?'.code): target == e;
			case EVar(_, null, _, _, _, _, _): around.isLaterAsked(isResultAsked, seen);
			case ETernary(test, _, _) | EIf(test, _, _): test != e && asWell();
			case EBlock(list): list[list.length - 1] == e && asWell();
			case ETry(_, _, _, _, _): asWell();
			case ESwitch(subject, cases, _) if (subject == e): Lambda.exists(cases, one -> Lambda.exists(one.values, isNothing));
			case ESwitch(_, cases, _): !Lambda.exists(cases, one -> one.guard == e || one.values.contains(e)) && asWell();
			case EReturn(_): around.isAnswerAsked(isResultAsked, seen);
			case _: false;
		}
	}

	/** @return Whether an expression is the word `null`, or one of the patterns of a case is. */
	public static function isNothing(e:Expr):Bool {
		return switch (e.e) {
			case EIdent('null'): true;
			case EParent(inner): isNothing(inner);
			case EBinop('|', a, b): isNothing(a) || isNothing(b);
			case _: false;
		}
	}

	/** How far from its bit for being given `null` a level has the one for being compared with it, see `nulled`. */
	static inline var COMPARED:Int = 16;

	/** @return Whether the first level is among some that `nulled` found. */
	public static inline function isNulled(levels:Int):Bool {
		return levels & (1 | 1 << COMPARED) != 0;
	}

	/**
	 * @param levels What `nulled` found of something that holds several.
	 * @param isMap Whether that is a map, which gives null for what it does not have, so that comparing with it says nothing, and which Haxe lets
	 *              have the word `null` by a key.
	 * @return The same for what is in it.
	 */
	public static function inside(levels:Int, isMap:Bool):Int {
		var compared:Int = levels >>> COMPARED + 1;
		return (levels & (1 << COMPARED) - 1) >> 1 | (isMap ? compared & ~1 : compared) << COMPARED;
	}

	/**
	 * @param e An expression.
	 * @return At which levels it is the word `null`, as bits: the first for itself or one of its branches, the next for what
	 *         is in the list or the map it writes out, and so on.
	 */
	public static function nothingIn(e:Null<Expr>):Int {
		if (e == null)
			return 0;

		return switch (e.e) {
			case EIdent('null'): 1;
			case EParent(inner) | EMeta(_, _, inner) | EBinop('=' | '??' | '=>', _, inner) | EFor(_, _, inner) | EForGen(_, inner) | EWhile(_, inner) |
				EDoWhile(_, inner): nothingIn(inner);
			case ETernary(_, a, b) | EIf(_, a, b): nothingIn(a) | nothingIn(b);
			case EBlock(list): nothingIn(list[list.length - 1]);
			case ESwitch(_, cases, other): Lambda.fold(cases, (one, levels) -> levels | nothingIn(one.expr), nothingIn(other));
			case ETry(body, _, _, caught, more): Lambda.fold(more ?? [], (one, levels) -> levels | nothingIn(one.expr), nothingIn(body) | nothingIn(caught));
			case EArrayDecl(parts): Lambda.fold(parts, (part, levels) -> levels | nothingIn(part), 0) << 1;
			case _: 0;
		}
	}

	/**
	 * Whether a script gives what stands there the word `null`, or compares it with that. Haxe refuses both of a number and of
	 * a truth value, so a script that does it means something that may be null, whatever it began with.
	 *
	 * @param isResultAsked Tells of what the function around all this answers whether it is compared, as for `isAsked`.
	 * @return At which levels, as bits: the first for the thing itself, the next for what is in it, and so on. Those it is only
	 *         compared at, or given null by an index or a key, come behind the others, see `isNulled` and `inside`.
	 */
	public function nulled(isResultAsked:Void->Bool):Int {
		var levels:Int = 0;
		var depth:Int = 0;
		var at:Spot = this;
		while (at.by != null) {
			if (!at.isBehindNothing() && at.isAsked(isResultAsked))
				levels |= 1 << COMPARED + depth;

			var by:Spot = at.by;
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _):
				case ECall(callee, _) if (callee == at.e):
				case EArray(owner, _) if (owner == at.e):
					depth++;
				case EBinop('=', target, v) if (target == at.e):
					var given:Int = nothingIn(v);
					return levels | (at.e.e.match(EArray(_, _)) ? given & ~1 | (given & 1) << COMPARED : given) << depth;
				case EField(owner, f, _) if (owner == at.e && !by.isWhole):
					return switch (by.out(1).e.e) {
						case ECall(callee, args) if (callee == by.e): levels | nothingIn(args[Interp.taken.get(f) ?? args.length]) << depth + 1;
						case _: levels;
					}
				case EFor(_, _, _) | EBinop('in', _, _):
					at.steps(function(use:Spot):Bool {
						var found:Int = use.nulled(isResultAsked);
						levels |= (found | found >>> COMPARED) << depth + 1;
						return false;
					});
					return levels;
				case _:
					return levels;
			}
			at = by;
		}
		return levels;
	}

	/** @return Whether what is assigned to a name is asked for as what a variable without a type holds, which was not declared as `null`. */
	static function isTakenAsked(target:Spot, isResultAsked:Void->Bool, seen:Array<Expr>):Bool {
		return switch (target.e.e) {
			case EIdent(name):
				switch (target.declaration(name)) {
					case DVariable(at):
						switch (at.e.e) {
							case EVar(_, null, init, _, _, _, _): (init == null || !isNothing(init)) && at.isLaterAsked(isResultAsked, seen);
							case _: false;
						}
					case _: false;
				}
			case _: false;
		}
	}

	/** @return Whether it is asked of the variable that is declared there. */
	function isLaterAsked(isResultAsked:Void->Bool, seen:Array<Expr>):Bool {
		if (seen.contains(e) || isWhole)
			return false;

		seen.push(e);
		var name:String = switch (e.e) {
			case EVar(n, _, _, _, _, _, _): n;
			case _: return false;
		}
		return by.named(name, use -> switch (use.declaration(name)) {
			case DVariable(at) if (at.e == e): use.asks(isResultAsked, seen);
			case _: false;
		});
	}

	/** @return Whether it is asked of what the function answers that the `return` belongs to. One that also answers `null` says that it may be. */
	function isAnswerAsked(isResultAsked:Void->Bool, seen:Array<Expr>):Bool {
		var made:Null<Spot> = within();
		if (made == null)
			return false;

		return switch (made.e.e) {
			case EFunction(_, body, name, ret, _):
				if (ret != null || answersNothing(body))
					false;
				else if (name != null)
					made.isCallAsked(name, isResultAsked, seen);
				else if (made.isWhole)
					isResultAsked();
				else
					switch (made.by.e.e) {
						case EVar(n, null, _, _, _, _, _): made.by.isCallAsked(n, isResultAsked, seen);
						case _: false;
					}
			case _: false;
		}
	}

	/** @return The function it stands in, or null when it is in none. */
	public function within():Null<Spot> {
		var at:Null<Spot> = by;
		while (at != null && !at.e.e.match(EFunction(_, _, _, _, _)))
			at = at.by;
		return at;
	}

	/** @return Whether a script compares what the function answers with `null` that the `return` belongs to, or that one answers `null` as well. */
	public function isResultNulled(isResultAsked:Void->Bool):Bool {
		return switch (within()?.e.e) {
			case EFunction(_, body, _, _, _): answersNothing(body) || isAnswerAsked(isResultAsked, []);
			case _: false;
		}
	}

	/** @return Whether a function has a `return null` of its own. */
	static function answersNothing(body:Expr):Bool {
		switch (body.e) {
			case EReturn(v) if (v != null && isNothing(v)): return true;
			case EFunction(_, _, _, _, _): return false;
			case _:
		}
		var isThere:Bool = false;
		ExprTools.iter(body, part -> isThere = isThere || answersNothing(part));
		return isThere;
	}

	/** @return Whether it is asked of what a call of the function gives that is declared there. */
	function isCallAsked(name:String, isResultAsked:Void->Bool, seen:Array<Expr>):Bool {
		if (seen.contains(e) || isWhole)
			return false;

		seen.push(e);
		return by.named(name, use -> !use.isWhole && use.by.e.e.match(ECall(_ == use.e => true, _)) && use.by.asks(isResultAsked, seen));
	}

	/**
	 * Goes through the expression it is about and everything in it.
	 *
	 * @param look Is called at each of them, and answers whether that was enough.
	 * @return Whether it was.
	 */
	public function visit(look:Spot->Bool):Bool {
		if (look(this))
			return true;

		var isEnough:Bool = false;
		ExprTools.iter(e, part -> isEnough = isEnough || new Spot(part, this).visit(look));
		return isEnough;
	}

	/**
	 * Goes through the places in it where a name stands by itself.
	 *
	 * @param name The name.
	 * @param look Is called at each of them, and answers whether that was enough.
	 * @return Whether it was.
	 */
	public function named(name:String, look:Spot->Bool):Bool {
		return outline == null ? visit(use -> use.isNamed(name) && look(use)) : outline.visit(name, this, look);
	}

	/**
	 * Goes through the uses of what a loop takes from what stands there, of the value where it takes the key as well.
	 *
	 * @param look Is called at each of them, and answers whether that was enough.
	 * @return Whether it was.
	 */
	public function steps(look:Spot->Bool):Bool {
		var by:Spot = this.by;
		while (by.by != null && by.e.e.match(EBinop('in' | '=>', _, _)))
			by = by.by;

		var name:Null<String> = switch (by.e.e) {
			case EFor(v, _, _): v;
			case EForGen(it, _): ExprTools.getKeyIterator(it, (_, value, inner) -> inner == e ? value : null);
			case _: null;
		}
		return name != null && by.named(name, use -> switch (use.declaration(name)) {
			case DStep({e: _ == e => true}, false): look(use);
			case _: false;
		});
	}

	/**
	 * Takes note of the functions whose answer a script compares with `null` somewhere.
	 *
	 * @param outline What is written for a class.
	 * @param into Where their names go.
	 */
	public static function noteAsked(outline:Outline, into:Map<String, Bool>):Void {
		for (piece in outline.pieces)
			outline.whole(piece).visit(function(use:Spot):Bool {
				switch (use.e.e) {
					case ECall({e: EIdent(name) | EField(_, name, _)}, _):
						if (!into.exists(name) && use.isAsked(() -> false))
							into.set(name, true);
					case _:
				}
				return false;
			});
	}
}
