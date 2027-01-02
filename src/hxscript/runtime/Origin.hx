package hxscript.runtime;

import haxe.ds.ObjectMap;
import hxscript.proxy.TypeProxy;
import hxscript.syntax.Expr;
import hxscript.syntax.Outline;
import hxscript.syntax.Spot;
import hxscript.syntax.Turns;
import hxscript.types.AbstractOperator;
import hxscript.types.Externs;
import hxscript.types.Members;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.ScriptedTypedef;
import hxscript.types.TypeParams;
import hxscript.types.Ways;

using hxscript.types.TypeTools;

/** Something of which nothing says of what type it is, such as what an empty list will hold, and where it is in something that is followed. */
private class Unsaid {
	/** The longest way that is gone. */
	public static inline final FARTHEST:Int = 6;

	/** The step to what a function answers. */
	public static inline final ANSWER:String = '()';

	/** The path of the type of the list, the vector or the map that holds it, where one does. */
	public final path:Array<String>;

	/** Whether that is a vector rather than a list. */
	public final isVector:Bool;

	/** Whether that is a map. */
	public final isMap:Bool;

	/**
	 * The way to it from what is followed: null for what a list or a map holds, the name of a field, what `argument` and
	 * `ANSWER` say of a function, or what `parameter` says of an object.
	 */
	public final way:Array<Null<String>>;

	/** The way as a text. */
	public final key:String;

	/** Whether its type has null on top, so that null says nothing of it but where Haxe makes it one type with something else. */
	public final isUnder:Bool;

	/**
	 * @param path See the field.
	 * @param way The way to it, which is that to what a list or a map holds when none is given.
	 * @param isUnder See the field.
	 */
	public function new(path:Array<String>, ?way:Array<Null<String>>, isUnder:Bool = false) {
		this.path = path;
		this.isUnder = isUnder;
		isVector = path[path.length - 1] == 'Vector';
		isMap = path[path.length - 1] == 'Map';
		this.way = way ?? [null];
		key = [for (step in this.way) step ?? '[]'].join('.');
	}

	/** @return Whether what is followed is what holds it. */
	public inline function isHere():Bool {
		return way.length == 1 && way[0] == null;
	}

	/** @return Whether what is followed is a list or a map. */
	public inline function isHeld():Bool {
		return way.length > 0 && way[0] == null;
	}

	/** @return Whether what is followed is the very thing. */
	public inline function isItself():Bool {
		return way.length == 0;
	}

	/** @return The same in what holds what was followed so far. */
	public function within(step:Null<String>):Unsaid {
		return new Unsaid(path, [step].concat(way), isUnder);
	}

	/** @return The same in what that way leads to first. */
	public function nearer():Unsaid {
		return new Unsaid(path, way.slice(1), isUnder);
	}

	/** @return The same with null on top. */
	public function under():Unsaid {
		return isUnder ? this : new Unsaid(path, way, true);
	}

	/** @return The step to an argument of a function. */
	public static inline function argument(place:Int):String {
		return '($place';
	}

	/** @return Which argument of a function a step leads to, or -1 for any other step. */
	public static function placeOf(step:Null<String>):Int {
		return step == null || step == ANSWER || step.charCodeAt(0) != '('.code ? -1 : Std.parseInt(step.substr(1));
	}

	/** @return The step to what is given for a type parameter of a class, an interface or an enum, by the path of that and the place of the parameter. */
	public static inline function parameter(path:String, place:Int):String {
		return '<$place $path';
	}

	/** @return Whether a step is such a one. */
	public static inline function isParameter(step:Null<String>):Bool {
		return step != null && step.charCodeAt(0) == '<'.code;
	}

	/** @return The path such a step names. */
	public static inline function ownerOf(step:String):String {
		return step.substr(step.indexOf(' ') + 1);
	}

	/** @return The place such a step names. */
	public static inline function parameterOf(step:String):Int {
		return Std.parseInt(step.substring(1, step.indexOf(' ')));
	}

	/** @return Whether what is followed is an object, or a value of an enum, and it is a type parameter of that which has it. */
	public inline function isGiven():Bool {
		return way.length > 0 && isParameter(way[0]);
	}
}

/**
 * A way to something in a type, as `Unsaid.way` has it, the path of the list or the map that holds it where the last step goes into one, and whether
 * null is on top of it there.
 */
private typedef Reached = {way:Array<Null<String>>, path:Array<String>, isUnder:Bool};

/** What makes an object or a value of an enum: its type as a function, and what that gets. */
private typedef Making = {t:CType, args:Array<Expr>};

