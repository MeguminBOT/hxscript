package hxscript.syntax;

import hxscript.syntax.Expr;

/**
 * Turns the `static var` of a function into a static field of the class around it, which is what Haxe makes of
 * it: one value, whichever instance is called and however often.
 */
class StaticLocals {
	/** The names the class already has. */
	final taken:Map<String, Bool> = [];

	/** The fields made. */
	final made:Array<FieldDecl> = [];

	/** The function being walked, whose name a field made for it starts with. */
	var inside:String = '';

	function new(names:Array<String>) {
		for (name in names)
			taken.set(name, true);
	}

	/**
	 * Lifts every static local of a class. Haxe goes through the members of objects first, then through the statics and
	 * through `__init__` last, and puts each one it finds before all statics there are by then.
	 *
	 * @param fields The fields of the class, which those made are added to.
	 */
	public static function lift(fields:Array<FieldDecl>):Void {
		var self:StaticLocals = new StaticLocals([for (f in fields) f.name]);

		for (f in fields)
			if (!f.access.contains(AStatic))
				self.member(f.name, f.kind);
		for (f in fields)
			if (f.access.contains(AStatic) && f.name != '__init__')
				self.member(f.name, f.kind);
		for (f in fields)
			if (f.access.contains(AStatic) && f.name == '__init__')
				self.member(f.name, f.kind);

		for (f in self.made)
			fields.unshift(f);
	}

	/**
	 * Lifts the static locals of a function that stands beside the classes of a module.
	 *
	 * @param name The function's name.
	 * @param kind The function.
	 * @param names The names the module already has.
	 * @return The variables to declare beside it.
	 */
	public static function liftBeside(name:String, kind:FieldKind, names:Array<String>):Array<FieldDecl> {
		var self:StaticLocals = new StaticLocals(names);
		self.member(name, kind);
		return self.made;
	}

	function member(name:String, kind:FieldKind):Void {
		inside = name;

		switch (kind) {
			case KFunction(f):
				if (f.expr != null)
					f.expr = walk(f.expr, []);
			case KVar(v):
				if (v.expr != null)
					v.expr = walk(v.expr, []);
		}
	}

	/**
	 * @param e An expression.
	 * @param names The field each static local in view became; null for a name something nearer has taken.
	 * @return The expression, naming the fields. A declaration adds to `names`.
	 */
	function walk(e:Expr, names:Map<String, Null<String>>):Expr {
		if (e == null)
			return null;

		var def:ExprDef = switch (e.e) {
			case EIdent(name):
				var field:Null<String> = names.get(name);
				if (field == null)
					return e;
				EIdent(field);

			case EVar(name, t, init, get, set, isFinal, isStatic):
				if (isStatic != true) {
					var value:Expr = walk(init, names);
					names.set(name, null);
					EVar(name, t, value, get, set, isFinal);
				} else {
					var field:String = fresh('${inside}_$name');

					made.push({
						name: field,
						meta: [],
						access: [APrivate, AStatic],
						kind: KVar({
							get: null,
							set: null,
							type: t,
							expr: walk(init, names),
							isFinal: isFinal
						})
					});

					names.set(name, field);
					EBlock([]);
				}

			case EBlock(list):
				var own:Map<String, Null<String>> = names.copy();
				EBlock([for (item in list) walk(item, own)]);

			case EFunction(args, body, name, ret, id):
				if (name != null)
					names.set(name, null);

				var own:Map<String, Null<String>> = names.copy();
				for (a in args)
					own.set(a.name, null);
				EFunction(args, walk(body, own), name, ret, id);

			case EFor(v, it, body):
				var over:Expr = walk(it, names);
				EFor(v, over, walk(body, without(names, [v])));

			case EForGen(it, body):
				EForGen(walk(it, without(names, bound(it))), walk(body, without(names, bound(it))));

			case ETry(body, v, t, ecatch, extra):
				ETry(walk(body, names.copy()), v, t, walk(ecatch, without(names, [v])), extra == null ? null : [
					for (c in extra)
						{v: c.v, t: c.t, expr: walk(c.expr, without(names, [c.v]))}
				]);

			case ESwitch(cond, cases, defaultExpr):
				ESwitch(walk(cond, names), [
					for (c in cases) {
						var own:Map<String, Null<String>> = without(names, []);
						for (value in c.values)
							for (name in bound(value))
								own.set(name, null);

						{values: c.values, expr: walk(c.expr, own), guard: walk(c.guard, own)};
					}
				], walk(defaultExpr, names.copy()));

			case _:
				return ExprTools.map(e, child -> walk(child, names));
		}

		return ExprTools.mk(def, e.pos);
	}

	/** @return A copy of `names` in which some are taken by something nearer. */
	static function without(names:Map<String, Null<String>>, hidden:Array<String>):Map<String, Null<String>> {
		var own:Map<String, Null<String>> = names.copy();
		for (name in hidden)
			own.set(name, null);
		return own;
	}

	/** @return The names a pattern or the head of a loop binds. */
	static function bound(pattern:Expr):Array<String> {
		var found:Array<String> = [];

		function look(e:Expr):Void {
			switch (e.e) {
				case EIdent(name) | EVar(name, _): found.push(name);
				case EBinop('in', head, _): look(head);
				case ECall(_, params): for (p in params) look(p);
				case _: ExprTools.iter(e, look);
			}
		}

		look(pattern);
		return found;
	}

	/** @return The name, or the first of its kind that is free. */
	function fresh(name:String):String {
		var free:String = name;
		var at:Int = 1;

		while (taken.exists(free))
			free = name + '_' + at++;

		taken.set(free, true);
		return free;
	}
}
