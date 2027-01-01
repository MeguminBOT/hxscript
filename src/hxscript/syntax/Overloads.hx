package hxscript.syntax;

import hxscript.syntax.Expr;
import hxscript.types.ScriptedClass;

/**
 * Functions of one name that are declared with `overload`. Each gets a name of its own, and one of the name they share
 * calls the first that takes what is given: by the number of arguments, then by what these are.
 */
class Overloads {
	/** The metadata the parser leaves on a function declared with `overload`. */
	public static inline var MARK:String = ':overloaded';

	/** What stands between the name they share and the number of one. */
	static inline var BESIDE:String = '@as';

	/** What the function that picks calls its arguments. */
	static inline var GIVEN:String = 'given';

	/** Where the code written here is said to stand. */
	var at:Position;

	function new(at:Position) {
		this.at = at;
	}

	/**
	 * @param type A class, or what the functions of a module are in.
	 * @param name The name of a function of it.
	 * @return Whether the script declares several of that name, or whether it is one of those by the name of its own.
	 */
	public static function isShared(type:ScriptedClass, name:String):Bool {
		return name.indexOf(BESIDE) >= 0 || type.declares(name + BESIDE + 0);
	}

	/** @return Whether a function is declared with `overload`. */
	static function isMarked(meta:Null<Metadata>):Bool {
		return meta != null && Lambda.exists(meta, entry -> entry.name == MARK);
	}

	/**
	 * @param fields The fields of a class.
	 * @return Them, with one function for each name that several are declared with.
	 */
	public static function ofClass(fields:Array<FieldDecl>):Array<FieldDecl> {
		return joined(fields, field -> field, (field, name, kind) -> {name: name, meta: field.meta, access: field.access, kind: kind});
	}

	/**
	 * @param decls What a module declares.
	 * @return That, with one function for each name that several are declared with.
	 */
	public static function ofModule(decls:Array<ModuleDecl>):Array<ModuleDecl> {
		return joined(decls, decl -> switch (decl.d) {
			case DField(field): field;
			case _: null;
		}, (decl, name, kind) -> switch (decl.d) {
			case DField(field): {d: DField({name: name, meta: field.meta, kind: kind, params: field.params, isPrivate: field.isPrivate}), pos: decl.pos};
			case _: decl;
		});
	}

	static function joined<T>(list:Array<T>, fieldOf:T->Null<{name:String, meta:Metadata, kind:FieldKind}>, renamed:(T, String, FieldKind) -> T):Array<T> {
		var named:Map<String, Array<FunctionDecl>> = [];
		var isAny:Bool = false;
		for (one in list) {
			var field = fieldOf(one);
			if (field == null || !isMarked(field.meta))
				continue;
			switch (field.kind) {
				case KFunction(fun):
					var others:Null<Array<FunctionDecl>> = named.get(field.name);
					if (others == null)
						named.set(field.name, [fun]);
					else {
						others.push(fun);
						isAny = true;
					}
				case KVar(_):
			}
		}
		if (!isAny)
			return list;

		var made:Array<T> = [];
		for (one in list) {
			var field = fieldOf(one);
			var all:Null<Array<FunctionDecl>> = field == null || !isMarked(field.meta) ? null : named.get(field.name);
			if (all == null || all.length < 2) {
				made.push(one);
				continue;
			}

			var place:Int = 0;
			switch (field.kind) {
				case KFunction(fun): place = all.indexOf(fun);
				case KVar(_):
			}
			if (place == 0)
				made.push(renamed(one, field.name, KFunction(new Overloads(all[0].expr.pos).picker(field.name, all))));
			made.push(renamed(one, field.name + BESIDE + place, field.kind));
		}
		return made;
	}

	inline function mk(e:ExprDef):Expr {
		return {e: e, pos: at};
	}

	inline function given(i:Int):Expr {
		return mk(EArray(mk(EIdent(GIVEN)), mk(EConst(CInt(i)))));
	}

	/** @return The function that hands a call on to the one of `all` that takes what it is given. */
	function picker(name:String, all:Array<FunctionDecl>):FunctionDecl {
		var body:Array<Expr> = [];
		for (round in [EXACT, FITTING, COUNTED])
			for (isOpen in [false, true])
				for (i => fun in all)
					if ((fun.args.length > 0 && fun.args[fun.args.length - 1].rest == true) == isOpen)
						choose(name + BESIDE + i, fun, isOpen, round, body);
		body.push(mk(EThrow(mk(EConst(CString('No overload of $name takes these arguments'))))));

		return {args: [{name: GIVEN, rest: true}], expr: mk(EBlock(body)), ret: answer(all), params: []};
	}

