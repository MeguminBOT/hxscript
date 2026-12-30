package hxscript.syntax;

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

	/** What a pattern takes out of a value, or a `catch`. */
	DTaken;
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
	/** The expressions around it, the outermost first, and the one it is about at the end. */
	public var path(default, null):Array<Expr>;

	/** The expression it is about. */
	public var e(get, never):Expr;

	inline function get_e():Expr {
		return path[path.length - 1];
	}

	/** @param path The expressions around it and itself. */
	public function new(path:Array<Expr>) {
		this.path = path;
	}

	/**
	 * @param root A piece of a script.
	 * @param wanted An expression.
	 * @return Where it is in that, or null when it is not.
	 */
	public static function find(root:Expr, wanted:Expr):Null<Spot> {
		var path:Array<Expr> = [];
		return lead(root, wanted, path) ? new Spot(path) : null;
	}

	static function lead(e:Expr, wanted:Expr, path:Array<Expr>):Bool {
		path.push(e);
		if (e == wanted)
			return true;

		var isThere:Bool = false;
		ExprTools.iter(e, function(part:Expr):Void {
			if (!isThere)
				isThere = lead(part, wanted, path);
		});
		if (!isThere)
			path.pop();
		return isThere;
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
	public inline function at(part:Expr):Spot {
		return new Spot(path.concat([part]));
	}

	/** @return The place of the expression around it that is `count` steps out. */
	public inline function out(count:Int):Spot {
		return new Spot(path.slice(0, path.length - count));
	}

	/**
	 * @param name A name.
	 * @return What declares it there, or null when nothing in this piece of a script does.
	 */
	public function declaration(name:String):Null<Declared> {
		var i:Int = path.length - 1;
		while (--i >= 0) {
			var found:Null<Declared> = declaredIn(i, path[i + 1], name);
			if (found != null)
				return found;
		}
		return null;
	}

	/** @return What an expression around it declares of a name for one of the parts of that. */
	function declaredIn(i:Int, part:Expr, name:String):Null<Declared> {
		inline function here(e:Expr):Spot
			return new Spot(path.slice(0, i + 1).concat([e]));

		switch (path[i].e) {
			case EBlock(list):
				var before:Int = list.indexOf(part);
				while (--before >= 0)
					switch (list[before].e) {
						case EVar(n, _, _, _, _, _, _) if (n == name): return DVariable(here(list[before]));
						case EFunction(_, _, n, _, _) if (n == name): return DFunction(here(list[before]));
						case _:
					}
			case EFor(n, over, body) if (part == body && n == name):
				return DStep(here(over), false);
			case EForGen(over, body) if (part == body):
				return ExprTools.getKeyIterator(over, (key, value, inner) -> key == name ? DStep(here(inner), true) : value == name ? DStep(here(inner), false) : null);
			case EFunction(args, body, n, _, _) if (part == body):
				for (arg in args)
					if (arg.name == name)
						return DArgument(arg, new Spot(path.slice(0, i + 1)));
				if (n == name)
					return DFunction(new Spot(path.slice(0, i + 1)));
			case ETry(_, n, _, caught, more):
				if (part == caught && n == name)
					return DTaken;
				for (one in more ?? [])
					if (part == one.expr && one.v == name)
						return DTaken;
			case ESwitch(_, cases, _):
				for (one in cases)
					if ((part == one.expr || part == one.guard) && Lambda.exists(one.values, value -> names(value, name)))
						return DTaken;
			case _:
		}
		return null;
	}

	/** @return Whether a name stands anywhere in an expression. */
	static function names(e:Expr, name:String):Bool {
		switch (e.e) {
			case EIdent(id) if (id == name): return true;
			case EVar(n, _, _, _, _, _, _) if (n == name): return true;
			case _:
		}
		var isThere:Bool = false;
		ExprTools.iter(e, part -> isThere = isThere || names(part, name));
		return isThere;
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
		if (path.length < 2)
			return false;

		var around:Spot = out(1);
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
		if (seen.contains(e) || path.length < 2)
			return false;

		seen.push(e);
		var name:String = switch (e.e) {
			case EVar(n, _, _, _, _, _, _): n;
			case _: return false;
		}
		return out(1).visit(function(use:Spot):Bool {
			return switch (use.e.e) {
				case EIdent(id) if (id == name):
					switch (use.declaration(name)) {
						case DVariable(at) if (at.e == e): use.asks(isResultAsked, seen);
						case _: false;
					}
				case _: false;
			}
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
				else if (made.path.length == 1)
					isResultAsked();
				else
					switch (made.out(1).e.e) {
						case EVar(n, null, _, _, _, _, _): made.out(1).isCallAsked(n, isResultAsked, seen);
						case _: false;
					}
			case _: false;
		}
	}

	/** @return The function it stands in, or null when it is in none. */
	public function within():Null<Spot> {
		var i:Int = path.length - 1;
		while (--i >= 0)
			if (path[i].e.match(EFunction(_, _, _, _, _)))
				return new Spot(path.slice(0, i + 1));
		return null;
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
		if (seen.contains(e) || path.length < 2)
			return false;

		seen.push(e);
		return out(1).visit(use -> switch (use.e.e) {
			case ECall({e: EIdent(id)}, _) if (id == name): use.asks(isResultAsked, seen);
			case _: false;
		});
	}

	/**
	 * Goes through the expression it is about and everything in it. It is moved from one to the next.
	 *
	 * @param look Is called at each of them, and answers whether that was enough.
	 * @return Whether it was.
	 */
	public function visit(look:Spot->Bool):Bool {
		if (look(this))
			return true;

		var isEnough:Bool = false;
		ExprTools.iter(e, function(part:Expr):Void {
			if (isEnough)
				return;
			path.push(part);
			isEnough = visit(look);
			path.pop();
		});
		return isEnough;
	}

	/**
	 * Takes note of the functions whose answer a script compares with `null` somewhere.
	 *
	 * @param roots Pieces of a script.
	 * @param into Where their names go.
	 */
	public static function noteAsked(roots:Array<Expr>, into:Map<String, Bool>):Void {
		for (root in roots)
			new Spot([root]).visit(function(use:Spot):Bool {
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
