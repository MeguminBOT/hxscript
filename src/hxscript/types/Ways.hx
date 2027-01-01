package hxscript.types;

import haxe.Constraints.IMap;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Interp;
import hxscript.runtime.Numbers;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

/**
 * The ways a value goes into an abstract and out of it, in the order Haxe looks for them, and how it compares types for
 * that. The types have their full paths. Null is a type nobody knows, which fits everything.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.types.ScriptedEnum)
class Ways {
	/** How many of the things a list or a map holds are looked at to tell its type. */
	static inline var LOOKED_AT:Int = 32;

	/** How many values inside each other are looked at for that. */
	static inline var DEPTH:Int = 4;

	/** How many structures inside each other are compared. */
	static inline var COMPARED:Int = 64;

	static final NONE:Array<CType> = [];

	static final INT:CType = CTPath(['Int'], null);

	static final FLOAT:CType = CTPath(['Float'], null);

	static final BOOL:CType = CTPath(['Bool'], null);

	static final TEXT:CType = CTPath(['String'], null);

	/** The abstract as a type. */
	public final self:CType;

	/** What it is declared `from`. */
	final from:Array<CType>;

	/** What it is declared `to`. */
	final to:Array<CType>;

	/** What each function marked `@:from` takes. */
	final takes:Array<CType>;

	/** What each function marked `@:to` gives, null where that is not written. */
	final gives:Array<Null<CType>>;

	/** @param owner An abstract whose module knows the names in its types by now. */
	public function new(owner:ScriptedAbstract) {
		var reader:Interp = owner.impl.interp;
		self = CTPath(owner.path.split('.'), null);
		from = [for (t in owner.from) reader.absolute(t)];
		to = [for (t in owner.to) reader.absolute(t)];
		takes = [for (one in owner.conversions) one.takes == null ? CTPath(['Dynamic'], null) : reader.absolute(one.takes)];
		gives = [for (one in owner.givers) one.gives == null ? null : reader.absolute(one.gives)];
	}

	/**
	 * Looks for how Haxe takes a value of one type for one of another: two rounds, one for what is the very type and one for
	 * what is taken for it. In each the types an abstract is declared `to` and `from` come before its functions.
	 *
	 * @param a What there is.
	 * @param b What is wanted.
	 * @param out The abstract the first one is, or null.
	 * @param held What is given for the type parameters of that, or null.
	 * @param into The abstract the second one is, or null.
	 * @param given What is given for the type parameters of that, or null.
	 * @param reader Who knows the names in both.
	 * @param isLiteral Whether the first is the type of a structure written there.
	 * @return The way, or null when there is none.
	 */
	public static function between(a:CType, b:CType, out:Null<ScriptedAbstract>, held:Null<Array<CType>>, into:Null<ScriptedAbstract>,
			given:Null<Array<CType>>, reader:Interp, isLiteral:Bool = false):Null<Way> {
		if (Interp.isAnyType(a) || Interp.isAnyType(b))
			return new Way(into ?? out, null);

		var left:Array<CType> = out == null ? NONE : filled(out.ways.to, out, held);
		var right:Array<CType> = into == null ? NONE : filled(into.ways.from, into, given);
		var gives:Array<Null<CType>> = out == null ? NONE : filled(out.ways.gives, out, held);
		var takes:Array<CType> = into == null ? NONE : filled(into.ways.takes, into, given);

		for (isExact in [true, false]) {
			for (t in left)
				if (!isAnything(t) && (isExact ? equal(t, b, false, reader) : unifies(t, b, reader)))
					return new Way(out, null);
			for (t in right)
				if (!isAnything(t) && (isExact ? equal(a, t, true, reader) : unifies(a, t, reader, isLiteral)))
					return new Way(into, null);
			for (i => t in gives)
				if (t != null && !isAnything(t) && (isExact ? equal(t, b, false, reader) : unifies(t, b, reader)))
					return new Way(out, out.givers[i].name);
			for (i => t in takes)
				if (!isAnything(t) && (isExact ? equal(a, t, false, reader) : unifies(a, t, reader, isLiteral)))
					return new Way(into, into.conversions[i].name);
		}
		return null;
	}

	/** @return Every type an abstract takes, by its `from` or by a function, with what is given for its type parameters. */
	public static function into(of:ScriptedAbstract, given:Null<Array<CType>>):Array<CType> {
		return filled(of.ways.from.concat(of.ways.takes), of, given);
	}

	/** @return Types of an abstract with what is given for its type parameters. */
	static function filled(types:Array<Null<CType>>, of:ScriptedAbstract, given:Null<Array<CType>>):Array<Null<CType>> {
		return given == null ? types : [for (t in types) t == null || !TypeParams.mentions(t) ? t : TypeParams.filled(t, of.params(), given)];
	}

	/** @return Whether a type is `Any`, which Haxe takes for a type of its own where it looks for a conversion. */
	static inline function isAnything(t:CType):Bool {
		return t.match(CTPath(['Any'], _));
	}

	/**
	 * @param v A value.
	 * @param depth How many others it is in.
	 * @return The type it shows to be of, or null when it does not show.
	 */
	public static function typeOf(v:Dynamic, depth:Int = 0):Null<CType> {
		if (v == null || depth > DEPTH)
			return null;
		if (v is AbstractValue)
			return Shapes.ofBox(v);

		var noted:Null<CType> = Shapes.of(v);
		if (noted != null)
			return noted;

		switch (Numbers.kind(v)) {
			case Numbers.INT:
				return INT;
			case Numbers.FLOAT:
				return FLOAT;
			case _:
		}

		if (v is String)
			return TEXT;
		if (v is Bool)
			return BOOL;

		if (v is Array) {
			var list:Array<Dynamic> = v;
			var of:Null<CType> = null;
			for (i in 0...(list.length < LOOKED_AT ? list.length : LOOKED_AT))
				of = joined(of, typeOf(list[i], depth + 1));
			return CTPath(['Array'], of == null ? null : [of]);
		}

		if (v is IMap) {
			var key:Null<CType> = null;
			var of:Null<CType> = null;
			var left:Int = LOOKED_AT;
			for (one => held in (v : IMap<Dynamic, Dynamic>)) {
				key = joined(key, typeOf(one, depth + 1));
				of = joined(of, typeOf(held, depth + 1));
				if (--left == 0)
					break;
			}
			return CTPath(['Map'], key == null ? null : [key, of]);
		}

		if (ReflectProxy.isFunction(v) || TypeTools.isClass(v) || TypeTools.isEnumType(v))
			return null;
		if (v is ScriptedEnumValue || Reflect.isEnumValue(v))
			return enumOf(v, depth);

		var type:Dynamic = TypeProxy.getClass(v);
		if (type != null) {
			var path:Null<String> = TypeTools.pathOf(type);
			return path == null ? null : CTPath(path.split('.'), null);
		}
		return CTAnon([for (name in Reflect.fields(v)) {name: name, t: typeOf(ReflectProxy.field(v, name), depth + 1)}]);
	}

	/** @return The type a value shows to be of, with `Dynamic` for each part that does not show, or null when nothing does. */
	public static function shownBy(v:Dynamic):Null<CType> {
		return whole(typeOf(v));
	}

	/** @return A type with `Dynamic` for each part of it that is not known. */
	static function whole(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(path, params) if (params != null): CTPath(path, [for (one in params) whole(one) ?? CTPath(['Dynamic'], null)]);
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: whole(field.t) ?? CTPath(['Dynamic'], null)}]);
			case _: t;
		}
	}

	/** @return The type of a value of an enum, with what its arguments say of the type parameters of a script's one. */
	static function enumOf(v:Dynamic, depth:Int):Null<CType> {
		var type:Dynamic = TypeProxy.getEnum(v);
		var path:Null<String> = type == null ? null : TypeTools.pathOf(type);
		if (path == null)
			return null;

		var declared:Null<ScriptedEnum> = type is ScriptedEnum ? cast type : #if (hxscript_cppia || hxscript_hl) TypeProxy.environment?.enumOf(v) #else null #end;
		var names:Array<String> = declared?.decl.params ?? [];
		var given:Array<Null<CType>> = [for (_ in names) null];
		if (names.length > 0) {
			var takes:Null<Array<Argument>> = declared.constructs.get(TypeProxy.enumConstructor(v))?.arguments;
			for (i => arg in TypeProxy.enumParameters(v)) {
				var t:Null<CType> = typeOf(arg, depth + 1);
				if (t != null && takes != null && takes[i] != null && takes[i].t != null)
					TypeParams.compare(takes[i].t, t, names, given);
			}
		}
		return CTPath(path.split('.'), names.length == 0 ? null : given);
	}

	/** @return The type of what a list holds that has both in it. */
	static function joined(a:Null<CType>, b:Null<CType>):Null<CType> {
		return switch ([a, b]) {
			case [null, t] | [t, null]: t;
			case [CTPath(['Int'] | ['Float'], _), CTPath(['Int'] | ['Float'], _)]: a.match(CTPath(['Int'], _)) ? b : a;
			case [CTPath(p, _), CTPath(q, _)]: p.join('.') == q.join('.') ? a : null;
			case [CTAnon(_), CTAnon(_)]: a;
			case _: CTPath(['Dynamic'], null);
		}
	}

	/** @return A type without what says that null may stand there, and what a typedef stands for. */
	public static function opened(t:Null<CType>, reader:Interp):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): opened(inner, reader);
			case CTPath(_, _): reader.behind(t) ?? t;
			case _: t;
		}
	}

	/**
	 * @param a What there is.
	 * @param b What is declared.
	 * @param takesAll Whether `Dynamic` in what is declared is the same as anything.
	 * @param reader Who knows the names in them.
	 * @param inside The structures both are in, or null.
	 * @return Whether both are the same type. A null beside either makes no difference.
	 */
	public static function equal(a:Null<CType>, b:Null<CType>, takesAll:Bool, reader:Interp, ?inside:Compared):Bool {
		var one:Null<CType> = a;
		var other:Null<CType> = b;
		a = opened(a, reader);
		b = opened(b, reader);
		return switch ([a, b]) {
			case [null, _] | [CTPath(['Dynamic'], [CTNamed(_, _)]), _] | [_, CTPath(['Dynamic'], [CTNamed(_, _)])]: true;
			case [_, null]: false;
			case [CTPath(['Dynamic'], _), CTPath(['Dynamic'], _)]: true;
			case [_, CTPath(['Dynamic'], _)]: takesAll;
			case [CTFun(p, x), CTFun(q, y)]:
				var mine:Array<CType> = p.filter(isGiven);
				var others:Array<CType> = q.filter(isGiven);
				mine.length == others.length && equal(told(x, mine, others), y, takesAll, reader, inside) && allEqual(mine, others, takesAll, reader, inside);
			case [CTAnon(p), CTAnon(q)]:
				if (p.length != q.length)
					return false;
				if (isCompared(one, other, inside))
					return true;
				var within:Compared = {a: one, b: other, above: inside, depth: inside == null ? 1 : inside.depth + 1};
				Lambda.foreach(p, function(field:{name:String, t:CType, ?meta:Metadata}):Bool {
					var held = Lambda.find(q, one -> one.name == field.name);
					return held != null && equal(field.t, held.t, takesAll, reader, within);
				});
			case [CTPath(p, x), CTPath(q, y)]: p.join('.') == q.join('.') && (x == null || y == null || allEqual(x, y, takesAll, reader, inside));
			case _: false;
		}
	}

	static function allEqual(a:Array<CType>, b:Array<CType>, takesAll:Bool, reader:Interp, inside:Null<Compared>):Bool {
		for (i => one in a)
			if (i < b.length && !equal(one, b[i], takesAll, reader, inside))
				return false;
		return true;
	}

	/** @return Whether two structures are being compared already, as those that name themselves are inside themselves. */
	static function isCompared(a:Null<CType>, b:Null<CType>, inside:Null<Compared>):Bool {
		if (inside != null && inside.depth >= COMPARED)
			return true;

		var at:Null<Compared> = inside;
		while (at != null) {
			if (isAlike(at.a, a) && isAlike(at.b, b))
				return true;
			at = at.above;
		}
		return false;
	}

	/** @return Whether two types are written the same way. A null beside either makes no difference. */
	public static function isAlike(a:Null<CType>, b:Null<CType>):Bool {
		return switch ([a, b]) {
			case [CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner), _]: isAlike(inner, b);
			case [_, CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner)]: isAlike(a, inner);
			case [CTPath(p, x), CTPath(q, y)]:
				if (p.join('.') != q.join('.') || (x == null ? 0 : x.length) != (y == null ? 0 : y.length))
					return false;
				if (x != null)
					for (i => one in x)
						if (!isAlike(one, y[i]))
							return false;
				true;
			case _: a == b;
		}
	}

	/** @return What a function gives, which is what it takes as one of its arguments where that has no type. */
	static function told(gives:CType, takes:Array<CType>, others:Array<CType>):CType {
		switch (gives) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]) if (name != ''):
				for (i => one in takes)
					if (one.match(CTPath(['Dynamic'], [CTNamed(_ == name => true, _)])))
						return others[i];
			case _:
		}
		return gives;
	}

	/** @return Whether a type among the parameters of a function stands for one. */
	static inline function isGiven(t:CType):Bool {
		return !t.match(CTPath(['Void'], _));
	}

	/** @return Whether Haxe takes a value of one type where another one is declared, also by a function of an abstract. */
	public static function isTaken(a:CType, b:CType, reader:Interp):Bool {
		return unifies(a, b, reader) || between(a, b, reader.abstractNamed(a), givenIn(a, reader), reader.abstractNamed(b), givenIn(b, reader), reader) != null;
	}

	/** @return What is given for the type parameters of a type, or null. */
	static function givenIn(t:CType, reader:Interp):Null<Array<CType>> {
		return switch (opened(t, reader)) {
			case CTPath(_, params) if (params != null && params.length > 0): params;
			case _: null;
		}
	}

	/**
	 * @param a What there is.
	 * @param b What is wanted.
	 * @param reader Who knows the names in them.
	 * @param isLiteral Whether the first is the type of a structure written there, which may lack an optional field.
	 * @param inside The structures both are in, or null.
	 * @return Whether Haxe takes one for the other without a function an abstract has for that. Of two abstracts only one
	 *         that is `@:transitive` leads on to what it is declared `from` or `to`.
	 */
	public static function unifies(a:Null<CType>, b:Null<CType>, reader:Interp, isLiteral:Bool = false, ?inside:Compared):Bool {
		var one:Null<CType> = a;
		var other:Null<CType> = b;
		a = opened(a, reader);
		b = opened(b, reader);
		return switch ([a, b]) {
			case [CTPath(['Void'], _), CTPath(['Void'], _)]: true;
			case [CTPath(['Void'], _), _] | [_, CTPath(['Void'], _)]: false;
			case [null, _] | [_, null] | [CTPath(['Dynamic'], _), _] | [_, CTPath(['Dynamic'] | ['Class'] | ['Enum'], _)]: true;
			case [CTPath(['Int'], _), CTPath(['Float'], _)]: true;
			case [CTFun(p, x), CTFun(q, y)]:
				var mine:Array<CType> = p.filter(isGiven);
				var others:Array<CType> = q.filter(isGiven);
				mine.length == others.length && (y.match(CTPath(['Void'], _)) || unifies(told(x, mine, others), y, reader, false, inside))
					&& Lambda.foreach([for (i => one in mine) unifies(others[i], one, reader, false, inside)], isTaken -> isTaken);
			case [CTFun(_, _), CTPath(path, _)]: path[path.length - 1] == 'Function';
			case [CTAnon(p), CTAnon(q)]:
				var within:Compared = {a: one, b: other, above: inside, depth: inside == null ? 1 : inside.depth + 1};
				isCompared(one, other, inside) || Lambda.foreach(q, function(field:{name:String, t:CType, ?meta:Metadata}):Bool {
					var held = Lambda.find(p, one -> one.name == field.name);
					if (held == null)
						return isLiteral && ExprTools.isOptionalField(field);
					return held.t == null || held.t.match(CTPath(['Dynamic'], _)) || equal(held.t, field.t, true, reader, within);
				});
			case [CTPath(['Int'] | ['Float'] | ['Bool'], _), CTAnon(_)]: false;
			case [CTPath(_, _), CTAnon(_)]: true;
			case [CTPath(['Array'], x), CTPath(['Iterable'], y)]: x == null || y == null || equal(x[0], y[0], true, reader, inside);
			case [CTPath(p, x), CTPath(q, y)]:
				p.join('.') == q.join('.') ? x == null || y == null || allEqual(x, y, true, reader, inside) : leads(p, q, a, b, reader);
			case _: false;
		}
	}

	/** @return Whether a type of one name is taken for one of another. */
	static function leads(p:Array<String>, q:Array<String>, a:CType, b:CType, reader:Interp):Bool {
		var name:String = q[q.length - 1];
		if (name == 'IMap')
			return p[p.length - 1] == 'Map';

		var one:Dynamic = reader.typeNamed(p.join('.'));
		if (name == 'EnumValue')
			return one is ScriptedEnum || TypeTools.isEnumType(one);

		var other:Dynamic = reader.typeNamed(q.join('.'));
		if (!(one is ScriptedAbstract || other is ScriptedAbstract))
			return isBelow(one, other);

		if (one is ScriptedAbstract && (cast one : ScriptedAbstract).isTransitive())
			for (t in (cast one : ScriptedAbstract).to)
				if (unifies((cast one : ScriptedAbstract).impl.interp.absolute(t), b, reader))
					return true;
		if (other is ScriptedAbstract && (cast other : ScriptedAbstract).isTransitive())
			for (t in (cast other : ScriptedAbstract).from)
				if (unifies(a, (cast other : ScriptedAbstract).impl.interp.absolute(t), reader))
					return true;
		return false;
	}

	/** @return Whether a class or an interface is another one or comes from it. */
	static function isBelow(one:Dynamic, other:Dynamic):Bool {
		if (one == null || other == null)
			return false;
		if (one is ScriptedInterface)
			return other is ScriptedInterface && (one == other || (cast one : ScriptedInterface).extendsInterface(cast other));

		if (one is ScriptedClass) {
			if (other is ScriptedInterface)
				return (cast one : ScriptedClass).implementsInterface(cast other);
			if (other is ScriptedClass)
				return (cast one : ScriptedClass).isOrExtends(cast other);
			one = (cast one : ScriptedClass).hostClass();
		}

		while (one != null) {
			if (one == other)
				return true;
			one = one is Class ? Type.getSuperClass(one) : null;
		}
		return false;
	}
}

/** Two structures that are being compared, and those they are in. */
private typedef Compared = {a:Null<CType>, b:Null<CType>, above:Null<Compared>, depth:Int};
