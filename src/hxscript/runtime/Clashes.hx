package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Outline;
import hxscript.syntax.Overloads;
import hxscript.syntax.Spot;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.Ways;

/** Of what sort the values of a type are, where Haxe takes none of one sort for one of another. */
private enum abstract Sort(Int) {
	/** That is not known, or there can be several. */
	var OPEN;

	var WHOLE;
	var PART;
	var TRUTH;
	var TEXT;
	var FUNCTION;
	var LIST;
	var MAP;
	var STRUCTURE;
	var OBJECT;
}

/**
 * Finds out whether a script puts values of several sorts into the same place, such as a number and then a text. Haxe refuses
 * that, so what comes first does not say there what anything else becomes: all stays as it is.
 */
@:access(hxscript.runtime.Origin)
@:access(hxscript.types.ScriptedClass)
class Clashes {
	/** What finds out the types. */
	final by:Origin;

	/** @param by What finds out the types where that is written. */
	public function new(by:Origin) {
		this.by = by;
	}

	/** @return Whether it is so anywhere in what is written there. */
	public inline function areIn(whole:Spot):Bool {
		return whole.visit(isClashing);
	}

	/** @return Whether it is so in a class, or of what other classes of its world give the members of that. */
	public function areOf(type:ScriptedClass):Bool {
		var outline:Outline = type.outline();
		return Lambda.exists(outline.pieces, piece -> areIn(outline.whole(piece))) || areGiven(type);
	}

	/** @return Whether other classes give something of another sort to a member of a class. */
	static function areGiven(type:ScriptedClass):Bool {
		var world:Null<Environment> = type.interp.environment;
		if (world == null)
			return false;

		for (module in world.modules)
			for (one in module.inOrder()) {
				var held:Null<ScriptedClass> = one is ScriptedClass ? cast one : one is ScriptedAbstract ? (cast one : ScriptedAbstract).impl : null;
				if (held == null || held == type)
					continue;
				for (field in type.decl.fields)
					for (use in held.outline().mentions(field.name))
						if (isGiving(use) && held.telling().keyOf(use) == Nulled.key(type, field.name) && new Clashes(held.telling()).isClashing(use.out(1)))
							return true;
			}
		return false;
	}

	/** @return Whether something is put into what stands there, or given to it. */
	static function isGiving(use:Spot):Bool {
		return !use.isWhole && switch (use.out(1).e.e) {
			case EBinop('=', target, _): target == use.e;
			case ECall(callee, _): callee == use.e;
			case _: false;
		}
	}

	/** @return Whether an expression puts something of another sort somewhere than what goes there. */
	function isClashing(at:Spot):Bool {
		return switch (at.e.e) {
			case EBinop('=', target = {e: EArray(owner, _)}, v):
				var of:Null<CType> = by.of(at.at(target).at(owner));
				var t:Null<CType> = by.isHolder(at.at(target).at(owner)) ? by.held(of) : by.writtenInto(at.at(target));
				isOther(at.at(v), t != null && sortOf(of) != LIST ? Origin.maybe(t) : t);
			case EBinop('=', target, v): isOther(at.at(v), by.writtenInto(at.at(target)));
			case ECall(callee = {e: EField(owner, f, _)}, args) if (Interp.taken.exists(f) && by.isHolder(at.at(callee).at(owner))):
				var of:Null<CType> = by.of(at.at(callee).at(owner));
				var place:Int = Interp.taken.get(f);
				place < args.length && (f != 'remove' || isOfElements(of)) && isOther(at.at(args[place]), by.held(of));
			case ECall(callee, args) if (args.length > 0): isGivenOther(at, by.of(at.at(callee)), args, isOfScript(at.at(callee)));
			case EReturn(v) if (v != null): isAnsweringOther(at, v);
			case _: false;
		}
	}

	/** @return Whether something holds no keys, so that an element is what is removed from it. */
	static function isOfElements(t:Null<CType>):Bool {
		return Origin.solid(t).match(CTPath(['Array'] | ['haxe', 'ds', 'List' | 'GenericStack'], _));
	}

	/** @return Whether what is called is a function of a script, and the only one of its name. */
	function isOfScript(callee:Spot):Bool {
		return switch (callee.e.e) {
			case EIdent(name) if (callee.declaration(name) != null): true;
			case EIdent(name) | EField(_, name, _):
				var key:Null<String> = by.keyOf(callee);
				var type:Dynamic = key == null ? null : by.reader.typeNamed(key.substr(0, key.length - name.length - 1));
				key != null && !(type is ScriptedClass && Overloads.isShared(cast type, name));
			case _: false;
		}
	}

	/** @return Whether one of the arguments is of another sort than what a function takes there. One that may leave out arguments says nothing. */
	function isGivenOther(at:Spot, t:Null<CType>, args:Array<Expr>, isOfScript:Bool):Bool {
		return isOfScript && switch (t) {
			case CTFun(takes, _) if (takes.length == args.length && !Lambda.exists(takes, Origin.isLeftOut)):
				Lambda.exists([for (i in 0...args.length) i], i -> isOther(at.at(args[i]), Interp.takenAt(t, i)));
			case _: false;
		}
	}

	/** @return Whether a function answers something of another sort than what tells first what it answers. The word null in front of that is fine. */
	function isAnsweringOther(at:Spot, v:Expr):Bool {
		var around:Null<Spot> = at.within();
		return around != null && switch (around.e.e) {
			case EFunction(_, body, name, null, _) if (around.isWhole || name != null):
				var all:Array<Spot> = Origin.returned(around.at(body));
				var first:Int = Lambda.findIndex(all, by.isTelling);
				first >= 0 && Lambda.findIndex(all, one -> one.e == v) > first && isOther(at.at(v), by.of(all[first]));
			case _: false;
		}
	}