/**
 * Tells of what type something in a script is by where it comes from, the way Haxe works that out where no type is written.
 *
 * It reads what is written and runs nothing. All types have full paths. `Dynamic` is something that is declared to be
 * anything, a type parameter what is not known there, and null what nothing tells.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.types.ScriptedInterface)
class Origin {
	static final WHOLE:CType = CTPath(['Int'], null);
	static final NUMBER:CType = CTPath(['Float'], null);
	static final TEXT:CType = CTPath(['String'], null);
	static final TRUTH:CType = CTPath(['Bool'], null);
	static final ANY:CType = CTPath(['Dynamic'], null);

	/** What comes out of `Dynamic` where Haxe leaves open what that is, so that what is done with it first tells it. Only `isVery` tells it from `ANY`. */
	static final UNBOUND:CType = CTPath(['Dynamic'], null);

	/** What is declared to be anything and may be null as well. */
	static final NULLABLE:CType = CTPath(['Dynamic'], null);

	/** What Haxe takes for a `Float` since something in it comes out of `Dynamic`, which no value has to be made for. */
	static final PART:CType = CTPath(['Float'], null);

	/** The name of what stands for something that is not known. */
	public static inline var UNKNOWN:String = '?';

	/** Stands for what is not known inside of a type that is. */
	static final LEFT:CType = CTPath(['Dynamic'], [CTNamed(UNKNOWN, ANY)]);

	/** The type of null where nothing else is known. */
	static final NOTHING:CType = CTPath(['Null'], [LEFT]);

	/** The interpreter that sees the names where what is asked for is written. */
	var reader:Interp;

	/** The class of the script that is written in, or null for a script by itself. */
	var around:Null<ScriptedClass>;

	/** What was found out so far. */
	var found:ObjectMap<Expr, Null<CType>>;

	/** What is being found out, of which nothing is known until then, with how many things were being found out when each began. */
	var sought:ObjectMap<{}, Int>;

	/** Whether such a thing was asked for since this was set to false. */
	static var isRound:Bool = false;

	/** Whether more was told than can be seen since what is being found out was begun, so that what is not known then is not merely open. */
	static var isBeyond:Bool = false;

	/** What is being followed to where it goes, and the variables it is in then, see `toldIn`, with the same number. */
	var followed:ObjectMap<{}, Int>;

	/** What stands in `followed` for something that has what is looked for in it, by the way to that. */
	var ways:ObjectMap<{}, Map<String, Unsaid>>;

	/** The function in which something that is followed was told last, where that is another place than the one it goes on from, see `earliest`. */
	var tellingIn:Null<Expr> = null;

	/** Where in the text that place is. */
	var tellingAt:Int = 0;

	/** Where null was told of it by itself, in front of what tells its type, or null where it was not. */
	var nulling:Null<Where> = null;

	/** Whether null was put there before. */
	var hadNull:Bool = false;

	/**
	 * What was found out with something that was still being found out itself. It may turn out to be otherwise once that is
	 * known, and is found out once more then: an answer does not depend on what was asked before.
	 */
	var halves:ObjectMap<{}, Half>;

	/** The things `halves` tells of, in order. */
	var halved:Array<{}>;

	/** The calls and constructors of which `atLeast` is finding out what they make. */
	var making:Array<Expr>;

	/** How many things are being found out. */
	static var depth:Int = 0;

	/** The outermost of them that was asked for again, or `NONE`. */
	static var outermost:Int = NONE;

	/** For each of them what `outermost` and `isBeyond` were when it began, and how many `halved` there were. */
	static final marks:Array<Int> = [];

	static inline final NONE:Int = 0x3FFFFFFF;

	/** The value of which `taken` asks what it becomes. Where it is the first in a place it tells the type of that itself. */
	var asked:Null<Expr>;

	/** Whether what got a value out of `Dynamic` is left open, also where a later use tells its type, see `isGivenAnything`. */
	var isAsGiven:Bool;

	/** The same for arguments that are written without a type. One nothing tells is a type parameter in its function. */
	var told:ObjectMap<Argument, Null<CType>>;

	/**
	 * @param reader The interpreter that sees the names where what is asked for is written.
	 * @param around The class of the script that is written in, or null for a script by itself.
	 * @param with What found out something so far that this goes on with, or null for nothing.
	 */
	public function new(reader:Interp, around:Null<ScriptedClass>, ?with:Origin) {
		this.reader = reader;
		this.around = around;
		found = with == null ? new ObjectMap() : with.found;
		sought = with == null ? new ObjectMap() : with.sought;
		told = with == null ? new ObjectMap() : with.told;
		followed = with == null ? new ObjectMap() : with.followed;
		ways = with == null ? new ObjectMap() : with.ways;
		halves = with == null ? new ObjectMap() : with.halves;
		halved = with == null ? [] : with.halved;
		making = with == null ? [] : with.making;
		asked = with == null ? null : with.asked;
		isAsGiven = with != null && with.isAsGiven;
	}

	/**
	 * @param at The place of something that is read.
	 * @return Whether a script may have a value out of `Dynamic` there that is not of the type Haxe has for it: something without a written type
	 *         keeps what it gets as it is, and a later use tells its type.
	 */
	public function isGivenAnything(at:Spot):Bool {
		if (reader.environment != null && !reader.environment.isGivenLater)
			return false;

		var by:Origin = new Origin(reader, around);
		by.isAsGiven = true;
		return isAnything(solid(by.of(at)));
	}

	/** Takes note of that a later use told the type of something that got a value out of `Dynamic` before. */
	function noteGiven():Void {
		if (reader.environment != null)
			reader.environment.isGivenLater = true;
	}

	/** @return Whether something is being found out, or was when that was broken off. */
	public function isBusy():Bool {
		return sought.keys().hasNext() || followed.keys().hasNext();
	}

	/** @return Whether something has its type from elsewhere. That of a choice or of a literal is told by where it goes. */
	public static function isBrought(e:Expr):Bool {
		return switch (e.e) {
			case EIdent(_) | EField(_, _, _) | EArray(_, _) | ECall(_, _): true;
			case EParent(inner) | EMeta(_, _, inner): isBrought(inner);
			case _: false;
		}
	}

	/** @return Whether something says itself of what type it is, wherever it goes. That of an empty list or of a new object may be told by where that is. */
	public static function speaksFor(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): speaksFor(inner);
			case EArrayDecl([]) | ENew(_, _) | EFunction(_, _, _, _, _): false;
			case _: true;
		}
	}

	/**
	 * @param at The place of an expression.
	 * @return Its type, or null when nothing tells it.
	 */
	public function of(at:Spot):Null<CType> {
		var e:Expr = at.e;
		if (found.exists(e))
			return found.get(e);
		if (isUnderway(e))
			return halves.exists(e) ? halves.get(e).t : atLeast(at);

		var within:Null<Expr> = tellingIn;
		var before:Int = tellingAt;
		var nulled:Null<Where> = nulling;
		begin(sought, e);
		var t:Null<CType> = typeOf(at);
		if (end(sought, e, t))
			found.set(e, t);
		tellingIn = within;
		tellingAt = before;
		nulling = nulled;
		return t;
	}

	/** @return What something is in any case while it is being found out, or null when that is not known. */
	function atLeast(at:Spot):Null<CType> {
		return switch (at.e.e) {
			case EField(owner, 'length', _) if (isUntold(at.at(owner))): WHOLE;
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by): atLeast(by);
					case null if (isMember(name)): atLeast(root(name));
					case _: null;
				}
			case _ if (beginsBare(at.e)): CTPath(['Array'], [LEFT]);
			case EVar(_, null, init, _, _, _, _) if (init != null && !init.e.match(EIdent(_))): atLeast(at.at(init));
			case ENew(path, _): openObject(path);
			case ECall(_, _) | EField(_, _, _) if (!making.contains(at.e)):
				making.push(at.e);
				var made:Null<CType> = given(makingOf(at)?.t);
				making.pop();
				switch (made) {
					case CTPath(path, params) if (params != null): CTPath(path, [for (_ in params) LEFT]);
					case _: null;
				}
			case _: null;
		}
	}

	/** @return The type of a new object while nothing is known of what is given for the type parameters of its class. */
	function openObject(path:String):CType {
		var t:CType = Ways.opened(full(CTPath(path.split('.'), null)), reader);
		return switch (t) {
			case CTPath(path, null):
				var names:Array<String> = paramsOf(path.join('.'));
				names.length == 0 ? t : CTPath(path, [for (_ in names) LEFT]);
			case _: t;
		}
	}

	/** @return The type of a function of a list or a map while nothing is known of what that holds, or null. */
	function atLeastOf(owner:Spot, name:String):Null<CType> {
		var on:Null<CType> = atLeast(owner);
		return on == null ? null : memberOf(on, name) ?? broughtFor(on, name);
	}

	/** @return Whether something is being found out, or was as far as it can be while something else is. */
	function isUnderway(key:{}):Bool {
		var by:Null<Int> = sought.get(key) ?? halves.get(key)?.by;
		if (by == null)
			return false;

		isRound = true;
		if (halves.get(key)?.isBeyond == true)
			isBeyond = true;
		reach(by);
		return true;
	}

	/** @return Whether something is not known only because that rests on what is still being found out. */
	inline function isResting(e:Expr):Bool {
		return sought.exists(e) || halves.get(e)?.isBeyond == false;
	}

	/** @return Whether something is among what is being found out or followed. */
	static function isAmid(among:ObjectMap<{}, Int>, key:{}):Bool {
		var by:Null<Int> = among.get(key);
		if (by != null)
			reach(by);
		return by != null;
	}

	/** Takes note of that something was asked for that is still being found out. */
	static inline function reach(by:Int):Void {
		if (by < outermost)
			outermost = by;
	}

	/** Takes note of that something is being found out from now on. */
	function begin(among:ObjectMap<{}, Int>, key:{}):Void {
		among.set(key, ++depth);
		marks.push(outermost);
		marks.push(isBeyond ? 1 : 0);
		marks.push(halved.length);
		outermost = NONE;
		isBeyond = false;
	}

	/**
	 * Takes note of that it is found out.
	 *
	 * @param t What it is, which is kept for as long as it holds where that is not for good. Nothing is with something that is only followed.
	 * @return Whether it is for good.
	 */
	function end(among:ObjectMap<{}, Int>, key:{}, ?t:CType):Bool {
		var from:Int = marks.pop();
		var wasBeyond:Bool = marks.pop() == 1;
		var before:Int = marks.pop();
		var isWhole:Bool = outermost >= depth;
		among.remove(key);
		depth--;

		if (isWhole) {
			outermost = NONE;
			while (halved.length > from)
				halves.remove(halved.pop());
		} else {
			for (i in from...halved.length) {
				var half:Half = halves.get(halved[i]);
				if (outermost < half.by)
					half.by = outermost;
			}
			if (among == sought) {
				halves.set(key, {t: t, by: outermost, isBeyond: isBeyond});
				halved.push(key);
			}
		}

		isBeyond = wasBeyond || isBeyond && (t == null || TypeParams.mentions(t));
		reach(before);
		return isWhole;
	}

	/**
	 * @param at The place of a list, a vector or a map.
	 * @return The type of what is in it, or null when nothing tells it.
	 */
	public function heldBy(at:Spot):Null<CType> {
		return held(of(at));
	}

	function typeOf(at:Spot):Null<CType> {
		inline function part(e:Expr):Null<CType> {
			return of(at.at(e));
		}

		return switch (at.e.e) {
			case EConst(CInt(_)): WHOLE;
			case EConst(CFloat(_)): NUMBER;
			case EConst(CString(_, _)): TEXT;
			case EIdent('true' | 'false'): TRUTH;
			case EIdent('null'): begunWith(at);
			case EIdent('this'): self();
			case EIdent(name): valueOf(at, at, named(at, name));
			case EParent(e) | EMeta(_, _, e): part(e);
			case ECheckType(_, t): full(t);
			case ECast(_, t): t == null ? UNBOUND : full(t);
			case ETernary(_, a, b) | EIf(_, a, b): b == null ? null : joined([at.at(a), at.at(b)]);
			case EBlock(list): list.length == 0 ? null : part(list[list.length - 1]);
			case ESwitch(_, cases, other): joined([for (one in cases) at.at(one.expr)].concat(other == null ? [] : [at.at(other)]));
			case ETry(e, _, _, caught, more):
				var all:Array<Spot> = [at.at(e), at.at(caught)].concat([for (one in more ?? []) at.at(one.expr)]);
				all.reverse();
				joined(all);
			case EArrayDecl(parts): list(at, parts);
			case EObject(fields): CTAnon([for (field in fields) {name: field.name, t: part(field.e) ?? LEFT}]);
			case EVar(_, _, _, _, _, _, _): variable(at);
			case ENew(path, args): made(at, path, args);
			case EField(owner, f, _): passed(at.e, valueOf(at, at, field(at, owner, f)));
			case EArray(owner, index): passed(at.e, indexed(part(owner), at.at(index)));
			case ECall(callee, args): passed(at.e, valueOf(at, at.at(callee), answer(at, callee, args)));
			case EBinop(op, a, b): reckoned(op, at.at(a), at.at(b));
			case EUnop('!', _, e): served('u!', [part(e)]) ?? TRUTH;
			case EUnop(op, prefix, e): op == '...' ? null : served((prefix ? 'u' : 'p') + op, [part(e)]) ?? turned(op, at.at(e));
			case EFunction(args, body, _, ret, _): work(at, args, body, ret);
			case _: null;
		}
	}

	/**
	 * @param at Where a value is made or read.
	 * @param by What names the constructor, where it is one of an enum.
	 * @param t What is known of its type.
	 * @return The type. What a value of an enum does not say itself of the type parameters of that is told by where it goes.
	 */
	function valueOf(at:Spot, by:Spot, t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(path, params) if (TypeParams.mentions(t) && path[0] != 'Dynamic' && constructing(by) != null):
				var names:Array<String> = paramsOf(path.join('.'));
				completedAt(at, TypeParams.filled(t, names, [for (_ in names) LEFT]), [], path);
			case _: t;
		}
	}

	/** @return A type as it is written, with full paths. */
	inline function full(t:CType):CType {
		return reader.absolute(t);
	}

	/** @return A type, or null for one that is not known. */
	static function known(t:Null<CType>):Null<CType> {
		return TypeParams.isName(t) ? null : t;
	}

	/** @return The same with what the interpreter found out with the names of another module in it. */
	function read(t:Null<CType>):Null<CType> {
		return t == null ? null : known((reader.writtenIn ?? reader).absolute(t));
	}

	static function isText(t:Null<CType>):Bool {
		return t.match(CTPath(['String'], _));
	}

	static function isWhole(t:Null<CType>):Bool {
		return t.match(CTPath(['Int'], _));
	}

	static function isNumber(t:Null<CType>):Bool {
		return t.match(CTPath(['Int'] | ['Float'], _));
	}

	/** @return Whether a type is the very one, and not only written the same. */
	static function isVery(t:Null<CType>, one:CType):Bool {
		return switch ([t, one]) {
			case [CTPath(path, _), CTPath(other, _)]: path == other;
			case _: false;
		}
	}

	/** @return Whether a type is a `Float` for no other reason than that something comes out of `Dynamic`, so that a whole number is as good there. */
	public static inline function isPart(t:Null<CType>):Bool {
		return isVery(t, PART);
	}

	/** @return Whether a type is `Dynamic` to Haxe by what is written, and not left open. */
	static function isDeclaredAny(t:Null<CType>):Bool {
		return isAnything(solid(t)) && !isVery(solid(t), UNBOUND);
	}

	/**
	 * @param t What something is to Haxe.
	 * @return The same without what Haxe makes a `Float` of since it comes out of `Dynamic`: a script has a whole number there where
	 *         that fits.
	 */
	public static function asHeld(t:Null<CType>):Null<CType> {
		return switch (t) {
			case null: null;
			case _ if (isPart(t)): LEFT;
			case CTPath(path, inner) if (inner != null): CTPath(path, [for (one in inner) asHeld(one)]);
			case CTFun(args, ret): CTFun([for (arg in args) asHeld(arg)], asHeld(ret));
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: asHeld(field.t), meta: field.meta}]);
			case CTParent(inner): CTParent(asHeld(inner));
			case CTOpt(inner): CTOpt(asHeld(inner));
			case CTNamed(name, inner): CTNamed(name, asHeld(inner));
			case _: t;
		}
	}

	/** @return What Haxe has of a type where none is written: one that is `Dynamic` is left open. */
	static function unbound(t:Null<CType>):Null<CType> {
		return isAnything(t) && !isVery(t, NULLABLE) ? UNBOUND : t;
	}

	/** @return A type that also has null. */
	static function maybe(t:CType):CType {
		return switch (t) {
			case CTPath(['Dynamic'], null) if (!isVery(t, UNBOUND)): NULLABLE;
			case CTPath(['Null'], [_]): t;
			case CTPath(['Dynamic'], null | [_]) if (!TypeParams.isName(t)): t;
			case _: CTPath(['Null'], [t]);
		}
	}

	/** @return A type without the null it has as well. */
	public static function solid(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): solid(inner);
			case _: t;
		}
	}

	/**
	 * @param places Some places, one of which is taken.
	 * @param isBound Whether the first one settles the type for the others, so that null in one of those is none, as with what
	 *                a function answers.
	 * @param isFilling Whether these are the sides of `??`, see `sideOf`.
	 * @return The one type of what stands there. What comes out of `Dynamic` says nothing beside something else.
	 */
	function joined(places:Array<Spot>, isBound:Bool = false, isFilling:Bool = false):Null<CType> {
		var one:Null<CType> = null;
		var isMaybe:Bool = false;
		var isLeft:Bool = false;
		var loose:Null<CType> = null;
		for (place in places) {
			if (Spot.isNothing(place.e)) {
				isMaybe = true;
				continue;
			}
			isRound = false;
			var t:Null<CType> = isFilling ? sideOf(place) : of(place);
			if (t == null && (isRound || halves.exists(place.e)))
				continue;
			if (t == null && (isLeaving(place.e) || isBare(place.e))) {
				isLeft = true;
				continue;
			}
			if (t == null)
				return null;
			if (isAnything(t)) {
				loose = loose == null ? t : UNBOUND;
				continue;
			}
			if (t.match(CTPath(['Null'], _))) {
				isMaybe = isMaybe || !isBound || one == null;
				t = solid(t);
			}
			one = one == null || isBound && !TypeParams.mentions(one) && !TypeParams.mentions(t) && (isTaken(t, one) || isAlike(t, one)) ? one ?? t : both(one, t);
		}
		if (one == null)
			return isLeft ? null : loose != null ? (isBound || isMaybe ? unbound(loose) : loose) : isMaybe ? maybe(LEFT) : null;
		return isMaybe ? maybe(one) : one;
	}

	/** @return Whether something is a new list that does not say what it will hold. */
	static function isBare(e:Expr):Bool {
		return switch (e.e) {
			case EArrayDecl([]) | ENew('Array', _): true;
			case EParent(inner) | EMeta(_, _, inner): isBare(inner);
			case EBlock(parts): parts.length > 0 && isBare(parts[parts.length - 1]);
			case EIf(_, a, b) | ETernary(_, a, b): b != null && (isBare(a) || isLeaving(a)) && (isBare(b) || isLeaving(b));
			case _: false;
		}
	}

	/** @return Whether something is such a list, or a variable that begins with one. */
	static function beginsBare(e:Expr):Bool {
		return switch (e.e) {
			case EVar(_, null, init, _, _, _, _): init != null && isBare(init);
			case _: isBare(e);
		}
	}

	/** @return Whether two types are the same but for what they hold. */
	static function isAlike(a:CType, b:CType):Bool {
		return switch ([a, b]) {
			case [CTPath(path, given), CTPath(other, params)]: path.join('.') == other.join('.') && (given ?? []).length > 0 && (params ?? []).length > 0;
			case _: false;
		}
	}

	/** @return The type that two others have in common. */
	function both(a:CType, b:CType):CType {
		if (isNumber(a) && isNumber(b))
			return numbered(a, b);
		if (TypeParams.isName(a))
			return b;
		if (TypeParams.isName(b) || isSame(a, b))
			return a;

		var alike:Null<CType> = isAlike(a, b) ? heldAlike(a, b) : null;
		if (alike != null)
			return alike;
		return switch ([a, b]) {
			case [CTPath(path, params), CTPath(other, given)] if (path.join('.') == other.join('.') && Lambda.exists(params ?? [], TypeParams.isName)):
				CTPath(path, [for (i => one in params) given == null || i >= given.length ? one : both(one, given[i])]);
			case [CTPath(path, _), CTPath(other, given)] if (path.join('.') == other.join('.') && Lambda.exists(given ?? [], TypeParams.isName)):
				both(b, a);
			case [CTPath(path, null | []), CTPath(other, null | [])]:
				shared(reader.typeNamed(path.join('.')), reader.typeNamed(other.join('.'))) ?? ANY;
			case _: ANY;
		}
	}

	/**
	 * @param a What a list, a map or something like it holds.
	 * @param b What another one holds.
	 * @return The type Haxe takes that for where one of them is taken: that of the first one, as null is no difference there. Null for two
	 *         types that differ in more than that.
	 */
	static function heldAlike(a:CType, b:CType):Null<CType> {
		var one:CType = solid(a);
		var other:CType = solid(b);
		if (TypeParams.isName(one))
			return one == a ? b : maybe(other);
		if (TypeParams.isName(other))
			return a;

		switch ([one, other]) {
			case [CTPath(path, params), CTPath(with, given)]:
				var count:Int = params?.length ?? 0;
				if (path.join('.') != with.join('.') || count != (given?.length ?? 0))
					return null;
				if (count == 0)
					return a;

				var all:Array<CType> = [];
				for (i => param in params) {
					var held:Null<CType> = heldAlike(param, given[i]);
					if (held == null)
						return null;
					all.push(held);
				}
				return one == a ? CTPath(path, all) : maybe(CTPath(path, all));
			case [CTPath(_, _), _] | [_, CTPath(_, _)]:
				return null;
			case _:
				return a;
		}
	}

	/** @return The type two types of numbers have in common. */
	static function numbered(a:CType, b:CType):CType {
		return isWhole(a) && isWhole(b) ? WHOLE : (isWhole(a) || isPart(a)) && (isWhole(b) || isPart(b)) ? PART : NUMBER;
	}

	/** @return The type of the first class or interface that the objects of two of those are of, or null when there is none. */
	static function shared(a:Dynamic, b:Dynamic):Null<CType> {
		if (a is ScriptedInterface || b is ScriptedInterface) {
			var face:ScriptedInterface = a is ScriptedInterface ? cast a : cast b;
			var other:Dynamic = a == face ? b : a;
			return other is ScriptedClass && (cast other : ScriptedClass).implementsInterface(face) ? CTPath(face.path.split('.'), null) : null;
		}

		var at:Dynamic = a;
		while (at is ScriptedClass) {
			if (isOf(b, at))
				return CTPath((cast at : ScriptedClass).path.split('.'), null);
			at = (cast at : ScriptedClass).extending;
		}
		if (at is Class)
			while (at != null) {
				if (isOf(b, at))
					return CTPath(TypeProxy.getClassName(at).split('.'), null);
				at = Type.getSuperClass(at);
			}

		at = a;
		while (at is ScriptedClass) {
			for (one in (cast at : ScriptedClass).interfaces)
				if (one is ScriptedInterface && b is ScriptedClass && (cast b : ScriptedClass).implementsInterface(cast one))
					return CTPath((cast one : ScriptedInterface).path.split('.'), null);
			at = (cast at : ScriptedClass).extending;
		}
		return null;
	}

	/** @return Whether a class is another one, or extends it. */
	static function isOf(type:Dynamic, by:Dynamic):Bool {
		while (type != null) {
			if (type == by)
				return true;
			type = type is ScriptedClass ? (cast type : ScriptedClass).extending : type is Class ? Type.getSuperClass(type) : null;
		}
		return false;
	}

	/** @return Whether two types are written the same, as far as that can matter for what they hold. */
	public static function isSame(a:CType, b:CType):Bool {
		return switch ([a, b]) {
			case [CTPath(path, params), CTPath(other, given)]:
				path.join('.') == other.join('.') && (params ?? []).length == (given ?? []).length
					&& !Lambda.exists([for (i => one in params ?? []) isSame(one, given[i])], same -> !same);
			case [CTPath(_, _), _] | [_, CTPath(_, _)]: false;
			case _: true;
		}
	}

	/** @return A type, with null beside that of a number or a truth value where a `?.` on the way to an expression may leave it out. */
	function passed(e:Expr, t:Null<CType>):Null<CType> {
		return t != null && isPassing(e) && reader.unsetHere(t) != null ? maybe(t) : t;
	}

	/** @return Whether a step on the way to an expression is a `?.`, after which Haxe takes none of the others where there is null. */
	public static function isPassing(e:Expr):Bool {
		return switch (e.e) {
			case EField(_, _, true): true;
			case EField(owner, _, _) | EArray(owner, _) | ECall(owner, _): isPassing(owner);
			case _: false;
		}
	}

	/** @return The type of `this`, which in a function of an abstract is what lies underneath that. */
	function self():Null<CType> {
		if (around == null)
			return null;
		if (around.holding == null)
			return CTPath(around.path.split('.'), ownOf(around.path));
		return around.holding.underlying == null ? null : full(around.holding.underlying);
	}

	/** @return Whether an expression is the object the class around is written for, so that what is behind its dot is a member of that. */
	function isSelf(e:Expr):Bool {
		return e.e.match(EIdent('this' | 'super')) && around?.holding == null;
	}

	/** @return The type of what a name stands for. */
	function named(at:Spot, name:String):Null<CType> {
		switch (at.declaration(name)) {
			case DVariable(by):
				return variable(by);
			case DFunction(by):
				return of(by);
			case DArgument(arg, by):
				return arg.rest == true ? CTPath(['haxe', 'Rest'], [argument(arg, by) ?? LEFT]) : argument(arg, by);
			case DStep(over, isKey):
				var t:Null<CType> = step(of(over), isKey);
				return !isKey && isOfMap(solid(of(over))) && !over.isWhole && over.out(1).e.e.match(EFor(_, _, _)) ? unbound(t) : t;
			case DTaken(by, pattern):
				return switch (by.e.e) {
					case ESwitch(subject, _, _): matching(pattern, name, of(by.at(subject)), by.at(subject));
					case _: null;
				}
			case DCaught(t):
				return t == null ? null : full(t);
			case null:
		}

		return isMember(name) ? member(name) : (name.isTypeIdentifier() ? expected(at, name) : null) ?? imported(name) ?? expected(at, name);
	}

	/** @return The type of what a bare name is in the type that is wanted there, where that has a constructor or a constant called so. */
	function expected(at:Spot, name:String):Null<CType> {
		return switch (solid(meant(at))) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				if (type is ScriptedAbstract)
					(cast type : ScriptedAbstract).constants.contains(name) ? ofType(type, name) : null;
				else
					constructed(type, name);
			case _: null;
		}
	}

	/** @return The type Haxe looks for a bare name in before it looks among what is imported: the one that is wanted of it, or of what it answers where it is called. */
	function meant(at:Spot):Null<CType> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): meant(by);
			case ECall(callee, _) if (callee == at.e): meant(by);
			case EBinop('==' | '!=' | '??', a, b) if (b == at.e): of(by.at(a));
			case ESwitch(over, cases, _) if (Lambda.exists(cases, one -> one.values.contains(at.e))): of(by.at(over));
			case _: wanted(at, true);
		}
	}

	/**
	 * @param pattern A pattern.
	 * @param name A name that stands in it.
	 * @param t The type of what the pattern is held against, or null when that is not known.
	 * @param from Where that is written, or null for something in it.
	 * @return The type of what the name has, or null when nothing tells it.
	 */
	function matching(pattern:Expr, name:String, t:Null<CType>, ?from:Spot):Null<CType> {
		inline function among(parts:Array<Expr>, of:Int->Null<CType>):Null<CType> {
			var at:Int = Lambda.findIndex(parts, part -> Spot.names(part, name));
			return at < 0 ? null : matching(parts[at], name, of(at));
		}

		return switch (pattern.e) {
			case EIdent(_) | EVar(_, _, _, _, _, _, _) | EBinop('=', {e: EIdent(_ == name => true)}, _): t;
			case EParent(inner) | EMeta(_, _, inner) | ECheckType(inner, _): matching(inner, name, t, from);
			case EBinop('=', _, inner): matching(inner, name, t, from);
			case EBinop('|', a, b): matching(Spot.names(a, name) ? a : b, name, t, from);
			case EObject(fields): among([for (field in fields) field.e], at -> memberOf(t, fields[at].name));
			case ECall({e: EIdent(constructor) | EField(_, constructor, _)}, args): among(args, at -> carried(t, constructor, at));
			case EArrayDecl(parts):
				switch (from?.e.e) {
					case EParent(e) | EMeta(_, _, e): matching(pattern, name, t, from.at(e));
					case EArrayDecl(given) if (given.length == parts.length): among(parts, at -> of(from.at(given[at])));
					case _: among(parts, at -> held(t));
				}
			case _: null;
		}
	}

	/** @return The type of an argument of a constructor in a value of an enum, or null when that is not known. */
	function carried(t:Null<CType>, constructor:String, at:Int):Null<CType> {
		return switch (solid(t)) {
			case CTPath(path, params):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				var decl:Null<EnumDecl> = type is ScriptedEnum ? (cast type : ScriptedEnum).decl : TypeTools.isEnumType(type) ? Externs.enumOf(type) : null;
				var takes:Null<CType> = type is ScriptedEnum ? (cast type : ScriptedEnum).argumentType(constructor, at)
					: decl != null ? Externs.takenBy(decl, constructor, at)
					: TypeTools.isEnumType(type) ? Interp.takenAt(Members.member(Type.getEnumName(type), constructor, true), at) : null;
				if (!TypeParams.mentions(takes))
					takes;
				else if (decl == null || decl.params == null || params == null || params.length != decl.params.length)
					null;
				else
					unbound(known(TypeParams.filled(takes, decl.params, params)));
			case _: null;
		}
	}

	/** @return The type of a static or of a constructor of an enum that is imported by its name, or null when there is none. */
	function imported(name:String):Null<CType> {
		switch (reader.imported(name)) {
			case RProperty(holder, f):
				return ofType(holder, f);
			case _:
		}

		var kept:Dynamic = reader.valueImported(name);
		if (!(kept is Reference))
			return null;
		return switch ((cast kept : Reference)) {
			case REnumValue(type, at): constructed(type, type is ScriptedEnum ? (cast type : ScriptedEnum).constructNames()[at] : Type.getEnumConstructs(type)[at]);
			case _: null;
		}
	}

	/** @return The type of a constructor of an enum: that of the enum where it takes nothing, else the one of a function, or null when there is none. */
	function constructed(type:Dynamic, name:String):Null<CType> {
		if (type is ScriptedEnum) {
			var decl:EnumDecl = (cast type : ScriptedEnum).decl;
			var made:Null<EnumFieldDecl> = decl.constructs.get(name);
			var gives:CType = CTPath((cast type : ScriptedEnum).path.split('.'), decl.params == null ? null : [for (param in decl.params) CTPath(['Dynamic'], [CTNamed(param, ANY)])]);
			if (made == null || made.arguments == null)
				return made == null ? null : gives;
			return CTFun([
				for (at => arg in made.arguments) {
					var t:CType = (cast type : ScriptedEnum).argumentType(name, at) ?? LEFT;
					arg.opt ? CTOpt(isVery(t, LEFT) ? t : maybe(t)) : t;
				}
			], gives);
		}

		if (!TypeTools.isEnumType(type) || !Type.getEnumConstructs(type).contains(name))
			return null;
		var path:String = Type.getEnumName(type);
		return switch (hosted(path, name, true)) {
			case CTFun(args, _): CTFun(args, CTPath(path.split('.'), [for (param in Members.params(path)) CTPath(['Dynamic'], [CTNamed(param, ANY)])]));
			case _: CTPath(path.split('.'), [for (_ in Members.params(path)) LEFT]);
		}
	}

	/** @return The type of the constructor of a class as a function: what that answers is an object of the class. */
	public function factory(type:Dynamic):Null<CType> {
		return switch (maker(type)) {
			case CTFun(args, gives): CTFun(args.map(needed), gives);
			case _: null;
		}
	}

	/** @return The same with the arguments as they are declared, also of an abstract, or null when that is not known. */
	function maker(type:Dynamic):Null<CType> {
		var isAbstract:Bool = type is ScriptedAbstract;
		if (!isAbstract && !(type is ScriptedClass) && !(type is Class) || isAbstract && !reader.isReady(cast type))
			return null;

		var path:String = isAbstract ? (cast type : ScriptedAbstract).path : type is ScriptedClass ? (cast type : ScriptedClass).path : TypeProxy.getClassName(type);
		var own:Null<Array<CType>> = ownOf(path);
		return switch (isAbstract ? ofValue(cast type, ScriptedAbstract.CTOR) : memberGiven(path, 'new', own ?? [])) {
			case CTFun(args, _): CTFun(args, CTPath(path.split('.'), own));
			case _: null;
		}
	}

	/** @return The type parameters of a type as they are given to its own object, or null for none. */
	function ownOf(path:String):Null<Array<CType>> {
		var names:Array<String> = paramsOf(path);
		return names.length == 0 ? null : [for (name in names) CTPath(['Dynamic'], [CTNamed(name, ANY)])];
	}

	/** @return What makes the object, or the value of an enum, that stands somewhere, or null where nothing is made. */
	function makingOf(at:Spot):Null<Making> {
		switch (at.e.e) {
			case ENew(path, args):
				var t:Null<CType> = maker(reader.typeNamed(path));
				return t == null ? null : {t: t, args: args};
			case ECall(callee, args):
				var t:Null<CType> = constructing(at.at(callee));
				return t.match(CTFun(_, _)) ? {t: t, args: args} : null;
			case _:
				var t:Null<CType> = constructing(at);
				return t == null || t.match(CTFun(_, _)) ? null : {t: CTFun([], t), args: []};
		}
	}

	/** @return The type of the constructor of an enum that is named somewhere, with the type parameters of that by their names, or null where none is. */
	function constructing(at:Spot):Null<CType> {
		switch (at.e.e) {
			case EIdent(name) if (at.declaration(name) == null && !isMember(name)):
				var t:Null<CType> = expected(at, name);
				if (t != null)
					return makesValue(given(t) ?? t) ? opening(t) : null;
				var kept:Dynamic = reader.valueImported(name);
				return kept is Reference && (cast kept : Reference).match(REnumValue(_, _)) ? opening(imported(name)) : null;
			case EField(owner, name, _):
				var type:Dynamic = typeBy(at, owner);
				return type is ScriptedEnum || TypeTools.isEnumType(type) ? opening(constructed(type, name)) : null;
			case _:
				return null;
		}
	}

	/** @return The type of a constructor of an enum with the type parameters of that by their names, also where it takes nothing. */
	function opening(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(path, params) if (params != null): CTPath(path, [for (name in paramsOf(path.join('.'))) CTPath(['Dynamic'], [CTNamed(name, ANY)])]);
			case _: t;
		}
	}

	/** @return The type of an argument that has to be given to a constructor as a value, whatever that takes where it is left out. */
	static function needed(arg:CType):CType {
		return switch (arg) {
			case CTNamed(name, inner): CTNamed(name, needed(inner));
			case CTOpt(inner): inner;
			case _: arg;
		}
	}

	/** @return The type of a variable that is declared somewhere. */
	function variable(by:Spot):Null<CType> {
		return switch (by.e.e) {
			case EVar(_, t, _, _, _, _, _) if (t != null): full(t);
			case EVar(name, _, null, _, _, _, _): usedAs(by, name);
			case EVar(name, _, init, _, _, _, _) if (Spot.isNothing(init)):
				var t:Null<CType> = usedAs(by, name);
				t == null ? null : isAnything(solid(t)) ? UNBOUND : maybe(t);
			case EVar(name, _, init, _, _, _, _): unbound(settled(of(by.at(init)), by, name));
			case _: null;
		}
	}

	/** @return The type of a variable by what it begins with. What a list that is made for it leaves open its first use tells. */
	function settled(t:Null<CType>, by:Spot, name:String):Null<CType> {
		return switch (t) {
			case CTPath(path = ['Array'] | ['haxe', 'ds', 'Vector'], [CTPath(['Dynamic'], [CTNamed(_, _)])]) if (!isPending(by.e)):
				begin(sought, by.e);
				var told:Null<CType> = firstIn(by, name, new Unsaid(path));
				end(sought, by.e);
				told == null ? t : CTPath(path, [told]);
			case _: t;
		}
	}

	/** @return The type of null by what is done first with what begins with it: a variable, a list, a map or a structure. */
	function begunWith(at:Spot):Null<CType> {
		if (at.isWhole)
			return null;

		var list:Null<Spot> = gatheredBy(at);
		var by:Spot = at.out(1);
		var t:Null<CType> = switch (by.e.e) {
			case _ if (list != null): begunIn(list, ['Array'], null);
			case EParent(_) | EMeta(_, _, _): begunWith(by);
			case EVar(name, null, _, _, _, _, _): usedAs(by, name);
			case EObject(fields): begunIn(by, ['Array'], Lambda.find(fields, field -> field.e == at.e).name);
			case EArrayDecl(_): begunIn(by, ['Array'], null);
			case EBinop('=>', _, v) if (v == at.e && !by.isWhole): begunIn(gatheredBy(by) ?? by.out(1), ['Map'], null);
			case _: null;
		}
		return t == null ? null : maybe(t);
	}

	/**
	 * @param at The place of a list, a map or a structure as it is written.
	 * @param path The path of its type.
	 * @param step The step to something in it, see `Unsaid.way`.
	 * @return The type of that by what is done with it first where the whole goes, or null when nothing tells it.
	 */
	function begunIn(at:Spot, path:Array<String>, step:Null<String>):Null<CType> {
		var t:Null<CType> = toldBy(look -> look(at), use -> toldIn(use, e -> e == at.e, new Unsaid(path, [step])));
		return isLeftInside(t) ? completedAt(at, t, [step], path) : t;
	}

	/** @return Whether it is being found out what an expression is, which so tells nothing by itself. */
	function isPending(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isPending(inner);
			case _: isAmid(sought, e);
		}
	}

	/** @return What a type tells where something is handed on that is followed: nothing where that takes anything, and more than can be seen where it is not known. */
	static function aside(t:Null<CType>, tell:CType->Null<CType>):Null<CType> {
		return t == null ? LEFT : isAny(solid(t)) ? null : tell(t);
	}

	/** @return The type of an argument: as it is written, of its default value, or as whoever is given the function takes it. */
	function argument(arg:Argument, by:Spot):Null<CType> {
		if (arg.t != null)
			return hasNull(arg) ? maybe(full(arg.t)) : full(arg.t);
		if (arg.value != null) {
			var given:Null<CType> = Spot.isNothing(arg.value) ? null : of(by.at(arg.value));
			return given != null && arg.isNulled ? maybe(given) : given;
		}

		var at:Int = switch (by.e.e) {
			case EFunction(args, _, _, _, _): args.indexOf(arg);
			case _: -1;
		}
		if (told.exists(arg))
			return told.get(arg);
		if (isUnderway(arg))
			return halves.get(arg)?.t;

		var within:Null<Expr> = tellingIn;
		var before:Int = tellingAt;
		var nulled:Null<Where> = nulling;
		begin(sought, arg);
		var t:Null<CType> = unbound(handedDown(by, at));
		if (t != null && hasNull(arg))
			t = maybe(t);
		if (t == null && isGivenAway(by))
			isBeyond = true;
		else if (t == null) {
			inline function follow(what:Unsaid):Null<CType> {
				return toldBy(look -> look(by), _ -> ofArgument(arg, by, what));
			}
			t = follow(new Unsaid(['Array'], []));
			if (isLeftInside(t))
				t = completedBy(t, [], ['Array'], what -> follow(what));
		}
		if (end(sought, arg, t))
			told.set(arg, t);
		tellingIn = within;
		tellingAt = before;
		nulling = nulled;
		return t;
	}

	/**
	 * Finds what Haxe knows of a function before it looks into it, by the type that is wanted where it stands. An abstract
	 * tells what all functions it takes have there that take as many arguments.
	 *
	 * @param by The function.
	 * @param at One of its arguments.
	 * @return The type of that, or null when it is not told.
	 */
	function handedDown(by:Spot, at:Int):Null<CType> {
		var t:Null<CType> = wanted(by, true);
		var all:Array<CType> = functionsWanted(t, switch (by.e.e) {
			case EFunction(args, _, _, _, _): args.length;
			case _: 0;
		});
		if (all.length == 0)
			return known(Interp.takenAt(t, at));

		var one:Null<CType> = Interp.takenAt(all[0], at);
		for (other in all)
			if (one != null && !Ways.equal(one, Interp.takenAt(other, at), false, reader))
				return null;
		return known(one);
	}

	/** @return Whether that tells an argument of a function. */
	function isHandedDown(arg:Argument, by:Spot):Bool {
		return switch (by.e.e) {
			case EFunction(args, _, _, _, _): handedDown(by, args.indexOf(arg)) != null;
			case _: false;
		}
	}

	/**
	 * @param t What is wanted where a function is written, or null.
	 * @param count How many arguments that has.
	 * @return The types of functions that are taken there: one, or for an abstract all it takes that have as many arguments.
	 */
	function functionsWanted(t:Null<CType>, count:Int):Array<CType> {
		var all:Array<CType> = [];
		if (t.match(CTFun(_, _)))
			all.push(t);
		else if (t != null)
			gatherWays(t, one -> switch (one) {
				case CTFun([CTPath(['Void'], _)], _): count == 0;
				case CTFun(args, _): args.length == count;
				case _: false;
			}, all, []);
		return all;
	}

	/**
	 * Looks for types among those an abstract takes, and among what abstracts take which are among those.
	 *
	 * @param t The type of the abstract.
	 * @param isMeant Tells which are looked for.
	 * @param found Where they go.
	 * @param seen The abstracts looked at already.
	 */
	function gatherWays(t:CType, isMeant:CType->Bool, found:Array<CType>, seen:Array<ScriptedAbstract>):Void {
		var owner:Null<ScriptedAbstract> = reader.abstractNamed(t);
		if (owner == null || seen.contains(owner)) {
			t = solid(t);
			if (owner == null && isMeant(t))
				found.push(t);
			return;
		}
		seen.push(owner);
		for (one in Ways.into(owner, givenBeside(t)))
			gatherWays(one, isMeant, found, seen);
	}

	/** @return Whether a function is an argument of something nothing is known of, which may tell what the function takes. */
	function isGivenAway(by:Spot):Bool {
		if (by.isWhole)
			return false;

		var outer:Spot = by.out(1);
		return switch (outer.e.e) {
			case EParent(_) | EMeta(_, _, _): isGivenAway(outer);
			case ECall(callee, _): callee != by.e && of(outer.at(callee)) == null && !isOfUntold(outer.at(callee));
			case _: false;
		}
	}

	/** @return Whether something is a method of a list, a vector or a map that does not say what it holds, of which nothing else is unknown. */
	function isOfUntold(callee:Spot):Bool {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): isOfUntold(callee.at(e));
			case EField(owner, _, _): isUntold(callee.at(owner));
			case _: false;
		}
	}

	/** @return Whether something is a new list, vector or map that does not say what it will hold, or what begins with one. */
	function isUntold(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isUntold(at.at(e));
			case EVar(_, null, init, _, _, _, _): init != null && isUntold(at.at(init));
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by): isUntold(by);
					case null: isUntoldIn(around, name);
					case _: false;
				}
			case EField(owner, name, _):
				var by:Null<Spot> = fieldOf(at.at(owner), name);
				by == null ? isUntoldIn(holder(at, owner), name) : isUntold(by);
			case EArrayDecl([]) | ENew('Array' | 'Map' | 'List' | 'haxe.ds.Map' | 'haxe.ds.List' | 'haxe.ds.Vector', _): true;
			case _: isBare(at.e);
		}
	}

	/** @return The place of what a field of a structure begins with, where that is written with the variable that holds it, or null. */
	function fieldOf(at:Spot, name:String):Null<Spot> {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): fieldOf(at.at(e), name);
			case EVar(_, null, init, _, _, _, _): init == null ? null : fieldOf(at.at(init), name);
			case EIdent(v):
				switch (at.declaration(v)) {
					case DVariable(by): fieldOf(by, name);
					case null: isMember(v) ? fieldOf(root(v), name) : null;
					case _: null;
				}
			case EField(owner, f, _):
				var by:Null<Spot> = fieldOf(at.at(owner), f);
				by == null ? null : fieldOf(by, name);
			case EObject(fields):
				var field:Null<{name:String, e:Expr}> = Lambda.find(fields, field -> field.name == name);
				field == null ? null : at.at(field.e);
			case _: null;
		}
	}

	/** @return The same of a variable of a class, or of one that extends. */
	function isUntoldIn(type:Null<ScriptedClass>, name:String):Bool {
		var by:Null<ScriptedClass> = type == null ? null : TypeParams.home(type, name);
		if (by == null || !by.declares(name))
			return false;

		var there:Origin = within(by);
		return there.isUntold(there.root(name));
	}

	/** @return The class of a script that something is asked for a member of, or null when it is nothing of one. */
	function holder(at:Spot, owner:Expr):Null<ScriptedClass> {
		if (isSelf(owner))
			return isAbove(owner) ? above() : around;

		var type:Dynamic = typeBy(at, owner) ?? switch (solid(of(at.at(owner)))) {
			case CTPath(path, _): reader.typeNamed(path.join('.'));
			case _: null;
		};
		return type is ScriptedClass ? cast type : null;
	}

	/** @return What finds out the types in another class, which goes on from what is known here. */
	inline function within(by:ScriptedClass):Origin {
		return by == around ? this : new Origin(by.interp, by, this);
	}

	/**
	 * Follows an argument that is written without a type.
	 *
	 * @param arg The argument.
	 * @param by The function it is one of.
	 * @param what What is looked for in it.
	 * @return What is told of that first in the text, by what is done with it or by what the function gets for it where it is
	 *         called, as `toldBy` takes it.
	 */
	function ofArgument(arg:Argument, by:Spot, what:Unsaid):Null<CType> {
		var mark:{} = marked(arg, what);
		if (isAmid(followed, mark))
			return null;

		var place:Int = switch (by.e.e) {
			case EFunction(args, _, _, _, _): args.indexOf(arg);
			case _: -1;
		}
		begin(followed, mark);
		var t:Null<CType> = soonest([
			() -> what.isItself() && !what.isUnder && hasNull(arg) ? NOTHING : null,
			() -> earliest(look -> usesOf(arg, by, look), use -> toldIn(use, isNamed(arg.name), what)),
			() -> handledAs(by, what.within(Unsaid.argument(place)))
		]);
		end(followed, mark);
		return t;
	}

	/** @return Whether the type of an argument has null whatever is written for it: it is null where it is left out, or a question mark says so. */
	public static function hasNull(arg:Argument):Bool {
		return arg.value == null ? arg.opt == true : arg.isNulled == true || Spot.isNothing(arg.value);
	}

	/**
	 * Follows a function to where it is called and handed on. A method is followed in its class. One that is not named there is
	 * called from elsewhere, which tells what nothing in it does.
	 *
	 * @param by The function.
	 * @param what One of its arguments or what it answers, or what is looked for in that.
	 * @return What is told of it there, as `toldBy` takes it.
	 */
	function handledAs(by:Spot, what:Unsaid):Null<CType> {
		if (by.isWhole) {
			var t:Null<CType> = calledAs(by, what);
			if (t != null || isNamedHere(by))
				return t;
			tellingIn = by.e;
			tellingAt = NONE;
			return LEFT;
		}

		var name:Null<String> = switch (by.e.e) {
			case EFunction(_, _, name, _, _): name;
			case _: null;
		}
		if (name == null)
			return toldIn(by, e -> e == by.e, what);
		return earliest(look -> by.out(1).named(name, use -> switch (use.declaration(name)) {
			case DFunction({e: _ == by.e => true}): look(use);
			case _: false;
		}), use -> toldIn(use, isNamed(name), what));
	}

	/** @return Whether something else in its class names a method. */
	function isNamedHere(by:Spot):Bool {
		var name:Null<String> = around?.outline().nameOf(by.e);
		return name != null && Lambda.exists(turns().mentions(name), use -> use.root != by.e && isOwn(use));
	}

	/** @return The same for a method, by what its class does with it. */
	function calledAs(by:Spot, what:Unsaid):Null<CType> {
		var name:Null<String> = around?.outline().nameOf(by.e);
		if (name == null)
			return null;

		var mark:{} = marked(by.e, what);
		if (isAmid(followed, mark))
			return null;

		begin(followed, mark);
		var t:Null<CType> = earliest(look -> uses(by, name, look), use -> toldIn(use, e -> e == use.e, what));
		end(followed, mark);
		return t;
	}

	/** @return A type, or for a type parameter what is written that it has to be, or null when that is not known. */
	static function bounded(t:Null<CType>):Null<CType> {
		return switch (solid(t)) {
			case CTPath(['Dynamic'], [CTNamed(_, CTPath(['Dynamic'], _))]): null;
			case CTPath(['Dynamic'], [CTNamed(_, bound)]): bounded(bound);
			case one: one;
		}
	}

	/** @return The type of what a loop takes from something. */
	function step(t:Null<CType>, isKey:Bool):Null<CType> {
		return switch (bounded(t)) {
			case null: null;
			case CTPath(['Dynamic'], _): UNBOUND;
			case CTPath(['IntIterator'], _): WHOLE;
			case CTPath(['Array'], _) if (isKey): WHOLE;
			case one: (isKey ? read(reading(() -> reader.keyBehind(one))) : held(one)) ?? known(walkedAs(one, isKey));
		}
	}

	/** @return The type of what an object gives, or of its key, where it is walked by itself or by an iterator it makes, or null when nothing tells it. */
	function walkedAs(t:CType, isKey:Bool):Null<CType> {
		return switch (t) {
			case CTPath(path, params) if (path[0] != 'Dynamic'):
				var name:String = path.join('.');
				switch (Ways.opened(given(memberGiven(name, isKey ? 'keyValueIterator' : 'iterator', params ?? [])), reader)) {
					case CTPath(['KeyValueIterator'], [key, _]) if (isKey): key;
					case CTPath(['Iterator'], [one]) if (!isKey): one;
					case CTPath(by, held) if (!isKey && by[0] != 'Dynamic'): given(memberGiven(by.join('.'), 'next', held ?? []));
					case null if (!isKey): given(memberGiven(name, 'next', params ?? []));
					case _: null;
				}
			case _: null;
		}
	}

	/**
	 * Compares the type of an argument with that of what is given for it, see `TypeParams.compare`.
	 *
	 * @param takes The type of the argument, which mentions type parameters.
	 * @param t That of what it is given, which may come from the class that is taken, or can be walked where that is asked for.
	 * @param names The type parameters.
	 * @param given What is known to be given for them, which is added to.
	 * @param isBare Whether a type parameter in what is given tells something as well.
	 */
	function learn(takes:CType, t:Null<CType>, names:Array<String>, given:Array<Null<CType>>, isBare:Bool = false):Void {
		var by:Null<CType> = switch [solid(takes), solid(t)] {
			case [CTPath([wanted = 'Iterable' | 'Iterator'], _), one = CTPath(path, _)] if (path[0] != wanted && path[0] != 'Dynamic' && Interp.elementType(one) == null):
				var held:Null<CType> = walkedAs(one, false);
				held == null ? null : CTPath([wanted], [held]);
			case [CTPath(base, _), CTPath(path, _)] if (path[0] != 'Dynamic' && base[0] != 'Dynamic' && path.join('.') != base.join('.')): asBase(t, base.join('.'));
			case _: null;
		}
		TypeParams.compare(takes, by ?? t, names, given, isBare, true);
	}

	/** @return What a function of the interpreter that looks into a type answers for the names seen here. */
	inline function reading(ask:Void->Null<CType>):Null<CType> {
		reader.writtenIn = reader;
		return ask();
	}

	/** @return The type of what is in something. */
	function held(t:Null<CType>):Null<CType> {
		return switch (bounded(t)) {
			case null: null;
			case CTPath(['Dynamic'], _): UNBOUND;
			case one: read(reading(() -> reader.elementBehind(one) ?? reader.elementBeneath(one)));
		}
	}

	/**
	 * @param t The type of what has elements.
	 * @param index The index or the key.
	 * @return The type of what is read from that with it.
	 */
	function indexed(t:Null<CType>, index:Spot):Null<CType> {
		switch (solid(t)) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				var reads:Null<Array<AbstractOperator>> = type is ScriptedAbstract && reader.isReady(cast type) ? (cast type : ScriptedAbstract).operators.get('[]') : null;
				if (reads != null && reads.length > 1) {
					var by:Null<CType> = of(index);
					var one:Null<AbstractOperator> = by == null ? null : Lambda.find(reads, o -> isServedBy(cast type, o, 2, 0, by));
					return one == null ? null : answeredBy(cast type, one, solid(t));
				}
				if (reads != null)
					return switch ((cast type : ScriptedAbstract).methodType(reads[0].name)) {
						case CTFun(_, ret):
							ret = (cast type : ScriptedAbstract).impl.interp.absolute(ret);
							known(TypeParams.mentions(ret) ? TypeParams.filled(ret, (cast type : ScriptedAbstract).params(), givenBeside(solid(t)) ?? []) : ret);
						case _: null;
					}
			case _:
		}

		var of:Null<CType> = held(t);
		return of != null && isOfMap(t) ? maybe(of) : of;
	}

	/** @return Whether a type is one of a map, or of a list of Haxe that is none of the platform. */
	static function isOfMap(t:Null<CType>):Bool {
		return t.match(CTPath(['Map'] | ['haxe', 'ds', _], _)) && !t.match(CTPath(['haxe', 'ds', 'Vector'], _));
	}

	/**
	 * @param at A place that is written.
	 * @return The type of what goes there. A value of an abstract may take something else than it gives: what a property is
	 *         declared as, or what the function takes that serves every name or index.
	 */
	function writtenInto(at:Spot):Null<CType> {
		var on:Null<CType> = switch (at.e.e) {
			case EField(owner, _, _) | EArray(owner, _): solid(of(at.at(owner)));
			case _: null;
		}
		var by:Null<ScriptedAbstract> = on == null ? null : reader.abstractNamed(on);
		var t:Null<CType> = switch (at.e.e) {
			case EField(_, name, _) if (by != null && !by.passesOn(name)):
				by.writtenType(name);
			case EArray(_, _) if (by != null && by.operators.exists('[]=')):
				var puts:Array<AbstractOperator> = by.operators.get('[]=');
				var takes:Null<CType> = puts.length > 1 ? null : puts[0].takes[puts[0].takes.length - 1];
				takes == null ? null : by.impl.interp.absolute(takes);
			case _:
				return of(at);
		}
		return TypeParams.mentions(t) ? known(TypeParams.filled(t, by.params(), givenBeside(on) ?? [])) : t;
	}

	/** @return The type of a list or a map as it is written. */
	function list(at:Spot, parts:Array<Expr>):Null<CType> {
		if (parts.length == 0)
			return opened(at, ['Array']);

		var isLoop:Bool = isGathering(parts);
		var places:Array<Spot> = partsOf(at, parts);
		if (places.length > 0 && places[0].e.e.match(EBinop('=>', _, _))) {
			var keys:Array<Spot> = [];
			var values:Array<Spot> = [];
			for (place in places)
				switch (place.e.e) {
					case EBinop('=>', key, value):
						keys.push(place.at(key));
						values.push(place.at(value));
					case _:
				}
			var held:Null<CType> = heldBeside(values);
			return CTPath(['Map'], [joined(keys) ?? LEFT, (isLoop ? unbound(held) : held) ?? LEFT]);
		}

		var t:Null<CType> = heldBeside(places);
		return t == null ? null : CTPath(['Array'], [isLoop ? unbound(t) : t]);
	}

	/** @return The one type of what is put into a list or a map as it is written. Where all of that is null, the first use tells it. */
	function heldBeside(places:Array<Spot>):Null<CType> {
		var t:Null<CType> = joined(places);
		return t.match(CTPath(['Null'], [CTPath(['Dynamic'], [CTNamed(_ == UNKNOWN => true, _)])])) ? begunWith(places[0]) ?? t : t;
	}

	/** @return Whether what stands in a list or a map is a loop that makes it. */
	static inline function isGathering(parts:Array<Expr>):Bool {
		return parts.length == 1 && Interp.isComprehension(parts[0]);
	}

	/** @return The places of what a list or a map holds as it is written. */
	static function partsOf(at:Spot, parts:Array<Expr>):Array<Spot> {
		return isGathering(parts) ? yielded(at.at(parts[0])) : [for (part in parts) at.at(part)];
	}

	/** @return The places of what a comprehension puts into its list. */
	static function yielded(at:Spot):Array<Spot> {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e) | EFor(_, _, e) | EForGen(_, e) | EWhile(_, e) | EDoWhile(_, e) | EIf(_, e, null): yielded(at.at(e));
			case EIf(_, a, b) | ETernary(_, a, b): yielded(at.at(a)).concat(yielded(at.at(b)));
			case EBlock(list) if (list.length > 0): yielded(at.at(list[list.length - 1]));
			case _: [at];
		}
	}

	/** @return The type of a new object. */
	function made(at:Spot, path:String, args:Array<Expr>):Null<CType> {
		switch (path) {
			case 'Array':
				return opened(at, ['Array']);
			case 'haxe.ds.Vector':
				return opened(at, ['haxe', 'ds', 'Vector']);
			case 'Map' | 'haxe.ds.Map':
				return opened(at, ['Map']);
			case 'List' | 'haxe.ds.List':
				return opened(at, ['haxe', 'ds', 'List']);
			case _:
		}

		var t:CType = full(CTPath(path.split('.'), null));
		switch (t) {
			case CTPath(['haxe', 'ds', 'Vector'], _):
				return opened(at, ['haxe', 'ds', 'Vector']);
			case CTPath(['haxe', 'ds', name = 'StringMap' | 'IntMap' | 'ObjectMap' | 'EnumValueMap'], _):
				var isKeyed:Bool = name == 'StringMap' || name == 'IntMap';
				return switch (opened(at, ['Map'])) {
					case null: CTPath(['haxe', 'ds', name], isKeyed ? [LEFT] : [LEFT, LEFT]);
					case CTPath(['Map'], [key, value]): CTPath(['haxe', 'ds', name], isKeyed ? [value] : [key, value]);
					case asked: asked;
				}
			case _:
		}

		return madeOf(at, Ways.opened(t, reader), maker(reader.typeNamed(path)), args);
	}

	/**
	 * @param at Where something is made.
	 * @param t Its type, without what is given for its type parameters.
	 * @param by The type of its constructor, see `maker`, or null when that is not known.
	 * @param args What that gets.
	 * @return The type with what is given for them: by what is wanted there, by what the constructor gets, or by what is done with it first.
	 */
	function madeOf(at:Spot, t:CType, by:Null<CType>, args:Array<Expr>):CType {
		var path:Array<String> = switch (t) {
			case CTPath(path, null): path;
			case _: return t;
		}
		var name:String = path.join('.');
		var names:Array<String> = paramsOf(name);
		if (names.length == 0)
			return t;

		var asked:Null<CType> = wanted(at);
		var given:Array<Null<CType>> = [
			for (i in 0...names.length) {
				var one:Null<CType> = asked == null ? null : givenIn(asked, Unsaid.parameter(name, i));
				TypeParams.mentions(one) ? null : one;
			}
		];
		var bound:Array<Null<CType>> = given.copy();
		var hidden:Array<String> = [];
		var nulled:Array<String> = [];
		var left:Int = leftAt(by);
		for (i => arg in args) {
			var takes:Null<CType> = Interp.takenAt(by, i);
			if (!TypeParams.mentions(takes))
				continue;
			if (i == left && args.length > i + 1 && TypeParams.isName(takes)) {
				learn(takes, joined([for (j in i...args.length) at.at(args[j])]), names, given, true);
				break;
			}
			if (Spot.isNothing(arg)) {
				switch (takes) {
					case CTPath(['Dynamic'], [CTNamed(name, _)]) if (given[names.indexOf(name)] == null): nulled.push(name);
					case _:
				}
				continue;
			}

			var one:Null<CType> = of(at.at(arg)) ?? atLeast(at.at(arg));
			if (one != null)
				learn(takes, one, names, given, true);
			else if (!isOpen(at.at(arg)))
				TypeParams.name(takes, hidden);
		}
		return CTPath(path, [
			for (i => one in given)
				if (one == null && hidden.contains(names[i]))
					LEFT;
				else {
					var t:CType = (one == bound[i] ? one : unbound(one)) ?? LEFT;
					completedAt(at, nulled.contains(names[i]) ? maybe(t) : t, [Unsaid.parameter(name, i)], path);
				}
		]);
	}

	/**
	 * @param at Where something is made.
	 * @param t What is known of a part of its type.
	 * @param way The way to that part, see `Unsaid.way`.
	 * @param path The path of the type the last step of that goes into.
	 * @return The part with what is told first where that goes which is made, in the place of what is not known of it.
	 */
	function completedAt(at:Spot, t:CType, way:Array<Null<String>>, path:Array<String>):CType {
		return completedBy(t, way, path, what -> toldBy(look -> look(at), use -> toldIn(use, e -> e == at.e, what)));
	}

	/** @return Whether a type is known but for something inside of it. */
	static function isLeftInside(t:Null<CType>):Bool {
		return switch (solid(t)) {
			case null | CTPath(['Dynamic'], _): false;
			case one: TypeParams.mentions(one);
		}
	}

	/** @return The same by what follows something else. What it tells may leave something open again, further inside. */
	function completedBy(t:CType, way:Array<Null<String>>, path:Array<String>, follow:Unsaid->Null<CType>):CType {
		inline function part(t:CType, step:Null<String>, within:Array<String>):CType {
			return completedBy(t, way.concat([step]), within, follow);
		}

		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_ == UNKNOWN => true, _)]):
				var told:Null<CType> = follow(new Unsaid(path, way));
				isLeftInside(told) ? completedBy(told, way, path, follow) : told ?? t;
			case CTPath(['Dynamic'], _): t;
			case CTPath(['Null'], [inner]): maybe(completedBy(inner, way, path, follow));
			case CTPath(within, params) if (TypeParams.mentions(t)):
				var isHolding:Bool = stepIn(t, null) != null;
				CTPath(within, [for (i => one in params) part(one, isHolding && i == params.length - 1 ? null : Unsaid.parameter(within.join('.'), i), within)]);
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: part(field.t, field.name, path), meta: field.meta}]);
			case CTFun(args, ret): CTFun([for (i => arg in args) part(arg, Unsaid.argument(i), path)], part(ret, Unsaid.ANSWER, path));
			case CTOpt(inner): CTOpt(completedBy(inner, way, path, follow));
			case CTNamed(name, inner): CTNamed(name, completedBy(inner, way, path, follow));
			case _: t;
		}
	}

	/** @return The type of a list, a vector or a map that does not say what it will hold: as it is wanted there, or as its first use tells. */
	function opened(at:Spot, path:Array<String>):Null<CType> {
		var isMap:Bool = path[0] == 'Map';
		var asked:Null<CType> = wanted(at);
		if (asked != null && isWalked(asked) && !isMap)
			asked = CTPath(path, [held(asked) ?? LEFT]);
		if (asked != null && !TypeParams.mentions(asked))
			return asked;

		var t:Null<CType> = toldBy(look -> look(at), use -> toldIn(use, e -> e == at.e, new Unsaid(path)));
		if (t == null)
			return asked;
		if (isLeftInside(t))
			t = completedAt(at, t, [null], path);
		return CTPath(path, isMap ? [asked == null ? LEFT : step(asked, true) ?? LEFT, t] : [t]);
	}

	/** @return Whether a type only says that something can be walked, so that what stands there says the rest. */
	static function isWalked(t:CType):Bool {
		return switch (solid(t)) {
			case CTPath(['Iterable' | 'KeyValueIterable'], _) | CTAnon(_): true;
			case _: false;
		}
	}

	/** @return The place of the declaration of a variable of the class around. */
	function root(name:String):Spot {
		var outline:Outline = around.outline();
		var piece:Null<Piece> = outline.pieceOf(name);
		return piece == null ? new Spot({e: EVar(name, null, null), pos: reader.position}) : outline.whole(piece);
	}

	/**
	 * @param at A place.
	 * @param isPut Whether what something is put into tells it as well, where no type is written.
	 * @param isBefore Whether only what a function was given before it tells what that takes there.
	 * @return The type that is written for what stands there, or null when none is.
	 */
	function wanted(at:Spot, isPut:Bool = false, isBefore:Bool = false):Null<CType> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EVar(_, t, _, _, _, _, _) | ECast(_, t): t == null ? null : full(t);
			case ECheckType(_, t): full(t);
			case EParent(_) | EMeta(_, _, _): wanted(by, isPut, isBefore);
			case ETernary(test, _, _) | EIf(test, _, _) | ESwitch(test, _, _) if (test != at.e): wanted(by, isPut, isBefore);
			case ETry(_, _, _, _, _): wanted(by, isPut, isBefore);
			case EBlock(list) if (list[list.length - 1] == at.e): wanted(by, isPut, isBefore);
			case EBinop('??', _, b) if (b == at.e): wanted(by, isPut, isBefore);
			case ENew(path, args): takenBy(by, maker(reader.typeNamed(path)), args.indexOf(at.e));
			case EBinop(op, {e: EIdent(name)}, _) if (op == '=' || Interp.fillsIn(op)):
				switch (by.declaration(name)) {
					case DVariable(at): variable(at);
					case DArgument(arg, by) if (isPut && arg.value != null): argument(arg, by);
					case DArgument({t: t}, _): t == null ? null : full(t);
					case null: isMember(name) ? member(name) : imported(name);
					case _: null;
				}
			case EBinop(op, target, _) if (target != at.e && (op == '=' || Interp.fillsIn(op))): writtenInto(by.at(target));
			case EBinop('=>', key, _) if (isPut && !by.isWhole):
				var of:Null<CType> = wanted(by.out(1), true);
				of == null || isAny(of) ? null : step(of, key == at.e);
			case EUnop('...', _, _):
				var one:Null<CType> = wanted(by, isPut);
				one == null ? null : CTPath(['Array'], [one]);
			case EArray(owner, index) if (isPut && index == at.e): step(of(by.at(owner)), true);
			case ECall(callee, args) if (callee != at.e):
				var type:Null<CType> = of(by.at(callee));
				var place:Int = args.indexOf(at.e);
				known(besides(by, args, type, Interp.takenAt(type, place), place, isBefore));
			case EArrayDecl(_): held(wanted(by, isPut, isBefore));
			case EObject(fields):
				var of:Null<CType> = wanted(by, isPut, isBefore);
				of == null ? null : memberOf(of, Lambda.find(fields, field -> field.e == at.e).name);
			case EReturn(_):
				switch (by.within()?.e.e) {
					case EFunction(_, _, _, ret, _) if (ret != null): full(ret);
					case EFunction(_, body, _, _, _) if (isPut):
						known(handedBack(by.within())) ?? (Lambda.find(returned(by.within().at(body)), isTelling)?.e == at.e ? null : answering(by.within()));
					case _: null;
				}
			case _: null;
		}
	}

	/** @return Whether something says of what type it is, so that what stands behind it is made that: null does not, nor what comes out of `Dynamic`. */
	function isTelling(place:Spot):Bool {
		return !Spot.isNothing(place.e) && !isLeaving(place.e) && !isAnything(of(place));
	}

	/**
	 * @param at The place of a choice, a list, a map, a structure or a function as it is written.
	 * @return The type Haxe hands on to what is in it, or null where it hands on none. `LEFT` where there is one that is not
	 *         known, and where nobody asks for what stands there.
	 */
	function expecting(at:Spot):Null<CType> {
		if (at.isWhole)
			return LEFT;

		var list:Null<Spot> = gatheredBy(at);
		if (list != null)
			return handedAmong(list, at);

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _) | ETry(_, _, _, _, _): expecting(by);
			case EBlock(parts): parts[parts.length - 1] == at.e ? expecting(by) : LEFT;
			case ETernary(test, _, _) | EIf(test, _, _): test == at.e ? null : expecting(by);
			case ESwitch(_, cases, other): other == at.e || Lambda.exists(cases, one -> one.expr == at.e) ? expecting(by) : null;
			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body): body == at.e ? LEFT : null;
			case EFunction(_, _, _, _, _): LEFT;
			case EVar(_, t, _, _, _, _, _): t == null ? null : full(t);
			case ECheckType(_, t): full(t);
			case EBinop('??', a, _): a == at.e ? expecting(by) : sideOf(by.at(a)) ?? LEFT;
			case EBinop('==' | '!=' | '<' | '>' | '<=' | '>=', a, _): a == at.e ? null : of(by.at(a)) ?? LEFT;
			case EBinop('=>', key, _):
				list = gatheredBy(by) ?? by.out(1);
				list.e.e.match(EArrayDecl(_)) ? handedAmong(list, at, key == at.e) : null;
			case EBinop(op, target, _): target != at.e && (op == '=' || Interp.fillsIn(op)) ? assignedTo(by.at(target)) : null;
			case EArrayDecl(_): handedAmong(by, at);
			case EObject(fields):
				var t:Null<CType> = expecting(by);
				TypeParams.isName(t) ? LEFT : t == null || isAnything(t) ? null : memberOf(t, Lambda.find(fields, field -> field.e == at.e).name);
			case ECall(callee, args) if (callee != at.e):
				var t:Null<CType> = of(by.at(callee));
				var takes:Null<CType> = Interp.takenAt(t, args.indexOf(at.e));
				isAnything(t) ? null : takes == null || takes.match(CTPath(_, [CTNamed(_ == UNKNOWN => true, _)])) ? LEFT : wanted(at, true);
			case ENew(path, _): maker(reader.typeNamed(path)) == null ? LEFT : wanted(at, true);
			case EReturn(_): handedBack(by.within()) ?? wanted(at, true);
			case EThrow(_): ANY;
			case EUnop('...', _, _):
				var one:Null<CType> = expecting(by);
				one == null || TypeParams.isName(one) ? one : CTPath(['Array'], [one]);
			case _: null;
		}
	}

	/** @return The type of what is in a map where something is put into that by its key, or null anywhere else. Reading it has null on top of that. */
	function putByKey(at:Spot):Null<CType> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EBinop('=', {e: EArray(owner, _)}, v) if (v == at.e):
				var on:Null<CType> = solid(of(by.at(owner)));
				var t:Null<CType> = isOfMap(on) ? held(on) : null;
				TypeParams.isName(t) ? null : t;
			case _: null;
		}
	}

	/** @return What is handed on to something that is put somewhere: the type of that, but none where a function of an abstract or a map takes it. */
	function assignedTo(target:Spot):Null<CType> {
		return switch (target.e.e) {
			case EArray(owner, _):
				switch (Ways.opened(of(target.at(owner)), reader)) {
					case null: LEFT;
					case CTPath(['Array'], _): writtenInto(target) ?? LEFT;
					case _: null;
				}
			case _: writtenInto(target) ?? LEFT;
		}
	}

	/** The functions for which it is being found out where they go, see `answering`. */
	static final going:Array<Expr> = [];

	/** @return What a function answers that does not say it: what else it answers tells that, or where that says nothing what it goes to. */
	function answering(by:Spot):Null<CType> {
		var t:Null<CType> = given(of(by));
		if (t != null && !isAnything(t) || by.isWhole || going.contains(by.e))
			return t;

		going.push(by.e);
		var to:Null<CType> = try taken(by) catch (e:haxe.Exception) {
			going.pop();
			throw e;
		}
		going.pop();
		return known(given(to)) ?? t;
	}

	/** @return What is handed on to what a function answers: what is written for that, or wanted of it where the function goes. */
	function handedBack(by:Null<Spot>):Null<CType> {
		return switch (by?.e.e) {
			case EFunction(_, _, _, ret, _) if (ret != null): full(ret);
			case EFunction(args, _, null, _, _) if (!by.isWhole):
				var t:Null<CType> = expecting(by);
				var gives:Null<CType> = TypeParams.isName(t) ? LEFT : null;
				for (one in functionsWanted(t, args.length)) {
					var other:Null<CType> = known(given(one));
					if (other == null || isAnything(other) || gives != null && !Ways.equal(gives, other, false, reader))
						return null;
					gives = other;
				}
				gives.match(CTPath(['Void'], _)) ? LEFT : gives;
			case _: null;
		}
	}

	/**
	 * @param list The place of a list or a map as it is written.
	 * @param at The place of something that is put into it.
	 * @param isKey Whether that is a key of a map, or null for what is in a list.
	 * @return What is handed on to it, see `expecting`: what is wanted of the whole tells that, or what a loop put there before.
	 */
	function handedAmong(list:Spot, at:Spot, ?isKey:Bool):Null<CType> {
		var t:Null<CType> = expecting(list);
		if (TypeParams.isName(t))
			return LEFT;

		var one:Null<CType> = t == null ? null : isKey == null ? held(t) : isAnything(t) ? null : step(t, isKey);
		if (one != null)
			return one;

		return switch (list.e.e) {
			case EArrayDecl([loop]) if (Interp.isComprehension(loop)):
				var first:Null<Spot> = Lambda.find([
					for (place in yielded(list.at(loop)))
						switch (place.e.e) {
							case EBinop('=>', key, value) if (isKey != null): place.at(isKey ? key : value);
							case _: place;
						}
				], isTelling);
				first == null || first.isIn(at.e) ? null : of(first);
			case _: null;
		}
	}

	/** @return The place of the choice that something is a branch of, or null. A loop puts each branch of an `if` into a list by itself. */
	static function choiceAround(at:Spot):Null<Spot> {
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _):
				case EBlock(parts) if (parts[parts.length - 1] == at.e):
				case EIf(test, _, other) if (test != at.e && (other == null || gatheredBy(by) != null)):
				case ETernary(test, _, _) | EIf(test, _, _) if (test != at.e): return by;
				case ESwitch(_, cases, other) if (other == at.e || Lambda.exists(cases, one -> one.expr == at.e)): return by;
				case ETry(_, _, _, _, _) | EBinop('??', _, _): return by;
				case _: return null;
			}
			at = by;
		}
		return null;
	}

	/** @return The type of a side of `??`: a choice there is of the type that is wanted of the whole, or on the right one of what stands on the left. */
	function sideOf(at:Spot):Null<CType> {
		var e:Expr = at.e;
		while (true)
			switch (e.e) {
				case EParent(inner) | EMeta(_, _, inner): e = inner;
				case EBlock(parts) if (parts.length > 0): e = parts[parts.length - 1];
				case ETernary(_, _, _) | EIf(_, _, _) | ESwitch(_, _, _) | ETry(_, _, _, _, _): return known(expecting(at) ?? of(at));
				case _: return of(at);
			}
	}

	/** @return What something becomes that is a branch of a choice or stands in a list or a map as it is written, or null for anything else. */
	function takenBeside(at:Spot):Null<CType> {
		var whole:Null<Spot> = choiceAround(at);
		if (whole != null)
			return whole.e.e.match(EBinop(_, _, _)) ? of(whole) : expecting(whole) ?? of(whole);

		var isKey:Null<Bool> = null;
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _):
				case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) if (body == at.e):
				case EIf(test, _, _) if (test != at.e):
				case EBlock(parts) if (parts[parts.length - 1] == at.e):
				case EBinop('=>', key, _): isKey = key == at.e;
				case EArrayDecl(_):
					var t:Null<CType> = handedAmong(by, at, isKey);
					if (t != null)
						return t;
					t = of(by);
					return t == null ? null : isKey == null ? held(t) : step(t, isKey);
				case _: return null;
			}
			at = by;
		}
		return null;
	}

	/** @return The type of what a constructor takes in a place, where an object is made with it. */
	function takenBy(by:Spot, constructor:Null<CType>, place:Int):Null<CType> {
		var t:Null<CType> = Interp.takenAt(constructor, place);
		if (!TypeParams.mentions(t))
			return t;
		return switch (given(constructor)) {
			case CTPath(path, _): known(TypeParams.filled(t, paramsOf(path.join('.')), givenBeside(of(by)) ?? []));
			case _: known(t);
		}
	}

	/**
	 * Goes through the places a variable is used in, or a member of the class around, in the order in which Haxe comes to them.
	 *
	 * @param by Where it is declared.
	 * @param name Its name.
	 * @param look Is called at each, and answers whether that was enough.
	 */
	function uses(by:Spot, name:String, look:Spot->Bool):Void {
		if (!by.isWhole) {
			by.out(1).named(name, use -> switch (use.declaration(name)) {
				case DVariable(at): at.e == by.e && look(use);
				case _: false;
			});
			return;
		}
		if (around == null)
			return;

		for (use in turns().mentions(name))
			if (isOwn(use) && look(use))
				return;
	}

	/**
	 * Works out when Haxe comes to what in the class around. Where a function is named through an object that takes the type of
	 * that, which is found out with the order there is without those.
	 *
	 * @return It.
	 */
	function turns():Turns {
		var outline:Outline = around.outline();
		var revision:Int = reader.environment == null ? 0 : reader.environment.revision;
		if (outline.turns != null && outline.turnsSince == revision)
			return outline.turns;

		var isLeft:Bool = false;
		outline.turnsSince = revision;
		outline.turns = new Turns(outline, use -> switch (use.e.e) {
			case EField(owner, _, _) if (!isSelf(owner)):
				var type:Dynamic = typeBy(use, owner);
				isLeft = isLeft || type == null;
				type == around;
			case _: isOwn(use);
		});

		if (isLeft) {
			var wasBeyond:Bool = isBeyond;
			var wasRound:Bool = isRound;
			outline.turns = new Turns(outline, new Origin(reader, around).isOwn);
			isBeyond = wasBeyond;
			isRound = wasRound;
		}
		return outline.turns;
	}

	/** @return Whether a name, or the member of something, is one of the class around. */
	function isOwn(use:Spot):Bool {
		return switch (use.e.e) {
			case EIdent(name): use.declaration(name) == null;
			case EField(owner = {e: EIdent('this')}, _, _) if (isSelf(owner)): true;
			case EField(owner, _, _):
				var type:Dynamic = typeBy(use, owner);
				type != null ? type == around : solid(of(use.at(owner))).match(CTPath(_.join('.') == around.path => true, _));
			case _: false;
		}
	}

	/**
	 * @param by Where a variable is declared.
	 * @param name Its name.
	 * @param what The list, the vector or the map it holds.
	 * @return The type of what is in that, by what is done with the variable first, or null when nothing tells it.
	 */
	function firstIn(by:Spot, name:String, what:Unsaid):Null<CType> {
		return sure(firstUse(by, name, what));
	}

	/** @return The same, as `toldBy` takes it, also for what is somewhere in what the variable holds. */
	function firstUse(by:Spot, name:String, what:Unsaid):Null<CType> {
		var mark:{} = marked(by.e, what);
		if (isAmid(followed, mark))
			return null;

		begin(followed, mark);
		var t:Null<CType> = earliest(look -> uses(by, name, look), use -> toldIn(use, isNamed(name), what));
		end(followed, mark);
		return what.isItself() ? unbound(t) : t;
	}

	static function isNamed(name:String):Expr->Bool {
		return e -> e.e.match(EIdent(_ == name => true));
	}

	/** @return What stands for something in `followed`: itself, or for each way to what is looked for in it another one. */
	function marked(e:{}, what:Unsaid):{} {
		if (what.isHere())
			return e;

		var by:Null<Map<String, Unsaid>> = ways.get(e);
		if (by == null)
			ways.set(e, by = []);
		if (!by.exists(what.key))
			by.set(what.key, new Unsaid(what.path, what.way));
		return by.get(what.key);
	}

	/**
	 * Follows a list, a vector or a map that does not say what it will hold to where it goes, by itself or in something that
	 * holds it: Haxe takes a copy of it, the variable or the field it is put into and what a function hands back of it for
	 * one that holds the same.
	 *
	 * @param at Where it stands, or what it is in.
	 * @param isSame Whether an expression is that very one.
	 * @param what What is looked for.
	 * @return What is told there of what is in it, as `toldBy` takes it.
	 */
	function toldIn(at:Spot, isSame:Expr->Bool, what:Unsaid):Null<CType> {
		if (at.isWhole)
			return null;
		if (what.isItself())
			return toldAt(at, isSame, what.isUnder);

		if (what.way.length > Unsaid.FARTHEST)
			return LEFT;

		var mark:{} = marked(at.e, what);
		if (isAmid(followed, mark))
			return null;

		begin(followed, mark);
		var t:Null<CType> = goingTo(at, isSame, what);
		end(followed, mark);
		return t;
	}

	function goingTo(at:Spot, isSame:Expr->Bool, what:Unsaid):Null<CType> {
		var by:Spot = at.out(1);
		var later:Null<CType> = null;

		inline function onwards():Null<CType> {
			return toldIn(by, e -> e == by.e, what);
		}

		inline function wantedThere():Null<CType> {
			var t:Null<CType> = saidThere(at, () -> wanted(at), what);
			later = saidLater;
			return t;
		}

		return orLater(at, switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): toldIn(by, isSame, what);
			case EArray(owner, _) if (owner == at.e):
				if (what.isGiven())
					LEFT;
				else if (what.isVector && what.isHere() && !by.isWhole && by.out(1).e.e.match(EUnop('++' | '--', _, _)))
					null;
				else
					ofElement(by, e -> switch (e.e) {
						case EArray(owner, _): isSame(owner);
						case _: false;
					}, what, what.isMap && (by.isWhole || !by.out(1).e.e.match(EBinop('=', _ == by.e => true, _))));
			case EField(owner, f, maybe) if (owner == at.e):
				if (what.isGiven())
					byParameter(by, f, isSame, what);
				else if (what.isHeld())
					byMember(by, f, isSame, what);
				else if (f == what.way[0])
					ofElement(by, e -> switch (e.e) {
						case EField(owner, name, _): name == f && isSame(owner);
						case _: false;
					}, what, maybe == true);
				else
					f == 'bind' ? ofBound(by, what) : null;
			case ECall(callee, args) if (callee == at.e && !what.isHeld()): what.isGiven() ? LEFT : ofCalled(by, args, what);
			case EFor(_, over, _) | EBinop('in', _, over) if (over == at.e): stepped(at, what.way[0] == 'next' ? what.nearer().nearer().within(null) : what);
			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) if (body == at.e):
				var list:Null<Spot> = gatheredBy(at);
				list == null ? null : toldIn(list, e -> e == list.e, what.within(null));
			case EVar(again, null, init, _, _, _, _) if (init == at.e): firstUse(by, again, what);
			case EBinop(op, target, v) if (target == at.e && (op == '=' || Interp.fillsIn(op))): saidByValue(by.at(v), what);
			case EBinop(op, target, _) if (op == '=' || Interp.fillsIn(op)):
				(isLeftOpen(by.at(target), what) ? null : wantedThere()) ?? saidAmong(by, [() -> into(by.at(target), what), () -> onwards()]);
			case EBinop('==' | '!=', _, _): null;
			case EBinop('??', a, b): wantedThere() ?? saidAmong(by, [() -> saidByValue(by.at(a == at.e ? b : a), what), () -> onwards()]);
			case EBinop('=>', _, v) if (v == at.e): onwards();
			case ETernary(test, _, _) | EIf(test, _, _) | ESwitch(test, _, _) if (test != at.e):
				wantedThere() ?? besideBranch(at, what, isSame, one -> saidByValue(by.at(one), what));
			case ESwitch(_, cases, _): byPatterns(by, cases, what);
			case ETry(_, _, _, _, _): wantedThere() ?? besideBranch(at, what, isSame, one -> saidByValue(by.at(one), what));
			case EBlock(list):
				if (by.isWhole || list[list.length - 1] != at.e)
					null;
				else
					wantedThere() ?? onwards();
			case EObject(fields): wantedThere() ?? toldIn(by, e -> e == by.e, what.within(Lambda.find(fields, field -> field.e == at.e).name));
			case EArrayDecl(parts):
				wantedThere() ?? saidBeside(by, parts.length + 1, function(i:Int):Null<CType> {
					if (i == parts.length)
						return toldIn(by, e -> e == by.e, what.within(null));
					return parts[i] == at.e ? null : saidByValue(by.at(parts[i]), what);
				});
			case ECall(callee, args) if (callee != at.e): wantedThere() ?? asArgument(by, callee, args.indexOf(at.e), what);
			case ENew(path, args): asMade(by, path, args, at.e, what);
			case EReturn(_): wantedThere() ?? asAnswer(by, what);
			case _: wantedThere();
		}, later);
	}

	/** What the last type that was wanted somewhere says and is not to be taken before all else, see `saidThere`. */
	var saidLater:Null<CType> = null;

	/**
	 * @param at Where something stands.
	 * @param find Finds the type that is wanted there.
	 * @param what What is looked for in that.
	 * @return What that type says of it, as `toldBy` takes it. Where it rests on what is being found out, `saidLater` has it.
	 */
	function saidThere(at:Spot, find:Void->Null<CType>, what:Unsaid):Null<CType> {
		var before:Int = outermost;
		var wasBeyond:Bool = isBeyond;
		outermost = NONE;
		isBeyond = false;
		var asked:Null<CType> = find();
		var t:Null<CType> = asked == null ? null : saidBy(asked, what);
		saidLater = null;
		tellingIn = null;
		if (t == LEFT && outermost != NONE && !isBeyond) {
			t = null;
		} else if (t == LEFT && reader.abstractNamed(asked) != null) {
			tellingIn = at.root;
			tellingAt = at.e.pos.pmax;
		} else if (t != LEFT && outermost != NONE) {
			saidLater = t;
			t = null;
		}
		nulling = null;
		reach(before);
		isBeyond = wasBeyond || isBeyond;
		return t;
	}

	/**
	 * @param at Where something stands.
	 * @param t What is told by following it from there.
	 * @param later What is wanted there, where that rests on what is being found out: something behind that told it.
	 * @return The first of them, or the other one, told at the end, where following it tells nothing.
	 */
	function orLater(at:Spot, t:Null<CType>, later:Null<CType>):Null<CType> {
		if (later == null || t != null && t != LEFT && t != NOTHING)
			return t;
		if (t == LEFT)
			return later;

		nulling = t == null ? null : {root: tellingIn, at: tellingAt};
		tellingIn = at.root;
		tellingAt = NONE;
		return t == null ? later : maybe(later);
	}

	/**
	 * Goes on with what a list or a map gives that is followed.
	 *
	 * @param at Where that stands.
	 * @param isSame Whether an expression is one like it.
	 * @param what What is looked for in the list or the map.
	 * @param isAbsent Whether it may be missing, so that what is read has null on top.
	 * @return What is told there, as `toldBy` takes it: where the list is what is looked for, by what is done with it.
	 */
	function ofElement(at:Spot, isSame:Expr->Bool, what:Unsaid, isAbsent:Bool = false):Null<CType> {
		var one:Unsaid = what.nearer();
		return toldIn(at, isSame, isAbsent && one.isItself() ? one.under() : one);
	}

	/** @return The same where what is followed is a function that is called. What is done with its answer is told behind what it gets. */
	function ofCalled(call:Spot, args:Array<Expr>, what:Unsaid):Null<CType> {
		var place:Int = Unsaid.placeOf(what.way[0]);
		if (place >= args.length)
			return null;
		if (place >= 0) {
			var given:Null<CType> = saidByValue(call.at(args[place]), what.nearer());
			return given == null ? null : toldBehind(given, call.root, args[place].pos.pmax);
		}

		var t:Null<CType> = ofElement(call, e -> e == call.e, what);
		return t == null ? null : toldBehind(t, call.root, call.e.pos.pmax);
	}

	/** @return What was told, which is told no sooner than at a place then. */
	function toldBehind(t:CType, root:Expr, at:Int):CType {
		inline function isSooner(within:Null<Expr>, there:Int):Bool {
			return within == null || isLater(root, at, within, there);
		}

		if (isSooner(tellingIn, tellingAt)) {
			tellingIn = root;
			tellingAt = at;
		}
		if (nulling != null && isSooner(nulling.root, nulling.at))
			nulling = {root: root, at: at};
		return t;
	}

	/** @return The same where it is a function of which `bind` makes another one. */
	function ofBound(at:Spot, what:Unsaid):Null<CType> {
		var call:Null<Spot> = at.isWhole ? null : at.out(1);
		var args:Array<Expr> = switch (call?.e.e) {
			case ECall(callee, args) if (callee == at.e): args;
			case _: return LEFT;
		}

		inline function isLeft(i:Int):Bool {
			return i >= args.length || args[i].e.match(EIdent('_'));
		}

		var place:Int = Unsaid.placeOf(what.way[0]);
		if (place < 0)
			return toldIn(call, e -> e == call.e, what);
		if (!isLeft(place))
			return saidByValue(call.at(args[place]), what.nearer());

		var before:Int = 0;
		for (i in 0...place)
			if (isLeft(i))
				before++;
		return toldIn(call, e -> e == call.e, what.nearer().within(Unsaid.argument(before)));
	}

	/** @return What is told of what is in a list or a map, or further inside of it, where one of its members is named, as `toldBy` takes it. */
	function byMember(at:Spot, f:String, isSame:Expr->Bool, what:Unsaid):Null<CType> {
		if (f == 'length' || at.isWhole)
			return null;

		var call:Spot = at.out(1);
		var args:Array<Expr> = switch (call.e.e) {
			case ECall(callee, args) if (callee == at.e): args;
			case _: return asValue(at, f, what);
		}

		/** Another one of what is in it: one read from it tells nothing. */
		function other(at:Spot):Null<CType> {
			return switch (at.e.e) {
				case EArray(isSame(_) => true, _) | ECall({e: EField(isSame(_) => true, 'get' | 'pop' | 'shift' | 'first' | 'last', _)}, _): null;
				case _: saidByValue(at, what.nearer());
			}
		}

		function onwards():Null<CType> {
			return toldIn(call, e -> e == call.e, what);
		}

		var isItsOwn:Bool = what.isHere() && isMemberOf(CTPath(what.path, null), f);
		return switch (f) {
			case 'copy' | 'slice' | 'splice': onwards();
			case 'next' if (args.length == 0): ofElement(call, e -> e == call.e, what);
			case 'pop' | 'shift' | 'first' | 'last' if (args.length == 0): ofElement(call, e -> e == call.e, what, true);
			case 'get' if (args.length == 1): ofElement(call, e -> e == call.e, what, true);
			case 'iterator' if (args.length == 0): iterated(call, what);
			case _ if (args.length == 0): isItsOwn ? null : asOwner(call, at, f, args, what);
			case 'remove' if (what.isMap && what.isHere()): null;
			case 'push' | 'add' | 'unshift' | 'remove' | 'contains' | 'indexOf' | 'lastIndexOf' | 'fill': other(call.at(args[0]));
			case 'insert' | 'set': other(call.at(args[args.length - 1]));
			case 'concat': saidAmong(call, [() -> saidByValue(call.at(args[0]), what), onwards]);
			case 'filter': askedBy(call.at(args[0]), 0, what.nearer()) ?? onwards();
			case 'map' | 'sort': askedBy(call.at(args[0]), 0, what.nearer());
			case 'find' if (isFunction(args[0])):
				saidAmong(call, [() -> askedBy(call.at(args[0]), 0, what.nearer()), () -> ofElement(call, e -> e == call.e, what, true)]);
			case 'iter' | 'exists' | 'foreach' | 'findIndex' | 'count' | 'flatMap' | 'fold' if (isFunction(args[0])):
				askedBy(call.at(args[0]), 0, what.nearer());
			case _: isItsOwn ? null : asOwner(call, at, f, args, what);
		}
	}

	/** What stands for what is looked for in the type of a function. No name of a script is like that. */
	static final INSIDE:CType = CTPath(['Dynamic'], [CTNamed('[]', CTPath(['Dynamic'], null))]);

	/** @return The same where one of its functions is read without being called: what that takes or answers has what is in the list or the map in it. */
	function asValue(at:Spot, f:String, what:Unsaid):Null<CType> {
		var on:Null<CType> = what.isHere() ? CTPath(what.path, what.isMap ? [LEFT, LEFT] : [LEFT]) : switch (at.e.e) {
			case EField(owner, _, _): solid(of(at.at(owner)));
			case _: null;
		}
		var shown:CType = switch (on) {
			case CTPath(path, params) if (params != null && params.length > 0): CTPath(path, params.slice(0, params.length - 1).concat([INSIDE]));
			case _: return LEFT;
		}

		var t:Null<CType> = memberOf(shown, f);
		if (t == null) {
			var by:Dynamic = bringing(on, f);
			var asked:Null<CType> = by == null ? null : Interp.takenAt(ofType(by, f), 0);
			var told:Null<CType> = asked == null ? null : saidBy(asked, what);
			if (told != null)
				return told;
			t = broughtFor(shown, f);
		}
		if (t == null)
			return LEFT;

		var rest:Array<Null<String>> = what.nearer().way;
		return soonest([for (to in waysTo(t, '[]')) () -> toldAlong(at, e -> e == at.e, to, rest, what)]);
	}

	/** @return The same where a member of an object is named whose class has a type parameter for it: by what has that in the type of the member. */
	function byParameter(at:Spot, f:String, isSame:Expr->Bool, what:Unsaid):Null<CType> {
		var t:Null<CType> = memberGiven(Unsaid.ownerOf(what.way[0]), f, markedBy(what.way[0]));
		if (t == null) {
			var call:Null<Spot> = at.isWhole ? null : at.out(1);
			return switch (call?.e.e) {
				case ECall(callee, args) if (callee == at.e): asOwner(call, at, f, args, what);
				case _: LEFT;
			}
		}

		function isAlike(e:Expr):Bool {
			return switch (e.e) {
				case EField(owner, name, _): name == f && isSame(owner);
				case _: false;
			}
		}

		var rest:Array<Null<String>> = what.nearer().way;
		return soonest([for (to in waysTo(t, '[]')) () -> toldAlong(at, isAlike, to, rest, what)]);
	}

	/** @return What an object is given for its type parameters, where a step leads to one of them: `INSIDE` for that. */
	function markedBy(step:String):Array<CType> {
		var place:Int = Unsaid.parameterOf(step);
		return [for (i in 0...paramsOf(Unsaid.ownerOf(step)).length) i == place ? INSIDE : LEFT];
	}

	/** @return The same where a `using` brings what is called on it, which gets it as its first argument. */
	function asOwner(call:Spot, at:Spot, f:String, args:Array<Expr>, what:Unsaid):Null<CType> {
		var owner:Spot = switch (at.e.e) {
			case EField(owner, _, _): at.at(owner);
			case _: at;
		}
		var by:Dynamic = bringing(what.isHere() ? CTPath(what.path, what.isMap ? [LEFT, LEFT] : [LEFT]) : of(owner), f);
		var t:Null<CType> = by == null ? null : ofType(by, f);
		return switch (t) {
			case CTFun(takes, gives) if (takes.length > 0):
				var told:Null<CType> = saidThere(owner, () -> known(besides(call, args, CTFun(takes.slice(1), gives), Interp.takenAt(t, 0), -1)), what);
				var later:Null<CType> = saidLater;
				orLater(call, told ?? (by is ScriptedClass ? inMethod(cast by, f, 0, what) : null)
					?? handedOn(call, t, [owner].concat([for (arg in args) call.at(arg)]), 0, what), later);
			case _: Lambda.exists(args, isFunction) ? LEFT : null;
		}
	}

	static function isFunction(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isFunction(inner);
			case EFunction(_, _, _, _, _): true;
			case _: false;
		}
	}

	/** @return The same where an iterator of it is made. */
	function iterated(at:Spot, what:Unsaid):Null<CType> {
		if (at.isWhole || at.out(1).isWhole)
			return LEFT;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EFor(_, _, _) | EBinop('in', _, _): stepped(at, what);
			case _: toldIn(at, e -> e == at.e, what.nearer().within(Unsaid.ANSWER).within('next'));
		}
	}

	/**
	 * @param at Where a function answers something.
	 * @param what What is looked for in that.
	 * @return The same where no result is written for the function: by what else it answers, and by what its calls and those it is handed to
	 *         do with that.
	 */
	function asAnswer(at:Spot, what:Unsaid):Null<CType> {
		var by:Null<Spot> = at.within();
		return switch (by?.e.e) {
			case EFunction(_, body, _, null, _):
				saidAmong(at, [() -> besideAnswer(at, returned(by.at(body)), what), () -> handledAs(by, what.within(Unsaid.ANSWER))]);
			case _: null;
		}
	}

	/**
	 * @param at Where a function answers something.
	 * @param all The places of everything it answers, as `returned` gives them.
	 * @param what What is looked for in that.
	 * @return What the other ones tell of it, since all of them are of one type, as `toldBy` takes it.
	 */
	function besideAnswer(at:Spot, all:Array<Spot>, what:Unsaid):Null<CType> {
		var told:Telling = new Telling(this);
		var end:Int = at.e.pos.pmax;
		for (one in all) {
			if (at.e.e.match(EReturn(_ == one.e => true)) || isLeaving(one.e) || isBare(one.e))
				continue;

			told.begin();
			var t:Null<CType> = saidByValue(one, what);
			told.take(isAnything(t) ? null : t, at.root, one.e.pos.pmax > end ? one.e.pos.pmax : end);
		}
		return told.first();
	}

	/** @return The same where an object is made with it. */
	function asMade(by:Spot, path:String, args:Array<Expr>, e:Expr, what:Unsaid):Null<CType> {
		var type:Dynamic = reader.typeNamed(path);
		var place:Int = args.indexOf(e);
		var t:Null<CType> = maker(type);
		var takes:Null<CType> = besides(by, args, t, Interp.takenAt(t, place), place);
		return (takes == null ? null : saidBy(takes, what)) ?? (type is ScriptedClass ? inMethod(cast type, 'new', place, what) : null)
			?? (t == null ? null : handedOn(by, t, [for (arg in args) by.at(arg)], place, what));
	}

	/** @return The same where a function gets it as an argument. */
	function asArgument(call:Spot, callee:Expr, place:Int, what:Unsaid):Null<CType> {
		var by:Spot = call.at(callee);
		switch (callee.e) {
			case EField(owner, f, _) if (isHolder(by.at(owner))):
				if (Interp.taken.get(f) == place)
					return into(by.at(owner), what.within(null));
				if (f == 'concat')
					return into(by.at(owner), what);
			case _:
		}

		var t:Null<CType> = of(by) ?? switch (callee.e) {
			case EField(owner, f, _): atLeastOf(by.at(owner), f);
			case _: null;
		}

		var told:Null<CType> = inFunction(by, place, what) ?? switch (callee.e) {
			case EField(owner, f, _): intoOwner(by.at(owner), f, place, what);
			case _: null;
		}
		if (told == null && t == null)
			return isResting(callee) ? null : LEFT;
		if (told != null)
			return told;

		var given:Array<Spot> = switch (call.e.e) {
			case ECall(_, args): [for (arg in args) call.at(arg)];
			case _: return null;
		}
		return handedOn(call, t, given, place, what) ?? switch (callee.e) {
			case EField(owner, f, _):
				var on:Null<CType> = bounded(of(by.at(owner)));
				var brought:Dynamic = on == null || on.match(CTPath(['Dynamic'], _)) || isMemberOf(on, f) ? null : bringing(on, f);
				var whole:Null<CType> = brought == null ? null : ofType(brought, f);
				whole == null ? null : handedOn(call, whole, [by.at(owner)].concat(given), place + 1, what);
			case _: null;
		}
	}

	/**
	 * Goes on with an object that gets something in a member for which its class has a type parameter.
	 *
	 * @param owner The object.
	 * @param f The member.
	 * @param place Which argument of that gets it, or -1 when it is a variable.
	 * @param what What is looked for in what it gets.
	 * @return What is told of it there, as `toldBy` takes it.
	 */
	function intoOwner(owner:Spot, f:String, place:Int, what:Unsaid):Null<CType> {
		var path:String = switch (solid(of(owner) ?? atLeast(owner))) {
			case CTPath(path, params) if (params != null && params.length > 0 && path[0] != 'Dynamic'): path.join('.');
			case _: return null;
		}
		var names:Array<String> = [for (i in 0...paramsOf(path).length) '[$i'];
		var t:Null<CType> = memberGiven(path, f, [for (name in names) CTPath(['Dynamic'], [CTNamed(name, ANY)])]);
		var on = parameterOn(place < 0 ? t : Interp.takenAt(t, place), what.way);
		var at:Int = on == null ? -1 : names.indexOf(on.name);
		return at < 0 ? null : into(owner, new Unsaid(what.path, [Unsaid.parameter(path, at)].concat(on.way), what.isUnder));
	}

	/** @return The type parameter that stands on a way into a type, and what is left of the way from there, or null when there is none. */
	function parameterOn(t:Null<CType>, way:Array<Null<String>>):Null<{name:String, way:Array<Null<String>>}> {
		var left:Array<Null<String>> = way.copy();
		var at:Null<CType> = solid(t);
		while (left.length > 0 && !TypeParams.isName(at))
			at = solid(stepIn(at, left.shift()));
		return switch (at) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]) if (name != UNKNOWN): {name: name, way: left};
			case _: null;
		}
	}

	/**
	 * Goes on with what a function gets where its type says that it hands that on: into the functions and into what else is
	 * open that it gets besides, and with what it answers.
	 *
	 * @param call The call.
	 * @param t The type of the function.
	 * @param args What it gets.
	 * @param place Which of them is followed.
	 * @param what What is looked for in that.
	 * @return What is told of it there, as `toldBy` takes it.
	 */
	function handedOn(call:Spot, t:CType, args:Array<Spot>, place:Int, what:Unsaid):Null<CType> {
		var on = parameterOn(Interp.takenAt(t, place), what.way);
		if (on == null)
			return null;

		var isBound:Bool = call.e.e.match(ECall({e: EField(_, 'bind', _)}, _));
		var all:Array<Void->Null<CType>> = [];
		for (i => arg in args) {
			if (isBound && arg.isNamed('_'))
				continue;

			var fn:Spot = arg;
			while (fn.e.e.match(EParent(_) | EMeta(_, _, _)))
				fn = switch (fn.e.e) {
					case EParent(e) | EMeta(_, _, e): fn.at(e);
					case _: fn;
				}
			switch (fn.e.e) {
				case EFunction(params, _, _, _, _) if (i != place):
					for (j => param in params)
						if (param.t == null)
							for (to in waysTo(Interp.takenAt(Interp.takenAt(t, i), j), on.name))
								all.push(() -> earliest(look -> usesOf(param, fn, look), use -> toldAlong(use, isNamed(param.name), to, on.way, what)));
				case _ if (i != place):
					for (to in waysTo(Interp.takenAt(t, i), on.name)) {
						var there:Unsaid = along(to, on.way, what);
						if (!Spot.isNothing(arg.e))
							all.push(() -> isLeftOpen(arg, there) ? saidByValue(arg, there) : toldBeside(arg, there));
						else if (there.isItself() && !there.isUnder)
							all.push(() -> NOTHING);
					}
				case _ if (what.isItself() && !what.isUnder && Interp.takenAt(t, i).match(CTOpt(_) | CTPath(['Null'], _))):
					all.push(() -> NOTHING);
				case _:
			}
		}
		for (to in waysTo(given(t), on.name))
			all.push(() -> toldAlong(call, e -> e == call.e, to, on.way, what));
		return saidAmong(call, all);
	}

	/** @return What something else that a call gets tells of what is looked for in it, which is nothing where that is `Dynamic`, as `toldBy` takes it. */
	function toldBeside(arg:Spot, what:Unsaid):Null<CType> {
		var t:Null<CType> = saidByValue(arg, what);
		return isAnything(t) ? null : t;
	}

	/**
	 * @param at Where something stands that has what a type parameter stands for in it.
	 * @param isSame Whether an expression is that very one.
	 * @param to The way to that.
	 * @param on The way from there to what is in the list, the vector or the map that is looked for.
	 * @param what That.
	 * @return What is told there, as `toldBy` takes it.
	 */
	function toldAlong(at:Spot, isSame:Expr->Bool, to:Reached, on:Array<Null<String>>, what:Unsaid):Null<CType> {
		return toldIn(at, isSame, along(to, on, what));
	}

	/** @return What is looked for then in what has it in there. */
	static inline function along(to:Reached, on:Array<Null<String>>, what:Unsaid):Unsaid {
		return new Unsaid(on.length > 0 ? what.path : to.path, to.way.concat(on), what.isUnder || on.length == 0 && to.isUnder);
	}

	/** @return The ways in a type to a type parameter. */
	function waysTo(t:Null<CType>, name:String):Array<Reached> {
		var found:Array<Reached> = [];
		function look(t:Null<CType>, way:Array<Null<String>>, path:Array<String>):Void {
			if (!TypeParams.mentions(t))
				return;

			switch (Ways.opened(t, reader)) {
				case CTPath(['Dynamic'], [CTNamed(_ == name => true, _)]):
					found.push({way: way, path: path, isUnder: t.match(CTPath(['Null'], _) | CTOpt(_))});
				case CTPath(['Dynamic'] | ['Class'] | ['Enum'], _):
				case one = CTPath(path, params) if (params != null):
					var isHolding:Bool = stepIn(one, null) != null;
					for (i => param in params)
						look(param, way.concat([isHolding && i == params.length - 1 ? null : Unsaid.parameter(path.join('.'), i)]), path);
				case CTAnon(fields):
					for (field in fields)
						look(field.t, way.concat([field.name]), path);
				case CTFun(args, answer):
					for (i in 0...args.length)
						look(Interp.takenAt(solid(t), i), way.concat([Unsaid.argument(i)]), path);
					look(answer, way.concat([Unsaid.ANSWER]), path);
				case _:
			}
		}
		look(t, [], ['Array']);
		return found;
	}

	/** @return What a step leads to in a type as it is written, see `Unsaid.way`, or null when it does not go there. */
	function stepIn(t:Null<CType>, step:Null<String>):Null<CType> {
		if (Unsaid.isParameter(step))
			return givenIn(t, step);

		return switch (t) {
			case CTPath(['haxe', 'ds', 'Option' | 'Either'], _): null;
			case CTPath(['Array'] | ['Map'] | ['Iterable'] | ['Iterator'] | ['haxe', 'ds', _], params) if (step == null && params != null && params.length > 0): params[params.length - 1];
			case CTAnon(fields) if (step != null): Lambda.find(fields, field -> field.name == step)?.t;
			case CTFun(_, answer) if (step != null): step == Unsaid.ANSWER ? answer : Unsaid.placeOf(step) < 0 ? null : Interp.takenAt(t, Unsaid.placeOf(step));
			case _: null;
		}
	}

	/**
	 * @param t The type of an object or of a value of an enum.
	 * @param step The step to a type parameter, see `Unsaid.parameter`.
	 * @return What the type gives for that. It may be the one of a class that extends the one which has it, or of a base of that.
	 */
	function givenIn(t:Null<CType>, step:String):Null<CType> {
		var path:String = Unsaid.ownerOf(step);
		switch (asBase(t, path)) {
			case CTPath(_, params) if (params != null):
				return params[Unsaid.parameterOf(step)];
			case _:
		}

		var given:Array<Null<CType>> = [null];
		var marked:Array<CType> = markedBy(step);
		switch (Ways.opened(t, reader)) {
			case CTPath(['Iterable'], [held]):
				TypeParams.compare(walkedAs(CTPath(path.split('.'), marked), false), held, ['[]'], given, true, true);
			case CTPath(['Iterator'], [held]):
				TypeParams.compare(Origin.given(memberGiven(path, 'next', marked)), held, ['[]'], given, true, true);
			case one = CTPath(base, _):
				TypeParams.compare(asBase(CTPath(path.split('.'), marked), base.join('.')), one, ['[]'], given, true, true);
			case CTAnon(fields):
				for (field in fields)
					TypeParams.compare(memberGiven(path, field.name, marked), field.t, ['[]'], given, true, true);
			case _:
		}
		return given[0];
	}

	/**
	 * @param t The type of an object.
	 * @param path The path of a class or an interface.
	 * @return The type as that one, with what it gives for its type parameters, or null when it does not come from it.
	 */
	function asBase(t:Null<CType>, path:String):Null<CType> {
		var one:Null<CType> = Ways.opened(t, reader);
		switch (one) {
			case CTPath(own, _) if (own.join('.') == path):
				return one;
			case CTPath(own, params):
				for (base in basesOf(own.join('.'), params)) {
					var found:Null<CType> = asBase(base, path);
					if (found != null)
						return found;
				}
			case _:
		}
		return null;
	}

	/** @return What a type extends and implements by itself, with what that gives them where it is given some types. */
	function basesOf(path:String, params:Null<Array<CType>>):Array<CType> {
		var type:Dynamic = reader.typeNamed(path);
		var bases:Array<CType> = if (type is ScriptedClass) {
			var by:ScriptedClass = cast type;
			(by.decl.extend == null ? [] : [by.decl.extend]).concat(by.decl.implement ?? []).map(by.interp.absolute);
		} else if (type is ScriptedInterface) {
			var by:ScriptedInterface = cast type;
			(by.decl.implement ?? []).map(by.interp.absolute);
		} else {
			Members.basesOf(path);
		}
		var names:Array<String> = bases.length == 0 || params == null ? [] : paramsOf(path);
		return names.length == 0 ? bases : [for (base in bases) TypeParams.filled(base, names, params)];
	}

	/** @return The names of the type parameters of a type. */
	function paramsOf(path:String):Array<String> {
		var type:Dynamic = reader.typeNamed(path);
		if (type is ScriptedClass)
			return (cast type : ScriptedClass).decl.params ?? [];
		if (type is ScriptedInterface)
			return (cast type : ScriptedInterface).decl.params ?? [];
		if (type is ScriptedEnum)
			return (cast type : ScriptedEnum).decl.params ?? [];
		if (type is ScriptedAbstract)
			return (cast type : ScriptedAbstract).params();
		return Externs.find(path)?.params ?? Members.params(path);
	}

	/**
	 * @param path The path of a class or an interface.
	 * @param name One of its members, or `new`.
	 * @param given What is given for its type parameters, which may be names of others.
	 * @return The type of the member with that in it, or null when it is not known.
	 */
	function memberGiven(path:String, name:String, given:Array<CType>):Null<CType> {
		var type:Dynamic = reader.typeNamed(path);
		if (type is ScriptedClass) {
			var home:ScriptedClass = TypeParams.home(cast type, name);
			if (!home.declares(name))
				return Interp.hostedIn(cast type, name, given);
			var t:Null<CType> = inside(home, name);
			return t == null ? null : TypeParams.seen(t, home, cast type, given);
		}

		if (type is ScriptedInterface) {
			var by:ScriptedInterface = cast type;
			for (field in by.decl.fields)
				if (field.name == name) {
					var t:Null<CType> = Externs.typeOf(field);
					return t == null ? null : TypeParams.filled(by.interp.absolute(t), by.decl.params ?? [], given);
				}
			for (base in basesOf(path, given))
				switch (base) {
					case CTPath(above, params):
						var t:Null<CType> = memberGiven(above.join('.'), name, params ?? []);
						if (t != null)
							return t;
					case _:
				}
			return null;
		}

		if (type is ScriptedAbstract) {
			var by:ScriptedAbstract = cast type;
			if (!reader.isReady(by))
				return null;
			if (by.passesOn(name))
				return switch (Ways.opened(TypeParams.filled(by.impl.interp.absolute(by.underlying), by.params(), given), reader)) {
					case CTPath(under, params): memberGiven(under.join('.'), name, params ?? []);
					case under: memberOf(under, name);
				}
			var t:Null<CType> = ofValue(by, name);
			return t == null ? null : TypeParams.filled(t, by.params(), given);
		}

		var t:Null<CType> = declaredBy(path, name, false);
		return t == null ? null : TypeParams.filled(t, paramsOf(path), given);
	}

	/** @return Whether something is a list, a vector or a map, also one that does not say what it holds. */
	function isHolder(at:Spot):Bool {
		return switch (solid(of(at))) {
			case null: isUntold(at);
			case CTPath(['Array'] | ['Map'] | ['haxe', 'ds', _], _): true;
			case _: false;
		}
	}

	/**
	 * Goes on with what something is put into.
	 *
	 * @param target What names that: a variable, a field, or an element of either.
	 * @param what What is looked for in it.
	 * @return What is told of it by what is done with that first, wherever, as `toldBy` takes it.
	 */
	function into(target:Spot, what:Unsaid):Null<CType> {
		return switch (target.e.e) {
			case EParent(e) | EMeta(_, _, e): into(target.at(e), what);
			case EIdent(name):
				switch (target.declaration(name)) {
					case DVariable(by): intoVariable(by, name, what);
					case DArgument(arg, by) if (arg.t == null): ofArgument(arg, by, what);
					case DStep(over, false): into(over, what.within(null));
					case null if (isMember(name)): intoVariable(root(name), name, what);
					case _: null;
				}
			case EArray(owner, _): into(target.at(owner), what.within(null));
			case ECall({e: EField(_, _, _)}, _) if (isReadFrom(target, what, 0)): into(ownerOf(target), what.within(null));
			case EField(owner, name, _) if (isSelf(owner) || isMember(name) && isOwn(target)): isMember(name) ? intoVariable(root(name), name, what) : null;
			case EField(owner, name, _) if (fieldOf(target.at(owner), name) != null): into(target.at(owner), what.within(name));
			case EField(owner, name, _): intoOwner(target.at(owner), name, -1, what);
			case EArrayDecl(_) | EObject(_): saidByValue(target, what);
			case _: intoAll(target, what);
		}
	}

	/** @return The same for what only hands on what other places have, see `standsFor`. */
	function intoAll(target:Spot, what:Unsaid):Null<CType> {
		var all:Null<Array<Spot>> = standsFor(target);
		if (all == null)
			return null;

		var mark:{} = marked(target.e, what);
		if (isAmid(followed, mark))
			return null;

		begin(followed, mark);
		var t:Null<CType> = saidBeside(target, all.length, i -> !Spot.isNothing(all[i].e) ? saidByValue(all[i], what) : what.isUnder || !what.isItself() ? null : NOTHING,
			what.isItself());
		end(followed, mark);
		return t;
	}

	/** @return Whether a call reads what is in a list or a map that leaves open what is looked for in that. */
	function isReadFrom(call:Spot, what:Unsaid, deep:Int):Bool {
		return switch (call.e.e) {
			case ECall({e: EField(_, 'get', _)}, [_]) | ECall({e: EField(_, 'pop' | 'shift' | 'first' | 'last', _)}, []):
				isLeftOpen(ownerOf(call), what.within(null), deep);
			case _: false;
		}
	}

	/** @return The place of what a function is called on. */
	static function ownerOf(call:Spot):Spot {
		return switch (call.e.e) {
			case ECall(callee = {e: EField(owner, _, _)}, _): call.at(callee).at(owner);
			case _: call;
		}
	}

	/**
	 * @param at Where something that is left open is read.
	 * @param what What is looked for in it.
	 * @return What is told of it by what is done with what it is in, as `toldBy` takes it, with the null that is read where a map has nothing and
	 *         where a list is empty.
	 */
	function readFrom(at:Spot, what:Unsaid):Null<CType> {
		var t:Null<CType> = into(at, what);
		return what.isItself() && !what.isUnder && mayBeAbsent(at) ? withNull(t) : t;
	}

	/** @return Whether what is read there may be null whatever is put into what it is in. */
	function mayBeAbsent(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): mayBeAbsent(at.at(e));
			case EArray(owner, _): isOfMap(solid(of(at.at(owner)) ?? atLeast(at.at(owner))));
			case ECall({e: EField(_, _, _)}, _): isReadFrom(at, new Unsaid(['Array'], []), 0);
			case _: false;
		}
	}

	/** @return What was told of something, which has null there in any case. */
	function withNull(t:Null<CType>):Null<CType> {
		if (t == null || t == NOTHING) {
			tellingIn = null;
			nulling = null;
			return NOTHING;
		}
		nulling = {root: null, at: 0};
		return t == LEFT ? t : maybe(t);
	}

	/**
	 * @param at Where something stands.
	 * @return The places Haxe makes of one type with it, where it is of no type by itself: the branches of a choice, what a
	 *         block ends with, what a function of the script answers that does not say so. Null where it is something else.
	 */
	function standsFor(at:Spot):Null<Array<Spot>> {
		var all:Null<Array<Spot>> = switch (at.e.e) {
			case EBlock(list) if (list.length > 0): [at.at(list[list.length - 1])];
			case ETernary(_, a, b) | EIf(_, a, b) if (b != null): [at.at(a), at.at(b)];
			case ESwitch(_, cases, other): [for (one in cases) at.at(one.expr)].concat(other == null ? [] : [at.at(other)]);
			case ETry(e, _, _, caught, more): [at.at(e), at.at(caught)].concat([for (one in more ?? []) at.at(one.expr)]);
			case EBinop('??', a, b): [at.at(a), at.at(b)];
			case EBinop('=', a, _): [at.at(a)];
			case ECall(callee, _): answersOf(at.at(callee));
			case _: null;
		}
		return all == null ? null : all.filter(one -> !isLeaving(one.e));
	}

	/** @return The places of what a function of the script around answers that does not say of what type that is, or null for anything else. */
	function answersOf(callee:Spot):Null<Array<Spot>> {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): answersOf(callee.at(e));
			case EFunction(_, body, _, null, _): returned(callee.at(body));
			case EVar(_, null, init, _, _, _, _) if (init != null && init.e.match(EFunction(_, _, _, _, _))): answersOf(callee.at(init));
			case EIdent(name):
				switch (callee.declaration(name)) {
					case DFunction(by) | DVariable(by): answersOf(by);
					case null if (isMember(name)): answersOf(root(name));
					case _: null;
				}
			case EField(_, name, _) if (isMember(name) && isOwn(callee)): answersOf(root(name));
			case _: null;
		}
	}

	/** @return The same for a variable, or for a member of the class around: by what is done with that, and with what it begins with. */
	function intoVariable(by:Spot, name:String, what:Unsaid):Null<CType> {
		return switch (by.e.e) {
			case EVar(_, null, init, _, _, _, _) if (init != null):
				var first:Spot = by.at(init);
				var isShared:Bool = (isBrought(init) || standsFor(first) != null) && isLeftOpen(first, what);
				var t:Null<CType> = isShared ? soonest([() -> firstUse(by, name, what), () -> readFrom(first, what)]) : firstUse(by, name, what);
				!what.isUnder && isBegunNull(first, what) ? withNull(t) : t;
			case EVar(_, null, null, _, _, _, _): firstUse(by, name, what);
			case _: by.isWhole ? firstUse(by, name, what) : null;
		}
	}

	/** @return What is told first in the text by things that say the same of something, as `toldBy` takes it. */
	function soonest(all:Array<Void->Null<CType>>):Null<CType> {
		var told:Telling = new Telling(this);
		for (tell in all) {
			told.begin();
			told.take(tell(), null, 0);
			if (told.isSettled())
				break;
		}
		return told.first();
	}

	/** @return The same for some things Haxe makes of one type where they stand, see `saidBeside`. */
	inline function saidAmong(at:Spot, all:Array<Void->Null<CType>>):Null<CType> {
		return saidBeside(at, all.length, i -> all[i]());
	}

	/**
	 * Finds what is told first by some things Haxe makes of one type where they stand.
	 *
	 * @param at Where that is. What one of them was told before counts as told there, where the first of those is taken.
	 * @param count How many there are.
	 * @param tell What each of them tells, as `toldBy` takes it.
	 * @param isWhole Whether that is asked of the one type and not of one of them, so that null is in it whichever of them has it.
	 * @return What is told, as `toldBy` takes it, with the null that was told before.
	 */
	function saidBeside(at:Spot, count:Int, tell:Int->Null<CType>, isWhole:Bool = false):Null<CType> {
		var told:Telling = new Telling(this);
		var end:Int = at.e.pos.pmax;
		for (i in 0...count) {
			told.begin();
			told.take(tell(i), at.root, end);
			if (!isWhole && told.isBehind(at.root, end))
				break;
		}

		var t:Null<CType> = told.first(isWhole);
		if (tellingIn == at.root && tellingAt == end)
			tellingIn = null;
		if (nulling != null && nulling.root == at.root && nulling.at == end)
			nulling = {root: null, at: 0};
		return t;
	}

	/**
	 * Finds what is told of something by others Haxe makes of one type with it, one after the other. Null that one of them has by then is in the
	 * type of those behind it, and not of those in front of it.
	 *
	 * @param by What they stand in.
	 * @param all All of them in that order.
	 * @param isIt Whether one of them is what is followed, or the same.
	 * @param tell What another one tells, as `toldBy` takes it.
	 * @param onwards What is told by what is done with the whole, which may have null on top.
	 * @return What is told first, as `toldBy` takes it.
	 */
	function saidInTurn(by:Spot, all:Array<Expr>, isIt:Expr->Bool, tell:Expr->Null<CType>, onwards:Bool->Null<CType>):Null<CType> {
		var place:Int = Lambda.findIndex(all, isIt);
		var isNulled:Bool = false;

		function others():Null<CType> {
			return saidBeside(by, all.length, function(i:Int):Null<CType> {
				if (i == place)
					return null;

				var t:Null<CType> = tell(all[i]);
				if (!hasNullBy(by, t))
					return t;
				isNulled = true;
				return i < place ? t : bare(t);
			}, true);
		}
		return saidBeside(by, 2, i -> i == 0 ? others() : onwards(isNulled));
	}

	/** @return Whether something that was told has null at the end of an expression. */
	function hasNullBy(by:Spot, t:Null<CType>):Bool {
		inline function isThere(root:Null<Expr>, at:Int):Bool {
			return root == null || !isLater(root, at, by.root, by.e.pos.pmax);
		}

		if (t == null)
			return false;
		if (nulling != null)
			return isThere(nulling.root, nulling.at);
		return t.match(CTPath(['Null'], _) | CTOpt(_)) && isThere(tellingIn, tellingAt);
	}

	/** @return The same without null. */
	function bare(t:Null<CType>):Null<CType> {
		nulling = null;
		return t == NOTHING ? null : solid(t);
	}

	/** How many variables may begin with one another until that is given up: some may do so in a circle. */
	static inline final DEEPEST:Int = 8;

	/** @return Whether no type is written for something, and what it begins with leaves open what is looked for in it. */
	function isLeftOpen(at:Spot, what:Unsaid, deep:Int = 0):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isLeftOpen(at.at(e), what, deep);
			case _ if (isMadeOpen(at, what, deep)): true;
			case ENew('Array' | 'Map' | 'List' | 'haxe.ds.Map' | 'haxe.ds.List' | 'haxe.ds.Vector', _): what.isHeld();
			case EArrayDecl(parts): what.isHeld() && Lambda.foreach(partsOf(at, parts), part -> isPartLeft(part, what, deep));
			case EObject(fields):
				var field:Null<{name:String, e:Expr}> = what.isItself() ? null : Lambda.find(fields, field -> field.name == what.way[0]);
				field != null && isPartLeft(at.at(field.e), what, deep);
			case ECall({e: EField(_, _, _)}, _) if (isReadFrom(at, what, deep)): true;
			case EIdent(name):
				switch (at.declaration(name)) {
					case DStep(over, false): isLeftOpen(over, what.within(null), deep);
					case DVariable(by): isBegunOpen(by, what, deep);
					case DArgument(arg = {t: null, value: null, rest: rest}, by): rest != true && !isGivenAway(by) && !(what.isItself() && isHandedDown(arg, by));
					case null: isMember(name) && isBegunOpen(root(name), what, deep);
					case _: false;
				}
			case EArray(owner, _): isLeftOpen(at.at(owner), what.within(null), deep);
			case EField(owner, name, _) if (isSelf(owner) || isMember(name) && isOwn(at)): isMember(name) && isBegunOpen(root(name), what, deep);
			case EField(owner, name, _): isLeftOpen(at.at(owner), what.within(name), deep);
			case _ if (deep < DEEPEST):
				var all:Null<Array<Spot>> = standsFor(at);
				var further:Int = deep + (at.e.e.match(ECall(_, _)) ? 3 : 1);
				all != null && Lambda.exists(all, one -> !Spot.isNothing(one.e)) && Lambda.foreach(all, one -> Spot.isNothing(one.e) || isLeftOpen(one, what, further));
			case _: false;
		}
	}

	/** @return The same for a variable, or for a member of the class around. */
	function isBegunOpen(by:Spot, what:Unsaid, deep:Int):Bool {
		return switch (by.e.e) {
			case EVar(_, null, null, _, _, _, _): !by.isWhole;
			case EVar(_, null, init, _, _, _, _): Spot.isNothing(init) || deep < DEEPEST && isLeftOpen(by.at(init), what, deep + 1);
			case _: false;
		}
	}

	/** @return The same for what is written for a part of a list, a map or a structure that is looked into. */
	function isPartLeft(part:Spot, what:Unsaid, deep:Int):Bool {
		return switch (part.e.e) {
			case EBinop('=>', _, v): isPartLeft(part.at(v), what, deep);
			case _: Spot.isNothing(part.e) || isLeftOpen(part, what.nearer(), deep);
		}
	}

	/** @return The same for what is made there, by what its constructor gets. */
	function isMadeOpen(at:Spot, what:Unsaid, deep:Int):Bool {
		var by:Null<Making> = what.isGiven() ? makingOf(at) : null;
		var parts:Null<Array<{e:Expr, what:Unsaid}>> = by == null ? null : handedIn(by, what);
		return parts != null && Lambda.foreach(parts, part -> Spot.isNothing(part.e) || isLeftOpen(at.at(part.e), part.what, deep));
	}

	/** @return Whether what is looked for in something is the word null as that is written, or as what it begins with is, so that its type has null as well. */
	function isBegunNull(at:Spot, what:Unsaid, deep:Int = 0):Bool {
		inline function begins(by:Spot):Bool {
			return deep < DEEPEST && switch (by.e.e) {
				case EVar(_, null, init, _, _, _, _): init != null && isBegunNull(by.at(init), what, deep + 1);
				case _: false;
			}
		}

		return switch (at.e.e) {
			case EIdent('null'): what.isItself();
			case EParent(e) | EMeta(_, _, e) | EBinop('=>', _, e): isBegunNull(at.at(e), what, deep);
			case EArrayDecl(parts): what.isHeld() && Lambda.exists(partsOf(at, parts), part -> isBegunNull(part, what.nearer(), deep));
			case EObject(fields):
				var field:Null<{name:String, e:Expr}> = what.isItself() ? null : Lambda.find(fields, field -> field.name == what.way[0]);
				field != null && isBegunNull(at.at(field.e), what.nearer(), deep);
			case ENew(_, _) | ECall(_, _) if (what.isGiven() && deep < DEEPEST): isMadeNull(at, what, deep + 1);
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by): begins(by);
					case DArgument(arg, _): arg.t == null && what.isItself() && hasNull(arg);
					case null: isMember(name) && begins(root(name));
					case _: false;
				}
			case EArray(owner, _): isBegunNull(at.at(owner), what.within(null), deep);
			case EField(owner, name, _) if (isSelf(owner) || isMember(name) && isOwn(at)): isMember(name) && begins(root(name));
			case EField(owner, name, _): isBegunNull(at.at(owner), what.within(name), deep);
			case _: false;
		}
	}

	/** @return The same for an object or a value of an enum that is made there: by what it gets first that tells of it. */
	function isMadeNull(at:Spot, what:Unsaid, deep:Int):Bool {
		var made:Null<Making> = makingOf(at);
		var parts:Null<Array<{e:Expr, what:Unsaid}>> = made == null ? null : handedIn(made, what);
		for (part in parts ?? []) {
			if (isBegunNull(at.at(part.e), part.what, deep))
				return true;
			if (!isLeftOpen(at.at(part.e), part.what, deep))
				return false;
		}
		return false;
	}

	/**
	 * @param by What makes an object or a value of an enum.
	 * @param what What is looked for in that.
	 * @return What it gets that has the same in it, with what is looked for in each, or null when that does not say.
	 */
	function handedIn(by:Making, what:Unsaid):Null<Array<{e:Expr, what:Unsaid}>> {
		var on = parameterOn(given(by.t), what.way);
		return on == null ? null : [
			for (i => e in by.args)
				for (to in waysTo(Interp.takenAt(by.t, i), on.name))
					{e: e, what: along(to, on.way, what)}
		];
	}

	/** @return What the patterns of a `switch` over something tell of what is looked for in it, as `toldBy` takes it. */
	function byPatterns(at:Spot, cases:Array<{values:Array<Expr>, expr:Expr, ?guard:Expr}>, what:Unsaid):Null<CType> {
		var told:Telling = new Telling(this);
		for (one in cases)
			for (value in one.values) {
				told.begin();
				told.take(byPattern(at, value, value, what), null, 0);
				if (told.isSettled())
					return told.first();
			}
		return told.first();
	}

	/** @return The same for one of them, `whole`, or for a part of that. A name it takes tells by where it is used. */
	function byPattern(at:Spot, whole:Expr, pattern:Expr, what:Unsaid):Null<CType> {
		return switch (pattern.e) {
			case EParent(e) | EMeta(_, _, e): byPattern(at, whole, e, what);
			case EBinop('|', a, b): soonest([for (one in [a, b]) () -> byPattern(at, whole, one, what)]);
			case EIdent('_'): null;
			case EIdent('null'): what.isItself() && !what.isUnder ? NOTHING : null;
			case EIdent('true' | 'false') | EConst(_) | EUnop(_, _, _): what.isItself() ? beside(at.at(pattern)) : null;
			case EArrayDecl(parts) if (what.way.length > 0 && what.isHeld()):
				soonest([for (part in parts) () -> byPattern(at, whole, part, what.nearer())]);
			case EObject(fields) if (what.isGiven()):
				soonest([
					for (field in fields)
						for (to in waysTo(memberGiven(Unsaid.ownerOf(what.way[0]), field.name, markedBy(what.way[0])), '[]'))
							() -> byPattern(at, whole, field.e, along(to, what.nearer().way, what))
				]);
			case EObject(fields) if (what.way.length > 0):
				var field:Null<{name:String, e:Expr}> = Lambda.find(fields, field -> field.name == what.way[0]);
				field == null ? null : byPattern(at, whole, field.e, what.nearer());
			case ECall({e: EIdent(name) | EField(_, name, _)}, parts) if (what.isGiven()):
				var by:Null<CType> = opening(constructed(reader.typeNamed(Unsaid.ownerOf(what.way[0])), name));
				var taken:Null<Array<{e:Expr, what:Unsaid}>> = by == null ? null : handedIn({t: by, args: parts}, what);
				taken == null ? LEFT : soonest([for (part in taken) () -> byPattern(at, whole, part.e, part.what)]);
			case EIdent(name) if (what.isGiven() && constructed(reader.typeNamed(Unsaid.ownerOf(what.way[0])), name) != null): null;
			case EBinop('=', {e: EIdent(name)}, inner): soonest([() -> byPattern(at, whole, inner, what), () -> asTaken(at, whole, name, what)]);
			case EIdent(name) | EVar(name, _, _, _, _, _, _): asTaken(at, whole, name, what);
			case _: LEFT;
		}
	}

	/** @return The same for a name that a pattern takes. */
	function asTaken(at:Spot, pattern:Expr, name:String, what:Unsaid):Null<CType> {
		return earliest(look -> at.named(name, use -> switch (use.declaration(name)) {
			case DTaken(_, _ == pattern => true): look(use);
			case _: false;
		}), use -> toldIn(use, isNamed(name), what));
	}

	/** @return The list or the map a loop makes of what stands in it, or null when it makes none. */
	static function gatheredBy(at:Spot):Null<Spot> {
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _):
				case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) if (body == at.e):
				case EIf(test, _, _) | ETernary(test, _, _) if (test != at.e):
				case EBlock(list) if (list[list.length - 1] == at.e):
				case EArrayDecl([one]) if (one == at.e): return by;
				case _: return null;
			}
			at = by;
		}
		return null;
	}

	/**
	 * @param t The type of something that has what is looked for in it, or that is wanted of it.
	 * @param what What is looked for.
	 * @return What it says of what is in that: null for nothing, `LEFT` when that is not known.
	 */
	function saidBy(t:Null<CType>, what:Unsaid):Null<CType> {
		for (step in what.way) {
			if (t == null)
				return LEFT;
			if (isAny(solid(t)))
				return null;

			var next:Null<CType> = step == null ? held(t) : Unsaid.isParameter(step) || solid(t).match(CTFun(_, _)) ? stepIn(solid(t), step) : memberOf(solid(t), step);
			if (next == null)
				return TypeParams.mentions(t) ? null : LEFT;
			t = next;
		}
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]) if (name != UNKNOWN): null;
			case _:
				var told:Null<CType> = what.isItself() || what.way[what.way.length - 1] != null ? aside(t, known) : t;
				what.isUnder ? solid(told) : told;
		}
	}

	/** @return The same for what is put in its place or beside it, which says nothing where it leaves the same open. */
	function saidByValue(at:Spot, what:Unsaid):Null<CType> {
		switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e) | EBinop('=>', _, e): return saidByValue(at.at(e), what);
			case _:
		}
		if (what.isItself() && (Spot.isNothing(at.e) || !isLeftOpen(at, what)))
			return unbound(what.isUnder ? bare(beside(at)) : beside(at));

		var made:Null<Making> = what.isGiven() ? makingOf(at) : null;
		var parts:Null<Array<{e:Expr, what:Unsaid}>> = made == null ? null : handedIn(made, what);
		if (parts != null)
			return saidBeside(at, parts.length, i -> saidByValue(at.at(parts[i].e), parts[i].what));

		return switch (at.e.e) {
			case EIdent('null') | EArrayDecl([]) | ENew('Array' | 'Map' | 'List' | 'haxe.ds.Map' | 'haxe.ds.List', _): null;
			case EObject(fields) if (what.way[0] != null):
				var field:Null<{name:String, e:Expr}> = Lambda.find(fields, field -> field.name == what.way[0]);
				field == null ? null : saidByValue(at.at(field.e), what.nearer());
			case EArrayDecl(parts) if (what.isHeld() && (isLeftOpen(at, what) || what.way.length > 1 && !isGathering(parts))):
				var held:Array<Spot> = partsOf(at, parts);
				saidBeside(at, held.length, i -> saidByValue(held[i], what.nearer()), what.way.length == 1);
			case EFunction(_, _, _, _, _) if (Unsaid.placeOf(what.way[0]) >= 0): askedBy(at, Unsaid.placeOf(what.way[0]), what.nearer());
			case _: isBare(at.e) || isPending(at.e) ? null : isLeftOpen(at, what) ? readFrom(at, what) : saidByType(at, what);
		}
	}

	/** @return The same by the type that has, which says nothing where it rests on what is being found out. */
	function saidByType(at:Spot, what:Unsaid):Null<CType> {
		var told:Null<CType> = saidBy(of(at), what);
		return told == LEFT && isResting(at.e) ? null : told;
	}

	/**
	 * Follows a list, a vector or a map into a function of a script whose argument has no type.
	 *
	 * @param callee What names the function.
	 * @param place The place of the argument.
	 * @param what What is looked for in the argument.
	 * @return What the function tells of what is in it by what it does with that first, as `toldBy` takes it.
	 */
	function inFunction(callee:Spot, place:Int, what:Unsaid):Null<CType> {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): inFunction(callee.at(e), place, what);
			case EVar(_, null, init, _, _, _, _): init == null ? null : inFunction(callee.at(init), place, what);
			case EIdent(name):
				switch (callee.declaration(name)) {
					case DFunction(by) | DVariable(by): inFunction(by, place, what);
					case null: inMethod(around, name, place, what);
					case _: null;
				}
			case EField(owner, 'bind', _) if (solid(of(callee.at(owner))).match(CTFun(_, _))): inFunction(callee.at(owner), place, what);
			case EField(owner, name, _): inMethod(holder(callee, owner), name, place, what);
			case EFunction(args, _, _, _, _):
				var arg:Null<Argument> = args[place];
				arg == null || arg.t != null || arg.rest == true || arg.value != null && !Spot.isNothing(arg.value) ? null : ofArgument(arg, callee, what);
			case _: null;
		}
	}

	/** @return The same for a method of a class of a script. */
	function inMethod(type:Null<ScriptedClass>, name:String, place:Int, what:Unsaid):Null<CType> {
		var by:Null<ScriptedClass> = type == null ? null : TypeParams.home(type, name);
		if (by == null || !by.declares(name))
			return null;

		var there:Origin = within(by);
		return there.inFunction(there.root(name), place, what);
	}

	/** @return What a function that is handed on tells of one of its arguments where that is what is looked for or has it in it, as `toldBy` takes it. */
	function askedBy(fn:Spot, place:Int, what:Unsaid):Null<CType> {
		inline function taking(t:Null<CType>):Null<CType> {
			return !what.isItself() ? saidBy(t, what) : t == null || isAny(solid(t)) ? null : known(t);
		}

		return switch (fn.e.e) {
			case EParent(e) | EMeta(_, _, e): askedBy(fn.at(e), place, what);
			case EFunction(args, _, _, _, _) if (args.length > place):
				if (args[place].t != null)
					taking(full(args[place].t));
				else if (what.isItself())
					usedAs(fn, args[place].name, args[place]);
				else
					earliest(look -> usesOf(args[place], fn, look), use -> toldIn(use, isNamed(args[place].name), what));
			case _: isPending(fn.e) ? LEFT : taking(Interp.takenAt(of(fn), place));
		}
	}

	/** @return Whether anybody asks for what an expression gives: the branches of a choice are of one type then. */
	static function isUsed(at:Spot):Bool {
		if (at.isWhole)
			return false;

		var by:Spot = at.out(1);
		return gatheredBy(at) != null || switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _) | ETry(_, _, _, _, _): isUsed(by);
			case EBlock(parts): parts[parts.length - 1] == at.e && isUsed(by);
			case ETernary(test, _, _) | EIf(test, _, _) | ESwitch(test, _, _): test == at.e || isUsed(by);
			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body): body != at.e;
			case EFunction(_, _, _, _, _): false;
			case _: true;
		}
	}

	/**
	 * @param at One of the branches of a choice.
	 * @param what What is looked for in that.
	 * @param isSame Whether an expression is that very branch.
	 * @param tell What another one of them tells, as `toldBy` takes it.
	 * @return What they tell of it, or what is done with the whole.
	 */
	function besideBranch(at:Spot, what:Unsaid, isSame:Expr->Bool, tell:Expr->Null<CType>):Null<CType> {
		var by:Spot = at.out(1);
		var all:Array<Null<Expr>> = !isUsed(by) ? [] : switch (by.e.e) {
			case ETernary(_, a, b) | EIf(_, a, b): [a, b];
			case ESwitch(_, cases, other): [for (one in cases) one.expr].concat([other]);
			case ETry(e, _, _, caught, more):
				var turned:Array<Expr> = [e, caught].concat([for (one in more ?? []) one.expr]);
				turned.reverse();
				turned;
			case _: [];
		}
		var others:Array<Expr> = [for (one in all) if (one != null && (one == at.e || !isLeaving(one) && !isBare(one))) one];
		return saidBeside(by, others.length + 1, i -> i == others.length ? toldIn(by, e -> e == by.e, what) : others[i] == at.e ? null : tell(others[i]));
	}

	/** @return The list that a loop puts something into by itself, which it does with every branch of an `if`, or null. */
	static function pushedInto(at:Spot):Null<Spot> {
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_):
				case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) if (body == at.e):
				case EIf(test, _, _) if (test != at.e):
				case EBlock(list) if (list[list.length - 1] == at.e):
				case EArrayDecl([_.e => EFor(_, _, _) | EForGen(_, _) | EWhile(_, _) | EDoWhile(_, _)]): return by;
				case _: return null;
			}
			at = by;
		}
		return null;
	}

	/** @return What a loop puts into the list it makes, one after the other. */
	static function pushedBy(e:Expr):Array<Expr> {
		return switch (e.e) {
			case EParent(inner): pushedBy(inner);
			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body): pushedBy(body);
			case EIf(_, a, b): b == null ? pushedBy(a) : pushedBy(a).concat(pushedBy(b));
			case EBlock(list) if (list.length > 0): pushedBy(list[list.length - 1]);
			case _: [e];
		}
	}

	/** @return Whether something is one of those a choice or `??` makes one type of, or stands in parentheses or at the end of a block. */
	static function isOneOf(at:Spot):Bool {
		return !at.isWhole && switch (at.out(1).e.e) {
			case EParent(_) | EMeta(_, _, _) | ETry(_, _, _, _, _) | EBinop('??', _, _): true;
			case EBlock(list): list[list.length - 1] == at.e;
			case ETernary(test, _, _) | EIf(test, _, _): test != at.e;
			case ESwitch(_, cases, other): other == at.e || Lambda.exists(cases, one -> one.expr == at.e);
			case _: false;
		}
	}

	/** @return Whether Haxe makes one type of the parts of something: always beside `??`, in a choice only where anybody asks for what it gives. */
	static function isMade(at:Spot):Bool {
		return at.e.e.match(EBinop('??', _, _)) || isUsed(at);
	}

	/** @return Whether something is the word null, or made of other things which Haxe makes one type of. */
	static function isMadeOne(e:Expr):Bool {
		return switch (e.e) {
			case EIdent('null') | EParent(_) | EMeta(_, _, _) | ETernary(_, _, _) | EIf(_, _, _) | ESwitch(_, _, _) | ETry(_, _, _, _, _) | EBinop('??', _, _): true;
			case EBlock(list): list.length > 0;
			case _: false;
		}
	}

	/** @return Whether something is a variable or an argument without a written type, whose type Haxe keeps apart from the one it finds for it. */
	function isInferred(at:Spot):Bool {
		return switch (at.e.e) {
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable({e: {e: EVar(_, null, _, _, _, _, _)}}) | DArgument({t: null}, _): true;
					case null: isMember(name) && root(name).e.e.match(EVar(_, null, _, _, _, _, _));
					case _: false;
				}
			case _: false;
		}
	}

	/** @return What a loop over something tells of what is in that, or further inside of it, by the first use of its variable. */
	function stepped(over:Spot, what:Unsaid):Null<CType> {
		if (what.isGiven()) {
			var walk:Null<CType> = walkedAs(CTPath(Unsaid.ownerOf(what.way[0]).split('.'), markedBy(what.way[0])), false);
			var rest:Array<Null<String>> = what.nearer().way;
			return walk == null ? LEFT : soonest([
				for (to in waysTo(walk, '[]'))
					() -> stepped(over, along(to, rest, what).within(null))
			]);
		}
		if (!what.isHere())
			return earliest(look -> over.steps(look), use -> toldIn(use, isAlikeNamed(use), what.nearer()));

		return toldBy(look -> over.steps(look), use -> toldAt(use, isAlikeNamed(use), what.isUnder));
	}

	static function isAlikeNamed(use:Spot):Expr->Bool {
		var named:ExprDef = use.e.e;
		return e -> e.e.match(EIdent(_)) && Type.enumEq(e.e, named);
	}

	/**
	 * Puts together what the uses of something tell of its type.
	 *
	 * @param go Goes through the uses until one is enough.
	 * @param tell What a use tells: a type, `LEFT` when Haxe is told more there than can be seen here, or null for nothing.
	 * @return The type, or null when it is not known.
	 */
	function toldBy(go:(Spot->Bool)->Void, tell:Spot->Null<CType>):Null<CType> {
		var t:Null<CType> = unbound(sure(earliest(go, tell)));
		return !hadNull ? t : t == null ? NOTHING : maybe(t);
	}

	/**
	 * Finds what is told first in the text. Where something is handed on, into another variable, a structure or a copy, that
	 * is told where the other one is used, which may be further on than the next use here.
	 *
	 * @param go Goes through the uses until nothing before what was told is left.
	 * @param tell What a use tells, as `toldBy` takes it.
	 * @return It, as `toldBy` takes it.
	 */
	function earliest(go:(Spot->Bool)->Void, tell:Spot->Null<CType>):Null<CType> {
		var told:Telling = new Telling(this);
		go(function(use:Spot):Bool {
			var here:Int = use.e.pos.pmin;
			if (told.isBehind(use.root, here))
				return true;

			told.begin();
			told.take(tell(use), use.root, here);
			return told.isBehind(use.root, here);
		});
		return told.first();
	}

	/**
	 * @param a A piece of a script.
	 * @param at A place in that.
	 * @param b Another one, or the same.
	 * @param there A place in that.
	 * @return Whether Haxe comes to the first place behind the other one. What is in another class is never said to be.
	 */
	function isLater(a:Expr, at:Int, b:Expr, there:Int):Bool {
		return a == b ? at > there : around != null && turns().isLater(a, at, b, there);
	}

	/** @return What was told, or null when that is more than can be seen. */
	static function sure(t:Null<CType>):Null<CType> {
		if (t != LEFT)
			return t;
		isBeyond = true;
		return null;
	}

	/** @return An expression without the parentheses and the metadata around it. */
	static function unwrapped(e:Expr):Expr {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): unwrapped(inner);
			case _: e;
		}
	}

	/** @return What something tells of what has to be of the same type, which is only what it is in any case where it rests on what is being found out. */
	function beside(at:Spot):Null<CType> {
		if (isAllNothing(at))
			return NOTHING;
		return unwrapped(at.e) == asked ? LEFT : of(at) ?? (isResting(at.e) ? atLeast(at) : LEFT);
	}

	/** @return Whether nothing but the word null stands there: by itself, in every branch or answer, for every type parameter, or as what a pattern takes. */
	function isAllNothing(at:Spot):Bool {
		var all:Null<Array<Spot>> = standsFor(at);
		if (all != null)
			return all.length > 0 && Lambda.foreach(all, one -> Spot.isNothing(one.e));

		return switch (at.e.e) {
			case EIdent(name) if (name != 'null'):
				switch (at.declaration(name)) {
					case DTaken(by, pattern):
						var from:Null<Spot> = switch (by.e.e) {
							case ESwitch(subject, _, _): partTaken(pattern, name, by.at(subject));
							case _: null;
						}
						from != null && Spot.isNothing(from.e);
					case _: false;
				}
			case ECall(callee, args):
				var t:Null<CType> = of(at.at(callee));
				switch (given(t)) {
					case CTPath(['Dynamic'], [CTNamed(name, _)]) if (name != UNKNOWN):
						var taking:Array<Expr> = [for (i => arg in args) if (waysTo(Interp.takenAt(t, i), name).length > 0) arg];
						taking.length > 0 && Lambda.foreach(taking, Spot.isNothing);
					case _: false;
				}
			case _: Spot.isNothing(at.e);
		}
	}

	/** @return The place of what a name in a pattern takes out of something that is written out there, or null where that is not written out. */
	static function partTaken(pattern:Expr, name:String, from:Spot):Null<Spot> {
		inline function among(parts:Array<Expr>, given:Array<Expr>):Null<Spot> {
			var at:Int = Lambda.findIndex(parts, part -> Spot.names(part, name));
			return at < 0 || parts.length != given.length ? null : partTaken(parts[at], name, from.at(given[at]));
		}

		return switch [pattern.e, from.e.e] {
			case [EParent(inner) | EMeta(_, _, inner), _]: partTaken(inner, name, from);
			case [_, EParent(e) | EMeta(_, _, e)]: partTaken(pattern, name, from.at(e));
			case [EIdent(_) | EVar(_, _, _, _, _, _, _), _]: from;
			case [EArrayDecl(parts), EArrayDecl(given)]: among(parts, given);
			case [ECall({e: EIdent(a) | EField(_, a, _)}, parts), ECall({e: EIdent(b) | EField(_, b, _)}, given)] if (a == b): among(parts, given);
			case [EObject(parts), EObject(given)]:
				var part:Null<{name:String, e:Expr}> = Lambda.find(parts, part -> Spot.names(part.e, name));
				var field:Null<{name:String, e:Expr}> = part == null ? null : Lambda.find(given, field -> field.name == part.name);
				field == null ? null : partTaken(part.e, name, from.at(field.e));
			case _: null;
		}
	}

	/**
	 * @param op A binary operator, or `[]` or `[]=` for an index.
	 * @param other The type of one of its operands.
	 * @param isFirst Whether that is the first one.
	 * @return What the first function of an abstract that serves it beside that takes as the other operand, which is what Haxe
	 *         takes that for where it knows nothing else of it. Null where there is none, or it does not say.
	 */
	function operandOf(op:String, other:Null<CType>, isFirst:Bool):Null<CType> {
		var owner:Null<ScriptedAbstract> = other == null ? null : reader.abstractNamed(other);
		if (owner == null)
			return null;

		var symbols:Array<String> = [op];
		if (op.length > 1 && op != '<=' && op != '>=' && op != '[]=' && StringTools.endsWith(op, '='))
			symbols.push(op.substr(0, op.length - 1));
		for (symbol in symbols)
			for (o in owner.operators.get(symbol) ?? []) {
				if (o.takes.length != (symbol == '[]=' ? 1 : 0) + (o.isStatic ? 2 : 1))
					continue;

				var t:Null<CType> = switch [o.isStatic, isFirst] {
					case [false, true]: o.takes[0];
					case [false, false] if (o.commutative): owner.isNamedBy(o.takes[0]) ? owner.underlying : o.takes[0];
					case [true, _] if (owner.isNamedBy(o.takes[isFirst ? 0 : 1])): o.takes[isFirst ? 1 : 0];
					case [true, _] if (o.commutative && owner.isNamedBy(o.takes[isFirst ? 1 : 0])): o.takes[isFirst ? 0 : 1];
					case _: continue;
				}
				if (t == null)
					return null;

				t = owner.impl.interp.absolute(t);
				return known(TypeParams.mentions(t) ? TypeParams.filled(t, owner.params(), givenBeside(other) ?? []) : t);
			}
		return null;
	}

	/** @return The same for the place of something in an expression, where that is an operand or an index. */
	function besideOperand(by:Spot, place:Expr):Null<CType> {
		return switch (by.e.e) {
			case EBinop('=' | '==' | '!=' | '??' | '=>' | 'is', _, _): null;
			case EBinop(op, a, b) if (!Interp.fillsIn(op)): operandOf(op, of(by.at(a == place ? b : a)), b == place);
			case EArray(owner, index) if (index == place): operandOf(!by.isWhole && by.out(1).e.e.match(EBinop('=', _ == by.e => true, _)) ? '[]=' : '[]', of(by.at(owner)), true);
			case _: null;
		}
	}

	/**
	 * What the place something stands in tells of its type, where nothing else does. What is calculated with is an `Int` to
	 * Haxe then, except beside a `+`, which wants both of one type.
	 *
	 * @param place Where it stands.
	 * @param isSame Whether an expression is of that very type, so that it tells nothing.
	 * @param isUnder Whether what stands there has null on top, see `Unsaid.isUnder`.
	 * @return What `toldBy` takes.
	 */
	function toldAt(place:Spot, isSame:Expr->Bool, isUnder:Bool = false):Null<CType> {
		var by:Spot = place.out(1);
		while (!by.isWhole && by.e.e.match(EParent(_) | EMeta(_, _, _))) {
			place = by;
			by = place.out(1);
		}

		final itself:Unsaid = new Unsaid(['Array'], [], isUnder);

		function like(other:Spot, otherwise:Null<CType>):Null<CType> {
			if (unwrapped(other.e) == asked)
				return LEFT;
			if (isSame(other.e))
				return otherwise;

			var t:Null<CType> = isLeftOpen(other, itself) || isOpen(other) ? readFrom(other, itself) : beside(other);
			if (isVery(t, UNBOUND))
				return otherwise ?? UNBOUND;
			if (isUnder)
				t = bare(t);
			if (isVery(unbound(t), UNBOUND))
				return UNBOUND;
			return t == null || t == NOTHING && otherwise != null ? otherwise : t;
		}

		inline function inside(step:Null<String>):Null<CType> {
			return toldIn(by, e -> e == by.e, itself.within(step));
		}

		var later:Null<CType> = null;

		/** What is written for a place, or null where that takes anything. */
		function asWanted(place:Spot):Null<CType> {
			var before:Int = outermost;
			outermost = NONE;
			var t:Null<CType> = putByKey(place) ?? wanted(place);
			var isWhole:Bool = outermost == NONE;
			reach(before);
			tellingIn = null;
			nulling = null;
			if (t.match(CTPath(['Dynamic'] | ['Any'], _)) || TypeParams.isName(t))
				return null;
			if (isUnder)
				t = solid(t);
			if (isWhole)
				return t;
			later = t;
			return null;
		}

		/**
		 * What the others tell that are made one type with it, however deep in choices all of them stand, or what is done with the whole. Whether its
		 * own type has null after that and whether the whole has, see `Joint`.
		 */
		function together():Null<CType> {
			var top:Spot = place;
			var isFilled:Bool = false;
			while (isOneOf(top) && isMade(top.out(1)) && !(top.out(1).e.e.match(EIf(_, _, _)) && pushedInto(top) != null)) {
				top = top.out(1);
				isFilled = isFilled || top.e.e.match(EBinop('??', _, _));
			}

			var pushed:Null<Spot> = pushedInto(top);
			var list:Null<Spot> = pushed ?? (top.isWhole ? null : top.out(1));
			var parts:Array<Expr> = [];
			switch (list?.e.e) {
				case EArrayDecl(all): parts = pushed == null ? all : pushedBy(all[0]);
				case _: list = null;
			}

			var all:Spot = list ?? top;
			var by:Null<Spot> = top.isWhole ? null : top.out(1);
			var own:Joint = Joint.open();
			var isNulled:Bool = false;
			final plain:Unsaid = new Unsaid(['Array'], []);

			function tellingOf(other:Spot):Null<CType> {
				if (unwrapped(other.e) == asked)
					return LEFT;
				var t:Null<CType> = isLeftOpen(other, plain) || isOpen(other) ? readFrom(other, plain) : beside(other);
				return isVery(t, UNBOUND) ? null : t;
			}

			/** What Haxe knows of the type of something before it comes to another thing. */
			function knownOf(other:Spot, t:Null<CType>, before:Spot):Joint {
				inline function isBefore(root:Null<Expr>, at:Int):Bool {
					return root == null || (root == before.root ? at < before.e.pos.pmin : !isLater(root, at, before.root, before.e.pos.pmin));
				}

				var isNulled:Bool = t != null && (nulling != null ? isBefore(nulling.root, nulling.at) : t.match(CTPath(['Null'], _) | CTOpt(_)) && isBefore(tellingIn, tellingAt));
				var out:Joint = t != null && t != NOTHING && isBefore(tellingIn, tellingAt) ? Joint.known() : Joint.open();
				if (isNulled)
					out = Joint.nulled(out);
				return isInferred(other) ? Joint.open(out) : out;
			}

			/** What Haxe knows of the type of what it is put into before it comes to that, or null where that says nothing of it. */
			function aimed():Null<Joint> {
				tellingIn = null;
				nulling = null;
				switch (by?.e.e) {
					case EBinop('=', target, _) if (target != top.e):
						return isSame(unwrapped(target)) ? own : knownOf(by.at(target), tellingOf(by.at(target)), by);
					case ECall(callee, args) if (callee != top.e):
						var told:Null<CType> = asArgument(by, callee, args.indexOf(top.e), plain);
						return told == null ? null : knownOf(by, told, by);
					case _:
						return null;
				}
			}

			var t:Null<CType> = asWanted(top);
			var aim:Null<Joint> = null;
			if (list == null && (t ?? later) != null && (t ?? later).match(CTPath(['Null'], _) | CTOpt(_))) {
				aim = aimed();
				if (aim != null && aim.isOpen())
					t = later = null;
				tellingIn = null;
				nulling = null;
			}
			if (!isFilled && (t != null || list == null && !isUsed(top)))
				return t;

			function others():Null<CType> {
				var beside:Array<{of:Joint, t:Null<CType>, tellingIn:Null<Expr>, tellingAt:Int, nulling:Null<Where>}> = [];

				function leaf(at:Spot):Null<Joint> {
					if (at.e == place.e || isSame(at.e))
						return isUnder ? Joint.nulled(own) : own;
					if (isLeaving(at.e))
						return Joint.open();
					if (isMadeOne(at.e))
						return null;

					tellingIn = null;
					nulling = null;
					var t:Null<CType> = tellingOf(at);
					var out:Joint = knownOf(at, t, all);
					beside.push({of: out, t: t, tellingIn: tellingIn, tellingAt: tellingAt, nulling: nulling});
					return out;
				}

				var whole:Joint;
				if (list != null)
					whole = pushed == null ? Joint.held(list, parts, leaf) : Joint.gathered(list, parts, leaf);
				else {
					var into:Null<Joint> = t != null ? (t.match(CTPath(['Null'], _) | CTOpt(_)) ? Joint.nulled(Joint.known()) : Joint.known()) : aim ?? aimed();
					into ??= switch (by?.e.e) {
						case null: null;
						case EVar(_, _, _, _, _, _, _) | EReturn(_) | ENew(_, _): Joint.open();
						case ECall(callee, _) if (callee != top.e): Joint.open();
						case EBinop('=>', _, _) if (pushedInto(by) != null): Joint.open();
						case _: null;
					}
					whole = Joint.of(top, into, leaf);
				}
				isNulled = whole.isNulled();

				var told:Telling = new Telling(this);
				for (one in beside) {
					tellingIn = one.tellingIn;
					tellingAt = one.tellingAt;
					nulling = one.nulling;
					told.take(own.isOne(one.of) ? one.t : bare(one.t), all.root, all.e.pos.pmax);
				}

				var t:Null<CType> = told.first(true);
				return own.isNulled() ? withNull(t) : t;
			}

			return saidBeside(all, 2, i -> i == 0 ? others() : t ?? toldIn(all, e -> e == all.e, new Unsaid(['Array'], list == null ? [] : null, isNulled)));
		}

		/** What others that are made one type with it tell, or what is done with the whole. Null on top is in its own type then. */
		function inTurn(among:Spot, all:Array<Expr>, isIt:Expr->Bool, tell:Expr->Null<CType>, path:Array<String>):Null<CType> {
			var t:Null<CType> = saidInTurn(among, all, isIt, tell, isNulled -> toldIn(among, e -> e == among.e, new Unsaid(path, null, isUnder || isNulled)));
			return isUnder && all.length > 1 ? withNull(t) : t;
		}

		var served:Null<CType> = ScriptedAbstract.serving ? besideOperand(by, place.e) : null;
		if (served != null)
			return isAny(served) ? null : served;

		return orLater(place, switch (by.e.e) {
			case EBinop('=', a, b):
				a == place.e ? like(by.at(b), null) : asWanted(place) ?? saidAmong(by, [() -> into(by.at(a), itself), () -> toldIn(by, e -> e == by.e, itself)]);
			case EBinop('+' | '+=' | '<' | '>' | '<=' | '>=', a, b):
				var t:Null<CType> = like(by.at(a == place.e ? b : a), WHOLE);
				isWhole(solid(t)) ? bare(t) : t;
			case EBinop('==' | '!=', a, b): like(by.at(a == place.e ? b : a), null);
			case EBinop('??', _, _): together();
			case EBinop('&&' | '||', _, _) | EUnop('!', _, _): TRUTH;
			case EBinop('=>', _, v) if (v == place.e && !by.isWhole):
				var list:Spot = by.out(1);
				switch (list.e.e) {
					case EArrayDecl(parts):
						var turned:Array<Expr> = parts.copy();
						turned.reverse();
						asWanted(by) ?? inTurn(list, turned, part -> part == by.e || part.e.match(EBinop('=>', _, isSame(unwrapped(_)) => true)), part -> switch (part.e) {
							case EBinop('=>', _, other): like(list.at(part).at(other), null);
							case _: null;
						}, ['Map']);
					case _: asYielded(by, ['Map']);
				}
			case EBinop('is' | '=>', _, _) | EUnop('...', _, _) | ECast(_, _): null;
			case EBinop(op, a, b) if (Interp.fillsIn(op) && a == place.e): withNull(like(by.at(b), null));
			case EBinop(op, a, _) if (Interp.fillsIn(op)): like(by.at(a), null);
			case EBinop(_, _, _) | EUnop(_, _, _): WHOLE;
			case EIf(test, _, _) | ETernary(test, _, _) | EWhile(test, _) | EDoWhile(test, _) if (test == place.e): TRUTH;
			case EIf(_, _, _) | ETernary(_, _, _) | ETry(_, _, _, _, _): together();
			case ESwitch(subject, cases, _) if (subject == place.e): byPatterns(by, cases, itself);
			case ESwitch(_, cases, other) if (other == place.e || Lambda.exists(cases, one -> one.expr == place.e)): together();
			case EBlock(parts) if (parts[parts.length - 1] == place.e): asWanted(place) ?? (isUsed(by) ? toldIn(by, e -> e == by.e, itself) : null);
			case EArray(owner, index) if (index == place.e): step(of(by.at(owner)), true);
			case EArrayDecl(parts):
				Lambda.exists(parts, part -> part.e.match(EBinop('=>', _, _))) ? asWanted(place) : together();
			case EObject(fields): asWanted(place) ?? inside(Lambda.find(fields, field -> field.e == place.e).name);
			case ECall(callee, args) if (callee != place.e): asWanted(place) ?? asArgument(by, callee, args.indexOf(place.e), itself);
			case ENew(path, args): asWanted(place) ?? asMade(by, path, args, place.e, itself);
			case EVar(name, null, init, _, _, _, _) if (init == place.e): usedAs(by, name, null, isUnder);
			case EReturn(_): asWanted(place) ?? asAnswer(by, itself);
			case _: asWanted(place) ?? asYielded(place, ['Array']);
		}, later);
	}

	/** @return The same where a loop makes a list or a map of it. */
	function asYielded(place:Spot, path:Array<String>):Null<CType> {
		var list:Null<Spot> = gatheredBy(place);
		return list == null ? null : toldIn(list, e -> e == list.e, new Unsaid(path));
	}

	/** @return Whether an expression is an argument nothing is known of. */
	function isOpen(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e): isOpen(at.at(e));
			case EIdent(name):
				switch (at.declaration(name)) {
					case DArgument({t: null, value: null}, _): of(at) == null;
					case _: false;
				}
			case _: false;
		}
	}

	/** Goes through the places an argument of a function is used in, until one is enough. */
	static function usesOf(arg:Argument, by:Spot, look:Spot->Bool):Void {
		by.named(arg.name, use -> switch (use.declaration(arg.name)) {
			case DArgument(_ == arg => true, _): look(use);
			case _: false;
		});
	}

	/**
	 * @param by Where a variable or an argument without a type is declared.
	 * @param name Its name.
	 * @param of The argument, or null for a variable.
	 * @param isUnder Whether what is looked for has null on top in it, see `Unsaid.isUnder`.
	 * @return Its type by what is done with it first, or null when nothing tells it.
	 */
	function usedAs(by:Spot, name:String, ?of:Argument, isUnder:Bool = false):Null<CType> {
		function go(look:Spot->Bool):Void {
			if (of == null)
				uses(by, name, look);
			else
				usesOf(of, by, look);
		}

		var t:Null<CType> = toldBy(go, use -> toldAt(use, isNamed(name), isUnder));
		return isLeftInside(t) ? completedBy(t, [], ['Array'], what -> toldBy(go, use -> toldIn(use, isNamed(name), what))) : t;
	}

	/**
	 * Tells what null becomes where no type is written: Haxe has none of it where the first value was a number or a truth
	 * value.
	 *
	 * @param at The place of the value, which is assigned, put into a list, a map or a structure, or returned.
	 * @return `Int`, `Float`, `Bool`, a typedef of one or an abstract over one, or null where null stays: where nothing tells such a
	 *         type, and where a script gives the word `null` or compares with it, which Haxe refuses there.
	 */
	public function firm(at:Spot):Null<CType> {
		if (isMixed(at) || isToldNothing(at) || isLeftApart(at))
			return null;

		var t:Null<CType> = firmPut(at) ?? firmJoined(at);
		if (t != null || isKeptEmpty(at) || isFilledIn(at))
			return t;

		var by:Origin = new Origin(reader, around);
		by.asked = unwrapped(at.e);
		return solidIn(known(by.takenBeside(at)), 0);
	}

	/** @return The same for a branch of a choice that goes where null may go and nothing tells the type by then, so that Haxe makes one of the branches first. */
	function firmJoined(at:Spot):Null<CType> {
		var whole:Null<Spot> = choiceAround(at);
		if (whole == null || whole.e.e.match(EBinop(_, _, _)))
			return null;

		var top:Spot = whole;
		var next:Null<Spot> = choiceAround(top);
		while (next != null) {
			top = next;
			next = choiceAround(top);
		}
		if (!mayTakeNull(top))
			return null;

		var by:Origin = new Origin(reader, around);
		by.asked = putWith(top);
		return known(by.expecting(whole)) == null ? solidIn(known(by.of(whole)), 0) : null;
	}

	/** @return What goes somewhere as one with something: that, the block that ends with it, or the list or the map it is written in. */
	static function putWith(at:Spot):Expr {
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _) | EBinop('=>', _, _) | EArrayDecl(_):
				case EBlock(list) if (list[list.length - 1] == at.e):
				case _: break;
			}
			at = by;
		}
		return unwrapped(at.e);
	}

	/** @return Whether null may go where something is put, by the type Haxe has for that in the end. */
	function mayTakeNull(at:Spot):Bool {
		if (at.isWhole)
			return false;

		var by:Spot = at.out(1);
		var t:Null<CType> = switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _) | EBlock(_): return mayTakeNull(by);
			case EBinop(_, _, _) if (isPutLoosely(at)): return true;
			case EBinop(op, target, _) if (target != at.e && (op == '=' || Interp.fillsIn(op))): writtenInto(by.at(target));
			case EBinop('=>', key, _) if (!by.isWhole): step(of(by.out(1)), key == at.e);
			case EArrayDecl(_): held(of(by));
			case EReturn(_): null;
			case _: wanted(at, true);
		}
		return isNullable(t);
	}

	/** @return Whether a type has null on top, or is that of an argument that may be left out. */
	public static function isNullable(t:Null<CType>):Bool {
		return t != null && t.match(CTPath(['Null'], _) | CTOpt(_));
	}

	/** @return Whether a choice has more than a value in one of its branches: something that is done before that, or a `try`. */
	static function isLong(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isLong(inner);
			case EBlock(list): list.length > 1 || list.length > 0 && isLong(list[0]);
			case EIf(_, a, b) | ETernary(_, a, b): isLong(a) || b != null && isLong(b);
			case ESwitch(_, cases, other): other != null && isLong(other) || Lambda.exists(cases, one -> isLong(one.expr));
			case ETry(_, _, _, _, _): true;
			case _: false;
		}
	}

	/**
	 * @param at The place of a choice that has more than a value in a branch.
	 * @return Whether Haxe has each of its branches go by itself where the choice goes: into a variable of the function around that no other one
	 *         sees, into what such a one holds, or into a map.
	 */
	function isPutApart(at:Spot):Bool {
		if (at.isWhole)
			return false;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _) | EBlock(_): isPutApart(by);
			case EBinop('=>', _, _): true;
			case EBinop(_, target, _) if (target != at.e): isNear(by.at(target));
			case EArrayDecl(_): !by.isWhole && by.out(1).e.e.match(EVar(_, _, _, _, _, _, _)) && !by.out(1).isWhole;
			case ECall(callee = {e: EField(owner, 'set', _)}, _): isOfMap(solid(of(by.at(callee).at(owner))));
			case _: false;
		}
	}

	/** @return Whether something is a variable or an argument of the function around that no other one sees, something in one, or in a map. */
	function isNear(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e) | EField(e, _, _): isNear(at.at(e));
			case EArray(e, _): isOfMap(solid(of(at.at(e)))) || isNear(at.at(e));
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by) | DArgument(_, by): !isSeenInside(by, name);
					case _: false;
				}
			case _: false;
		}
	}

	/** @return Whether a function inside of the one that a variable or an argument belongs to names that. */
	static function isSeenInside(by:Spot, name:String):Bool {
		var home:Null<Expr> = by.e.e.match(EFunction(_, _, _, _, _)) ? by.e : by.within()?.e;
		return (by.isWhole ? by : by.out(1)).named(name, use -> use.within()?.e != home && switch (use.declaration(name)) {
			case DVariable({e: _ == by.e => true}) | DArgument(_, {e: _ == by.e => true}): true;
			case _: false;
		});
	}

	/** @return Whether a script puts values of several sorts into one place in the class around, or in the program something is in, see `Clashes`. */
	function isMixed(at:Spot):Bool {
		if (around == null) {
			if (!mixed.exists(at.root))
				mixed.set(at.root, new Clashes(this).areIn(at.whole()));
			return mixed.get(at.root);
		}

		var outline:Outline = around.outline();
		var revision:Int = reader.environment == null ? 0 : reader.environment.revision;
		if (outline.mixedSince != revision) {
			outline.isMixed = new Clashes(this).areOf(around);
			outline.mixedSince = revision;
		}
		return outline.isMixed;
	}

	/** What `isMixed` found out of programs. */
	final mixed:ObjectMap<Expr, Bool> = new ObjectMap();

	/** @return Whether it is the word `null` with a type behind it as a value of a map that is written out, which Haxe puts there as it is. */
	static function isToldNothing(at:Spot):Bool {
		return !at.isWhole && at.out(1).e.e.match(EBinop('=>', _, _)) && switch (unwrapped(at.e).e) {
			case ECheckType(e, _): Spot.isNothing(e);
			case _: false;
		}
	}

	/** @return Whether something else is taken where that is null, by `??`. */
	static function isFilledIn(at:Spot):Bool {
		return switch (choiceAround(at)?.e.e) {
			case EBinop(_, first, _): at.isIn(first);
			case _: false;
		}
	}

	/** @return The same where it is a branch of a choice, or the second one of several `??`, and what that gives is filled in. */
	static function isReplaced(at:Spot):Bool {
		var whole:Null<Spot> = choiceAround(at);
		return whole != null && (isFilledIn(at) || isReplaced(whole));
	}

	/**
	 * @param at The place of something that is put or given where null may go.
	 * @return Whether null stays null there in a branch of a choice that has more than a value in one of them: Haxe has each go by itself where the
	 *         choice goes, and into a variable first where `??` stands behind that.
	 */
	function isLeftApart(at:Spot):Bool {
		var whole:Null<Spot> = choiceAround(at);
		while (whole != null && isLong(whole.e)) {
			var next:Null<Spot> = choiceAround(whole);
			if (next == null)
				return mayTakeNull(whole) && isPutApart(whole);
			if (isFilledIn(whole))
				return true;
			whole = next;
		}
		return false;
	}

	/**
	 * @param at The place of something.
	 * @param depth How far within that: 0 for itself, 1 for what is in it, and so on.
	 * @return Whether a script gives the place it goes to the word `null`, or compares what it gives with that.
	 */
	function isKeptEmpty(at:Spot, depth:Int = 0):Bool {
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EParent(_) | EMeta(_, _, _) | EBlock(_) | ETry(_, _, _, _, _) | ETernary(_, _, _) | EIf(_, _, _) | ESwitch(_, _, _):
				case EFor(_, _, _) | EForGen(_, _) | EWhile(_, _) | EDoWhile(_, _):
				case EBinop('=>', key, _) if (key != at.e):
				case EArrayDecl(_):
					depth++;
				case EVar(name, _, _, _, _, _, _):
					return !by.isWhole ? isAmong(nulledBy(by, name), of(by), depth) : isMemberNulled(Nulled.key(around, name), of(by), depth);
				case EBinop(op, target, _) if (op == '=' || Interp.fillsIn(op)):
					return isNulled(by.at(target), depth);
				case EBinop('==' | '!=', a, b):
					return Spot.isNothing(a == at.e ? b : a);
				case EObject(fields):
					return isMemberNulled(Nulled.STRUCTURE + Lambda.find(fields, field -> field.e == at.e).name, of(at), depth);
				case EReturn(_):
					var home:Null<Spot> = by.within();
					if (depth > 0)
						return home != null && isAnswerHeldNulled(home, depth);
					return by.isResultNulled(() -> isAnswerCompared(by.root)) || home != null && isNullable(given(of(home)));
				case ECall(callee = {e: EField(owner, f, _)}, args) if (f == 'concat' || Interp.taken.exists(f) && args[Interp.taken.get(f)] == at.e):
					return isNulled(by.at(callee).at(owner), f == 'concat' ? depth : depth + 1);
				case _:
					return false;
			}
			at = by;
		}
		return false;
	}

	/** @return The same as `firm` for what is no branch of a choice and stands in nothing that is written there. */
	function firmPut(at:Spot):Null<CType> {
		var depth:Int = 0;
		while (!at.isWhole) {
			var by:Spot = at.out(1);
			switch (by.e.e) {
				case EBinop('=>', key, _) if (key == at.e):
					return null;
				case EParent(_) | EMeta(_, _, _) | EBlock(_) | ETry(_, _, _, _, _) | EBinop('=>', _, _):
				case EIf(test, _, _) | ETernary(test, _, _) | ESwitch(test, _, _) if (test != at.e):
				case EArrayDecl(_):
					depth++;
				case EBinop(op, target, v) if (v == at.e && (op == '=' || Interp.fillsIn(op))):
					return switch (target.e) {
						case EArray(owner, _): depth == 0 && isHandedOn(at) ? null : firmElement(by.at(target), owner, depth);
						case _: firmIn(by.at(target), depth, isTakingOn(v));
					}
				case ECall(callee, args):
					return switch (callee.e) {
						case EField(owner, f, _) if (Interp.taken.exists(f) && args[Interp.taken.get(f)] == at.e && !isOfAbstract(of(by.at(callee).at(owner)), f)):
							firmAmong(by.at(callee).at(owner), depth, at);
						case EField(owner, 'append' | 'prepend', _) if (isLeftOver(of(by.at(callee).at(owner)))): firmAmong(by.at(callee).at(owner), depth, at);
						case EField(owner, 'concat', _) if (isNulled(by.at(callee).at(owner), depth)): null;
						case _: depth == 0 ? firmGiven(at, of(by.at(callee)), args.indexOf(at.e), isTakenLoosely(by.at(callee), args.indexOf(at.e))) : solidIn(wanted(at), depth);
					}
				case ENew(path, args) if (depth == 0):
					var t:Null<CType> = maker(reader.typeNamed(path));
					return firmGiven(at, t, args.indexOf(at.e), TypeParams.isName(Interp.takenAt(t, args.indexOf(at.e))));
				case EObject(fields):
					var t:Null<CType> = wanted(by);
					var name:String = Lambda.find(fields, field -> field.e == at.e).name;
					if (depth == 0 && isPartBare(at))
						return null;
					t = t == null ? null : memberOf(t, name);
					return isMemberNulled(Nulled.STRUCTURE + name, t, depth) ? null : solidIn(t, depth);
				case EReturn(_) if (depth == 0):
					return firmAnswer(by);
				case _:
					return null;
			}
			at = by;
		}
		return null;
	}

	/**
	 * Tells what a value is made that goes where no type is written: Haxe has the type of the first value for that place. A
	 * branch of a choice becomes what is wanted of the whole, or where nothing is what the other branches are.
	 *
	 * @param at The place of the value, which is assigned, put into a list, a map or a structure, an index of a map, given to
	 *           a method of those, returned, or one of several something is chosen from.
	 * @return The type, or null when nothing tells it and where anything goes.
	 */
	public function taken(at:Spot):Null<CType> {
		if (isMixed(at))
			return null;

		var by:Origin = new Origin(reader, around);
		by.asked = unwrapped(at.e);
		var t:Null<CType> = known((choiceAround(at) == null ? by.wanted(at, true) : null) ?? by.takenBeside(at));
		return t == null || isAny(solid(t)) || Interp.isBasic(t) && isLeftThere(at) ? null : t;
	}

	/**
	 * @param at The place of something that is given to a function.
	 * @param t The type of that.
	 * @param place For which of its arguments.
	 * @param isLoose Whether the function takes that as nothing but a type parameter, see `isTakenLoosely`.
	 * @return The same for that. Null stays where the argument may be left out, and in one that is taken loosely, unless what
	 *         is given is made what is wanted there.
	 */
	function firmGiven(at:Spot, t:Null<CType>, place:Int, isLoose:Bool):Null<CType> {
		return switch (solid(t)) {
			case CTFun(takes, _) if (place < 0 || place >= takes.length || isLeftOut(takes[place]) || isLoose && !isTakingOn(at.e)): null;
			case CTFun(_, _):
				var wished:Null<CType> = wanted(at);
				isLoose && wished != null && reader.emptyOf(wished) != null ? wished : solidIn(wished, 0);
			case _: null;
		}
	}

	/** @return Whether an argument may be left out, by its type in that of its function. */
	static function isLeftOut(t:CType):Bool {
		return switch (t) {
			case CTOpt(_): true;
			case CTNamed(_, inner) | CTParent(inner): isLeftOut(inner);
			case _: false;
		}
	}

	/**
	 * @param at The place of what something is put into.
	 * @param depth How deep: 0 for itself, 1 for what is in it, and so on.
	 * @param isMade Whether what is put there is made what is wanted of it, see `isTakingOn`.
	 * @return The same for that.
	 */
	function firmIn(at:Spot, depth:Int, isMade:Bool = false):Null<CType> {
		var t:Null<CType> = depth == 0 && !isMade && isLoosely(at) ? null : solidIn(of(at), depth);
		return t == null || isNulled(at, depth) ? null : t;
	}

	/** @return Whether a type is that of the arguments a function takes more of than it names, which is a list of them underneath. */
	static function isLeftOver(t:Null<CType>):Bool {
		return solid(t)?.match(CTPath(['haxe', 'Rest'] | ['Rest'], _)) == true;
	}

	/** @return Whether a method is one an abstract of a script declares, which takes what is written for it. */
	function isOfAbstract(t:Null<CType>, name:String):Bool {
		return switch (solid(t)) {
			case null | CTPath(['Array'] | ['Map'] | ['haxe', 'ds', 'Map'], _): false;
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				type is ScriptedAbstract && (cast type : ScriptedAbstract).impl.declares(name);
			case _: false;
		}
	}

	/** @return The same for what is put at a depth into an element, which a function of an abstract may take. */
	function firmElement(target:Spot, owner:Expr, depth:Int):Null<CType> {
		var on:Null<CType> = solid(of(target.at(owner)));
		var by:Null<ScriptedAbstract> = on == null ? null : reader.abstractNamed(on);
		if (by == null || !by.operators.exists('[]='))
			return firmIn(target.at(owner), depth + 1);

		var t:Null<CType> = solidIn(writtenInto(target), depth);
		return t == null || isNulled(target.at(owner), depth + 1) ? null : t;
	}

	/** @return The same for what is put among others at a depth. */
	function firmAmong(by:Spot, depth:Int, v:Spot):Null<CType> {
		return depth == 0 && isHandedOn(v) ? null : firmIn(by, depth + 1);
	}

	/**
	 * Haxe puts a value among others as it is in all that is no list of the platform, null too, whatever is declared there,
	 * unless it takes the type that is wanted of it. What a map takes is made what it holds before, but for what a variable of
	 * a function already has, and for what is given to its function at the end of a block or as one of two with `??` between
	 * them. With brackets a function of an abstract gets it as it is where it takes nothing but a type parameter.
	 *
	 * @param at The place of a value.
	 * @param t The type of what it is put into, or null for what is written there.
	 * @return Whether null stays null there.
	 */
	public function isHandedOn(at:Spot, ?t:CType):Bool {
		if (t == null) {
			var by:Null<Spot> = among(at);
			t = by == null ? null : of(by);
		}
		return switch (solid(t)) {
			case CTPath(_[_.length - 1] => 'List' | 'StringMap' | 'IntMap' | 'ObjectMap' | 'EnumValueMap' | 'BalancedTree' | 'IMap', _): !isTakingOn(at.e);
			case CTPath(_[_.length - 1] => 'Map' | 'DynamicAccess', params) if (params != null && params.length > 0):
				var by:Null<Spot> = userOf(at);
				by != null && !by.e.e.match(EBinop(Interp.fillsIn(_) => true, _, _)) && isVariable(at, by.e.e.match(ECall(_, _))) && switch (of(at)) {
					case null: true;
					case CTPath(['Null'], [own]): reader.isFloatType(own) == reader.isFloatType(solid(params[params.length - 1]));
					case _: false;
				}
			case CTPath(_, _): !isCast(at.e) && isPutLoosely(at);
			case _: false;
		}
	}

	/** @return Whether something is put into a value of an abstract with brackets whose function takes it as nothing but a type parameter. */
	function isPutLoosely(at:Spot):Bool {
		var by:Null<Spot> = userOf(at);
		return switch (by?.e.e) {
			case EBinop('=', target = {e: EArray(owner, _)}, _) if (!at.isIn(target)):
				var type:Null<ScriptedAbstract> = abstractOf(of(by.at(target).at(owner)));
				var puts:Null<Array<AbstractOperator>> = type == null ? null : type.operators.get('[]=');
				puts != null && puts.length == 1 && TypeParams.isName(puts[0].takes[puts[0].takes.length - 1]) && !isWrittenOut(type.impl, puts[0].name);
			case _: false;
		}
	}

	/** @return Whether something is a `cast` without a type, which is made what is wanted of it. */
	static function isCast(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isCast(inner);
			case EBlock(list): list.length > 0 && isCast(list[list.length - 1]);
			case ECast(_, null): true;
			case _: false;
		}
	}

	/** @return The place of what something is a part of, without the parentheses around it, or null. */
	static function userOf(at:Spot):Null<Spot> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return by.e.e.match(EParent(_) | EMeta(_, _, _)) ? userOf(by) : by;
	}

	/** @return Whether Haxe makes something the type that is wanted of it: a choice, a `cast` without a type, a block that ends with one. */
	public static function isTakingOn(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isTakingOn(inner);
			case EBlock(list): list.length > 0 && isTakingOn(list[list.length - 1]);
			case ECast(_, null) | ETernary(_, _, _) | EIf(_, _, _) | ESwitch(_, _, _) | ETry(_, _, _, _, _): true;
			case _: false;
		}
	}

	/**
	 * @param at The place of something that is walked.
	 * @return What null becomes that a loop takes from there: `Int`, `Float`, `Bool`, a typedef of one or an abstract over one, or null where null stays, see `firm`.
	 */
	public function firmStep(at:Spot):Null<CType> {
		var t:Null<CType> = isMixed(at) || isNulled(at, 1) ? null : step(of(at), false);
		return t == null || reader.emptyOf(t) == null ? null : t;
	}

	/**
	 * Tells what null becomes that something gives which is declared with nothing but a type parameter: to Haxe that is a
	 * number or a truth value where the parameter stands for one. It is the same for a part of a structure.
	 *
	 * @param at The place of a call, of a member, of an element or of a name that a pattern takes.
	 * @return `Int`, `Float`, `Bool`, a typedef of one or an abstract over one, or null where null stays, also where a script
	 *         asks for it. One that may be null is for what stays null: a part of a structure and what a function gives by a
	 *         type parameter of its own, where that is declared so, and anything in front of `??`, as Haxe has it on hxcpp.
	 */
	public function firmRead(at:Spot):Null<CType> {
		if (!isReadLoosely(at) || isMixed(at))
			return null;

		var t:Null<CType> = known(of(at));
		if (isNullable(t) && reader.emptyOf(solid(t)) != null)
			return isStructurePart(at) || isByFunction(at) ? t : null;
		if (t == null || reader.emptyOf(t) == null || at.isAsked(() -> isAnswerCompared(at.root)) || isKeptEmpty(at))
			return null;
		return isReplaced(at) ? maybe(t) : t;
	}

	/** @return Whether it is a part of a structure, which holds whatever was there when the structure came out of `Dynamic`. */
	public function isStructurePart(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isStructurePart(at.at(e));
			case EField(owner, name, _):
				var t:Null<CType> = solid(of(at.at(owner)));
				switch (t?.match(CTAnon(_)) == true ? t : reader.behind(t)) {
					case CTAnon(fields): Lambda.exists(fields, field -> field.name == name);
					case _: false;
				}
			case _: false;
		}
	}

	/** @return Whether a call gives what is declared with nothing but a type parameter of the function itself. */
	function isByFunction(at:Spot):Bool {
		return switch (at.e.e) {
			case ECall(callee, _):
				switch (declaredFrom(at)) {
					case CTPath(['Dynamic'], [CTNamed(param, _)]): !isOfObject(at.at(callee), param);
					case _: false;
				}
			case _: false;
		}
	}

	/**
	 * Tells what is in a list that something gives which is declared as one of nothing but a type parameter: to Haxe that is a
	 * list of numbers or of truth values as soon as it is taken for one.
	 *
	 * @param at The place of a call, of a member or of an element.
	 * @return `Int`, `Float`, `Bool`, a typedef of one or an abstract over one, or null where what is in it stays as it is, also
	 *         where a script asks for null there or nothing looks at it.
	 */
	public function firmList(at:Spot):Null<CType> {
		if (!isListedLoosely(at) || !isLookedInto(at) || isNulled(at, 1) || isKeptEmpty(at, 1) || isMixed(at))
			return null;

		var t:Null<CType> = Interp.elementType(known(of(at)));
		return t == null || reader.emptyOf(t) == null ? null : t;
	}

	/**
	 * @return Whether something gives a list that is declared with nothing but a type parameter for what is in it. A variable that
	 *         has one got it from such a place already.
	 */
	function isListedLoosely(at:Spot):Bool {
		return switch (at.e.e) {
			case EIdent(name):
				switch (at.declaration(name)) {
					case null | DStep(_, _) | DTaken(_, _) | DArgument(_, _): isBareList(declaredFrom(at));
					case _: false;
				}
			case ECall(callee, _): isHeld(at.at(callee)) || isBareList(declaredFrom(at));
			case EField(_, _, _) | EArray(_, _): isBareList(declaredFrom(at));
			case _: false;
		}
	}

	/** @return Whether a type is that of a list with nothing but a type parameter for what is in it. */
	static function isBareList(t:Null<CType>):Bool {
		return switch (solid(t)) {
			case CTPath(_[_.length - 1] => 'Array', [held]): TypeParams.isName(held);
			case _: false;
		}
	}

	/** @return Whether anything depends on what is in a list, other than on what is at an index. */
	static function isLookedInto(at:Spot):Bool {
		return switch (userOf(at)?.e.e) {
			case EArray(list, _): !at.isIn(list);
			case EField(_, 'length' | 'push' | 'unshift' | 'insert' | 'resize', _): false;
			case _: true;
		}
	}

	/** @return Whether what something gives is declared with nothing but a type parameter, so that it may be null whatever that stands for. */
	function isReadLoosely(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isReadLoosely(at.at(e));
			case ECall(callee, _): isHeld(at.at(callee)) || TypeParams.isName(given(declared(at.at(callee))));
			case EField(_, _, _): isStructurePart(at) || TypeParams.isName(declaredFrom(at));
			case EArray(owner, _): TypeParams.mentions(declaredFrom(at.at(owner))) && !isNulled(at.at(owner), 1);
			case EBinop('=', target, _): isSetByFunction(at.at(target)) && TypeParams.isName(declared(at.at(target)));
			case EIdent(name):
				switch (at.declaration(name)) {
					case DTaken(_, _): true;
					case DStep(_, _): TypeParams.isName(declaredFrom(at));
					case null: isMember(name) && TypeParams.isName(declared(at));
					case _: false;
				}
			case _: false;
		}
	}

	/**
	 * Finds what declares a value: null may be in a list, a map or a structure that is declared with a type parameter, whatever that stands
	 * for. One that is declared with the type itself keeps what the host or something out of `Dynamic` put there.
	 *
	 * @param at The place of the value.
	 * @param seen What variables it was followed to on the way there.
	 * @return Its type as it is written where it comes from, with the type parameters there by their names, or null when nothing tells it.
	 */
	function declaredFrom(at:Spot, ?seen:Array<Expr>):Null<CType> {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): declaredFrom(at.at(e), seen);
			case ECall(callee, _): answeredFrom(at.at(callee), seen);
			case EArray(owner, _): heldFrom(declaredFrom(at.at(owner), seen));
			case EField(owner, name, _): declared(at) ?? partFrom(declaredFrom(at.at(owner), seen), name);
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by): begunFrom(by, seen);
					case DStep(over, isKey): steppedFrom(over, isKey, seen);
					case DArgument(arg, by): handedFrom(by, arg);
					case DTaken(by, pattern):
						switch (by.e.e) {
							case ESwitch(subject, _, _): matching(pattern, name, ownNamed(of(by.at(subject))), by.at(subject));
							case _: null;
						}
					case null if (isMember(name)):
						var t:Null<CType> = declared(at);
						TypeParams.mentions(t) ? t : begunFrom(root(name), seen) ?? t;
					case _: null;
				}
			case _: null;
		}
	}

	/** @return A type of a script with its own type parameters for what is given for them. */
	function ownNamed(t:Null<CType>):Null<CType> {
		return switch (solid(t)) {
			case CTPath(path, [_]) | CTPath(path, [_, _]): CTPath(path, ownOf(path.join('.')));
			case one: one;
		}
	}

	/** @return The same for what a function answers. A method of a list or a map answers what is in that. */
	function answeredFrom(callee:Spot, seen:Null<Array<Expr>>):Null<CType> {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): answeredFrom(callee.at(e), seen);
			case EField(owner, name, _) if (Interp.elementType(solid(of(callee.at(owner)))) != null):
				var t:Null<CType> = declaredFrom(callee.at(owner), seen);
				switch (name) {
					case 'pop' | 'shift' | 'get': heldFrom(t);
					case 'toArray' if (t != null): CTPath(['Array'], [heldFrom(t)]);
					case _: t;
				}
			case _: given(declared(callee));
		}
	}

	/** @return The same for what a variable begins with. */
	function begunFrom(by:Spot, seen:Null<Array<Expr>>):Null<CType> {
		return switch (by.e.e) {
			case EVar(_, _, init, _, _, _, _) if (init != null && seen?.contains(init) != true): declaredFrom(by.at(init), (seen ?? []).concat([init]));
			case _: null;
		}
	}

	/** @return The same for what a loop takes from something, or for the key of that. */
	function steppedFrom(over:Spot, isKey:Bool, seen:Null<Array<Expr>>):Null<CType> {
		var t:Null<CType> = declaredFrom(over, seen);
		if (isKey)
			return t == null ? null : step(t, true);

		var walked:Null<CType> = Interp.elementType(solid(t)) == null ? of(over) : null;
		return walked == null || Interp.elementType(solid(walked)) != null ? heldFrom(t) : walkedAs(ownNamed(walked), false) ?? t;
	}

	/** @return The same for an argument of a function, as what the function is handed to declares that it gives there. */
	function handedFrom(fn:Spot, arg:Argument):Null<CType> {
		return switch [fn.e.e, solid(writtenWhereGiven(passedAt(fn) ?? fn))] {
			case [EFunction(args, _, _, _, _), t = CTFun(_, _)]: Interp.takenAt(t, args.indexOf(arg));
			case _: null;
		}
	}

	/** @return What something is given or assigned to, as it is declared there with its type parameters by their names, or null when nothing tells it. */
	function writtenWhereGiven(at:Spot):Null<CType> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): writtenWhereGiven(by);
			case ECall(callee, args) if (callee != at.e): argumentThere(by.at(callee), args.indexOf(at.e));
			case ENew(path, args): Interp.takenAt(maker(reader.typeNamed(path)), args.indexOf(at.e));
			case EBinop('=', target, v) if (v == at.e): declared(by.at(target));
			case _: null;
		}
	}

	/** @return The same for what is in a list or a map of a type, or that type where it does not tell it. */
	static function heldFrom(t:Null<CType>):Null<CType> {
		return Interp.elementType(solid(t)) ?? t;
	}

	/** @return The same for a part of a structure. */
	function partFrom(t:Null<CType>, name:String):Null<CType> {
		return switch (solid(t)) {
			case CTAnon(fields): Lambda.find(fields, field -> field.name == name)?.t;
			case one: declaredOn(one, name);
		}
	}

	/** @return Whether a member is a property of a script that a function sets: what an assignment to it gives is the answer of that. */
	function isSetByFunction(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isSetByFunction(at.at(e));
			case EField(owner, name, _):
				var type:Dynamic = switch (solid(of(at.at(owner)))) {
					case CTPath(path, _): reader.typeNamed(path.join('.'));
					case _: null;
				}
				var by:Null<ScriptedClass> = type is ScriptedClass ? TypeParams.home(cast type, name) : null;
				by != null && Lambda.exists(by.decl.fields, field -> field.name == name && field.kind.match(KVar({set: 'set'})));
			case _: false;
		}
	}

	/** @return Whether something that is called is a function held as the value of a variable. */
	static function isHeld(callee:Spot):Bool {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): isHeld(callee.at(e));
			case EIdent(name): callee.declaration(name)?.match(DVariable(_) | DArgument(_, _)) == true;
			case _: false;
		}
	}

	/**
	 * @param at The place of a member of something, or of a function.
	 * @return Its type as it is written where it is declared, with the type parameters there by their names, or null when
	 *         nothing tells it. One that a `using` brings takes its value first.
	 */
	function declared(at:Spot):Null<CType> {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): declared(at.at(e));
			case EIdent(name) if (at.declaration(name) == null && isMember(name)): inside(around, name);
			case EField(owner, name, _):
				var by:Null<ScriptedClass> = holder(at, owner);
				var type:Dynamic = by == null ? typeBy(at, owner) : null;
				if (by != null)
					inside(by, name);
				else if (type is Class)
					declaredBy(TypeProxy.getClassName(type), name, true);
				else if (type != null)
					ofType(type, name);
				else {
					var on:Null<CType> = of(at.at(owner));
					declaredOn(solid(on), name) ?? declaredBeside(on, name);
				}
			case _: of(at);
		}
	}

	/** @return The same for a member of a value of a type. */
	function declaredOn(t:Null<CType>, name:String):Null<CType> {
		return switch (t) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				if (type is ScriptedTypedef)
					Lambda.find((cast type : ScriptedTypedef).structFieldTypes ?? [], field -> field.name == name)?.t;
				else
					memberGiven(path.join('.'), name, ownOf(path.join('.')) ?? []);
			case _: null;
		}
	}

	/** @return The same for a function that a `using` brings for one. */
	function declaredBeside(t:Null<CType>, name:String):Null<CType> {
		var on:Null<CType> = bounded(t);
		var by:Dynamic = on == null ? null : bringing(on, name);
		return by == null ? null : by is Class ? declaredBy(TypeProxy.getClassName(by), name, true) : ofType(by, name);
	}

	/**
	 * @param callee The place of a function that is called.
	 * @param place One of its arguments.
	 * @return What it takes there as it is declared, with its type parameters by their names, or null when nothing tells it, and
	 *         for a function that Haxe writes out where it is called, which takes what its type parameters stand for.
	 */
	function argumentThere(callee:Spot, place:Int):Null<CType> {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): argumentThere(callee.at(e), place);
			case EIdent(name): callee.declaration(name) != null || isWrittenOut(around, name) ? null : argumentOf(declared(callee), place);
			case EField(owner, name, _):
				var by:Null<ScriptedClass> = holder(callee, owner);
				if (by != null)
					return isWrittenOut(by, name) ? null : argumentOf(inside(by, name), place);
				if (typeBy(callee, owner) != null)
					return argumentOf(declared(callee), place);

				var on:Null<CType> = of(callee.at(owner));
				var t:Null<CType> = declaredOn(solid(on), name);
				if (t != null)
					return isWrittenOut(abstractOf(on)?.impl, name) ? null : argumentOf(t, place);
				var type:Dynamic = on == null ? null : bringing(on, name);
				type is ScriptedClass && isWrittenOut(cast type, name) ? null : argumentOf(declaredBeside(on, name), place + 1);
			case _: null;
		}
	}

	/** @return What a function of a type takes in a place, with the mark of one that may be left out, or of all that are left. */
	static function argumentOf(t:Null<CType>, place:Int):Null<CType> {
		var left:Int = leftAt(t);
		return switch (solid(t)) {
			case CTFun(_, _) if (left != -1 && place >= left): CTPath(['haxe', 'Rest'], [Interp.takenAt(t, place)]);
			case CTFun(takes, _) if (place >= 0 && place < takes.length && isLeftOut(takes[place])): CTOpt(Interp.takenAt(t, place));
			case CTFun(_, _) if (place >= 0): Interp.takenAt(t, place);
			case _: null;
		}
	}

	/**
	 * @param callee The place of a function that is called.
	 * @param place One of its arguments.
	 * @return Whether null stays null in that, as it is declared with nothing but a type parameter.
	 */
	function isTakenLoosely(callee:Spot, place:Int):Bool {
		return switch (argumentThere(callee, place)) {
			case CTPath(['haxe', 'Rest'], [t]) | t: TypeParams.isName(t);
		}
	}

	/**
	 * @param at The place of a part of a structure as it is written.
	 * @return Whether null stays null there: the structure is given to a function that declares that part with nothing but a
	 *         type parameter. What comes out of `Dynamic` is made what that stands for.
	 */
	public function isPartBare(at:Spot):Bool {
		if (at.isWhole || isTakingOn(at.e) || isAnything(solid(of(at))))
			return false;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EObject(fields): isPartTakenLoosely(by, Lambda.find(fields, field -> field.e == at.e).name);
			case _: false;
		}
	}

	/** @return Whether a structure is given to a function that declares a part of it with nothing but a type parameter. */
	function isPartTakenLoosely(at:Spot, name:String):Bool {
		if (at.isWhole)
			return false;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): isPartTakenLoosely(by, name);
			case ECall(callee, args) if (callee != at.e): TypeParams.isName(declaredOn(solid(argumentThere(by.at(callee), args.indexOf(at.e))), name));
			case _: false;
		}
	}

	/**
	 * @param at The place of something that is given or assigned.
	 * @return Whether it stays what it is there where it comes out of `Dynamic`: a constructor, a field, an argument that may be
	 *         left out and one whose type parameter is constrained have no more than that type parameter to go by. Nor has a method
	 *         with one of its object that stands for what may be null.
	 */
	public function isLeftThere(at:Spot):Bool {
		if (at.isWhole || isTakingOn(at.e))
			return false;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): isLeftThere(by);
			case ENew(path, args): TypeParams.isName(argumentOf(maker(reader.typeNamed(path)), args.indexOf(at.e)));
			case EBinop('=', target = {e: EField(_, _, _)}, v) if (v == at.e): TypeParams.isName(declared(by.at(target)));
			case ECall(callee, args) if (callee != at.e):
				switch (argumentThere(by.at(callee), args.indexOf(at.e))) {
					case CTOpt(t): TypeParams.isName(t);
					case CTPath(['Dynamic'], [CTNamed(param, CTPath(['Dynamic'], _))]): isOfObject(by.at(callee), param) && isNullable(wanted(at));
					case t: TypeParams.isName(t);
				}
			case _: false;
		}
	}

	/** @return Whether a type parameter is one of the object whose method is called, and not one of the method itself. Haxe writes those of a `Map` and a stack out. */
	function isOfObject(callee:Spot, param:String):Bool {
		return switch (callee.e.e) {
			case EParent(e) | EMeta(_, _, e): isOfObject(callee.at(e), param);
			case EIdent(name): around != null && !around.ownParams(name).contains(param);
			case EField(owner, name, _):
				var by:Null<ScriptedClass> = holder(callee, owner);
				by != null ? !by.ownParams(name).contains(param) : typeBy(callee, owner) == null && switch (solid(of(callee.at(owner)))) {
					case CTPath(['Map'] | ['haxe', 'ds', 'Map' | 'GenericStack'], _): false;
					case CTPath(path, _): declaredOn(CTPath(path, null), name) != null;
					case _: false;
				}
			case _: false;
		}
	}

	/** @return The abstract of a script that a type names, or null. */
	function abstractOf(t:Null<CType>):Null<ScriptedAbstract> {
		var type:Dynamic = switch (solid(t)) {
			case CTPath(path, _): reader.typeNamed(path.join('.'));
			case _: null;
		};
		return type is ScriptedAbstract ? cast type : null;
	}

	/** @return Whether a method is `inline`, which Haxe writes out where it is called. */
	static function isWrittenOut(type:Null<ScriptedClass>, name:String):Bool {
		var by:Null<ScriptedClass> = type == null ? null : TypeParams.home(type, name);
		return by != null && Lambda.exists(by.decl.fields, field -> field.name == name && field.access.contains(AInline));
	}

	/**
	 * @param target The place of an element that something is assigned to.
	 * @return What null becomes that the assignment gives, in the same way.
	 */
	public function firmBack(target:Spot):Null<CType> {
		var t:Null<CType> = isMixed(target) || isNulled(target, 0) ? null : assigned(target);
		return t == null || reader.emptyOf(t) == null ? null : t;
	}

	/** @return The place of what a value is put into with an index or with a method, or null. */
	static function among(at:Spot):Null<Spot> {
		if (at.isWhole)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EParent(_) | EMeta(_, _, _): among(by);
			case EBinop('=', target = {e: EArray(owner, _)}, _) if (target != at.e): by.at(target).at(owner);
			case ECall(callee = {e: EField(owner, _, _)}, _) if (callee != at.e): by.at(callee).at(owner);
			case _: null;
		}
	}

	/** @return Whether something is a variable or an argument of a function, or with `isGiven` a block that ends with one or a `??`. */
	static function isVariable(at:Spot, isGiven:Bool):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isVariable(at.at(e), isGiven);
			case EBlock(list) if (isGiven && list.length > 0): isVariable(at.at(list[list.length - 1]), true);
			case EBinop('??', _, _): isGiven;
			case EIdent(name): at.declaration(name) != null;
			case _: false;
		}
	}

	/** @return Whether a member is declared with nothing but a type parameter, so that it holds null whatever is given for that. */
	function isLoosely(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isLoosely(at.at(e));
			case EField(owner, name, _) if (typeBy(at, owner) == null):
				switch (solid(of(at.at(owner)))) {
					case CTPath(path, _):
						var type:Dynamic = reader.typeNamed(path.join('.'));
						type is ScriptedClass && TypeParams.isName(inside(cast type, name));
					case _: false;
				}
			case _: false;
		}
	}

	/** @return The type of what is in something at a depth, when that is one of a number, of a truth value or of an abstract over one. */
	function solidIn(t:Null<CType>, depth:Int):Null<CType> {
		for (_ in 0...depth)
			t = held(t);
		return t == null || reader.emptyOf(t) == null ? null : t;
	}

	/** @return The same for what a function without a written type answers that a `return` belongs to, which the first one in it tells. */
	function firmAnswer(at:Spot):Null<CType> {
		var by:Null<Spot> = at.within();
		var t:Null<CType> = by == null || by.e.e.match(EFunction(_, _, _, _ != null => true, _)) ? null : solidIn(answering(by), 0);
		return t == null || at.isResultNulled(() -> isAnswerCompared(at.root)) ? null : t;
	}

	/** @return Whether a script compares with null what the member answers that a piece of a script is. */
	public function isAnswerCompared(root:Expr):Bool {
		var name:Null<String> = around?.outline().nameOf(root);
		return name != null && reader.environment != null && reader.environment.isCompared(name);
	}

	/** @return Whether a script does what `isNulled` tells with what is at a depth in something that a function answers. */
	function isAnswerHeldNulled(home:Spot, depth:Int):Bool {
		return switch (home.e.e) {
			case EFunction(_, _, _, _ != null => true, _): false;
			case EFunction(_, _, name, _, _) if (!home.isWhole): name != null && isAmong(nulledBy(home, name), given(of(home)), depth);
			case _:
				var name:Null<String> = around?.outline().nameOf(home.root);
				name != null && isMemberNulled(Nulled.key(around, name), given(of(home)), depth);
		}
	}

	/**
	 * @param at What is given something.
	 * @param depth How far within: 0 for itself, 1 for what is in it, and so on.
	 * @return Whether a script gives it the word `null` there, or compares it with that.
	 */
	function isNulled(at:Spot, depth:Int):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isNulled(at.at(e), depth);
			case EArray(owner, _): isNulled(at.at(owner), depth + 1);
			case ECall(callee, _): isNulled(at.at(callee), depth);
			case EIdent(name):
				switch (at.declaration(name)) {
					case DArgument({t: _ != null => true}, _): false;
					case DVariable(by) | DFunction(by) | DArgument(_, by): isAmong(nulledBy(by, name), of(at), depth);
					case DStep(over, isKey): !isKey && isNulled(over, depth + 1);
					case DTaken(_, _) | DCaught(_): false;
					case null: isMemberNulled(keyOf(at), of(at), depth);
				}
			case EField(_, _, _): isMemberNulled(keyOf(at), of(at), depth);
			case _: false;
		}
	}

	/** @return The same for a member of a type, by what `Nulled` knows it by. */
	function isMemberNulled(key:Null<String>, t:Null<CType>, depth:Int):Bool {
		return key != null && reader.environment != null && isAmong(reader.environment.nothings().at(key), t, depth);
	}

	/** @return Whether the type of something is written, there or where what it comes from is declared. */
	public function isWritten(at:Spot):Bool {
		return switch (at.e.e) {
			case ECheckType(_, _) | ECast(_, _ != null => true) | EFunction(_, _, _, _ != null => true, _): true;
			case EVar(_, t, init, _, _, _, _): t != null || init != null && isWritten(at.at(init));
			case ECall(callee = {e: EField(list, 'copy' | 'concat' | 'filter' | 'slice' | 'splice', _)}, _): isWritten(at.at(callee).at(list));
			case EParent(e) | EMeta(_, _, e) | ECall(e, _): isWritten(at.at(e));
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by) | DFunction(by): isWritten(by);
					case DArgument({t: t}, _): t != null;
					case DStep(_, _) | DTaken(_, _) | DCaught(_): false;
					case null: isMemberTyped(at);
				}
			case EField(_, _, _): isMemberTyped(at);
			case _: false;
		}
	}

	function isMemberTyped(at:Spot):Bool {
		var key:Null<String> = reader.environment == null ? null : keyOf(at);
		return key != null && reader.environment.nothings().isTyped(key);
	}

	/**
	 * @param at The place of a function that is called.
	 * @return Its type, where one is written where it is held: what it is given becomes what that says, also when the function itself does not say
	 *         what it takes. Null elsewhere.
	 */
	public function heldAs(at:Spot):Null<CType> {
		return isHeldAs(at) ? Ways.opened(of(at), reader) : null;
	}

	/**
	 * @param fn The place of a function that is written where nothing says what it takes.
	 * @return What it takes, where the script hands it on by its name to something that says that: to Haxe it is a function with such
	 *         arguments then, whoever calls it. Null for one that the script only calls.
	 */
	public function passedOn(fn:Spot):Null<Array<Null<CType>>> {
		return isMixed(fn) || passedAt(fn) == null ? null : switch (fn.e.e) {
			case EFunction(args, _, _, _, _): [for (arg in args) known(argument(arg, fn))];
			case _: null;
		}
	}

	/** @return Where a function is handed on by its name to something that says what such a one takes, or null. */
	function passedAt(fn:Spot):Null<Spot> {
		if (fn.isWhole)
			return null;

		var by:Spot = fn.out(1);
		while (!by.isWhole && by.e.e.match(EParent(_) | EMeta(_, _, _)))
			by = by.out(1);

		var name:Null<String> = switch [fn.e.e, by.e.e] {
			case [EFunction(_, _, own, _, _), _] if (own != null):
				by = fn;
				own;
			case [_, EVar(own, null, _, _, _, _, _)]: own;
			case _: null;
		}
		if (name == null || by.isWhole)
			return null;

		var found:Null<Spot> = null;
		by.out(1).named(name, use -> switch (use.declaration(name)) {
			case DVariable(at) | DFunction(at) if (at.e == by.e && solid(wanted(use)).match(CTFun(_, _))):
				found = use;
				true;
			case _: false;
		});
		return found;
	}

	/** @return Whether that is so: a type is written somewhere between there and the function itself. */
	function isHeldAs(at:Spot):Bool {
		if (traced.contains(at.e))
			return false;

		traced.push(at.e);
		var isHeld:Bool = switch (at.e.e) {
			case ECheckType(_, _): true;
			case EVar(_, t, init, _, _, _, _): t != null || init != null && isHeldAs(at.at(init));
			case EParent(e) | EMeta(_, _, e): isHeldAs(at.at(e));
			case EArray(owner, _): isWritten(at.at(owner)) || isPartHeldAs(at.at(owner), null);
			case ECall(callee = {e: EField(f, 'bind', _)}, _) if (solid(of(at.at(callee).at(f))).match(CTFun(_, _))): isHeldAs(at.at(callee).at(f));
			case ECall(_, _): isWritten(at) || isAnyHeldAs(standsFor(at));
			case EFunction(_, _, _, _, _): TypeParams.any && switch (of(at)) {
				case CTFun(takes, _): TypeParams.mentionsAny(takes);
				case _: false;
			}
			case EIdent(name):
				switch (at.declaration(name)) {
					case DVariable(by) | DFunction(by): isHeldAs(by);
					case DArgument({t: t}, by): t != null || wanted(by) != null;
					case DStep(over, isKey): !isKey && (isWritten(over) || isPartHeldAs(over, null));
					case null: isFieldTyped(at, name) || isMember(name) && isHeldAs(root(name));
					case _: false;
				}
			case EField(_, name, _) if (isMember(name) && isOwn(at)): isFieldTyped(at, name) || isHeldAs(root(name));
			case EField(owner, name, _): isFieldTyped(at, name) || isWritten(at.at(owner)) && Ways.opened(of(at.at(owner)), reader).match(CTAnon(_) | CTIntersect(_))
				|| isPartHeldAs(at.at(owner), name) || TypeParams.any && isBroughtOpen(at, owner, name);
			case _: isAnyHeldAs(standsFor(at));
		}
		traced.pop();
		return isHeld;
	}

	/** @return Whether a `using` brings a function there that has type parameters, which what it is brought for tells. */
	function isBroughtOpen(at:Spot, owner:Expr, name:String):Bool {
		if (holder(at, owner) != null || typeBy(at, owner) != null)
			return false;

		var on:Null<CType> = of(at.at(owner));
		return declaredOn(solid(on), name) == null && TypeParams.mentions(declaredBeside(on, name));
	}

	/** What `isHeldAs` is at, from the outermost on. */
	var traced:Array<Expr> = [];

	function isAnyHeldAs(all:Null<Array<Spot>>):Bool {
		return all != null && Lambda.exists(all, isHeldAs);
	}

	/**
	 * @param at The place of a list, a map or a structure.
	 * @param name The field that is asked for, or null for an element.
	 * @return Whether that is made with a function in it that is held where a type is written.
	 */
	function isPartHeldAs(at:Spot, name:Null<String>):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isPartHeldAs(at.at(e), name);
			case EVar(_, null, init, _, _, _, _) if (init != null): isPartHeldAs(at.at(init), name);
			case EIdent(id):
				switch (at.declaration(id)) {
					case DVariable(by): isPartHeldAs(by, name);
					case null if (isMember(id)): isPartHeldAs(root(id), name);
					case _: false;
				}
			case EField(_, id, _) if (isMember(id) && isOwn(at)): isPartHeldAs(root(id), name);
			case EArrayDecl(list) if (name == null): Lambda.exists(list, one -> switch (one.e) {
				case EBinop('=>', _, v): isHeldAs(at.at(one).at(v));
				case _: isHeldAs(at.at(one));
			});
			case EObject(fields) if (name != null): Lambda.exists(fields, one -> one.name == name && isHeldAs(at.at(one.e)));
			case _: false;
		}
	}

	/** @return Whether a member is a field that is declared with a type, and no method. */
	function isFieldTyped(at:Spot, name:String):Bool {
		var key:Null<String> = isMemberTyped(at) ? keyOf(at) : null;
		var type:Dynamic = key == null ? null : reader.typeNamed(key.substr(0, key.length - name.length - 1));
		return type is ScriptedClass && (cast type : ScriptedClass).methodType(name) == null;
	}

	/** @return Whether a depth within something of a type is among the levels that `Spot.nulled` found. */
	function isAmong(levels:Int, t:Null<CType>, depth:Int):Bool {
		for (_ in 0...depth) {
			levels = Spot.inside(levels, solid(t).match(CTPath(_[_.length - 1] => 'Map', _)));
			t = held(t);
		}
		return Spot.isNulled(levels);
	}

	/**
	 * @param by The place of a variable that is declared inside of a function, or of the function that has it as its name or
	 *           as an argument.
	 * @param name What it is called.
	 * @return At which levels a script gives it the word `null` or compares it with that, as bits, see `Spot.nulled`. That is
	 *         none where its type is written.
	 */
	public function nulledBy(by:Spot, name:String):Int {
		return by.e.e.match(EVar(_, _, _, _, _, _, _)) && isWritten(by) ? 0 : putInto(by, name);
	}

	/** @return The same whether its type is written or not. */
	public function putInto(by:Spot, name:String):Int {
		if (empties.exists(by.e) && empties.get(by.e).exists(name))
			return empties.get(by.e).get(name);

		var levels:Int = 0;
		(by.isWhole ? by : by.out(1)).named(name, function(use:Spot):Bool {
			switch (use.declaration(name)) {
				case DVariable({e: _ == by.e => true}) | DFunction({e: _ == by.e => true}) | DArgument(_, {e: _ == by.e => true}):
					levels |= use.nulled(() -> isAnswerCompared(use.root));
				case _:
			}
			return false;
		});

		if (!empties.exists(by.e))
			empties.set(by.e, []);
		empties.get(by.e).set(name, levels);
		return levels;
	}

	/** @return Whether a function compares an argument without a type with null, in whatever order, or gives it that word. */
	public function isArgumentAsked(fn:Spot, name:String):Bool {
		return Spot.isNulled(nulledBy(fn, name)) || fn.named(name, use -> switch (use.declaration(name)) {
			case DArgument(_, by) if (by.e == fn.e): use.isAsked(() -> isAnswerCompared(use.root));
			case _: false;
		});
	}

	/** What `putInto` found out so far. */
	var empties:ObjectMap<Expr, Map<String, Int>> = new ObjectMap();

	/**
	 * @param at The place of a name that is declared in no function, or of a member of something.
	 * @return What `Nulled` knows the member by that is, or null for one of the host.
	 */
	public function keyOf(at:Spot):Null<String> {
		switch (at.e.e) {
			case EIdent(name):
				if (isMember(name))
					return Nulled.key(around, name);
				return switch (reader.imported(name)) {
					case RProperty(holder, f): ofMember(holder, f);
					case _: null;
				}

			case EField(owner, name, _) if (isSelf(owner)):
				return Nulled.key(around, name);

			case EField(owner, name, _):
				var type:Dynamic = typeBy(at, owner);
				if (type != null)
					return ofMember(type, name);
				return switch (solid(of(at.at(owner)))) {
					case null | CTPath(['Dynamic' | 'Any'], _): Nulled.ANY + name;
					case CTAnon(_): Nulled.STRUCTURE + name;
					case CTPath(path, _):
						type = reader.typeNamed(path.join('.'));
						type is ScriptedTypedef || type is ScriptedInterface ? Nulled.ANY + name : ofMember(type, name);
					case _: null;
				}

			case _:
				return null;
		}
	}

	static function ofMember(type:Dynamic, name:String):Null<String> {
		if (type is ScriptedAbstract)
			type = (cast type : ScriptedAbstract).impl;
		return type is ScriptedClass ? Nulled.key(cast type, name) : null;
	}

	/** @return Whether an expression is `super`. */
	static function isAbove(e:Expr):Bool {
		return e.e.match(EIdent('super'));
	}

	/** @return The class of a script that the class around extends, or null when it extends none. */
	function above():Null<ScriptedClass> {
		var by:Dynamic = around?.extending;
		return by is ScriptedClass ? cast by : null;
	}

	/** @return Whether a name is one of a member of the class around, or of one that extends. */
	function isMember(name:String):Bool {
		return around != null && (around.declares(name) || around.hasMember(name));
	}

	/** @return The type of a member of the class around. */
	function member(name:String):Null<CType> {
		return fromHere(around, name) ?? inherited(name);
	}

	/** @return The type of a member of the class around or of one that extends, with what is given for the type parameters of that. */
	function fromHere(type:Null<ScriptedClass>, name:String):Null<CType> {
		var t:Null<CType> = inside(type, name);
		return TypeParams.mentions(t) ? TypeParams.seen(t, TypeParams.home(type, name), around, null) : t;
	}

	/** @return The type of a member that the class around has from a class of the host. */
	function inherited(name:String):Null<CType> {
		return read(reading(() -> reader.inheritedType(name)));
	}

	/** @return The type that is written for a variable of the class around, or null when none is. */
	function written(name:String):Null<CType> {
		var by:Null<ScriptedClass> = around == null ? null : TypeParams.home(around, name);
		var t:Null<CType> = by == null ? null : by.variableType(name);
		return t == null ? null : by.interp.absolute(t);
	}

	/** @return The type of a member of a class of a script, or of one that extends. */
	function inside(type:Null<ScriptedClass>, name:String):Null<CType> {
		var by:Null<ScriptedClass> = type == null ? null : TypeParams.home(type, name);
		if (by == null || !by.declares(name))
			return null;

		var there:Origin = within(by);
		for (field in by.decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KVar({type: t}): t == null ? there.variable(there.root(name)) : by.interp.absolute(t);
					case KFunction({args: args, expr: null, ret: ret}): Externs.ofFunction(args, ret);
					case KFunction(_): there.of(there.root(name));
				}
		return null;
	}

	/** @return The type of a member of an abstract as a value of that has it: its functions take that first where they are written. */
	function ofValue(type:ScriptedAbstract, name:String):Null<CType> {
		var t:Null<CType> = inside(type.impl, name);
		return switch (t) {
			case CTFun(takes, gives) if (type.impl.receivers?.exists(name) == true): CTFun(takes.slice(1), gives);
			case _: t;
		}
	}

	/** @return The type of a static of a class or of an abstract, of a constructor of an enum, or of a constant. */
	function ofType(type:Dynamic, name:String):Null<CType> {
		if (name == 'new' && !(type is ScriptedAbstract))
			return factory(type);
		if (type is ScriptedAbstract)
			return reader.isReady(cast type) ? inside((cast type : ScriptedAbstract).impl, name) : null;
		if (type is ScriptedClass)
			return inside(cast type, name);
		return type is Class ? hosted(TypeProxy.getClassName(type), name, true) : constructed(type, name);
	}

	/** @return The type of a member of a type of the host or of the library. */
	static function hosted(path:String, name:String, isStatic:Bool):Null<CType> {
		return known(declaredBy(path, name, isStatic));
	}

	/** @return The same as it is written there, which may be no more than a type parameter. */
	static function declaredBy(path:String, name:String, isStatic:Bool):Null<CType> {
		var t:Null<CType> = Members.member(path, name, isStatic);
		if (t == null)
			for (field in Externs.find(path)?.fields ?? [])
				if (field.name == name && field.access.contains(AStatic) == isStatic)
					t = Externs.typeOf(field);
		return t;
	}

	/** @return The type an expression names, or null when it names none. */
	function typeBy(at:Spot, e:Expr):Dynamic {
		var path:Null<String> = ScriptedClass.dotted(e);
		if (path == null)
			return null;

		var first:String = path.split('.')[0];
		var isType:Bool = path.substr(path.lastIndexOf('.') + 1).isTypeIdentifier();
		if (!isType || first == 'this' || first == 'super' || at.declaration(first) != null || isMember(first) || reader.imported(first) != null)
			return null;
		return reader.typeNamed(path);
	}

	/** @return The type of a member of something. */
	function field(at:Spot, owner:Expr, name:String):Null<CType> {
		if (isSelf(owner))
			return isAbove(owner) ? fromHere(above(), name) ?? inherited(name) : member(name) ?? (isMember(name) ? null : broughtFor(self(), name));

		var type:Dynamic = typeBy(at, owner);
		if (type != null)
			return ofType(type, name);

		var on:Null<CType> = of(at.at(owner));
		return switch (solid(on)) {
			case CTFun(takes, gives) if (name == 'bind'): binding(at, takes, gives);
			case _ if (name == 'match' && isMatching(on)): CTFun([ANY], TRUTH);
			case _: memberOf(on, name) ?? broughtFor(on, name);
		}
	}

	/** @return Whether `match` holds a value of a type against a pattern. It does for an enum, and for an abstract that hands on what it has not itself. */
	function isMatching(t:Null<CType>):Bool {
		return switch (solid(t)) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				type is ScriptedAbstract ? !(cast type : ScriptedAbstract).impl.declares('match') && (cast type : ScriptedAbstract).forwards('match') && isMatching((cast type : ScriptedAbstract).underlying)
					: type is ScriptedEnum || TypeTools.isEnumType(type);
			case _: false;
		}
	}

	/**
	 * @param at Where `bind` of a function is called.
	 * @param takes What the function takes.
	 * @param gives What it answers.
	 * @return The type `bind` has there, which gives a function of what is not bound, or null where it is not called.
	 */
	function binding(at:Spot, takes:Array<CType>, gives:CType):Null<CType> {
		var args:Null<Array<Expr>> = at.isWhole ? null : switch (at.out(1).e.e) {
			case ECall(callee, args) if (callee == at.e): args;
			case _: null;
		}
		return args == null ? null : CTFun(takes.slice(0, args.length), CTFun([
			for (i => one in takes)
				if (i < args.length ? args[i].e.match(EIdent('_')) : !one.match(CTOpt(_) | CTNamed(_, CTOpt(_))))
					one
		], gives));
	}

	/**
	 * @param t The type of a value.
	 * @param name A name.
	 * @return Whether it is known that such a value has no member of that name itself.
	 */
	public function isWithout(t:Null<CType>, name:String):Bool {
		var on:Null<CType> = solid(t);
		return switch (on) {
			case CTAnon(_) | CTIntersect(_) | CTFun(_, _): !isMemberOf(on, name);
			case CTPath(['Dynamic'], _): isAnything(on) && takingAnything(name) != null;
			case CTPath(path, _): (reader.typeNamed(path.join('.')) != null || Externs.find(path.join('.')) != null) && !isMemberOf(on, name);
			case _: false;
		}
	}

	/** @return Whether a value of a type has a member of a name itself, also one whose type nothing tells. */
	function isMemberOf(t:Null<CType>, name:String):Bool {
		switch (t) {
			case CTAnon(fields):
				return Lambda.exists(fields, field -> field.name == name);
			case CTIntersect(types):
				return Lambda.exists(types, one -> isMemberOf(solid(one), name));
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				if (type is ScriptedClass)
					return (cast type : ScriptedClass).hasMember(name);
				if (type is ScriptedAbstract)
					return (cast type : ScriptedAbstract).impl.declares(name)
						|| (cast type : ScriptedAbstract).forwards(name) && isMemberOf(solid((cast type : ScriptedAbstract).underlying), name);
				if (type is ScriptedInterface || type is ScriptedTypedef)
					return reader.fieldType(t, name) != null;
				return Lambda.exists(Externs.find(path.join('.'))?.fields ?? [], field -> field.name == name)
					|| type is Class && TypeProxy.getInstanceFields(type).contains(name);
			case _:
				return false;
		}
	}

	/**
	 * Finds what a `using` brings the way Haxe does: what the declaration of a type brings along with `@:using` comes first, then
	 * what the module names, the last one first. Of these it is the first whose function takes such a value. Where an abstract
	 * hands the name on, what it is underneath is asked after it.
	 *
	 * @param t The type of a value, or null for a list or a map of which nothing else is known.
	 * @param name The name of a function.
	 * @param member The member of the class it is called in, if any.
	 * @return The type that has it as a static, or null when none does or nothing tells which one it is.
	 */
	public function bringing(t:Null<CType>, name:String, ?member:String):Dynamic {
		var found:Dynamic = null;
		var on:Array<Null<CType>> = handingOn(t, name);
		var lists:Array<{t:Null<CType>, types:Null<Array<Dynamic>>}> = [for (one in on) {t: one, types: broughtAlong(one)}];
		for (one in on) {
			lists.push({t: one, types: reader.usings});
			lists.push({t: one, types: reader.outer?.usings});
		}

		var isOffered:Bool = Lambda.exists(lists, list -> list.types != null && Lambda.exists(list.types, type -> isOffering(type, name, member)));
		for (list in lists) {
			if (list.types == null)
				continue;
			for (type in list.types) {
				if (type == found || !(isOffered ? isOffering(type, name, member) : isExtending(type, name)))
					continue;

				var takes:Null<CType> = Interp.takenAt(ofType(type, name), 0);
				if (list.t != null && takes != null && !isBroughtFor(list.t, takes))
					continue;
				if (found != null)
					return null;
				if (list.t != null && takes != null)
					return type;
				found = type;
			}
		}
		return found;
	}

	/** @return Whether a function that takes such a type first is brought for values of a type. */
	function isBroughtFor(t:CType, takes:CType):Bool {
		var isWalked:Bool = solid(takes).match(CTPath(['Iterable'], _));
		return (isWalked ? stepIn(solid(t), null) != null || held(t) != null || walkedAs(solid(t), false) != null : isTaken(t, takes)) && keepsTo(t, takes);
	}

	/**
	 * @param t The type of a value.
	 * @param name A name.
	 * @return The type, and behind it what such a value is underneath as long as that is an abstract which hands the name on.
	 */
	function handingOn(t:Null<CType>, name:String):Array<Null<CType>> {
		var types:Array<Null<CType>> = [t];
		var seen:Array<ScriptedAbstract> = [];
		var by:Null<ScriptedAbstract> = t == null ? null : reader.abstractNamed(t);

		while (by != null && by.forwards(name) && !seen.contains(by)) {
			var under:Null<CType> = by.beneath(givenBeside(types[types.length - 1]));
			if (under == null)
				break;
			seen.push(by);
			types.push(under);
			by = reader.abstractNamed(under);
		}

		return types;
	}

	/**
	 * Finds what a `using` brings for null, which says nothing itself of what its declaration brings along.
	 *
	 * @param t The type null is written as.
	 * @param name The name of a function.
	 * @param member The member of the class it is called in, if any.
	 * @return The type that has it as a static. An empty list when a value of that type has a member of that name itself, or null
	 *         when nothing tells.
	 */
	public function forNull(t:CType, name:String, ?member:String):Null<Array<Dynamic>> {
		if (isUntyped(t))
			return null;
		if (isMemberOf(solid(t), name))
			return [];

		var by:Dynamic = bringing(t, name, member);
		return by == null ? null : [by];
	}

	/**
	 * @param name The name of a function.
	 * @return The type whose function of that name a `using` brings for anything, or null for none. Haxe asks that before a value
	 *         which is declared `Dynamic`.
	 */
	public function takingAnything(name:String):Dynamic {
		for (types in [reader.usings, reader.outer?.usings])
			if (types != null)
				for (type in types)
					if (isOffering(type, name) && isAnything(solid(Interp.takenAt(ofType(type, name), 0))))
						return type;
		return null;
	}

	/** @return Whether a type is `Dynamic` or `Any` as it is written. */
	public static function isUntyped(t:Null<CType>):Bool {
		var on:Null<CType> = solid(t);
		return isAnything(on) || on.match(CTPath(['Any'], _));
	}

	/** @return Whether a `using` brings a function of a type here, which may be for it to keep to itself. */
	function isOffering(type:Dynamic, name:String, ?member:String):Bool {
		return isExtending(type, name) && (!(type is ScriptedClass) || (cast type : ScriptedClass).offers(name, around, member));
	}

	/** @return The types that the declaration of a type brings along for its values, or null for none. */
	function broughtAlong(t:Null<CType>):Null<Array<Dynamic>> {
		var type:Dynamic = switch (solid(t)) {
			case CTPath(path, _): reader.typeNamed(path.join('.'));
			case _: null;
		}
		if (type is ScriptedAbstract)
			return (cast type : ScriptedAbstract).impl.extensions(reader.environment);
		if (type is ScriptedClass)
			return (cast type : ScriptedClass).extensions(reader.environment);
		if (type is ScriptedInterface)
			return (cast type : ScriptedInterface).extensions(reader.environment);
		if (type is ScriptedEnum)
			return (cast type : ScriptedEnum).extensions(reader.environment);
		if (!(type is ScriptedTypedef))
			return null;

		var alias:ScriptedTypedef = cast type;
		var own:Null<Array<Dynamic>> = alias.extensions(reader.environment);
		var further:Null<Array<Dynamic>> = alias.stands == null ? null : new Origin(alias.checker, null).broughtAlong(alias.stands);
		return own == null || further == null ? own ?? further : own.concat(further);
	}

	/** @return Whether a type has a static of a name that can be called on a value which a `using` brings it for. */
	static function isExtending(type:Dynamic, name:String):Bool {
		if (type is ScriptedClass)
			return (cast type : ScriptedClass).declares(name) && (cast type : ScriptedClass).receivers?.exists(name) != true;
		return type is Class && TypeProxy.getClassFields(type).contains(name);
	}

	/** @return The type of the function a `using` brings by a name for a value of a type, without the value it takes first, or null when there is none or nothing tells which. */
	function broughtFor(t:Null<CType>, name:String):Null<CType> {
		var on:Null<CType> = bounded(t);
		if (on == null || on.match(CTPath(['Dynamic'], _)) || isMemberOf(on, name))
			return null;

		var by:Dynamic = bringing(on, name);
		return switch (by == null ? null : ofType(by, name)) {
			case CTFun(takes, gives) if (takes.length > 0):
				var names:Array<String> = [];
				TypeParams.name(takes[0], names);
				var given:Array<Null<CType>> = [for (_ in names) null];
				learn(takes[0], on, names, given, true);
				TypeParams.filled(CTFun(takes.slice(1), gives), names, [for (one in given) one == null || one.match(CTPath(['Dynamic'], [CTNamed(UNKNOWN, _)])) ? null : one]);
			case _: null;
		}
	}

	/** @return The type of a member of a value of a type. */
	function memberOf(t:Null<CType>, name:String):Null<CType> {
		switch (bounded(t)) {
			case null:
				return null;
			case one = CTPath(['Dynamic'], _):
				return isVery(one, UNBOUND) ? UNBOUND : ANY;
			case CTPath(['Array' | 'String'] | ['haxe', 'ds', 'Vector'], _) if (name == 'length'):
				return WHOLE;
			case one:
				var found:Null<CType> = read(reading(() -> reader.fieldType(one, name)));
				if (found != null && !isLoose(found))
					return found;
				switch (one) {
					case CTPath(path, params):
						var type:Dynamic = reader.typeNamed(path.join('.'));
						if (type is ScriptedClass || type is ScriptedInterface)
							return known(memberGiven(path.join('.'), name, params ?? []));
						if (type is ScriptedAbstract && reader.isReady(cast type)) {
							var own:Null<CType> = ofValue(cast type, name);
							if (own != null)
								return TypeParams.mentions(own) ? TypeParams.filled(own, (cast type : ScriptedAbstract).params(), givenBeside(one) ?? []) : own;
						}
						if (path.length == 1) {
							var declared:Null<CType> = hosted(path[0], name, false);
							return found == null || declared != null && !TypeParams.mentions(declared) ? declared : found;
						}
					case _:
				}
				return found;
		}
	}

	/** @return Whether a type is one of a function that does not say all of what it takes and answers. */
	public static function isLoose(t:CType):Bool {
		return switch (t) {
			case CTFun(args, ret): isAny(ret) || Lambda.exists(args, isAny);
			case _: false;
		}
	}

	static function isAny(t:CType):Bool {
		return switch (t) {
			case CTNamed(_, inner) | CTOpt(inner) | CTParent(inner): isAny(inner);
			case CTPath(['Dynamic'], _): true;
			case _: false;
		}
	}

	/** @return Whether a type is `Dynamic` as it is written, and not a type parameter or something that is not known. */
	static function isAnything(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Dynamic'], params): params == null || params.length == 0 || !params[0].match(CTNamed(_, _));
			case _: false;
		}
	}

	/** @return The type of a function. An argument nothing is known of is a type parameter with its name, also in what it answers. */
	function work(at:Spot, args:Array<Argument>, body:Expr, ret:Null<CType>):CType {
		var takes:Array<CType> = [for (arg in args) argument(arg, at) ?? CTPath(['Dynamic'], [CTNamed(arg.name, ANY)])];
		var before:Array<Null<CType>> = [for (arg in args) told.get(arg)];
		var isWhole:Array<Bool> = [for (arg in args) told.exists(arg)];
		var gives:Null<CType> = null;
		if (ret == null) {
			var inside:Origin = new Origin(reader, around, this);
			inside.found = new ObjectMap();
			inside.halves = new ObjectMap();
			inside.halved = [];
			for (i => arg in args)
				told.set(arg, takes[i]);
			gives = inside.answered(at.at(body));
			for (i => arg in args)
				isWhole[i] ? told.set(arg, before[i]) : told.remove(arg);
		} else {
			gives = full(ret);
		}
		return CTFun([
			for (i => arg in args)
				arg.rest == true ? CTPath(['haxe', 'Rest'], [takes[i]]) : arg.opt ? CTOpt(takes[i]) : takes[i]
		], gives ?? LEFT);
	}

	/** @return The type of what a function answers, by its body. */
	function answered(body:Spot):Null<CType> {
		var all:Array<Spot> = returned(body);
		var places:Array<Spot> = all.filter(place -> !isLeaving(place.e));
		return places.length > 0 ? joined(places, true) : (all.length > 0 ? null : CTPath(['Void'], null));
	}

	/** @return The places of what a function answers, by its body, in the order they are written in. */
	static function returned(body:Spot):Array<Spot> {
		var places:Array<Spot> = [];
		function look(at:Spot):Void {
			switch (at.e.e) {
				case EFunction(_, _, _, _, _) | EReturn(null):
				case EReturn(v):
					places.push(at.at(v));
					look(at.at(v));
				case _:
					hxscript.syntax.ExprTools.iter(at.e, part -> look(at.at(part)));
			}
		}
		look(body);
		return places;
	}

	/** @return Whether an expression never has a value, since it leaves what it is in. */
	static function isLeaving(e:Expr):Bool {
		return switch (e.e) {
			case EReturn(_) | EThrow(_) | EBreak | EContinue: true;
			case EParent(inner) | EMeta(_, _, inner): isLeaving(inner);
			case EBlock(parts): parts.length > 0 && isLeaving(parts[parts.length - 1]);
			case EIf(_, a, b) | ETernary(_, a, b): b != null && isLeaving(a) && isLeaving(b);
			case ESwitch(_, cases, other): other != null && isLeaving(other) && !Lambda.exists(cases, one -> !isLeaving(one.expr));
			case ETry(body, _, _, caught, more): isLeaving(body) && isLeaving(caught) && !Lambda.exists(more ?? [], one -> !isLeaving(one.expr));
			case _: false;
		}
	}

	/** @return The type of what a call gives. */
	function answer(at:Spot, callee:Expr, args:Array<Expr>):Null<CType> {
		switch (callee.e) {
			case EField(owner, f, _) if (typeBy(at, owner) == null):
				var on:Null<CType> = solid(of(at.at(callee).at(owner)));
				switch ([on, f]) {
					case [CTPath(['Array'], [_]), 'copy' | 'filter' | 'slice' | 'splice' | 'concat']:
						return on;
					case [CTPath(['Array'], [_]), 'map'] if (args.length > 0):
						var gives:Null<CType> = known(given(of(at.at(args[0]))));
						return gives == null ? null : CTPath(['Array'], [gives]);
					case [CTPath(['Array'], [one]), 'pop' | 'shift']:
						return maybe(one);
					case [CTPath(['Array'], _), 'indexOf' | 'lastIndexOf' | 'push']:
						return WHOLE;
					case _:
				}
			case _:
		}
		var type:Null<CType> = of(at.at(callee));
		return known(besides(at, args, type, given(type), -1));
	}

	/**
	 * @param call The place of a call.
	 * @param args What it is given.
	 * @param type The type of what is called.
	 * @param t A type in that.
	 * @param but The argument that is asked about, or -1.
	 * @param isBefore Whether only the arguments before that one tell something.
	 * @return The type with what the other arguments tell in the place of the type parameters, and behind them what is wanted of the call.
	 *         For a constructor what is known of that before it is given anything comes first.
	 */
	function besides(call:Spot, args:Array<Expr>, type:Null<CType>, t:Null<CType>, but:Int, isBefore:Bool = false):Null<CType> {
		if (t == null || !TypeParams.mentions(t))
			return t;

		var names:Array<String> = [];
		TypeParams.name(t, names);
		names.remove(UNKNOWN);
		if (names.length == 0)
			return t;

		var given:Array<Null<CType>> = [for (_ in names) null];
		var gives:Null<CType> = Origin.given(type);
		if (gives.match(CTPath(_, _)) && makesValue(gives) && isConstructor(call))
			TypeParams.compare(gives, wanted(call, false, true), names, given, false, true);
		var nulled:Null<Array<Int>> = null;
		var own:Array<Int> = [];
		var left:Int = leftAt(type);
		for (i => arg in args) {
			if (isBefore && i >= but)
				break;
			if (i == left && args.length > i + 1 && TypeParams.isName(Interp.takenAt(type, i))) {
				if (given.contains(null))
					learn(Interp.takenAt(type, i), joined([for (j in i...(isBefore ? but : args.length)) if (j != but) call.at(args[j])]), names, given);
				break;
			}
			var takes:Null<CType> = Interp.takenAt(type, i);
			if (takes == null || !TypeParams.mentions(takes))
				continue;
			if (i == but) {
				if (arg.e.match(EObject(_) | EArrayDecl(_)))
					own = toldByItself(takes, call.at(arg), names, given);
				continue;
			}
			if (Spot.isNothing(arg)) {
				var at:Int = switch (takes) {
					case CTPath(['Dynamic'], [CTNamed(name, _)]): names.indexOf(name);
					case _: -1;
				}
				if (at >= 0 && given[at] == null)
					(nulled ??= []).push(at);
				continue;
			}
			TypeParams.compare(takes, writtenIn(arg), names, given, false, true);
			for (i => one in given)
				if (isHollow(one) || own.contains(i))
					given[i] = null;
			if (!given.contains(null))
				break;
			learn(takes, of(call.at(arg)), names, given);
			for (at in own)
				given[at] = null;
		}
		if (gives != null && given.contains(null) && !isBefore)
			learnWanted(gives, call, names, given, but < 0 ? null : args[but], but < 0 ? null : Interp.takenAt(type, but));
		for (at in nulled ?? [])
			given[at] = given[at] == null ? NOTHING : maybe(given[at]);
		return TypeParams.filled(t, names, [for (one in given) unbound(one)]);
	}

	/**
	 * @param takes The type of an argument, which mentions type parameters.
	 * @param at The place of a structure or a list as it is written that is given for it.
	 * @param names The type parameters.
	 * @param given What the arguments before it tell.
	 * @return Which of the type parameters that one tells by itself, so that the arguments behind it do not.
	 */
	function toldByItself(takes:CType, at:Spot, names:Array<String>, given:Array<Null<CType>>):Array<Int> {
		var own:Array<Null<CType>> = given.copy();
		learn(takes, of(at), names, own);
		return [
			for (i => one in own)
				if (given[i] == null && one != null && !isAny(solid(one)) && !isHollow(one)) i
		];
	}

	/**
	 * @param type The type of a function.
	 * @return Which argument takes all that are left, or -1. Haxe puts those into a list first and each becomes what that holds,
	 *         which all of them tell together where it is nothing but a type parameter.
	 */
	static function leftAt(type:Null<CType>):Int {
		return switch (solid(type)) {
			case CTFun(takes, _) if (takes.length > 0 && Interp.isRestType(solid(takes[takes.length - 1]))): takes.length - 1;
			case _: -1;
		}
	}

	/** @return Whether it is a constructor of an enum that is called, and no function that answers a value of one. */
	function isConstructor(call:Spot):Bool {
		return switch (call.e.e) {
			case ECall(callee, _): constructing(call.at(callee)) != null;
			case _: false;
		}
	}

	/**
	 * Lets what is wanted of a call tell type parameters that nothing it is given tells.
	 *
	 * @param gives The type of what the function answers.
	 * @param call The place of the call.
	 * @param names The type parameters.
	 * @param given What is known to be given for them, which is added to.
	 * @param arg The argument that is asked about, which tells them first where its type is known, or null.
	 * @param takes The type of that argument in the function.
	 */
	function learnWanted(gives:CType, call:Spot, names:Array<String>, given:Array<Null<CType>>, arg:Null<Expr>, takes:Null<CType>):Void {
		var told:Array<Null<CType>> = given.copy();
		TypeParams.compare(gives, wanted(call), names, told, false, true);
		var own:Array<Null<CType>> = [for (_ in names) null];
		if (arg != null && takes != null && !unwrapped(arg).e.match(EFunction(_, _, _, _, _)) && Lambda.exists([for (i => one in told) one != null && given[i] == null], isNew -> isNew))
			learn(takes, of(call.at(arg)), names, own);
		for (i => one in told)
			if (given[i] == null && (own[i] == null || isAnything(solid(own[i]))))
				given[i] = one;
	}

	/** @return Whether something is missing in the type of a function, see `writtenIn`. */
	static function isHollow(t:Null<CType>):Bool {
		return switch (t) {
			case CTFun(args, ret): ret == null || isHollow(ret) || Lambda.exists(args, arg -> arg == null || isHollow(arg));
			case null | _: false;
		}
	}

	/** @return The type of a function as far as it is written in it, which Haxe knows before it looks into that. Null for anything else. */
	function writtenIn(e:Expr):Null<CType> {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): writtenIn(inner);
			case EFunction(args, _, _, ret, _) if (ret != null || Lambda.exists(args, arg -> arg.t != null)):
				CTFun([for (arg in args) arg.t == null ? null : full(arg.t)], ret == null ? null : full(ret));
			case _: null;
		}
	}

	/** @return Whether a type is an enum: what is wanted tells a constructor of that first what it takes. */
	function makesValue(t:CType):Bool {
		return switch (t) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				type is ScriptedEnum || TypeTools.isEnumType(type);
			case _: false;
		}
	}

	/** @return The type of what a function of a type answers. */
	static function given(t:Null<CType>):Null<CType> {
		return switch (solid(t)) {
			case CTFun(_, ret): ret;
			case one = CTPath(['Dynamic'], _) if (known(t) != null): isVery(one, UNBOUND) ? UNBOUND : ANY;
			case _: null;
		}
	}

	/**
	 * @param op An operator, named as `AbstractOperator.symbol` does.
	 * @param operands The types of its operands, null for one nothing tells.
	 * @return The type of what the function of an abstract makes that serves it, or null when there is none or nothing tells which.
	 */
	function served(op:String, operands:Array<Null<CType>>):Null<CType> {
		if (!ScriptedAbstract.serving)
			return null;

		for (at => t in operands) {
			var owner:Null<ScriptedAbstract> = t == null ? null : reader.abstractNamed(t);
			var possible:Null<Array<AbstractOperator>> = owner == null ? null : owner.operators.get(op);
			if (possible == null)
				continue;

			var other:Null<CType> = operands[1 - at];
			if (operands.length > 1 && other == null && possible.length > 1)
				return null;
			for (o in possible)
				if (isServedBy(owner, o, operands.length, at, other))
					return answeredBy(owner, o, solid(t));
		}
		return null;
	}

	/**
	 * @param owner An abstract.
	 * @param o A function of it that serves an operator.
	 * @param count How many operands that has.
	 * @param at Which of them is of the abstract.
	 * @param other The type of the other one, or null.
	 * @return Whether the function takes them.
	 */
	function isServedBy(owner:ScriptedAbstract, o:AbstractOperator, count:Int, at:Int, other:Null<CType>):Bool {
		if (o.takes.length != (o.isStatic ? count : count - 1))
			return false;
		if (count == 1)
			return true;

		var isInPlace:Bool = o.isStatic ? owner.isNamedBy(o.takes[at]) : at == 0;
		if (!isInPlace && !(o.commutative && (!o.isStatic || owner.isNamedBy(o.takes[1 - at]))))
			return false;
		var takes:Null<CType> = o.takes[!o.isStatic ? 0 : isInPlace ? 1 - at : at];
		return other == null || takes == null || isTaken(other, owner.impl.interp.absolute(takes));
	}

	/** @return Whether a value of a type is taken where another one is declared, also by a function of an abstract. */
	function isTaken(t:CType, by:CType):Bool {
		return Ways.isTaken(t, by, reader);
	}

	/**
	 * @param t A type, or null when it is not known.
	 * @param by The type of an argument that takes it otherwise.
	 * @return Whether it keeps to what the type parameters in that are constrained to.
	 */
	function keepsTo(t:Null<CType>, by:CType):Bool {
		if (t == null || !TypeParams.mentions(by) || TypeParams.isName(t) || isAny(solid(t)))
			return true;

		return switch (by) {
			case CTPath(['Dynamic'], [CTNamed(_, bound)]): isTaken(t, bound) && keepsTo(t, bound);
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): keepsTo(solid(t), inner);
			case CTIntersect(types): Lambda.foreach(types, one -> isTaken(t, one) && keepsTo(t, one));
			case CTPath(['Iterable'], [inner]): keepsTo(stepIn(solid(t), null) ?? held(t), inner);
			case CTPath(path, params):
				switch (asBase(solid(t), path.join('.'))) {
					case CTPath(_, given) if (given != null && given.length == params.length):
						Lambda.foreach([for (i => one in params) keepsTo(given[i], one)], isKept -> isKept);
					case _: true;
				}
			case _: true;
		}
	}

	static function givenBeside(t:CType):Null<Array<CType>> {
		return switch (solid(t)) {
			case CTPath(_, params) if (params != null && params.length > 0): params;
			case _: null;
		}
	}

	/** @return The type of what a function of an abstract answers for a value of that. */
	function answeredBy(owner:ScriptedAbstract, o:AbstractOperator, t:CType):Null<CType> {
		var gives:Null<CType> = o.returns == null ? given(inside(owner.impl, o.name)) : owner.impl.interp.absolute(o.returns);
		var params:Null<Array<CType>> = givenBeside(t);
		return known(params == null || !TypeParams.mentions(gives) ? gives : TypeParams.filled(gives, owner.params(), params));
	}

	/** @return The type of one thing or, where that is null, another one: Haxe joins both, and only the second one leaves a null. */
	function insteadOfNull(a:Spot, b:Spot):Null<CType> {
		var t:Null<CType> = joined([a, b], false, true);
		return t != null && t.match(CTPath(['Null'], _)) && !Spot.isNothing(b.e) && of(b)?.match(CTPath(['Null'], _)) != true ? solid(t) : t;
	}

	/**
	 * @param target The place of what something is assigned to.
	 * @return The type of what that gives, which is the type of the target but for the null that reading it may give where it is not there yet.
	 */
	function assigned(target:Spot):Null<CType> {
		switch (target.e.e) {
			case EParent(e) | EMeta(_, _, e):
				return assigned(target.at(e));
			case EArray(owner, _):
				var on:Null<CType> = solid(of(target.at(owner)));
				if (isOfMap(on))
					return held(on);
				var by:Null<ScriptedAbstract> = on == null ? null : reader.abstractNamed(on);
				var puts:Null<Array<AbstractOperator>> = by == null ? null : by.operators.get('[]=');
				if (puts != null && puts.length == 1)
					return answeredBy(by, puts[0], on) ?? of(target);
			case _:
		}
		return of(target);
	}

	/** @return The type of what an operator makes of two things. */
	function reckoned(op:String, a:Spot, b:Spot):Null<CType> {
		var made:Null<CType> = op == '=' || op == '??' || op == 'is' || op == '...' || !ScriptedAbstract.serving ? null : served(op, [of(a), of(b)]);
		if (made != null)
			return made;

		switch (op) {
			case '==' | '!=' | '<' | '<=' | '>' | '>=' | '&&' | '||' | 'is':
				return TRUTH;
			case '...':
				return CTPath(['IntIterator'], null);
			case '=':
				return assigned(a) ?? of(b);
			case '??':
				return insteadOfNull(a, b);
			case '+' | '-' | '*' | '/' | '%' | '&' | '|' | '^' | '<<' | '>>' | '>>>':
			case _:
				return op.length > 1 && StringTools.endsWith(op, '=') ? assigned(a) : null;
		}

		var one:Null<CType> = solid(of(a));
		var other:Null<CType> = solid(of(b));
		if (op == '+' && (isText(one) || isText(other)))
			return TEXT;
		if (isAnything(one) || isAnything(other)) {
			if (op == '+' && (isDeclaredAny(one) || isDeclaredAny(other)))
				return of(isDeclaredAny(other) ? b : a);
			if (op == '+' && (one == null || other == null))
				return UNBOUND;
			return isOfBits(op) ? WHOLE : op == '/' ? NUMBER : switch (partIn(a, other, op == '+') | partIn(b, one, op == '+')) {
				case 0: UNBOUND;
				case 1: PART;
				case _: NUMBER;
			}
		}
		if (isNumber(one) != isNumber(other) && one != null && other != null && Ways.unifies(isNumber(one) ? other : one, isNumber(one) ? one : other, reader))
			return isNumber(one) ? one : other;
		if (!isNumber(one) || !isNumber(other))
			return null;
		return isOfBits(op) ? WHOLE : op == '/' ? NUMBER : numbered(one, other);
	}

	/** @return Whether an operator works on the bits of two whole numbers. */
	static function isOfBits(op:String):Bool {
		return op == '&' || op == '|' || op == '^' || op == '<<' || op == '>>' || op == '>>>';
	}

	/** @return The type of what an operator makes of one thing. */
	function turned(op:String, at:Spot):Null<CType> {
		var t:Null<CType> = of(at);
		var one:Null<CType> = solid(t);
		if (t == null || op == '~')
			return t == null ? null : WHOLE;
		if (!isAnything(one))
			return !isNumber(one) ? t : op != '-' && isPutBack(at) ? assigned(at) : one;
		if (op != '-' && isAccessed(at))
			return t;
		return isLooselyRead(at, op != '-') ? PART : UNBOUND;
	}

	/** @return Whether a function puts back what is counted in a place, as that of a property or of a map: that can be null to Haxe where the place can. */
	function isPutBack(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isPutBack(at.at(e));
			case EArray(owner, _): isOfMap(solid(of(at.at(owner))));
			case _: isAccessed(at);
		}
	}

	/** @return Whether a place is a property which a function gets or sets. */
	function isAccessed(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isAccessed(at.at(e));
			case EIdent(name): at.declaration(name) == null && around != null && isAccessor(around, name);
			case EField(owner, name, _):
				var type:Dynamic = typeBy(at, owner);
				if (type == null)
					type = switch (solid(of(at.at(owner)))) {
						case CTPath(path, _): reader.typeNamed(path.join('.'));
						case _: null;
					}
				isAccessor(type, name);
			case _: false;
		}
	}

	/** @return Whether a class of a script has a property of a name, or one it extends, which a function gets or sets. */
	static function isAccessor(type:Dynamic, name:String):Bool {
		while (type is ScriptedClass) {
			for (field in (cast type : ScriptedClass).decl.fields)
				if (field.name == name)
					return field.kind.match(KVar({get: 'get'} | {set: 'set'}));
			type = (cast type : ScriptedClass).extending;
		}
		return false;
	}

	/**
	 * Haxe calculates with what comes out of `Dynamic` as with a `Float`, but tells that only by where it is read: from what is declared
	 * to hold anything, and not from what is made of it, for which it has no type yet and then takes `Int`.
	 *
	 * @param at Something that is read.
	 * @param isPlace Whether that is changed there, so that what it is a member of was read before.
	 * @return Whether it is taken for a `Float` where it is one of `Dynamic`.
	 */
	function isLooselyRead(at:Spot, isPlace:Bool = false):Bool {
		return switch (at.e.e) {
			case EParent(e) | EMeta(_, _, e): isLooselyRead(at.at(e), isPlace);
			case EIdent(_): isDeclaredAny(of(at));
			case EField(owner, _, _):
				isDeclaredAny(of(at)) || !isPlace && isVery(solid(of(at)), UNBOUND) && isAnything(solid(of(at.at(owner)))) && isLooselyRead(at.at(owner));
			case EArray(owner, _):
				switch (solid(of(at.at(owner)))) {
					case one if (isAnything(one)): isDeclaredAny(one);
					case CTPath(['Map'] | ['haxe', 'ds', _], _): false;
					case _: isDeclaredAny(of(at)) && !isOfRest(at.at(owner));
				}
			case ECall(callee, _): isDeclaredAny(of(at)) && !isOfInlined(at.at(callee));
			case ECheckType(e, t): isExactly(full(t)) && isExactly(of(at.at(e))) && isLooselyRead(at.at(e), isPlace);
			case _: false;
		}
	}

	/** @return Whether a type is `Dynamic` as it is declared, without null. */
	static function isExactly(t:Null<CType>):Bool {
		return isAnything(t) && !isVery(t, UNBOUND) && !isVery(t, NULLABLE);
	}

	/** @return Whether a name is what is left of the arguments of a function, see `Argument.rest`. */
	static function isOfRest(at:Spot):Bool {
		return switch (at.e.e) {
			case EParent(e): isOfRest(at.at(e));
			case EIdent(name): at.declaration(name).match(DArgument({rest: true}, _));
			case _: false;
		}
	}

	/** @return Whether a function is one of a map or a vector, which Haxe puts its body in the place of. */
	function isOfInlined(callee:Spot):Bool {
		return switch (callee.e.e) {
			case EParent(e): isOfInlined(callee.at(e));
			case EField(owner, _, _): solid(of(callee.at(owner))).match(CTPath(['Map'] | ['haxe', 'ds', 'Vector'], _));
			case _: false;
		}
	}

	/**
	 * @param at What is calculated with.
	 * @param other The type of what it is calculated with together, or null.
	 * @param isAdded Whether the two are added, which makes a `Dynamic` again where one is declared as that.
	 * @param isPlace Whether it is changed by that.
	 * @return What that says of the result: 0 for a whole number or nothing, 1 for a `Float` since it comes out of `Dynamic`, and 3 for
	 *         a `Float` as it is declared, which hides the others.
	 */
	function partIn(at:Spot, other:Null<CType>, isAdded:Bool, isPlace:Bool = false):Int {
		var t:Null<CType> = solid(of(at));
		if (!isAnything(t))
			return isPart(t) ? 1 : reader.isFloatType(t) ? 3 : 0;
		return !(isAdded && (isDeclaredAny(t) || isDeclaredAny(other))) && isLooselyRead(at, isPlace) ? 1 : 0;
	}

	/**
	 * @param at The place of a calculation.
	 * @return Whether Haxe makes a `Float` of it, as `partIn` tells it.
	 */
	public function partOf(at:Spot):Int {
		return switch (at.e.e) {
			case EBinop(op, a, b):
				var isAdded:Bool = StringTools.fastCodeAt(op, 0) == '+'.code;
				partIn(at.at(a), solid(of(at.at(b))), isAdded, op.length > 1) | partIn(at.at(b), solid(of(at.at(a))), isAdded);
			case EUnop(op, _, e): partIn(at.at(e), WHOLE, op == '++', op.length > 1);
			case _: 0;
		}
	}
}

