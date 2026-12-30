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
}
