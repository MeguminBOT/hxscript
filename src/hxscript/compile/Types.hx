package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.runtime.Interp;
import hxscript.runtime.Origin;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Spot;
import hxscript.types.IScriptedType;
import hxscript.types.Members;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.ScriptedTypedef;
import hxscript.types.TypeParams;
import hxscript.types.TypeTools;

/** How surely a value of one kind can be given where another is wanted. */
enum abstract Fit(Int) {
	/** It cannot. */
	var No = 0;

	/** Only the value itself tells. */
	var Maybe = 1;

	/** It can. */
	var Yes = 2;

	/**
	 * @param other Another answer.
	 * @return The less sure one of both.
	 */
	public inline function and(other:Fit):Fit {
		return this < (cast other : Int) ? cast this : other;
	}
}

/** What the types written in a script mean, and what can be told from them. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedInterface)
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.types.ScriptedTypedef)
@:access(hxscript.runtime.Interp)
class Types {
	/** How often a type may stand inside itself before what is further in counts as unknown. */
	static inline var DEPTH:Int = 3;

	/** The typedefs that are being followed. */
	static var following:Array<ScriptedTypedef> = [];

	/** The abstracts that are being opened. */
	static var opening:Array<ScriptedAbstract> = [];

	/** The structures that are being compared, each followed by the one it is compared with. */
	static var comparing:Array<Structure> = [];

	/** Forgets what was being followed when something went wrong. */
	public static function restart():Void {
		following = [];
		opening = [];
		comparing = [];
	}

	/** @return Whether something stands as often in a list as a type may stand inside itself. */
	static function isDeep<T>(list:Array<T>, one:T):Bool {
		var count:Int = 0;
		for (other in list)
			if (other == one)
				count++;
		return count >= DEPTH;
	}

	/** @return What comes of comparing two structures, or `known` when they are being compared already. */
	static function comparison<T>(a:Structure, b:Structure, known:T, compare:Void->T):T {
		for (i in 0...comparing.length >> 1)
			if (comparing[i * 2].fields == a.fields && comparing[i * 2 + 1].fields == b.fields)
				return known;

		comparing.push(a);
		comparing.push(b);
		var found:T = compare();
		comparing.pop();
		comparing.pop();
		return found;
	}

	/**
	 * @param t A type as it is written.
	 * @param within Whose names it is written with.
	 * @param bound What is put in for the type parameters in reach.
	 * @return What it says about a value.
	 */
	public static function kindOf(t:Null<CType>, within:Null<Interp>, ?bound:Map<String, Kind>):Kind {
		return switch (t) {
			case null: KUnknown;
			case CTParent(inner) | CTNamed(_, inner): kindOf(inner, within, bound);
			case CTOpt(inner) | CTPath(['Null'], [inner]): nullable(kindOf(inner, within, bound));
			case CTPath(['Dynamic'], [CTNamed(name, by)]):
				var open:Kind = KParameter(name, constraint(by, within, bound));
				bound == null ? open : substitute(open, bound);
			case CTPath(['Dynamic'] | ['Class'] | ['Enum'], _): KAny;
			case CTPath(['Any'], _): KSealed;
			case CTPath(['Void'], _): KVoid;
			case CTPath(['Int'], _): KInt;
			case CTPath(['Float'] | ['Single'], _): KFloat;
			case CTPath(['Bool'], _): KBool;
			case CTPath(['String'], _): KText;
			case CTPath(['PosInfos'] | ['haxe', 'PosInfos'], _): KStructure(Structure.position());
			case CTPath(['Array'], [of]):
				var held:Kind = kindOf(of, within, bound);
				KArray(held, !of.match(CTPath(['Single'], _)) && isFixed(held));
			case CTPath(['Map'] | ['haxe', 'ds', 'Map'], [key, of]) if (within == null || within.ownMap('Map') == null):
				KMap(kindOf(key, within, bound), kindOf(of, within, bound));
			case CTPath(path, params):
				var given:Array<Kind> = params == null ? [] : [for (param in params) kindOf(param, within, bound)];
				within == null ? (walking(path.join('.'), given) ?? KHost(path.join('.'), given)) : named(path.join('.'), given, within);
			case CTFun(args, ret):
				KCallable([
					for (i => arg in args)
						if (!(args.length == 1 && arg.match(CTPath(['Void'], _)))) takes(arg, i, within, bound)
				], kindOf(ret, within, bound));
			case CTAnon(fields): KStructure(new Structure(fields, within, bound));
			case CTIntersect(types): intersection(types, within, bound);
			case CTExpr(e): KConstant(e);
		}
	}

	/** @return What a type parameter is constrained to, or null where that says nothing. */
	static function constraint(t:CType, within:Null<Interp>, bound:Null<Map<String, Kind>>):Null<Kind> {
		if (t.match(CTPath(['Dynamic'], null)))
			return null;

		var kind:Kind = solid(kindOf(t, within, bound));
		return switch (kind) {
			case KParameter(_, by): by;
			case KUnknown | KAny | KSealed | KVoid | KNothing | KNever | KOpen(_): null;
			case _: kind;
		}
	}

	/**
	 * @param kind A type parameter of a function that nothing the function is given tells, or null of it.
	 * @param t What is written for it.
	 * @param within The interpreter of the type that declares the function.
	 * @param bound What is put in for the other type parameters.
	 * @return It with what it is constrained to then. One whose constraint names something that is not known says nothing.
	 */
	public static function constrained(kind:Kind, t:Null<CType>, within:Interp, bound:Map<String, Kind>):Kind {
		return switch ([kind, t]) {
			case [KParameter(name, by), CTPath(['Dynamic'], [CTNamed(_, written)])] if (by != null && !bound.exists(name)):
				KParameter(name, isKnown(written, within, bound) ? constraint(written, within, bound) : null);
			case [KNull(of), CTPath(['Null'], [inner])]: nullable(constrained(of, inner, within, bound));
			case _: kind;
		}
	}

	/** @return Whether everything a constraint names is known. */
	static function isKnown(t:CType, within:Interp, bound:Map<String, Kind>):Bool {
		return switch (t) {
			case CTIntersect(types): !Lambda.exists(types, one -> !isKnown(one, within, bound));
			case _: !solid(kindOf(t, within, bound)).match(KUnknown | KAny | KParameter(_));
		}
	}

	/** @return What a value of a type parameter is by what that is constrained to, or null for any other kind and where that says nothing. */
	public static function constraintOf(kind:Kind):Null<Kind> {
		return switch (kind) {
			case KParameter(_, by): by;
			case KNull(of):
				var by:Null<Kind> = constraintOf(of);
				by == null ? null : nullable(by);
			case _: null;
		}
	}

	/** One argument of a function type. */
	static function takes(arg:CType, at:Int, within:Null<Interp>, bound:Null<Map<String, Kind>>):Parameter {
		return switch (arg) {
			case CTOpt(inner): {name: 'arg$at', kind: nullable(kindOf(inner, within, bound)), opt: true, isKept: TypeParams.isName(inner)};
			case CTNamed(name, inner):
				var made:Parameter = takes(inner, at, within, bound);
				{name: name, kind: made.kind, opt: made.opt, rest: made.rest, isKept: made.isKept};
			case CTPath(['Rest'] | ['haxe', 'Rest'], [of]): {name: 'arg$at', kind: KArray(kindOf(of, within, bound), false), opt: false, rest: true};
			case _: {name: 'arg$at', kind: kindOf(arg, within, bound), opt: false, isKept: TypeParams.isName(arg)};
		}
	}

	/** What `A & B` says: the fields of all of them, or the class among them. */
	static function intersection(types:Array<CType>, within:Null<Interp>, bound:Null<Map<String, Kind>>):Kind {
		var fields:Array<{name:String, t:CType, ?meta:Metadata}> = [];
		var kinds:Map<String, Kind> = [];
		var parts:Array<Kind> = [for (type in types) kindOf(type, within, bound)].filter(kind -> kind != KUnknown);
		if (parts.length == 1)
			return parts[0];

		for (kind in parts)
			switch (kind) {
				case KStructure(shape):
					for (field in shape.fields) {
						fields.push(field);
						kinds.set(field.name, shape.kindOf(field.name));
					}
				case KInterface(type, params):
					for (name in type.requiredFields())
						if (!kinds.exists(name)) {
							fields.push({name: name, t: null});
							kinds.set(name, memberKind(type, params, name));
						}
				case other: return other;
			}

		return KStructure(new Structure(fields, null, null, kinds));
	}

	/** @return What a member an interface asks for holds, or null when it asks for none of that name. */
	public static function memberKind(type:ScriptedInterface, params:Array<Kind>, name:String):Null<Kind> {
		var found:Null<{by:ScriptedInterface, field:FieldDecl}> = type.required(name);
		if (found == null)
			return null;

		var bound:Map<String, Kind> = found.by == type ? bind(type.decl.params, params) : [];
		return substitute(switch (found.field.kind) {
			case KVar(v): kindOf(v.type, found.by.interp);
			case KFunction(fn): KCallable(parameters(fn.args, found.by.interp), kindOf(fn.ret, found.by.interp));
		}, bound);
	}

	/** What a path leads to. */
	static function named(path:String, params:Array<Kind>, within:Interp):Kind {
		var alias:Null<ScriptedTypedef> = within.typedefNamed(path);
		if (alias != null) {
			if (isDeep(following, alias))
				return KUnknown;
			following.push(alias);
			var found:Kind = meant(alias, params, within);
			following.pop();
			return found;
		}

		var type:Dynamic = within.typeNamed(path);
		return (params.length > 0 && !(type is IScriptedType) ? walking(path, params) : null) ?? typed(type, params);
	}

	/** @return What the types of the root package say that name something to walk, or null for any other. */
	static function walking(path:String, params:Array<Kind>):Null<Kind> {
		inline function pair():Kind
			return KStructure(Structure.of([{name: 'key', kind: params[0]}, {name: 'value', kind: params[params.length - 1]}]));

		return switch (path) {
			case 'Iterator': steps(params[0]);
			case 'Iterable': KStructure(Structure.of([{name: 'iterator', kind: KCallable([], steps(params[0]))}]));
			case 'KeyValueIterator': steps(pair());
			case 'KeyValueIterable': KStructure(Structure.of([{name: 'keyValueIterator', kind: KCallable([], steps(pair()))}]));
			case _: null;
		}
	}

	/** @return Something that is asked whether there is more, and for the next one then. */
	static function steps(of:Kind):Kind {
		return KStructure(Structure.of([{name: 'hasNext', kind: KCallable([], KBool)}, {name: 'next', kind: KCallable([], of)}]));
	}

	/** What a typedef stands for. */
	static function meant(alias:ScriptedTypedef, params:Array<Kind>, within:Interp):Kind {
		var reader:Interp = alias.checker ?? alias.module?.interp ?? within;
		var put:Map<String, Kind> = bind(alias.decl.params, params);
		var brings:Null<Array<Dynamic>> = ScriptedTypedef.isBringing ? alias.extensions(reader.environment) : null;

		return switch (alias.decl.t) {
			case CTPath(path, _) if (reader.typedefNamed(path.join('.')) == alias): typed(alias.alias, params);
			case CTAnon(_) | CTIntersect(_) if (alias.structFieldTypes != null): KStructure(brings == null ? new Structure(alias.structFieldTypes, reader, put) : new Structure(alias.structFieldTypes, reader, put).bringing(brings));
			case t: switch (kindOf(t, reader, put)) {
					case KStructure(shape) if (brings != null): KStructure(shape.bringing(brings));
					case found: found;
				}
		}
	}

	/**
	 * @param names The type parameters of a declaration.
	 * @param given What is given for them.
	 * @return What is put in for each.
	 */
	public static function bind(names:Null<Array<String>>, given:Array<Kind>):Map<String, Kind> {
		return names == null ? [] : [for (i => name in names) name => i < given.length ? given[i] : KUnknown];
	}

	/**
	 * @param type A type of a script or of the host.
	 * @param params What is given for its type parameters.
	 * @return What it says about a value.
	 */
	public static function typed(type:Dynamic, params:Array<Kind>):Kind {
		if (type == null)
			return KUnknown;
		if (type is ScriptedClass)
			return KClass(cast type, params);
		if (type is ScriptedInterface)
			return KInterface(cast type, params);
		if (type is ScriptedEnum)
			return KEnum(cast type, params);
		if (type is ScriptedAbstract)
			return KAbstract(cast type, params);
		if (type is ScriptedTypedef)
			return KUnknown;
		if (TypeTools.isEnumType(type))
			return KHost(Type.getEnumName(type), params);
		if (!TypeTools.isClass(type))
			return KUnknown;

		return switch (Type.getClassName(type)) {
			case null: KUnknown;
			case 'String': KText;
			case 'Array': KArray(params.length > 0 ? params[0] : KUnknown, params.length > 0 && isFixed(params[0]));
			case 'Int': KInt;
			case 'Float': KFloat;
			case 'haxe.IMap' if (params.length == 2): KMap(params[0], params[1]);
			case path: KHost(path, params);
		}
	}

	/**
	 * @param kind A kind.
	 * @return The same, or null beside it.
	 */
	public static function nullable(kind:Kind):Kind {
		return switch (kind) {
			case KUnknown | KAny | KSealed | KNothing | KVoid | KNever | KNull(_): kind;
			case _: KNull(kind);
		}
	}

	/**
	 * What a value may be taken for that comes out of something no type was written for. Anything may have been put
	 * there by a script Haxe would refuse, so of numbers, texts and conditions only the value itself tells.
	 *
	 * @param kind What was put there first.
	 * @return What is still known of what comes out.
	 */
	public static function kept(kind:Kind):Kind {
		return switch (kind) {
			case KNothing | KVoid | KNever | KCaught(_): KUnknown;
			case _: kind;
		}
	}

	/** @return Whether null is among what a value of a kind can be. */
	public static function mayBeNull(kind:Kind):Bool {
		return kind.match(KNull(_)) || isOpen(kind);
	}

	/**
	 * @param kind What something begins with of which no type is written.
	 * @param levels At which levels a script gives it the word `null` or compares it with that, as bits, see `Spot.nulled`.
	 * @return What it holds, which is null beside a number or a truth value there.
	 */
	public static function holding(kind:Kind, levels:Int):Kind {
		return switch (kind) {
			case _ if (levels == 0): kind;
			case KInt | KFloat | KBool if (Spot.isNulled(levels)): KNull(kind);
			case KNull(of): nullable(holding(of, levels));
			case KArray(of, isFixed):
				var held:Kind = holding(of, Spot.inside(levels, false));
				KArray(held, isFixed && same(held, of));
			case KMap(key, of): KMap(key, holding(of, Spot.inside(levels, true)));
			case _: kind;
		}
	}

	/**
	 * @param kind A kind.
	 * @return It without the null beside it.
	 */
	public static function solid(kind:Kind):Kind {
		return switch (kind) {
			case KNull(of): solid(of);
			case _: kind;
		}
	}

	/**
	 * @param kind A kind.
	 * @return What a value of it is once the program runs, where an abstract is what lies underneath.
	 */
	public static function plain(kind:Kind):Kind {
		return switch (kind) {
			case KNull(of): nullable(plain(of));
			case KAbstract(type, params): loosened(opened(type, params));
			case KArray(of, fixed): KArray(plain(of), fixed);
			case KMap(key, of): KMap(plain(key), plain(of));
			case _: kind;
		}
	}

	/** @return What a value of an abstract is in the end. */
	static function opened(type:ScriptedAbstract, params:Array<Kind>):Kind {
		if (isDeep(opening, type))
			return KUnknown;
		opening.push(type);
		var found:Kind = plain(underneath(type, params));
		opening.pop();
		return found;
	}

	/**
	 * @param type A script's abstract.
	 * @param params What is given for its type parameters.
	 * @return The type it is declared over.
	 */
	public static function underneath(type:ScriptedAbstract, params:Array<Kind>):Kind {
		return kindOf(type.decl.underlying, type.impl?.interp, bind(type.decl.params, params));
	}

	/**
	 * @param kind A kind.
	 * @return Whether it is a number or a condition, which are never null where a type says so.
	 */
	public static inline function isBasic(kind:Kind):Bool {
		return kind == KInt || kind == KFloat || kind == KBool;
	}

	/**
	 * @param kind A kind.
	 * @return It the way it is written in a script.
	 */
	public static function describe(kind:Kind):String {
		return StringTools.replace(new hxscript.syntax.Printer().typeToString(written(kind)), '@', '');
	}

	/**
	 * @param kind A kind.
	 * @return Whether it is an abstract's, or null beside one.
	 */
	public static function isAbstract(kind:Kind):Bool {
		return switch (solid(kind)) {
			case KAbstract(_, _): true;
			case _: false;
		}
	}

	/**
	 * @param kind A kind.
	 * @param isNever Whether only one counts that is never null, which `Null<..>` underneath an abstract keeps it from.
	 * @return Whether it is an abstract that has a `haxe.Int64` underneath in the end, or that itself.
	 */
	public static function isLong(kind:Kind, isNever:Bool = false):Bool {
		return switch (isNever ? kind : solid(kind)) {
			case KAbstract(type, _) if (type.isLong): true;
			case KAbstract(type, params) if (!isDeep(opening, type)):
				opening.push(type);
				var found:Bool = isLong(underneath(type, params), isNever);
				opening.pop();
				found;
			case _: false;
		}
	}

	/** @return Whether null is never there where that is declared: for a number, a truth value and an abstract over one. */
	public static function isFilled(kind:Kind):Bool {
		return isBasic(plain(kind)) || isLong(kind, true);
	}

	/** @return Whether two kinds are that of values of the same abstract, whatever its type parameters stand for. */
	public static function isSameAbstract(a:Kind, b:Kind):Bool {
		return switch ([solid(a), solid(b)]) {
			case [KAbstract(x, _), KAbstract(y, _)]: x == y;
			case _: false;
		}
	}

	/** @return Whether a type parameter is named anywhere in it. */
	public static function isFree(kind:Kind):Bool {
		return switch (kind) {
			case KParameter(_): true;
			case KNull(of) | KArray(of, _): isFree(of);
			case KMap(key, of): isFree(key) || isFree(of);
			case KCallable(args, gives): isFree(gives) || Lambda.exists(args, arg -> isFree(arg.kind));
			case KAbstract(_, params): Lambda.exists(params, isFree) && isFree(plain(kind));
			case KClass(_, params) | KInterface(_, params) | KEnum(_, params) | KHost(_, params):
				Lambda.exists(params, isFree);
			case KStructure(shape): comparison(shape, shape, false, () -> Lambda.exists(shape.fields, field -> isFree(shape.kindOf(field.name))));
			case _: false;
		}
	}

	/**
	 * @return Whether a type parameter decides what a value is kept as. An object is one of its class whatever the
	 *         parameters of that stand for.
	 */
	public static function isUnplaced(kind:Kind):Bool {
		return switch (kind) {
			case KClass(_, _) | KInterface(_, _) | KEnum(_, _) | KHost(_, _): false;
			case KNull(of): isUnplaced(of);
			case _: isFree(kind);
		}
	}

	/** @return What it is by what was told so far, where that is left open as a whole. */
	public static function known(kind:Kind):Kind {
		return switch (kind) {
			case KOpen(slot): slot.kind == null ? (slot.isAnswer ? kind : KUnknown) : known(slot.kind);
			case KNull(KOpen(slot)): slot.kind == null ? (slot.isAnswer ? kind : KUnknown) : nullable(known(slot.kind));
			case _: kind;
		}
	}

	/**
	 * @param before What a list was said to hold.
	 * @param now What is known of that by now.
	 * @param isFixed Whether it was said to keep its elements as that.
	 * @return The list, which was not stored the way the elements are if that was only told later.
	 */
	public static function listOf(before:Kind, now:Kind, isFixed:Bool):Kind {
		return KArray(now, isFixed && (Access.isStoredAs(before) || !Access.isStoredAs(now)));
	}

	/** @return It with what was told of all that was left open in it. */
	public static function settled(kind:Kind):Kind {
		return switch (kind) {
			case KOpen(slot): slot.kind == null ? kind : settled(slot.kind);
			case KNull(of): nullable(settled(of));
			case KArray(of, isFixed): listOf(of, settled(of), isFixed);
			case KMap(key, of): KMap(settled(key), settled(of));
			case KClass(type, params): KClass(type, params.map(settled));
			case KHost(path, params): KHost(path, params.map(settled));
			case _: kind;
		}
	}

	/** @return The type parameter of a kind at a place, without null: what a list holds, or the key and the value of a map. Null where there is none. */
	public static function paramAt(kind:Null<Kind>, at:Int):Null<Kind> {
		return kind == null ? null : switch (solid(kind)) {
			case KArray(of, _) if (at == 0): solid(of);
			case KMap(key, of) if (at < 2): solid(at == 0 ? key : of);
			case KClass(_, params) | KHost(_, params) if (at < params.length): solid(params[at]);
			case _: null;
		}
	}

	/** @return It with what was put first where it was left open, see `Slot.begun`. */
	public static function begun(kind:Kind):Kind {
		return switch (kind) {
			case KOpen(slot): slot.kind == null ? slot.begun() ?? kind : begun(slot.kind);
			case KNull(of): nullable(begun(of));
			case KArray(of, isFixed): KArray(begun(of), isFixed);
			case KMap(key, of): KMap(begun(key), begun(of));
			case KClass(type, params): KClass(type, params.map(begun));
			case KHost(path, params): KHost(path, params.map(begun));
			case _: kind;
		}
	}

	/**
	 * @param kind A kind.
	 * @param by Another one of the same thing.
	 * @param depth How many structures within each other are looked into.
	 * @return The first with what the second knows where that leaves something open.
	 */
	public static function completed(kind:Kind, by:Kind, depth:Int = 3):Kind {
		return switch ([kind, by]) {
			case [KNull(of), KNull(other)]: nullable(completed(of, other, depth));
			case [KArray(of, isFixed), KArray(other, _)]: KArray(completed(of, other, depth), isFixed);
			case [KMap(key, of), KMap(by, other)]: KMap(completed(key, by, depth), completed(of, other, depth));
			case [KStructure(shape), KStructure(other)] if (depth > 0 && (isPartly(kind) || isFree(kind))):
				KStructure(Structure.of([
					for (field in shape.fields)
						{name: field.name, kind: completed(shape.kindOf(field.name) ?? KUnknown, other.kindOf(field.name) ?? KUnknown, depth - 1)}
				]));
			case [KUnknown | KOpen(_) | KParameter(_, _), _]: by;
			case _: kind;
		}
	}

	/** @return Whether some of it is not known, or some of what the fields of a structure hold. */
	public static function isPartly(kind:Kind):Bool {
		return switch (settled(kind)) {
			case KNull(of) | KArray(of, _): isPartly(of);
			case KMap(key, of): isPartly(key) || isPartly(of);
			case KStructure(shape): comparison(shape, shape, false, () -> Lambda.exists(shape.fields, field -> isPartly(shape.kindOf(field.name))));
			case _: isVague(kind);
		}
	}

	/** @return Whether some of it is not known. */
	public static function isVague(kind:Kind):Bool {
		return switch (settled(kind)) {
			case KUnknown | KOpen(_): true;
			case KNull(of) | KArray(of, _): isVague(of);
			case KMap(key, of): isVague(key) || isVague(of);
			case KCallable(args, gives): isVague(gives) || Lambda.exists(args, arg -> isVague(arg.kind));
			case _: false;
		}
	}

	/** @return Whether it was left open and something was told of it since. */
	public static function isTold(kind:Kind):Bool {
		return switch (kind) {
			case KOpen(slot): slot.kind != null;
			case _: false;
		}
	}

	/** @return Whether it is a list or the like of which it is left open what that holds. */
	public static function holdsOpen(kind:Kind):Bool {
		return switch (kind) {
			case KNull(of): holdsOpen(of);
			case KArray(of, _): of.match(KOpen(_)) || holdsOpen(of);
			case KMap(key, of): of.match(KOpen(_)) || holdsOpen(of);
			case KClass(_, params) | KHost(_, params): Lambda.exists(params, one -> one.match(KOpen(_)) || holdsOpen(one));
			case _: false;
		}
	}

	/** @return Whether what is told of a kind so far leads back to something left open. */
	public static function leadsTo(kind:Kind, to:Slot):Bool {
		return switch (kind) {
			case KOpen(slot): slot == to || slot.kind != null && leadsTo(slot.kind, to);
			case KNull(of) | KArray(of, _): leadsTo(of, to);
			case KMap(key, of): leadsTo(key, to) || leadsTo(of, to);
			case KCallable(args, gives): leadsTo(gives, to) || Lambda.exists(args, arg -> leadsTo(arg.kind, to));
			case KClass(_, params) | KInterface(_, params) | KEnum(_, params) | KHost(_, params) | KAbstract(_, params):
				Lambda.exists(params, one -> leadsTo(one, to));
			case KStructure(shape): comparison(shape, shape, false, () -> Lambda.exists(shape.fields, field -> leadsTo(shape.kindOf(field.name), to)));
			case _: false;
		}
	}

	/** @return Whether a value of it is of an abstract, or holds such values. */
	public static function holdsAbstract(kind:Kind):Bool {
		return switch (kind) {
			case KAbstract(_, _): true;
			case KOpen(slot): slot.kind != null && holdsAbstract(slot.kind);
			case KNull(of) | KArray(of, _): holdsAbstract(of);
			case KMap(key, of): holdsAbstract(key) || holdsAbstract(of);
			case KCallable(args, gives): holdsAbstract(gives) || Lambda.exists(args, arg -> holdsAbstract(arg.kind));
			case KClass(_, params) | KInterface(_, params) | KEnum(_, params) | KHost(_, params): Lambda.exists(params, holdsAbstract);
			case KStructure(shape): comparison(shape, shape, false, () -> Lambda.exists(shape.fields, field -> holdsAbstract(shape.kindOf(field.name))));
			case _: false;
		}
	}

	/**
	 * Takes note of what two kinds tell each other of what is left open in them, when a value of one goes where the other is.
	 *
	 * @param a One of them.
	 * @param b The other.
	 */
	public static function meet(a:Kind, b:Kind):Void {
		if (!Slot.any)
			return;

		switch ([a, b]) {
			case [KOpen(_), KOpen(_)]:
			case [KOpen(slot), _]: slot.tell(b);
			case [_, KOpen(slot)]: slot.tell(a);
			case [KNull(x), KNull(y)] | [KNull(x), y] | [x, KNull(y)]: meet(x, y);
			case [KArray(x, _), KArray(y, _)]: meet(x, y);
			case [KMap(k, x), KMap(l, y)]:
				meet(k, l);
				meet(x, y);
			case [KClass(x, p), KClass(y, q)]:
				var seen:Null<Array<Kind>> = asBase(x, p, y);
				if (seen != null)
					meetAll(seen, q);
			case [KHost(x, p), KHost(y, q)] if (x == y): meetAll(p, q);
			case [KCallable(p, x), KCallable(q, y)]:
				for (i => one in p)
					if (i < q.length)
						meet(one.kind, q[i].kind);
				meet(x, y);
			case [KStructure(x), KStructure(y)] if (x != y):
				comparison(x, y, true, function():Bool {
					for (field in x.fields) {
						var held:Null<Kind> = y.kindOf(field.name);
						if (held != null)
							meet(x.kindOf(field.name), held);
					}
					return true;
				});
			case _:
		}
	}

	static function meetAll(a:Array<Kind>, b:Array<Kind>):Void {
		for (i => one in a)
			if (i < b.length)
				meet(one, b[i]);
	}

	/** @return Whether something in it has never been given a value, as the elements of `[]`. */
	public static function isBlank(kind:Kind):Bool {
		return switch (kind) {
			case KNever | KOpen(_): true;
			case KNull(of) | KArray(of, _): isBlank(of);
			case KMap(key, of): isBlank(key) || isBlank(of);
			case KCallable(args, gives): isBlank(gives) || Lambda.exists(args, arg -> isBlank(arg.kind));
			case KAbstract(_, params) | KClass(_, params) | KInterface(_, params) | KEnum(_, params) | KHost(_, params):
				Lambda.exists(params, isBlank);
			case KStructure(shape): comparison(shape, shape, false, () -> Lambda.exists(shape.fields, field -> isBlank(shape.kindOf(field.name))));
			case _: false;
		}
	}

	/**
	 * @param wanted What is wanted, which names type parameters that are still to be found out.
	 * @param given What is given there, each on a way of its own.
	 * @return What they tell together: one that says nothing of a type parameter, as `[]` does, leaves it to the others.
	 */
	public static function learned(wanted:Kind, given:Array<Kind>):Kind {
		var named:Map<String, Kind> = [];
		infer(wanted, wanted, named);

		var open:Map<String, Kind> = [for (name in named.keys()) name => KNever];
		var joined:Kind = KNever;
		for (kind in given)
			joined = join(joined, substitute(kind, open));
		if (joined != KUnknown)
			return isBlank(joined) && !holdsOpen(joined) ? wanted : joined;

		var found:Map<String, Kind> = [];
		for (kind in given)
			infer(wanted, substitute(kind, open), found);
		return substitute(wanted, [for (name => kind in found) if (!isBlank(kind)) name => kind]);
	}

	/**
	 * @param kind What a value is declared to be.
	 * @return What a field, an element or a result of it is, when nothing else tells.
	 */
	public static function within(kind:Kind):Kind {
		return isAnything(kind) ? KAny : KUnknown;
	}

	/** @return Whether a list with such elements written in its type holds nothing else. Where it does not keep them as what they are, a number, a condition or a text can be anything. */
	static function isFixed(of:Kind):Bool {
		return Access.isStoredAs(of) || !plain(of).match(KInt | KFloat | KBool | KText);
	}

	/** @return Whether it is a list with a written type that keeps numbers, conditions or texts as what they are. */
	public static function isPacked(kind:Kind):Bool {
		return switch (solid(kind)) {
			case KArray(of, true): Access.isStoredAs(of);
			case _: false;
		}
	}

	/** @return The kind of a list that need not be stored the way its type says, for one that `isPacked`. */
	public static function loosened(kind:Kind):Kind {
		return switch (kind) {
			case KNull(of): nullable(loosened(of));
			case KArray(of, true) if (Access.isStoredAs(of)): KArray(of, false);
			case _: kind;
		}
	}

	/** @return Whether a value of one kind is a list that is not stored the way the other kind says. */
	public static function isLoose(kind:Kind, wanted:Kind):Bool {
		return isPacked(wanted) && !isPacked(kind) && kind != KNever && kind != KNothing;
	}

	/** @return Whether it is declared as what may hold anything, `Dynamic` or `Any`. */
	public static function isAnything(kind:Kind):Bool {
		return switch (solid(kind)) {
			case KAny | KSealed: true;
			case _: false;
		}
	}

	/** @return Whether only the value itself tells what it is. */
	public static function isOpen(kind:Kind):Bool {
		return switch (solid(kind)) {
			case KUnknown | KAny | KSealed | KParameter(_) | KCaught(_) | KNothing | KOpen(_): true;
			case _: false;
		}
	}

	/**
	 * @param kind A kind.
	 * @param put What is put in for type parameters.
	 * @return It with them.
	 */
	public static function substitute(kind:Kind, put:Map<String, Kind>):Kind {
		return switch (kind) {
			case KParameter(name, by):
				switch (put.get(name)) {
					case null: kind;
					case KParameter(other, null) if (by != null): KParameter(other, by);
					case given: given;
				}
			case KNull(of): nullable(substitute(of, put));
			case KArray(of, fixed): KArray(substitute(of, put), fixed);
			case KMap(key, of): KMap(substitute(key, put), substitute(of, put));
			case KCallable(args, gives):
				KCallable([for (arg in args) retaken(arg, substitute(arg.kind, put))], substitute(gives, put));
			case KStructure(shape): KStructure(shape.with(put));
			case KClass(type, params): KClass(type, all(params, put));
			case KInterface(type, params): KInterface(type, all(params, put));
			case KEnum(type, params): KEnum(type, all(params, put));
			case KAbstract(type, params): KAbstract(type, all(params, put));
			case KHost(path, params): KHost(path, all(params, put));
			case _: kind;
		}
	}

	/** @return A parameter that takes another kind and is the same in everything else a call asks about. */
	public static function retaken(param:Parameter, kind:Kind):Parameter {
		return {
			name: param.name,
			kind: kind,
			opt: param.opt,
			rest: param.rest,
			value: param.value,
			from: param.from,
			hint: param.hint,
			key: param.key,
			isHosted: param.isHosted,
			isKept: param.isKept,
			isUnsaid: param.isUnsaid
		};
	}

	static function all(params:Array<Kind>, put:Map<String, Kind>):Array<Kind> {
		return params.length == 0 ? params : [for (param in params) substitute(param, put)];
	}

	/**
	 * Works out type parameters from what is given, except for those that are known from elsewhere.
	 *
	 * @param wanted A kind that may name type parameters.
	 * @param given What stands in its place.
	 * @param into Where what was found out goes.
	 * @param bound What is known from elsewhere, or null.
	 * @param members See `infer`.
	 */
	public static function inferMore(wanted:Kind, given:Kind, into:Map<String, Kind>, bound:Null<Map<String, Kind>>, ?members:(Kind, String)->Null<Kind>):Void {
		if (bound == null) {
			infer(wanted, given, into, members);
			return;
		}

		for (name => of in bound)
			if (isFree(of) && into.exists(name) && same(into.get(name), of))
				into.remove(name);

		infer(wanted, given, into, members);
		for (name => of in bound)
			if (of != KUnknown && !(isFree(of) && into.exists(name)))
				into.set(name, of);
	}

	/**
	 * Works out type parameters from what is given.
	 *
	 * @param wanted A kind that may name type parameters.
	 * @param given What stands in its place.
	 * @param into Where what was found out goes.
	 * @param members What a member of an object of a script holds, for one that stands where a structure is wanted, or null when
	 *                there is no telling.
	 */
	public static function infer(wanted:Kind, given:Kind, into:Map<String, Kind>, ?members:(Kind, String)->Null<Kind>):Void {
		switch ([wanted, given]) {
			case [KParameter(name, by), _]:
				if (by != null)
					infer(by, given, into, members);
				var known:Null<Kind> = into.get(name);
				if (given == KNothing || given == KUnknown)
					return;
				if (known != null)
					meet(known, given);
				if (given.match(KOpen(_)) && known != null)
					return;
				if (known == null || known.match(KOpen(_)) || known.match(KNever | KUnknown | KNothing | KParameter(_)))
					into.set(name, given);
				else if (isOpen(known) || (isAbstract(known) ? isSameAbstract(known, given) : !isAbstract(given)))
					into.set(name, join(known, given));
			case [KNull(a), KNull(b)]: infer(a, b, into, members);
			case [KNull(a), _]: infer(a, given, into, members);
			case [_, KNull(b)]: infer(wanted, b, into, members);
			case [KArray(a, _), KArray(b, _)]: infer(a, b, into, members);
			case [KMap(a, c), KMap(b, d)]:
				infer(a, b, into, members);
				infer(c, d, into, members);
			case [KCallable(args, gives), KCallable(others, given)]:
				for (i => arg in args)
					if (i < others.length)
						infer(arg.kind, others[i].kind, into, members);
				infer(gives, given, into, members);
			case [KStructure(a), KStructure(b)]:
				comparison(a, b, true, function():Bool {
					for (field in a.fields) {
						var held:Null<Kind> = b.kindOf(field.name);
						if (held != null)
							infer(a.kindOf(field.name), held, into, members);
					}
					return true;
				});
			case [KStructure(a), KClass(_, _) | KInterface(_, _)] if (members != null):
				for (field in a.fields) {
					var held:Null<Kind> = members(given, field.name);
					if (held != null)
						infer(a.kindOf(field.name), held, into, members);
				}
			case [KStructure(a), KArray(_, _) | KMap(_, _) | KHost(_, _)]:
				switch (a.kindOf('iterator')) {
					case KCallable(_, by): infer(by, steps(elementOf(given)), into, members);
					case _:
				}
			case [KClass(a, params), KClass(b, given)]:
				var seen:Null<Array<Kind>> = asBase(b, given, a);
				if (seen != null)
					inferAll(params, seen, into, members);
			case [KInterface(a, params), KInterface(b, given)] if (a == b): inferAll(params, given, into, members);
			case [KEnum(a, params), KEnum(b, given)] if (a == b): inferAll(params, given, into, members);
			case [KAbstract(a, params), KAbstract(b, given)] if (a == b): inferAll(params, given, into, members);
			case [KHost(a, params), KHost(b, given)] if (a == b): inferAll(params, given, into, members);
			case _:
		}
	}

	static function inferAll(wanted:Array<Kind>, given:Array<Kind>, into:Map<String, Kind>, members:Null<(Kind, String)->Null<Kind>>):Void {
		for (i => one in wanted)
			if (i < given.length)
				infer(one, given[i], into, members);
	}

	/**
	 * @param type A class.
	 * @param params What is given for its type parameters.
	 * @param base One of its bases, or itself.
	 * @return What that gives for the type parameters of the base, or null when it is none.
	 */
	public static function asBase(type:ScriptedClass, params:Array<Kind>, base:ScriptedClass):Null<Array<Kind>> {
		var at:ScriptedClass = type;
		while (at != base) {
			var above:Dynamic = at.extending;
			if (!(above is ScriptedClass))
				return null;
			params = baseParams(at, params);
			at = cast above;
		}

		return params;
	}

	/**
	 * @param type A class.
	 * @param params What is given for its type parameters.
	 * @return What that gives for the type parameters of the class of the host it extends, by their names, or null for none.
	 */
	public static function hostGiven(type:ScriptedClass, params:Array<Kind>):Null<Map<String, Kind>> {
		var at:ScriptedClass = type;
		while (at.extending is ScriptedClass) {
			params = baseParams(at, params);
			at = cast at.extending;
		}

		var names:Array<String> = at.extending is Class ? Members.paramsOf(cast at.extending) : [];
		return names.length == 0 ? null : bind(names, [for (param in baseParams(at, params)) kept(param)]);
	}

	/** What a class gives for the type parameters of its base. */
	static function baseParams(type:ScriptedClass, params:Array<Kind>):Array<Kind> {
		return switch (type.decl.extend) {
			case CTPath(_, given) if (given != null):
				var bound:Map<String, Kind> = bind(type.decl.params, params);
				[for (one in given) kindOf(one, type.interp, bound)];
			case _: [];
		}
	}

	/** @return Whether both say the same. */
	public static function same(a:Kind, b:Kind):Bool {
		return switch ([a, b]) {
			case [KNull(x), KNull(y)] | [KArray(x, _), KArray(y, _)]: same(x, y);
			case [KMap(k, x), KMap(l, y)]: same(k, l) && same(x, y);
			case [KClass(x, p), KClass(y, q)]: x == y && sameAll(p, q);
			case [KInterface(x, p), KInterface(y, q)]: x == y && sameAll(p, q);
			case [KEnum(x, p), KEnum(y, q)]: x == y && sameAll(p, q);
			case [KAbstract(x, p), KAbstract(y, q)]: x == y && sameAll(p, q);
			case [KHost(x, p), KHost(y, q)]: x == y && sameAll(p, q);
			case [KParameter(x, _), KParameter(y, _)]: x == y;
			case [KOpen(x), KOpen(y)]: x == y;
			case [KType(x), KType(y)]: x == y;
			case [KConstant(x), KConstant(y)]: isSameConstant(x, y);
			case [KCallable(p, x), KCallable(q, y)]:
				var alike:Bool = p.length == q.length && same(x, y);
				for (i => one in p)
					alike = alike && same(one.kind, q[i].kind);
				alike;
			case [KStructure(x), KStructure(y)]: x == y || sameShape(x, y);
			case [KCaught(_), KCaught(_)]: false;
			case _: a.getIndex() == b.getIndex();
		}
	}

	static function isSameConstant(a:Expr, b:Expr):Bool {
		return switch ([a.e, b.e]) {
			case [EConst(x), EConst(y)]: Type.enumEq(x, y);
			case _: false;
		}
	}

	/**
	 * Compares types the way Haxe does where one has to be the other, which looks past a null beside either.
	 *
	 * @param a What there is.
	 * @param b What is declared.
	 * @param takesAll Whether `Dynamic` in what is declared is the same as anything.
	 * @return How surely both are the same.
	 */
	public static function equal(a:Kind, b:Kind, takesAll:Bool):Fit {
		return switch ([solid(a), solid(b)]) {
			case [KNever | KNothing | KOpen(_), _] | [_, KParameter(_) | KOpen(_)] | [KAny, KAny] | [KSealed, KSealed]: Yes;
			case [_, KAny] | [KAny, KSealed]: takesAll ? Yes : No;
			case [KUnknown | KParameter(_) | KCaught(_), _] | [_, KUnknown | KCaught(_)]: Maybe;
			case [KConstant(x), KConstant(y)]: isSameConstant(x, y) ? Yes : Maybe;
			case [KArray(x, _), KArray(y, _)]: equal(x, y, takesAll);
			case [KMap(k, x), KMap(l, y)]: equal(k, l, takesAll).and(equal(x, y, takesAll));
			case [KCallable(p, x), KCallable(q, y)]:
				var found:Fit = p.length != q.length ? No : (x == KUnknown ? (y == KVoid || y == KAny && !takesAll ? No : Yes) : equal(x, y, takesAll));
				if (found != No)
					for (i => one in p)
						found = found.and((one.opt == true) != (q[i].opt == true) ? No : (one.kind == KUnknown ? Yes : equal(one.kind, q[i].kind, takesAll)));
				found;
			case [KStructure(x), KStructure(y)]: x == y ? Yes : comparison(x, y, Yes, () -> equalShape(x, y, takesAll));
			case [KClass(x, p), KClass(y, q)]: x == y ? equalAll(p, q, takesAll) : No;
			case [KInterface(x, p), KInterface(y, q)]: x == y ? equalAll(p, q, takesAll) : No;
			case [KEnum(x, p), KEnum(y, q)]: x == y ? equalAll(p, q, takesAll) : No;
			case [KAbstract(x, p), KAbstract(y, q)]: x == y ? equalAll(p, q, takesAll) : No;
			case [KHost(x, p), KHost(y, q)]: x == y ? equalAll(p, q, takesAll) : No;
			case [x, y]: same(x, y) ? Yes : No;
		}
	}

	static function equalAll(a:Array<Kind>, b:Array<Kind>, takesAll:Bool):Fit {
		var found:Fit = Yes;
		for (i => one in a)
			if (i < b.length)
				found = found.and(equal(one, b[i], takesAll));
		return found;
	}

	static function equalShape(a:Structure, b:Structure, takesAll:Bool):Fit {
		if (a.fields.length != b.fields.length)
			return No;
		var found:Fit = Yes;
		for (field in a.fields) {
			var held:Kind = a.kindOf(field.name);
			var other:Null<Kind> = b.kindOf(field.name);
			found = found.and(other == null ? No : ((held == KUnknown || held.match(KNull(KOpen(_)))) && a.isLiteral() ? Yes : equal(held, other, takesAll)));
		}
		return found;
	}

	/**
	 * @param a A structure.
	 * @param b Another one.
	 * @return How surely Haxe takes the first for the second, whose fields have to hold the same.
	 */
	public static function unifiesShape(a:Structure, b:Structure):Fit {
		return comparison(a, b, Yes, function():Fit {
			var found:Fit = Yes;
			for (field in b.fields) {
				var held:Null<Kind> = a.kindOf(field.name);
				if (held == null ? !a.isLiteral() || !b.isOptional(field.name) : false)
					return No;
				if (held != null && !isAnything(held) && !((held == KUnknown || held.match(KNull(KOpen(_)))) && a.isLiteral()))
					found = found.and(equal(held, b.kindOf(field.name), true));
			}
			return found;
		});
	}

	static function sameAll(a:Array<Kind>, b:Array<Kind>):Bool {
		for (i => one in a)
			if (i < b.length && !same(one, b[i]))
				return false;
		return true;
	}

	static function sameShape(a:Structure, b:Structure):Bool {
		if (a.fields.length != b.fields.length)
			return false;
		for (field in a.fields)
			if (b.kindOf(field.name) == null)
				return false;
		return true;
	}

	/**
	 * @param from What there is.
	 * @param to What is wanted.
	 * @return How surely it can be given, conversions of abstracts left out.
	 */
	public static function fits(from:Kind, to:Kind):Fit {
		return switch ([from, to]) {
			case [_, KUnknown | KAny | KSealed | KParameter(_) | KOpen(_)] | [KOpen(_), _]: Yes;
			case [KUnknown | KAny | KSealed | KParameter(_) | KCaught(_), _]: Maybe;
			case [KNothing | KNever, _]: Yes;
			case [KNull(a), _]: fits(a, solid(to));
			case [_, KNull(b)]: fits(from, b);
			case [KInt, KInt | KFloat] | [KFloat, KFloat] | [KBool, KBool] | [KText, KText] | [KVoid, KVoid]: Yes;
			case [KArray(a, _), KArray(b, _)]: alike(a, b);
			case [KMap(k, a), KMap(l, b)]: alike(k, l).and(alike(a, b));
			case [KHost('haxe.ds.StringMap' | 'haxe.ds.IntMap' | 'haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap' | 'haxe.IMap' | 'haxe.Constraints.IMap', _), KMap(_, _)]: Yes;
			case [KMap(_, _), KHost('haxe.IMap' | 'haxe.Constraints.IMap', _)]: Yes;
			case [KClass(_, _), KMap(_, _)]: Maybe;
			case [KMap(_, _), KHost('haxe.ds.StringMap' | 'haxe.ds.IntMap' | 'haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap', _)]: Maybe;
			case [KCallable(p, _), KCallable(q, _)]: p.length == q.length ? Yes : Maybe;
			case [KStructure(a), KStructure(b)]: comparison(a, b, Yes, () -> fitsShape(a, b));
			case [KStructure(_), _]: No;
			case [KArray(_, _) | KMap(_, _) | KText, KStructure(shape)]: hasAll(from, shape) ? Yes : No;
			case [KClass(a, _), KClass(b, _)]: a.isOrExtends(b) ? Yes : No;
			case [KClass(a, _), KInterface(b, _)]: a.implementsInterface(b) ? Yes : Maybe;
			case [KInterface(a, _), KInterface(b, _)]: a == b || a.extendsInterface(b) ? Yes : No;
			case [KInterface(_, _), KClass(_, _)]: No;
			case [KClass(a, _), KHost(path, _)]: a.implementsHost(path) ? Yes : fitsHost(a.hostClass(), path);
			case [KInterface(a, _), KHost(path, _)]: ScriptedInterface.leadsToHost(a, path) ? Yes : No;
			case [KEnum(a, _), KEnum(b, _)]: a == b ? Yes : No;
			case [KEnum(_, _), KHost('EnumValue', _)]: Yes;
			case [KAbstract(a, _), KAbstract(b, _)]: a == b ? Yes : No;
			case [KHost(a, _), KHost(b, _)]: a == b ? Yes : fitsHost(Type.resolveClass(a), b);
			case [KHost(_, _) | KClass(_, _) | KInterface(_, _), KStructure(shape)]: answers(from, shape);
			case [KType(_), KClass(_, _) | KInt | KFloat | KBool | KText | KArray(_, _) | KMap(_, _)]: No;
			case [KType(_), _]: Maybe;
			case _: No;
		}
	}

	/** How surely what a list holds is what it should hold. */
	static function alike(a:Kind, b:Kind):Fit {
		if (a == KNever || a.match(KOpen(_)) || same(a, b))
			return Yes;
		if (isOpen(b))
			return Yes;
		if (isAbstract(a) || isAbstract(b))
			return alike(plain(a), plain(b));
		return isOpen(a) ? Maybe : (switch ([solid(a), solid(b)]) {
			case [KArray(x, _), KArray(y, _)]: alike(x, y);
			case [KClass(_, _), KClass(_, _) | KInterface(_, _) | KHost(_, _)] | [KHost(_, _), KHost(_, _)] | [KStructure(_), KStructure(_)]: fits(a, b);
			case [KInt, KInt] | [KFloat, KFloat] | [KBool, KBool] | [KText, KText]: Yes;
			case _: No;
		});
	}

	/** @return Whether a list, a map or a text has everything a structure asks for. */
	static function hasAll(kind:Kind, shape:Structure):Bool {
		for (field in shape.fields)
			if (Known.fieldOf(kind, field.name) == null && !shape.isOptional(field.name))
				return false;
		return true;
	}

	/** @return How surely an object has everything a structure asks for. */
	static function answers(kind:Kind, shape:Structure):Fit {
		var found:Fit = Yes;
		for (field in shape.fields)
			if (!shape.isOptional(field.name))
				found = found.and(hasMember(kind, field.name));
		return found;
	}

	/** @return How surely an object has a member of a name. An interface of the host does not tell what it asks for. */
	static function hasMember(kind:Kind, name:String):Fit {
		return switch (kind) {
			case KClass(type, _): type.hasMember(name) ? Yes : No;
			case KInterface(type, _): asksFor(type, name) ? Yes : No;
			case KHost(path, _):
				var type:Null<Class<Dynamic>> = Type.resolveEnum(path) != null ? null : Type.resolveClass(path);
				var members:Array<String> = type == null ? [] : Type.getInstanceFields(type);
				members.length == 0 ? Maybe : (members.indexOf(name) >= 0 || members.indexOf('get_$name') >= 0 ? Yes : No);
			case _: Maybe;
		}
	}

	/** @return Whether an interface or one it extends has a member of a name. */
	static function asksFor(type:ScriptedInterface, name:String):Bool {
		for (field in type.decl.fields)
			if (field.name == name)
				return true;
		for (parent in type.parents)
			if (parent is ScriptedInterface && asksFor(cast parent, name))
				return true;
		return false;
	}

	static function fitsShape(a:Structure, b:Structure):Fit {
		var found:Fit = Yes;
		for (field in b.fields) {
			var held:Null<Kind> = a.kindOf(field.name);
			if (held == null) {
				if (!b.isOptional(field.name))
					return No;
			} else if (!isAbstract(held) && !isAbstract(b.kindOf(field.name)))
				found = found.and(fits(held, b.kindOf(field.name)));
		}
		return found;
	}

	/** Whether a class of the host is the one at `path` or extends it. An interface cannot be told from here. */
	static function fitsHost(type:Null<Class<Dynamic>>, path:String):Fit {
		var known:Bool = type != null;
		while (type != null) {
			if (Type.getClassName(type) == path)
				return Yes;
			type = Type.getSuperClass(type);
		}

		return known ? Maybe : No;
	}

	/**
	 * @param a What one branch gives.
	 * @param b What another gives.
	 * @return What is known of a value that comes from either.
	 */
	public static function join(a:Kind, b:Kind):Kind {
		return switch ([a, b]) {
			case [KNever, _]: b;
			case [_, KNever]: a;
			case [KOpen(_), _]:
				meet(a, b);
				b;
			case [_, KOpen(_)]:
				meet(a, b);
				a;
			case [KNothing, KNothing]: KNothing;
			case [KNothing, _]: nullable(b);
			case [_, KNothing]: nullable(a);
			case [KInt, KFloat] | [KFloat, KInt]: KFloat;
			case [KNull(x), KNull(y)] | [KNull(x), y] | [x, KNull(y)]: nullable(join(x, y));
			case [KClass(x, p), KClass(y, q)]:
				x.isOrExtends(y) ? b : (y.isOrExtends(x) ? a : KUnknown);
			case [KClass(_, _), KInterface(_, _)] | [KInterface(_, _), KClass(_, _)] | [KInterface(_, _), KInterface(_, _)]:
				fits(a, b) == Yes ? b : (fits(b, a) == Yes ? a : KUnknown);
			case [KAbstract(x, p), KAbstract(y, q)] if (x == y && p.length == q.length): KAbstract(x, [for (i => one in p) join(one, q[i])]);
			case [KStructure(x), KStructure(y)]: x == y ? a : joinShape(a, b, x, y);
			case [KMap(k, of), KMap(l, held)]: KMap(k == KUnknown ? l : (l == KUnknown ? k : join(k, l)), join(of, held));
			case [KArray(x, p), KArray(y, q)]: KArray(same(x, y) ? x : (x.match(KOpen(_)) || y.match(KOpen(_)) ? join(x, y) : isOpen(x) || isOpen(y) ? KUnknown : join(x, y)), p && q && same(x, y));
			case _: same(a, b) ? a : KUnknown;
		}
	}

	/** @return What is known of a structure that is either of two: the one that takes both, or the fields they share with what is known of each. */
	static function joinShape(a:Kind, b:Kind, x:Structure, y:Structure):Kind {
		if (!isBlank(a) && !isBlank(b)) {
			if (fits(a, b) == Yes)
				return b;
			if (fits(b, a) == Yes)
				return a;
		}

		var shared:Array<String> = [for (field in x.fields) if (y.kindOf(field.name) != null) field.name];
		return shared.length == 0 ? KUnknown : comparison(x, y, KUnknown, () -> KStructure(Structure.of([
			for (name in shared)
				{name: name, kind: join(x.kindOf(name), y.kindOf(name))}
		])));
	}

	/**
	 * @param kind What is walked.
	 * @return What it holds, or `KUnknown`.
	 */
	public static function elementOf(kind:Kind):Kind {
		return switch (solid(kind)) {
			case KArray(of, _) | KMap(_, of): kept(of);
			case KHost('haxe.ds.List' | 'List' | 'haxe.ds.StringMap' | 'haxe.ds.IntMap', [of]): of;
			case KHost('haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap', [_, of]): of;
			case KHost('IntIterator', _) | KText: KInt;
			case KStructure(shape):
				switch ([shape.kindOf('next'), shape.kindOf('iterator') ?? shape.kindOf('keyValueIterator')]) {
					case [KCallable(_, of), _]: kept(of);
					case [_, KCallable(_, by)]: elementOf(by);
					case _: KUnknown;
				}
			case other: within(other);
		}
	}

	/** @return What a field of a structure holds, or `KUnknown`. */
	public static function partOf(kind:Kind, name:String):Kind {
		return switch (solid(kind)) {
			case KStructure(shape): shape.kindOf(name) ?? KUnknown;
			case _: KUnknown;
		}
	}

	/**
	 * @param kind A kind.
	 * @return It the way the compilers read a type: with full paths and without abstracts.
	 */
	public static function written(kind:Kind):CType {
		return switch (kind) {
			case KInt: CTPath(['Int'], null);
			case KFloat: CTPath(['Float'], null);
			case KBool: CTPath(['Bool'], null);
			case KText: CTPath(['String'], null);
			case KVoid: CTPath(['Void'], null);
			case KNull(of): CTPath(['Null'], [written(of)]);
			case KArray(of, true): CTPath(['Array'], [written(of)]);
			case KMap(key, of): CTPath(['Map'], [written(key), written(of)]);
			case KCallable(args, gives): CTFun([for (arg in args) arg.opt ? CTOpt(written(arg.kind)) : written(arg.kind)], written(gives));
			case KClass(type, _): CTPath(['@' + type.path], null);
			case KInterface(type, _): CTPath(['@' + type.path], null);
			case KEnum(type, _): CTPath(['@' + type.path], null);
			case KHost(path, _): CTPath(['@' + path], null);
			case KAbstract(_, _): written(plain(kind));
			case _: CTPath(['Dynamic'], null);
		}
	}

	/**
	 * @param kind A kind.
	 * @param depth How deep structures in it are written out, as one may hold itself.
	 * @return It the way a script writes a type, with full paths.
	 */
	public static function told(kind:Kind, depth:Int = 3):CType {
		return switch (kind) {
			case KNull(of): CTPath(['Null'], [told(of, depth)]);
			case KArray(of, _): CTPath(['Array'], [told(of, depth)]);
			case KMap(key, of): CTPath(['Map'], [told(key, depth), told(of, depth)]);
			case KCallable(args, gives): CTFun([for (arg in args) arg.opt ? CTOpt(told(arg.kind, depth)) : told(arg.kind, depth)], told(gives, depth));
			case KStructure(shape) if (depth > 0):
				CTAnon([for (field in shape.fields) {name: field.name, t: told(shape.kindOf(field.name) ?? KUnknown, depth - 1), meta: field.meta}]);
			case KClass(type, params): toldPath(type.path, params, depth);
			case KInterface(type, params): toldPath(type.path, params, depth);
			case KEnum(type, params): toldPath(type.path, params, depth);
			case KAbstract(type, params): toldPath(type.path, params, depth);
			case KHost(path, params): toldPath(path, params, depth);
			case KParameter(name, by): CTPath(['Dynamic'], [CTNamed(name, by == null ? CTPath(['Dynamic'], null) : told(by, depth))]);
			case KConstant(e): CTExpr(e);
			case KOpen(slot) if (slot.kind != null): told(slot.kind, depth);
			case KUnknown | KOpen(_): Shapes.PLAIN;
			case KSealed: CTPath(['Any'], null);
			case _: written(kind);
		}
	}

	static function toldPath(path:String, params:Array<Kind>, depth:Int):CType {
		return CTPath(path.split('.'), params.length == 0 ? null : [for (param in params) told(param, depth)]);
	}

	/** @return Whether nothing at all is known about a value, not even that it may be anything. */
	public static inline function isUnknown(kind:Kind):Bool {
		return solid(kind) == KUnknown;
	}

	/**
	 * @param fn A function.
	 * @param within Whose names its types are written with.
	 * @param bound What is put in for the type parameters in reach.
	 * @return What it takes.
	 */
	public static function takesOf(fn:FunctionDecl, within:Interp, ?bound:Map<String, Kind>):Array<Parameter> {
		return parameters(fn.args, within, bound);
	}

	/** See `takesOf`. */
	public static function parameters(args:Array<Argument>, within:Interp, ?bound:Map<String, Kind>):Array<Parameter> {
		return [
			for (arg in args) {
				var rest:Bool = arg.rest == true || Interp.isRestType(arg.t);
				var opt:Bool = arg.opt == true || arg.value != null;
				var kind:Kind = rest ? KArray(restOf(arg.t, within, bound), false) : kindOf(arg.t, within, bound);

				if (arg.t == null && arg.value != null && arg.value.e.match(EConst(CFloat(_))))
					kind = KFloat;
				if (!rest && Origin.hasNull(arg))
					kind = nullable(kind);

				{name: arg.name, kind: kind, opt: opt, rest: rest, value: arg.value, hint: arg.t == null && arg.value != null ? hintOf(arg.value) : null, isKept: TypeParams.isName(arg.t)};
			}
		];
	}

	/** @return What a value that is written down is, or null for any other. */
	static function hintOf(e:Expr):Null<Kind> {
		return switch (e.e) {
			case EConst(CInt(_)): KNull(KInt);
			case EConst(CFloat(_)): KNull(KFloat);
			case EConst(CString(_, _)): KNull(KText);
			case EIdent('true' | 'false'): KNull(KBool);
			case _: null;
		}
	}

	/** What each value of rest arguments is. */
	static function restOf(t:Null<CType>, within:Interp, bound:Null<Map<String, Kind>>):Kind {
		return switch (t) {
			case CTPath(['Rest'] | ['haxe', 'Rest'], [of]): kindOf(of, within, bound);
			case _: kindOf(t, within, bound);
		}
	}
}
#end