/** A place in the text, without the piece one in front of all others. */
private typedef Where = {
	var root:Null<Expr>;
	var at:Int;
}

/** Puts together what some things tell of one and the same, by where in the text each of them does. */
@:access(hxscript.runtime.Origin)
private class Telling {
	final by:Origin;

	/** What is told first so far. */
	var t:Null<CType> = null;

	/** Where that is. */
	var root:Null<Expr> = null;
	var at:Int = 0;

	/** Where null is told first. */
	var nulled:Null<Where> = null;

	/** Whether that was found before what is told, which counts where both are at one place. */
	var isNulledFirst:Bool = false;

	/** Where the first of them is that has it out of `Dynamic`, which tells nothing and is all that is known where no other one does. */
	var loose:Null<Where> = null;

	public function new(by:Origin) this.by = by;

	/** Gets ready to ask one of them. */
	public inline function begin():Void {
		by.tellingIn = null;
		by.nulling = null;
	}

	/**
	 * @param told What one of them tells, as `Origin.toldBy` takes it.
	 * @param within The piece it stands in, or null for what tells from the beginning.
	 * @param here Where in that it is: what was told in front of that is told there.
	 */
	public function take(told:Null<CType>, within:Null<Expr>, here:Int):Void {
		if (told == null)
			return;

		inline function isHere(root:Null<Expr>, at:Int):Bool {
			return root == null || within != null && !by.isLater(root, at, within, here);
		}

		var isNull:Bool = told == Origin.NOTHING;
		if (isNull || by.nulling != null) {
			var place:Where = isNull ? {root: by.tellingIn, at: by.tellingAt} : by.nulling;
			if (isHere(place.root, place.at))
				place = {root: within, at: here};
			if (nulled == null || isBefore(place.root, place.at, nulled.root, nulled.at))
				nulled = place;
		}
		if (isNull)
			return;

		var isThere:Bool = isHere(by.tellingIn, by.tellingAt);
		var thereIn:Null<Expr> = isThere ? within : by.tellingIn;
		var thereAt:Int = isThere ? here : by.tellingAt;
		if (Origin.isVery(told, Origin.UNBOUND)) {
			if (loose == null || isBefore(thereIn, thereAt, loose.root, loose.at))
				loose = {root: thereIn, at: thereAt};
			return;
		}

		if (t == null || isBefore(thereIn, thereAt, root, at)) {
			t = told;
			root = thereIn;
			at = thereAt;
			isNulledFirst = nulled != null;
		}
	}