	/** @return What all of them answer, or null when they answer one thing and another. */
	static function answer(all:Array<FunctionDecl>):Null<CType> {
		var printed:Null<String> = null;
		for (fun in all) {
			var name:Null<String> = fun.ret == null || fun.params != null && fun.params.length > 0 ? null : new Printer().typeToString(fun.ret);
			if (name == null || printed != null && printed != name)
				return null;
			printed = name;
		}
		return all[0].ret;
	}

	/** Every argument is of just the type that is declared. */
	static inline var EXACT:Int = 0;

	/** Every argument is taken by the type that is declared. */
	static inline var FITTING:Int = 1;

	/** Only the number of arguments is looked at. */
	static inline var COUNTED:Int = 2;

	/**
	 * Writes the calls of one of the functions, each under the condition that it takes what is given.
	 *
	 * @param name What it is called.
	 * @param fun Its declaration.
	 * @param isOpen Whether it takes any number of arguments.
	 * @param round How closely the arguments are looked at.
	 * @param into Where they go.
	 */
	function choose(name:String, fun:FunctionDecl, isOpen:Bool, round:Int, into:Array<Expr>):Void {
		var most:Int = isOpen ? fun.args.length - 1 : fun.args.length;
		var least:Int = 0;
		while (least < most && fun.args[least].opt != true && fun.args[least].value == null)
			least++;

		for (count in least...most + 1) {
			var isLast:Bool = isOpen && count == most;
			var length:Expr = mk(EField(mk(EIdent(GIVEN)), 'length', false));
			var condition:Expr = mk(EBinop(isLast ? '>=' : '==', length, mk(EConst(CInt(count)))));
			for (i in 0...count) {
				var tested:Null<Expr> = round == COUNTED ? null : test(given(i), fun.args[i].t, round == EXACT);
				if (tested != null)
					condition = mk(EBinop('&&', condition, tested));
			}

			var args:Array<Expr> = [for (i in 0...count) given(i)];
			if (isLast)
				args.push(mk(EUnop('...', true, mk(ECall(mk(EField(mk(ECall(mk(EField(mk(EIdent(GIVEN)), 'toArray', false)), [])), 'slice', false)), [mk(EConst(CInt(count)))])))));
			into.push(mk(EIf(condition, mk(EReturn(mk(ECall(mk(EIdent(name)), args)))))));
		}
	}

	/** @return The condition that a value is of a type, or null when every value is. */
	function test(v:Expr, t:Null<CType>, isExact:Bool):Null<Expr> {
		inline function isOf(path:String):Expr
			return mk(EBinop('is', v, mk(EIdent(path))));

		return switch (t) {
			case null | CTPath(['Dynamic'] | ['Any'], _): isExact ? mk(EIdent('false')) : null;
			case CTParent(inner) | CTNamed(_, inner): test(v, inner, isExact);
			case CTPath(['Null'], [inner]) | CTOpt(inner):
				var tested:Null<Expr> = test(v, inner, isExact);
				tested == null ? null : mk(EParent(mk(EBinop('||', mk(EBinop('==', v, mk(EIdent('null')))), tested))));
			case CTPath(['Float'], _) if (isExact): mk(EParent(mk(EBinop('&&', isOf('Float'), mk(EUnop('!', true, mk(EParent(isOf('Int')))))))));
			case CTPath([path = 'Int' | 'Float' | 'Bool' | 'String' | 'Array'], _): isOf(path);
			case CTPath(path, _):
				var named:Expr = mk(EIdent(path[0]));
				for (part in path.slice(1))
					named = mk(EField(named, part, false));
				isExact ? mk(EBinop('==', mk(ECall(mk(EField(mk(EIdent('Type')), 'getClass', false)), [v])), named)) : mk(EBinop('is', v, named));
			case CTFun(_, _): mk(ECall(mk(EField(mk(EIdent('Reflect')), 'isFunction', false)), [v]));
			case _: isExact ? mk(EIdent('false')) : null;
		}
	}
}
