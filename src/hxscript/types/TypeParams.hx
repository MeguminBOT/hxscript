package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;

/** Some type parameters, and what is known to be given for each, null where nothing is. */
typedef Told = {
	var names:Array<String>;
	var given:Array<Null<CType>>;

	/** The functions among the arguments whose result mentions one of them, and that result. What they give tells more. */
	var ?asked:Array<{f:Dynamic, gives:CType}>;
}

/** The type parameters of classes, enums and typedefs of scripts, and what is given for them where one is used. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.runtime.Interp)
class TypeParams {
	/** Whether a script has declared a type with type parameters so far. Nothing here is asked before. */
	public static var any(default, null):Bool = false;

	/** Takes note of the type parameters of a type that is declared. */
	public static inline function note(params:Null<Array<String>>):Void {
		if (params != null && params.length > 0)
			any = true;
	}

	/** Whether a script has a class or a function that asks what its type parameters stand for while it runs. */
	public static var asks(default, null):Bool = false;

	/** Takes note of a declaration that may do so, see `FunctionDecl.asks`. */
	public static inline function ask(by:Null<Asks>):Void {
		if (by != null && (by.isNamed || by.isGapped == true))
			asks = true;
	}

	/** What is given for the type parameters of the function called next, until it takes that. */
	static var handed:Null<Array<Null<CType>>> = null;

	/** The name of that function. */
	static var handedTo:Null<String> = null;

	/**
	 * Hands what is given for the type parameters of a function to it, right before it is called.
	 *
	 * @param f The name of the function.
	 * @param given That, null for each nothing is known of.
	 */
	public static function hand(f:String, given:Array<Null<CType>>):Void {
		handed = given;
		handedTo = f;
	}

	/**
	 * @param f The name of a function that begins to run.
	 * @param count How many type parameters it has.
	 * @return What it was handed for them, or null when that was nothing.
	 */
	public static function received(f:String, count:Int):Null<Array<Null<CType>>> {
		var given:Null<Array<Null<CType>>> = handedTo == f && handed?.length == count ? handed : null;
		handed = null;
		handedTo = null;
		return given;
	}

	/** @return Whether something was handed to a function of that name, which has not taken it yet. */
	public static inline function isHanded(f:String):Bool {
		return handedTo == f;
	}

	/** Takes note that a script has a literal whose type only its first use tells, see `Shapes.unknown`. */
	public static inline function wait():Void {
		any = true;
	}

	/** Takes note of a type of the library a script names, which may be an enum that has type parameters. */
	public static function meet(type:Dynamic):Void {
		if (!any && Externs.enumOf(type) != null)
			any = true;
	}

	/** @return Whether a type mentions a type parameter of a script's type or function. */
	public static inline function isOpen(t:Null<CType>):Bool {
		return any && mentions(t);
	}

	/** @return Whether a type is nothing but a type parameter, or that and null. */
	public static function isName(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_, _)]): true;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): isName(inner);
			case _: false;
		}
	}

	/**
	 * @param t A type.
	 * @param depth How often a constraint may name another type parameter that has one.
	 * @return It with what a type parameter is constrained to in the place of that.
	 */
	public static function bounded(t:CType, depth:Int = 3):CType {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_, by)]) if (depth > 0 && !by.match(CTPath(['Dynamic'], _))): bounded(by, depth - 1);
			case CTPath(path, params) if (params != null && path[0] != 'Dynamic'): CTPath(path, [for (one in params) bounded(one, depth)]);
			case CTParent(inner): bounded(inner, depth);
			case CTOpt(inner): CTOpt(bounded(inner, depth));
			case _: t;
		}
	}

	/** @return Whether a type mentions a type parameter. */
	public static function mentions(t:Null<CType>):Bool {
		return switch (t) {
			case null | CTPath(_, null): false;
			case CTPath(['Dynamic'], [CTNamed(_, _)]): true;
			case CTPath(_, params): mentionsAny(params);
			case CTFun(args, ret): mentions(ret) || mentionsAny(args);
			case CTAnon(fields): Lambda.exists(fields, field -> mentions(field.t));
			case CTParent(inner) | CTOpt(inner) | CTNamed(_, inner): mentions(inner);
			case CTIntersect(types): mentionsAny(types);
			case _: false;
		}
	}

	/** @return Whether one of some types mentions a type parameter. */
	public static function mentionsAny(types:Array<CType>):Bool {
		for (i in 0...types.length)
			if (mentions(types[i]))
				return true;
		return false;
	}

	/**
	 * Finds the type parameters in a type.
	 *
	 * @param t The type.
	 * @param into Where the names go that are not there yet.
	 */
	public static function name(t:CType, into:Array<String>):Void {
		switch (t) {
			case CTPath(['Dynamic'], [CTNamed(one, _)]):
				if (!into.contains(one))
					into.push(one);
			case CTPath(_, params):
				if (params != null)
					for (one in params)
						name(one, into);
			case CTFun(args, ret):
				for (one in args)
					name(one, into);
				name(ret, into);
			case CTAnon(fields):
				for (field in fields)
					name(field.t, into);
			case CTParent(inner) | CTOpt(inner) | CTNamed(_, inner):
				name(inner, into);
			case CTIntersect(types):
				for (one in types)
					name(one, into);
			case _:
		}
	}

	/**
	 * @param t A type.
	 * @param by What else is known of it, or null.
	 * @return The type with what that says where a type parameter stands in it.
	 */
	public static function completed(t:CType, by:Null<CType>):CType {
		return switch ([t, by]) {
			case [_, null]: t;
			case [CTPath(['Dynamic'], [CTNamed(_, _)]), _]: isUnknown(by) ? t : by;
			case [CTPath(['Null'], [inner]), CTPath(['Null'], [other])]: CTPath(['Null'], [completed(inner, other)]);
			case [CTPath(['Null'], [inner]), _]: CTPath(['Null'], [completed(inner, by)]);
			case [CTPath(path, inner), CTPath(other, held)] if (inner != null && held != null && inner.length == held.length && path.join('.') == other.join('.')):
				CTPath(path, [for (i => one in inner) completed(one, held[i])]);
			case [CTFun(args, ret), CTFun(others, given)] if (args.length == others.length):
				CTFun([for (i => one in args) completed(one, others[i])], completed(ret, given));
			case [CTAnon(fields), CTAnon(held)]:
				CTAnon([for (field in fields) {name: field.name, t: completed(field.t, fieldOf(held, field.name)), meta: field.meta}]);
			case _: t;
		}
	}

	/** @return The type of a field of a structure, or null when it has none of that name. */
	static function fieldOf(fields:Array<{name:String, t:CType, ?meta:Metadata}>, name:String):Null<CType> {
		for (field in fields)
			if (field.name == name)
				return field.t;
		return null;
	}

	/** @return Whether a type says nothing about its values. */
	static function isUnknown(t:CType):Bool {
		return t.match(CTPath(['Dynamic'] | ['Any'], _));
	}

	/**
	 * @param open A type that may mention type parameters, with full paths.
	 * @param t Another one, with full paths.
	 * @return Whether the first is the second where something their constraints allow is given for the type parameters.
	 */
	public static function accepts(open:CType, t:CType):Bool {
		return switch ([open, t]) {
			case [CTPath(['Dynamic'], [CTNamed(_, by)]), _]: allows(by, t);
			case [CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner), _]: accepts(inner, t);
			case [_, CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner)]: accepts(open, inner);
			case [_, CTNamed(_, inner)] if (!open.match(CTNamed(_, _))): accepts(open, inner);
			case [CTFun(args, ret), CTFun(others, answer)]:
				var mine:Array<CType> = args.filter(arg -> !arg.match(CTPath(['Void'], _)));
				var given:Array<CType> = others.filter(arg -> !arg.match(CTPath(['Void'], _)));
				mine.length == given.length && accepts(ret, answer) && !Lambda.exists([for (i => arg in mine) accepts(arg, given[i])], fits -> !fits);
			case [CTPath(path, inner), CTPath(other, held)]:
				path.join('.') == other.join('.') && (inner == null || held == null || inner.length == held.length
					&& !Lambda.exists([for (i => one in inner) accepts(one, held[i])], fits -> !fits));
			case [CTAnon(fields), CTAnon(others)]: fields.length == others.length;
			case _: false;
		}
	}

	/** @return Whether a type can be given where a type parameter is constrained to another one, as far as their names tell. */
	static function allows(by:CType, t:CType):Bool {
		return switch ([by, t]) {
			case [_, CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner)]: allows(by, inner);
			case [CTPath(['Dynamic'], _), _] | [_, CTPath(['Dynamic'], _)]: true;
			case [CTPath(['haxe', 'Constraints', 'Function'] | ['haxe', 'Function'] | ['Function'], _), _]: t.match(CTFun(_, _));
			case [CTPath(['Float'], _), _]: t.match(CTPath(['Float'] | ['Int'], _));
			case [CTPath([name = 'Int' | 'Bool' | 'String'], _), _]: t.match(CTPath([_ == name => true], _));
			case [CTAnon([]), _]: !t.match(CTPath(['Int'] | ['Float'] | ['Bool'], _));
			case _: true;
		}
	}

	/**
	 * @param t A type.
	 * @param names Some type parameters.
	 * @param given What is given for each, in the same order.
	 * @return The type with that in their place.
	 */
	public static function filled(t:CType, names:Array<String>, given:Array<CType>):CType {
		inline function each(inner:CType):CType
			return filled(inner, names, given);

		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]): names.indexOf(name) < 0 ? t : given[names.indexOf(name)] ?? t;
			case CTPath(path, inner) if (inner != null): CTPath(path, [for (one in inner) each(one)]);
			case CTFun(args, ret): CTFun([for (arg in args) each(arg)], each(ret));
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: each(field.t), meta: field.meta}]);
			case CTParent(inner): CTParent(each(inner));
			case CTOpt(inner): CTOpt(each(inner));
			case CTNamed(name, inner): CTNamed(name, each(inner));
			case CTIntersect(types): CTIntersect([for (one in types) each(one)]);
			case _: t;
		}
	}

	/**
	 * @param t A type, or null.
	 * @param names Type parameters of something else.
	 * @return It with other names for those type parameters in it that are called like one of these.
	 */
	public static function apart(t:Null<CType>, names:Array<String>):Null<CType> {
		return names.length == 0 || !mentions(t) ? t : filled(t, names, [for (one in names) CTPath(['Dynamic'], [CTNamed('$one\'', CTPath(['Dynamic'], null))])]);
	}

	/**
	 * @param t A type that is written in a class, with the full path of every type in it.
	 * @param home That class.
	 * @param from The class it is asked of, which is that one or extends it.
	 * @param given What is given for the type parameters of `from`, with full paths, or null.
	 * @return The type as it is there.
	 */
	public static function seen(t:CType, home:ScriptedClass, from:ScriptedClass, given:Null<Array<CType>>):CType {
		var at:ScriptedClass = from;
		while (at != home) {
			if (!(at.extending is ScriptedClass))
				return t;
			given = above(at, given);
			at = cast at.extending;
		}
		return given == null || at.decl.params == null ? t : filled(t, at.decl.params, given);
	}

	/**
	 * @param from A class.
	 * @param f A member of it.
	 * @return The class that declares the member, this one or one above it, or `from` itself when none does.
	 */
	public static function home(from:ScriptedClass, f:String):ScriptedClass {
		var at:Dynamic = from;
		while (at is ScriptedClass) {
			if ((cast at : ScriptedClass).declares(f))
				return cast at;
			at = (cast at : ScriptedClass).extending;
		}
		return from;
	}

	/** The class an instance is being made of, and what is given for its type parameters, until the instance takes that. */
	public static var made:Null<{of:String, given:Null<Array<CType>>}> = null;

	/** @return What is given for the type parameters of a class whose instance is being made, or null when nothing is. */
	public static inline function taken(of:ScriptedClass):Null<Array<CType>> {
		return made == null ? null : takenBy(of.path);
	}

	/** @return The same for the class at a path. */
	public static function takenBy(path:String):Null<Array<CType>> {
		if (made == null || made.of != path)
			return null;

		var given:Null<Array<CType>> = made.given;
		made = null;
		return given;
	}

	/**
	 * @param of A class with type parameters.
	 * @param args What its constructor is given.
	 * @return What the values of abstracts among that tell about the type parameters, or null when they tell nothing.
	 */
	public static function told(of:ScriptedClass, args:Array<Dynamic>):Null<Array<CType>> {
		var names:Null<Array<String>> = of.decl.params;
		if (names == null || names.length == 0)
			return null;

		var given:Array<CType> = [for (_ in names) null];
		var isTold:Bool = false;
		for (i => arg in args) {
			var held:Dynamic = arg is Array && (cast arg : Array<Dynamic>).length > 0 ? (cast arg : Array<Dynamic>)[0] : arg;
			if (!(held is AbstractValue))
				continue;

			var name:Null<String> = switch (of.argumentType('new', i)) {
				case CTPath(['Dynamic'], [CTNamed(name, _)]) if (held == arg): name;
				case CTPath(['Array'], [CTPath(['Dynamic'], [CTNamed(name, _)])]) if (held != arg): name;
				case _: null;
			}
			var at:Int = name == null ? -1 : names.indexOf(name);
			if (at >= 0 && given[at] == null) {
				given[at] = Shapes.ofBox(held);
				isTold = true;
			}
		}
		return isTold ? given : null;
	}

	/**
	 * @param names Some type parameters.
	 * @param types The types of what something takes, which may mention them.
	 * @param args What it is given.
	 * @return What the values of abstracts among that, and what holds some, tell about the type parameters, null for those
	 *         they do not tell about. Null when they tell nothing.
	 */
	public static function toldBy(names:Array<String>, types:Array<Null<CType>>, args:Array<Dynamic>):Null<Array<Null<CType>>> {
		var given:Array<Null<CType>> = [for (_ in names) null];
		var isTold:Bool = false;
		for (i => arg in args) {
			var t:Null<CType> = arg is AbstractValue ? Shapes.ofBox(arg) : Shapes.of(arg);
			if (t == null && arg is Array && (cast arg : Array<Dynamic>)[0] is AbstractValue)
				t = CTPath(['Array'], [Shapes.ofBox((cast arg : Array<Dynamic>)[0])]);
			if (t != null && types[i] != null)
				isTold = compare(types[i], t, names, given) || isTold;
		}
		return isTold ? given : null;
	}

	/**
	 * @param open A type that may mention type parameters.
	 * @param t The type of a value given for it, in which null stands for what does not show.
	 * @param names The type parameters.
	 * @param given What is known to be given for each, which is added to.
	 * @param isBare Whether a type parameter in the second type tells something as well.
	 * @param isWhole Whether they are told of null beside a type as well, and of `Any`.
	 * @return Whether the second tells anything about them.
	 */
	public static function compare(open:Null<CType>, t:Null<CType>, names:Array<String>, given:Array<Null<CType>>, isBare:Bool = false, isWhole:Bool = false):Bool {
		return switch ([open, t]) {
			case [null, _] | [_, null]: false;
			case [CTPath(['Dynamic'], [CTNamed(name, _)]), CTPath(['Null'], [_])] if (isWhole && names.contains(name)):
				given[names.indexOf(name)] ??= t;
				true;
			case [CTPath(['Null'], [inner]) | CTOpt(inner), CTPath(['Null'], [held]) | CTOpt(held)]: compare(inner, held, names, given, isBare, isWhole);
			case [CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner), _] if (!open.match(CTPath(['Dynamic'], _))): compare(inner, t, names, given, isBare, isWhole);
			case [_, CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner)]: compare(open, inner, names, given, isBare, isWhole);
			case [_, CTPath(['Dynamic'], _)] if (!isBare || !mentions(t)): false;
			case [_, CTPath(['Any'], _)] if (!isWhole): false;
			case [CTPath(['Dynamic'], [CTNamed(name, _)]), _]:
				var at:Int = names.indexOf(name);
				if (at >= 0 && given[at] == null)
					given[at] = t;
				at >= 0;
			case [CTPath(['Iterable'] | ['Iterator'], [inner]), CTPath(path, _)] if (path.length > 1 || path[0] != 'Iterable' && path[0] != 'Iterator'):
				var held:Null<CType> = Interp.elementType(t);
				held != null && compare(inner, held, names, given, isBare, isWhole);
			case [CTFun(args, ret), CTFun(others, answer)]:
				var isTold:Bool = false;
				for (i => one in args)
					if (i < others.length)
						isTold = compare(one, others[i], names, given, isBare, isWhole) || isTold;
				compare(ret, answer, names, given, isBare, isWhole) || isTold;
			case [CTPath(_, inner), CTPath(_, held)] if (inner != null && held != null && inner.length == held.length):
				var isTold:Bool = false;
				for (i => one in inner)
					isTold = compare(one, held[i], names, given, isBare, isWhole) || isTold;
				isTold;
			case [CTAnon(fields), CTAnon(held)]:
				var isTold:Bool = false;
				for (field in fields)
					for (one in held)
						if (one.name == field.name)
							isTold = compare(field.t, one.t, names, given, isBare, isWhole) || isTold;
				isTold;
			case _: false;
		}
	}

	/**
	 * @param type A class.
	 * @param given What is given for its type parameters, with full paths, or null.
	 * @return What that gives for those of the class it extends, or null when nothing does.
	 */
	public static function above(type:ScriptedClass, given:Null<Array<CType>>):Null<Array<CType>> {
		return switch (type.decl.extend) {
			case CTPath(_, params) if (params != null):
				var full:Array<CType> = params.map(type.interp.absolute);
				given == null || type.decl.params == null ? full : [for (one in full) filled(one, type.decl.params, given)];
			case _: null;
		}
	}

	/**
	 * @param t The type of a member of the class of the host that a class extends, directly or not.
	 * @param from The class.
	 * @param given What is given for its type parameters, with full paths, or null.
	 * @return The type as it is there.
	 */
	public static function hosted(t:CType, from:ScriptedClass, given:Null<Array<CType>>):CType {
		var at:ScriptedClass = from;
		while (at.extending is ScriptedClass) {
			given = above(at, given);
			at = cast at.extending;
		}

		var held:Null<Array<CType>> = above(at, given);
		var names:Array<String> = held == null ? [] : Members.paramsOf(cast at.extending);
		return names.length == 0 || names.length != held.length ? t : filled(t, names, held);
	}

	/** @return Whether a class has type parameters, or extends one of a script that has. */
	public static function isIn(type:ScriptedClass):Bool {
		var at:Dynamic = type;
		while (at is ScriptedClass) {
			if ((cast at : ScriptedClass).decl.params != null && (cast at : ScriptedClass).decl.params.length > 0)
				return true;
			at = (cast at : ScriptedClass).extending;
		}
		return false;
	}
}