	/** @return Whether a place is not in front of what is told first. */
	public inline function isBehind(within:Expr, here:Int):Bool {
		return t != null && (root == null || !by.isLater(root, at, within, here));
	}

	/** @return Whether nothing can be told before what is. */
	public inline function isSettled():Bool {
		return t != null && root == null;
	}

	/**
	 * @param isWhole Whether null counts in any order where it is told at the same place.
	 * @return What is told first, as `Origin.toldBy` takes it, with where that is in `tellingIn` and the others.
	 */
	public function first(isWhole:Bool = false):Null<CType> {
		var isNulled:Bool = nulled != null
			&& (t == null || isBefore(nulled.root, nulled.at, root, at) || (isNulledFirst || isWhole) && !isBefore(root, at, nulled.root, nulled.at));
		by.hadNull = isNulled;
		by.nulling = isNulled && t != null ? nulled : null;
		by.tellingIn = t == null && isNulled ? nulled.root : root;
		by.tellingAt = t == null && isNulled ? nulled.at : at;
		if (t == null && loose != null)
			return Origin.UNBOUND;
		if (loose != null && isBefore(loose.root, loose.at, root, at)) {
			if (by.isAsGiven) {
				by.tellingIn = loose.root;
				by.tellingAt = loose.at;
				return Origin.UNBOUND;
			}
			by.noteGiven();
		}
		return !isNulled || t == Origin.LEFT ? t : t == null ? Origin.NOTHING : Origin.maybe(t);
	}

	function isBefore(root:Null<Expr>, at:Int, other:Null<Expr>, there:Int):Bool {
		return root == null ? other != null : other != null && by.isLater(other, there, root, at);
	}
}

/** What something was found to be while something was not known, see `Origin.halves`. */
private typedef Half = {
	/** Its type, or null when nothing tells it so far. */
	var t:Null<CType>;

	/** How many things were being found out when the outermost of what was not known began. */
	var by:Int;

	/** Whether more was told of it than can be seen. */
	var isBeyond:Bool;
}