	/** @return Whether something does not go where values of a type do. Haxe makes what is written out there of that type, so that goes by what is in it. */
	function isOther(v:Spot, t:Null<CType>):Bool {
		if (t == null)
			return false;

		return switch (v.e.e) {
			case EParent(e) | EMeta(_, _, e): isOther(v.at(e), t);
			case EBlock(list) if (list.length > 0): isOther(v.at(list[list.length - 1]), t);
			case ETernary(_, a, b) | EIf(_, a, b) if (b != null): isOther(v.at(a), t) || isOther(v.at(b), t);
			case ESwitch(_, cases, other): Lambda.exists(cases, one -> isOther(v.at(one.expr), t)) || other != null && isOther(v.at(other), t);
			case ETry(e, _, _, caught, more): isOther(v.at(e), t) || isOther(v.at(caught), t) || Lambda.exists(more ?? [], one -> isOther(v.at(one.expr), t));
			case EBinop('??', a, b):
				!Spot.isNothing(a) && isOther(v.at(a), t)
				|| !Spot.isNothing(b) && !(ExprTools.isChoice(b) && Origin.isAnything(by.of(v.at(a)))) && isOther(v.at(b), t);
			case EArrayDecl(parts) if (parts.length > 0 && isOfSort(t, LIST, MAP)): isHoldingOther(v, parts, t);
			case _: Spot.isNothing(v.e) ? isFilled(t) : isApart(by.of(v), t);
		}
	}

	/** @return Whether a list or a map that is written out holds something that does not go into one of a type. */
	function isHoldingOther(at:Spot, parts:Array<Expr>, t:CType):Bool {
		var isList:Bool = isOfSort(t, LIST);
		return Lambda.exists(Origin.partsOf(at, parts), part -> switch (part.e.e) {
			case EBinop('=>', key, v): isList || isOther(part.at(key), by.step(t, true)) || isOther(part.at(v), by.held(t));
			case _: !isList || isOther(part, by.held(t));
		});
	}

	/** @return Whether the values of a type are of one of these sorts. */
	inline function isOfSort(t:CType, one:Sort, ?other:Sort):Bool {
		var sort:Sort = sortOf(t);
		return sort == one || other != null && sort == other;
	}

	/** @return Whether a type is one of a number or of a truth value, which is never null. */
	function isFilled(t:CType):Bool {
		return switch (t) {
			case CTPath(['Null'], _) | CTOpt(_): false;
			case CTParent(inner) | CTNamed(_, inner): isFilled(inner);
			case _: sortOf(t) == WHOLE || sortOf(t) == PART || sortOf(t) == TRUTH;
		}
	}

	/**
	 * @param a What there is.
	 * @param b What goes there.
	 * @param isInside Whether both say what something holds, which has to be the very same.
	 * @return Whether Haxe refuses it for its sort. An object may be one of a class that stands for a map.
	 */
	function isApart(a:Null<CType>, b:Null<CType>, isInside:Bool = false):Bool {
		if (Origin.isPart(Origin.solid(a)))
			return false;

		var one:Sort = sortOf(a);
		var other:Sort = sortOf(b);
		if (one == OPEN || other == OPEN || one == OBJECT && other == MAP)
			return false;
		if (one != other)
			return isInside || !(one == WHOLE && other == PART || other == STRUCTURE && !isBasic(one) || one == STRUCTURE && other == OBJECT);

		return (one == LIST || one == MAP) && switch ([Ways.opened(a, by.reader), Ways.opened(b, by.reader)]) {
			case [CTPath(_, x), CTPath(_, y)] if (x != null && y != null && x.length == y.length):
				Lambda.exists([for (i in 0...x.length) i], i -> isApart(x[i], y[i], true));
			case _: false;
		}
	}

	static inline function isBasic(sort:Sort):Bool {
		return sort == WHOLE || sort == PART || sort == TRUTH || sort == FUNCTION;
	}

	/** @return Of what sort the values of a type are, a null beside them left out. */
	function sortOf(t:Null<CType>):Sort {
		return switch (Ways.opened(t, by.reader)) {
			case CTPath(['Int'], _): WHOLE;
			case CTPath(['Float'], _): PART;
			case CTPath(['Bool'], _): TRUTH;
			case CTPath(['String'], _): TEXT;
			case CTPath(['Array'], _): LIST;
			case CTPath(['Dynamic'] | ['Any'] | ['Void'] | ['Class'] | ['Enum'] | ['EnumValue'], _): OPEN;
			case CTPath(_[_.length - 1] => 'Map' | 'IMap' | 'StringMap' | 'IntMap' | 'ObjectMap' | 'EnumValueMap', _): MAP;
			case CTPath(path, _): isOfObjects(path.join('.')) ? OBJECT : OPEN;
			case CTFun(_, _): FUNCTION;
			case CTAnon(_): STRUCTURE;
			case _: OPEN;
		}
	}

	/** @return Whether a path is that of a class, an interface or an enum, and not of an abstract, which may stand for anything. */
	function isOfObjects(path:String):Bool {
		var type:Dynamic = by.reader.typeNamed(path);
		return type is ScriptedClass || type is ScriptedEnum || type is ScriptedInterface || TypeTools.isClass(type) && TypeTools.pathOf(type) == path
			|| TypeTools.isEnumType(type);
	}
}
