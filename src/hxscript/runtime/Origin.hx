package hxscript.runtime;

import haxe.ds.ObjectMap;
import hxscript.proxy.TypeProxy;
import hxscript.syntax.Expr;
import hxscript.syntax.Spot;
import hxscript.types.AbstractOperator;
import hxscript.types.Externs;
import hxscript.types.Members;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeParams;
import hxscript.types.Ways;

using hxscript.types.TypeTools;

/**
 * Tells of what type something in a script is by where it comes from, the way Haxe works that out where no type is written.
 *
 * It reads what is written and runs nothing. All types have full paths. `Dynamic` is something that is declared to be
 * anything, a type parameter what is not known there, and null what nothing tells.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
class Origin {
	static final WHOLE:CType = CTPath(['Int'], null);
	static final NUMBER:CType = CTPath(['Float'], null);
	static final TEXT:CType = CTPath(['String'], null);
	static final TRUTH:CType = CTPath(['Bool'], null);
	static final ANY:CType = CTPath(['Dynamic'], null);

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

	/** What is being found out, of which nothing is known until then. */
	var sought:ObjectMap<Expr, Bool>;

	/** Whether such a thing was asked for since this was set to false. */
	static var isRound:Bool = false;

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
	}

	/** @return Whether something has its type from elsewhere. That of a choice or of a literal is told by where it goes. */
	public static function isBrought(e:Expr):Bool {
		return switch (e.e) {
			case EIdent(_) | EField(_, _, _) | EArray(_, _) | ECall(_, _): true;
			case EParent(inner) | EMeta(_, _, inner): isBrought(inner);
			case _: false;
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
		if (sought.exists(e)) {
			isRound = true;
			return e.e.match(EArrayDecl([]) | ENew('Array', _)) ? CTPath(['Array'], [LEFT]) : null;
		}

		sought.set(e, true);
		var t:Null<CType> = typeOf(at);
		sought.remove(e);
		found.set(e, t);
		return t;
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
			case EIdent('null'): null;
			case EIdent('this'): self();
			case EIdent(name): named(at, name);
			case EParent(e) | EMeta(_, _, e): part(e);
			case ECheckType(_, t): full(t);
			case ECast(_, t): t == null ? ANY : full(t);
			case ETernary(_, a, b) | EIf(_, a, b): b == null ? null : joined([at.at(a), at.at(b)]);
			case EBlock(list): list.length == 0 ? null : part(list[list.length - 1]);
			case ESwitch(_, cases, other): joined([for (one in cases) at.at(one.expr)].concat(other == null ? [] : [at.at(other)]));
			case ETry(e, _, _, caught, more): joined([at.at(e), at.at(caught)].concat([for (one in more ?? []) at.at(one.expr)]));
			case EArrayDecl(parts): list(at, parts);
			case EObject(fields): CTAnon([for (field in fields) {name: field.name, t: part(field.e) ?? LEFT}]);
			case ENew(path, args): made(at, path, args);
			case EField(owner, f, _): field(at, owner, f);
			case EArray(owner, _): indexed(part(owner));
			case ECall(callee, args): answer(at, callee, args);
			case EBinop(op, a, b): reckoned(op, at.at(a), at.at(b));
			case EUnop('!', _, e): served('u!', [part(e)]) ?? TRUTH;
			case EUnop(op, prefix, e): op == '...' ? null : served((prefix ? 'u' : 'p') + op, [part(e)]) ?? part(e);
			case EFunction(args, body, _, ret, _): work(at, args, body, ret);
			case _: null;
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

	/** @return A type that also has null. */
	static function maybe(t:CType):CType {
		return t.match(CTPath(['Null'] | ['Dynamic'], null | [_])) && !TypeParams.isName(t) ? t : CTPath(['Null'], [t]);
	}

	/** @return A type without the null it has as well. */
	static function solid(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): solid(inner);
			case _: t;
		}
	}

	/** @return The one type of what stands in some places, one of which is taken. */
	function joined(places:Array<Spot>):Null<CType> {
		var one:Null<CType> = null;
		var isMaybe:Bool = false;
		var isLeft:Bool = false;
		for (place in places) {
			if (Spot.isNothing(place.e)) {
				isMaybe = true;
				continue;
			}
			isRound = false;
			var t:Null<CType> = of(place);
			if (t == null && isRound)
				continue;
			if (t == null && (isLeaving(place.e) || isBare(place.e))) {
				isLeft = true;
				continue;
			}
			if (t == null)
				return null;
			if (t.match(CTPath(['Null'], _))) {
				isMaybe = true;
				t = solid(t);
			}
			one = one == null ? t : both(one, t);
		}
		return one == null && isLeft ? null : isMaybe ? maybe(one ?? LEFT) : one;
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

	/** @return The type that two others have in common. */
	static function both(a:CType, b:CType):CType {
		if (isNumber(a) && isNumber(b))
			return isWhole(a) && isWhole(b) ? WHOLE : NUMBER;
		if (TypeParams.isName(a))
			return b;
		if (TypeParams.isName(b) || isSame(a, b))
			return a;
		return switch ([a, b]) {
			case [CTPath(path, params), CTPath(other, given)] if (path.join('.') == other.join('.') && Lambda.exists(params ?? [], TypeParams.isName)):
				CTPath(path, [for (i => one in params) both(one, given[i])]);
			case [CTPath(path, _), CTPath(other, given)] if (path.join('.') == other.join('.') && Lambda.exists(given ?? [], TypeParams.isName)):
				both(b, a);
			case _: ANY;
		}
	}

	/** @return Whether two types are written the same, as far as that can matter for what they hold. */
	static function isSame(a:CType, b:CType):Bool {
		return switch ([a, b]) {
			case [CTPath(path, params), CTPath(other, given)]:
				path.join('.') == other.join('.') && (params ?? []).length == (given ?? []).length
					&& !Lambda.exists([for (i => one in params ?? []) isSame(one, given[i])], same -> !same);
			case [CTPath(_, _), _] | [_, CTPath(_, _)]: false;
			case _: true;
		}
	}

	function self():Null<CType> {
		return around == null ? null : CTPath(around.path.split('.'), null);
	}

	/** @return The type of what a name stands for. */
	function named(at:Spot, name:String):Null<CType> {
		switch (at.declaration(name)) {
			case DVariable(by):
				return variable(by);
			case DFunction(by):
				return of(by);
			case DArgument(arg, by):
				return argument(arg, by);
			case DStep(over, isKey):
				return step(of(over), isKey);
			case DTaken:
				return null;
			case null:
		}

		return isMember(name) ? member(name) : imported(name);
	}

	/** @return The type of a static that is imported by its name, or null when there is none. */
	function imported(name:String):Null<CType> {
		return switch (reader.imported(name)) {
			case RProperty(holder, f): ofType(holder, f);
			case _: null;
		}
	}

	/** @return The type of a variable that is declared somewhere. */
	function variable(by:Spot):Null<CType> {
		return switch (by.e.e) {
			case EVar(_, t, _, _, _, _, _) if (t != null): full(t);
			case EVar(name, _, init, _, _, _, _): init == null || Spot.isNothing(init) ? filled(by, name) : settled(of(by.at(init)), by, name);
			case _: null;
		}
	}

	/** @return The type of a variable by what it begins with. What a list that is made for it leaves open its first use tells. */
	function settled(t:Null<CType>, by:Spot, name:String):Null<CType> {
		return switch (t) {
			case CTPath(path = ['Array'] | ['haxe', 'ds', 'Vector'], [CTPath(['Dynamic'], [CTNamed(_, _)])]) if (!sought.exists(by.e)):
				sought.set(by.e, true);
				var told:Null<CType> = firstIn(by, name, path.length > 1);
				sought.remove(by.e);
				told == null ? t : CTPath(path, [told]);
			case _: t;
		}
	}

	/** @return The type of what is put first into a variable that has no value where it is declared. */
	function filled(by:Spot, name:String):Null<CType> {
		var t:Null<CType> = null;
		uses(by, name, function(use:Spot):Bool {
			var put:Spot = use.out(1);
			switch (put.e.e) {
				case EBinop('=', target, v) if (target == use.e && !Spot.isNothing(v)):
					t = of(put.at(v));
					return true;
				case _:
					return false;
			}
		});
		return t;
	}

	/** @return The type of an argument: as it is written, of its default value, or as whoever is given the function takes it. */
	function argument(arg:Argument, by:Spot):Null<CType> {
		if (arg.t != null)
			return arg.opt && arg.value == null || arg.value != null && Spot.isNothing(arg.value) ? maybe(full(arg.t)) : full(arg.t);
		if (arg.value != null)
			return Spot.isNothing(arg.value) ? null : of(by.at(arg.value));

		var at:Int = switch (by.e.e) {
			case EFunction(args, _, _, _, _): args.indexOf(arg);
			case _: -1;
		}
		if (told.exists(arg))
			return told.get(arg);

		told.set(arg, null);
		var t:Null<CType> = known(Interp.takenAt(wanted(by), at)) ?? usedAs(by, arg.name, arg) ?? calledWith(by, at);
		told.set(arg, t);
		return t;
	}

	/** @return The type of what a function inside of another one is called with first, or null when nothing tells it. */
	function calledWith(by:Spot, at:Int):Null<CType> {
		var name:Null<String> = switch (by.e.e) {
			case EFunction(_, _, f, _, _) if (by.path.length > 1): f;
			case _: null;
		}
		return name == null ? null : toldBy(look -> by.out(1).visit(use -> use.e.e.match(EIdent(_ == name => true)) && switch (use.declaration(name)) {
			case DFunction({e: _ == by.e => true}): look(use);
			case _: false;
		}), use -> switch (use.out(1).e.e) {
			case ECall(callee, args) if (callee == use.e && at < args.length): beside(use.out(1).at(args[at]));
			case _: null;
		});
	}

	/** @return The type of what a loop takes from something. */
	function step(t:Null<CType>, isKey:Bool):Null<CType> {
		return switch (solid(t)) {
			case null: null;
			case CTPath(['Dynamic'], _): ANY;
			case CTPath(['IntIterator'], _): WHOLE;
			case CTPath(['Array'], _) if (isKey): WHOLE;
			case one: isKey ? read(reading(() -> reader.keyBehind(one))) : held(one);
		}
	}

	/** @return What a function of the interpreter that looks into a type answers for the names seen here. */
	inline function reading(ask:Void->Null<CType>):Null<CType> {
		reader.writtenIn = reader;
		return ask();
	}

	/** @return The type of what is in something. */
	function held(t:Null<CType>):Null<CType> {
		return switch (solid(t)) {
			case null: null;
			case CTPath(['Dynamic'], _): ANY;
			case one: read(reading(() -> reader.elementBehind(one) ?? reader.elementBeneath(one)));
		}
	}

	/** @return The type of what is read from something with an index or a key. */
	function indexed(t:Null<CType>):Null<CType> {
		switch (solid(t)) {
			case CTPath(path, _):
				var type:Dynamic = reader.typeNamed(path.join('.'));
				if (type is ScriptedAbstract && reader.isReady(cast type) && (cast type : ScriptedAbstract).ops.exists('[]'))
					return switch ((cast type : ScriptedAbstract).methodType((cast type : ScriptedAbstract).ops.get('[]'))) {
						case CTFun(_, ret):
							ret = (cast type : ScriptedAbstract).impl.interp.absolute(ret);
							known(TypeParams.mentions(ret) ? TypeParams.filled(ret, (cast type : ScriptedAbstract).params(), givenBeside(solid(t)) ?? []) : ret);
						case _: null;
					}
			case _:
		}

		var of:Null<CType> = held(t);
		return of != null && t.match(CTPath(['Map'] | ['haxe', 'ds', _], _)) && !t.match(CTPath(['haxe', 'ds', 'Vector'], _)) ? maybe(of) : of;
	}

	/** @return The type of a list or a map as it is written. */
	function list(at:Spot, parts:Array<Expr>):Null<CType> {
		if (parts.length == 0)
			return opened(at, ['Array']);

		var isLoop:Bool = parts.length == 1 && Interp.isComprehension(parts[0]);
		var places:Array<Spot> = isLoop ? yielded(at.at(parts[0])) : [for (part in parts) at.at(part)];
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
			return CTPath(['Map'], [joined(keys) ?? LEFT, joined(values) ?? LEFT]);
		}

		var t:Null<CType> = joined(places);
		return t == null ? null : CTPath(['Array'], [t]);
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
			case _:
		}

		var t:CType = full(CTPath(path.split('.'), null));
		if (t.match(CTPath(['haxe', 'ds', 'Vector'], _)))
			return opened(at, ['haxe', 'ds', 'Vector']);
		var type:Dynamic = reader.typeNamed(path);
		return type is ScriptedClass && (cast type : ScriptedClass).hasParams() ? CTPath((cast type : ScriptedClass).path.split('.'), givenTo(at, cast type, args)) : t;
	}

	/** @return What is given for the type parameters of a class where an object is made of it: by what is wanted, by what its constructor gets, or by what is done with it first. */
	function givenTo(at:Spot, type:ScriptedClass, args:Array<Expr>):Array<CType> {
		var names:Array<String> = type.decl.params;
		switch (solid(wanted(at))) {
			case CTPath(path, params) if (params != null && params.length == names.length && path.join('.') == type.path):
				return params;
			case _:
		}

		var own:Array<CType> = [for (name in names) CTPath(['Dynamic'], [CTNamed(name, ANY)])];
		var given:Array<Null<CType>> = [for (_ in names) null];
		function tell(t:Null<CType>, f:String, from:Spot):Void {
			t = t == null ? null : TypeParams.seen(t, TypeParams.home(type, f), type, own);
			if (TypeParams.mentions(t))
				TypeParams.compare(t, of(from), names, given, false, true);
		}
		function hand(f:String, args:Array<Expr>, from:Spot):Void {
			var t:Null<CType> = inside(type, f);
			for (i => arg in args)
				tell(Interp.takenAt(t, i), f, from.at(arg));
		}

		hand('new', args, at);
		if (given.contains(null))
			begun(at, (by, name) -> uses(by, name, function(use:Spot):Bool {
				var place:Spot = use.out(1);
				switch (place.e.e) {
					case EField(owner, f, _) if (owner == use.e):
						var by:Spot = place.out(1);
						switch (by.e.e) {
							case ECall(callee, args) if (callee == place.e): hand(f, args, by);
							case EBinop('=', a, v) if (a == place.e): tell(inside(type, f), f, by.at(v));
							case _:
						}
					case _:
				}
				return !given.contains(null);
			}));
		return [for (t in given) t ?? LEFT];
	}

	/** Goes on with the variable without a type that something is the first value of, or is put into, if it is. */
	function begun(at:Spot, go:(by:Spot, name:String) -> Void):Void {
		if (at.path.length < 2)
			return;

		var outer:Spot = at.out(1);
		switch (outer.e.e) {
			case EParent(_) | EMeta(_, _, _):
				begun(outer, go);
			case EVar(name, null, _, _, _, _, _):
				go(outer, name);
			case EBinop('=', {e: EIdent(name)}, _):
				switch (outer.declaration(name)) {
					case DVariable(by) if (by.e.e.match(EVar(_, null, _, _, _, _, _))): go(by, name);
					case null if (isMember(name)): go(root(name), name);
					case _:
				}
			case EBinop('=', {e: EField({e: EIdent('this')}, name, _)}, _):
				go(root(name), name);
			case _:
		}
	}

	/** @return The type of a list or a vector that does not say what it will hold: as it is wanted there, or as its first use tells. */
	function opened(at:Spot, path:Array<String>):Null<CType> {
		var asked:Null<CType> = wanted(at);
		if (asked != null)
			return isWalked(asked) ? CTPath(path, [held(asked) ?? LEFT]) : asked;

		var t:Null<CType> = null;
		begun(at, (by, name) -> t = firstIn(by, name, path.length > 1));
		return t == null ? null : CTPath(path, [t]);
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
		for (piece in around.pieces())
			if (piece.name == name)
				return new Spot([piece.root]);
		return new Spot([{e: EVar(name, null, null), pos: reader.position}]);
	}

	/** @return The type that is written for what stands in a place, or null when none is. */
	function wanted(at:Spot):Null<CType> {
		if (at.path.length < 2)
			return null;

		var by:Spot = at.out(1);
		return switch (by.e.e) {
			case EVar(_, t, _, _, _, _, _) | ECast(_, t): t == null ? null : full(t);
			case ECheckType(_, t): full(t);
			case EParent(_) | EMeta(_, _, _): wanted(by);
			case ETernary(test, _, _) | EIf(test, _, _) | ESwitch(test, _, _) if (test != at.e): wanted(by);
			case ETry(_, _, _, _, _): wanted(by);
			case EBlock(list) if (list[list.length - 1] == at.e): wanted(by);
			case EBinop('=', {e: EIdent(name)}, _):
				switch (by.declaration(name)) {
					case DVariable(at): variable(at);
					case DArgument({t: t}, _): t == null ? null : full(t);
					case null: isMember(name) ? written(name) : imported(name);
					case _: null;
				}
			case EBinop('=', target, _) if (target != at.e): of(by.at(target));
			case ECall(callee, args) if (callee != at.e):
				var type:Null<CType> = of(by.at(callee));
				var place:Int = args.indexOf(at.e);
				known(besides(by, args, type, Interp.takenAt(type, place), place));
			case EArrayDecl(_): held(wanted(by));
			case EObject(fields):
				var of:Null<CType> = wanted(by);
				of == null ? null : memberOf(of, Lambda.find(fields, field -> field.e == at.e).name);
			case EReturn(_):
				switch (by.within()?.e.e) {
					case EFunction(_, _, _, ret, _) if (ret != null): full(ret);
					case _: null;
				}
			case _: null;
		}
	}

	/**
	 * Goes through the places a variable is used in. The functions of a class come as they are written, one that is named
	 * before that where it is named.
	 *
	 * @param by Where it is declared.
	 * @param name Its name.
	 * @param look Is called at each, and answers whether that was enough.
	 */
	function uses(by:Spot, name:String, look:Spot->Bool):Void {
		if (by.path.length > 1) {
			by.out(1).visit(use -> use.e.e.match(EIdent(_ == name => true)) && switch (use.declaration(name)) {
				case DVariable(at): at.e == by.e && look(use);
				case _: false;
			});
			return;
		}

		var pieces:Array<Piece> = around == null ? [] : around.pieces();
		var functions:Map<String, Expr> = [for (piece in pieces) if (piece.root.e.match(EFunction(_, _, _, _, _))) piece.name => piece.root];
		var seen:Array<Expr> = [];
		function through(root:Expr):Bool {
			if (seen.contains(root))
				return false;

			seen.push(root);
			return new Spot([root]).visit(function(use:Spot):Bool {
				var f:String = switch (use.e.e) {
					case EIdent(id) | EField(_, id, _): id;
					case _: return false;
				}
				if (f != name && !functions.exists(f) || !isOwn(use))
					return false;
				return f == name ? look(use) : through(functions.get(f));
			});
		}
		for (piece in pieces)
			if (through(piece.root))
				return;
	}

	/** @return Whether a name, or the member of something, is one of the class around. */
	function isOwn(use:Spot):Bool {
		return switch (use.e.e) {
			case EIdent(name): use.declaration(name) == null;
			case EField({e: EIdent('this')}, _, _): true;
			case EField(owner, _, _):
				var type:Dynamic = typeBy(use, owner);
				type != null ? type == around : solid(of(use.at(owner))).match(CTPath(_.join('.') == around.path => true, _));
			case _: false;
		}
	}

	/**
	 * @param by Where a variable is declared.
	 * @param name Its name.
	 * @param isVector Whether it holds a vector rather than a list.
	 * @return The type of what is in that, by what is done with the variable first, or null when nothing tells it.
	 */
	function firstIn(by:Spot, name:String, isVector:Bool):Null<CType> {
		function isElement(e:Expr):Bool {
			return e.e.match(EArray({e: EIdent(_ == name => true)}, _));
		}

		function other(at:Spot):Null<CType> {
			return isElement(at.e) ? null : beside(at);
		}

		return toldBy(look -> uses(by, name, look), function(use:Spot):Null<CType> {
			var place:Spot = use.out(1);
			return switch (place.e.e) {
				case EArray(owner, _) if (owner == use.e):
					isVector && place.out(1).e.e.match(EUnop('++' | '--', _, _)) ? null : toldAt(place, isElement);
				case EField(owner, f, _) if (owner == use.e):
					var call:Spot = place.out(1);
					switch (call.e.e) {
						case ECall(callee, args) if (callee == place.e && args.length > 0):
							switch (f) {
								case 'push' | 'unshift' | 'remove' | 'contains' | 'indexOf' | 'lastIndexOf' | 'fill': other(call.at(args[0]));
								case 'insert' | 'set': other(call.at(args[args.length - 1]));
								case 'concat': heldBy(call.at(args[0]));
								case 'map' | 'filter' | 'sort': known(Interp.takenAt(of(call.at(args[0])), 0));
								case _: null;
							}
						case _: null;
					}
				case EFor(_, _, _) | EBinop('in', _, _): stepped(use);
				case EVar(again, null, init, _, _, _, _) if (init == use.e): firstIn(place, again, isVector);
				case _: held(wanted(use));
			}
		});
	}

	/** @return What a loop over something tells of what is in that, by the first use of its variable. */
	function stepped(over:Spot):Null<CType> {
		var by:Spot = over.out(1);
		while (by.path.length > 1 && by.e.e.match(EBinop('in' | '=>', _, _)))
			by = by.out(1);

		var name:Null<String> = switch (by.e.e) {
			case EFor(v, _, _): v;
			case EForGen(it, _): ExprTools.getKeyIterator(it, (_, value, inner) -> inner == over.e ? value : null);
			case _: null;
		}
		return name == null ? null : toldBy(look -> by.visit(use -> use.e.e.match(EIdent(_ == name => true)) && switch (use.declaration(name)) {
			case DStep({e: _ == over.e => true}, false): look(use);
			case _: false;
		}), use -> toldAt(use, e -> e.e.match(EIdent(_ == name => true))));
	}

	/**
	 * Puts together what the uses of something tell of its type.
	 *
	 * @param go Goes through the uses until one is enough.
	 * @param tell What a use tells: a type, `LEFT` when Haxe is told more there than can be seen here, or null for nothing.
	 * @return The type, or null when it is not known.
	 */
	static function toldBy(go:(Spot->Bool)->Void, tell:Spot->Null<CType>):Null<CType> {
		var t:Null<CType> = null;
		var isMaybe:Bool = false;
		go(function(use:Spot):Bool {
			var told:Null<CType> = tell(use);
			if (told == NOTHING)
				isMaybe = true;
			else
				t = told;
			return t != null;
		});
		if (t == LEFT)
			t = null;
		return isMaybe ? maybe(t ?? LEFT) : t;
	}

	/** @return What something tells of what has to be of the same type. */
	function beside(at:Spot):CType {
		return Spot.isNothing(at.e) ? NOTHING : (of(at) ?? LEFT);
	}

	/**
	 * What the place something stands in tells of its type, where nothing else does. What is calculated with is an `Int` to
	 * Haxe then, except beside a `+`, which wants both of one type.
	 *
	 * @param place Where it stands.
	 * @param isSame Whether an expression is of that very type, so that it tells nothing.
	 * @return What `toldBy` takes.
	 */
	function toldAt(place:Spot, isSame:Expr->Bool):Null<CType> {
		var by:Spot = place.out(1);
		while (by.path.length > 1 && by.e.e.match(EParent(_) | EMeta(_, _, _))) {
			place = by;
			by = place.out(1);
		}

		inline function like(e:Expr, otherwise:Null<CType>):Null<CType> {
			return isSame(e) || isOpen(by.at(e)) ? otherwise : beside(by.at(e));
		}

		return switch (by.e.e) {
			case EBinop('=', a, b): a == place.e ? like(b, null) : asWanted(place);
			case EBinop('+' | '+=' | '<' | '>' | '<=' | '>=', a, b): solid(like(a == place.e ? b : a, WHOLE));
			case EBinop('==' | '!=' | '??', a, b): like(a == place.e ? b : a, null);
			case EBinop('&&' | '||', _, _) | EUnop('!', _, _): TRUTH;
			case EBinop('is' | '=>', _, _) | EUnop('...', _, _) | ECast(_, _): null;
			case EBinop(op, a, b) if (Interp.fillsIn(op)): a == place.e ? maybe(solid(like(b, LEFT))) : like(a, null);
			case EBinop(_, _, _) | EUnop(_, _, _): WHOLE;
			case EIf(test, _, _) | ETernary(test, _, _) | EWhile(test, _) | EDoWhile(test, _) if (test == place.e): TRUTH;
			case EIf(_, a, b) | ETernary(_, a, b) if (b != null):
				asWanted(by) ?? (by.path.length < 2 || by.out(1).e.e.match(EBlock(_)) ? null : like(a == place.e ? b : a, null));
			case ESwitch(subject, cases, _) if (subject == place.e):
				var t:Null<CType> = null;
				for (one in cases)
					for (value in one.values)
						t ??= matched(value, by);
				t;
			case EArray(owner, index) if (index == place.e): step(of(by.at(owner)), true);
			case EArrayDecl(parts):
				var t:Null<CType> = asWanted(place);
				for (part in parts)
					if (part != place.e && !part.e.match(EBinop('=>', _, _)))
						t ??= like(part, null);
				t;
			case EVar(name, null, init, _, _, _, _) if (init == place.e): usedAs(by, name);
			case _: asWanted(place);
		}
	}

	/** @return What is written for a place, or null where that takes anything. */
	function asWanted(place:Spot):Null<CType> {
		var t:Null<CType> = wanted(place);
		return t.match(CTPath(['Dynamic'] | ['Any'], _)) ? null : t;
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

	/**
	 * @param by Where a variable or an argument without a type is declared.
	 * @param name Its name.
	 * @param of The argument, or null for a variable.
	 * @return Its type by what is done with it first, or null when nothing tells it.
	 */
	function usedAs(by:Spot, name:String, ?of:Argument):Null<CType> {
		return toldBy(function(look:Spot->Bool):Void {
			if (of == null)
				uses(by, name, look);
			else
				by.visit(use -> use.e.e.match(EIdent(_ == name => true)) && switch (use.declaration(name)) {
					case DArgument(_ == of => true, _): look(use);
					case _: false;
				});
		}, use -> toldAt(use, e -> e.e.match(EIdent(_ == name => true))));
	}

	/** @return What a pattern tells of what it is asked of. */
	function matched(pattern:Expr, by:Spot):Null<CType> {
		return switch (pattern.e) {
			case EBinop('|', a, b): matched(a, by) ?? matched(b, by);
			case EConst(_) | EUnop(_, _, _) | EIdent('true' | 'false' | 'null'): beside(by.at(pattern));
			case _: null;
		}
	}

	/** @return Whether a name is one of a member of the class around, or of one that extends. */
	function isMember(name:String):Bool {
		return around != null && (around.declares(name) || around.hasMember(name));
	}

	/** @return The type of a member of the class around. */
	function member(name:String):Null<CType> {
		return inside(around, name) ?? read(reading(() -> reader.inheritedType(name)));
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

		var there:Origin = by == around ? this : new Origin(by.interp, by, this);
		for (field in by.decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KVar({type: t}): t == null ? there.variable(there.root(name)) : by.interp.absolute(t);
					case KFunction({args: args, expr: null, ret: ret}): Externs.ofFunction(args, ret);
					case KFunction(_): there.of(there.root(name));
				}
		return null;
	}

	/** @return The type of a static of a class or of an abstract, of a constructor of an enum, or of a constant. */
	function ofType(type:Dynamic, name:String):Null<CType> {
		if (type is ScriptedAbstract)
			return reader.isReady(cast type) ? inside((cast type : ScriptedAbstract).impl, name) : null;
		if (type is ScriptedClass)
			return inside(cast type, name);
		return type is Class ? hosted(TypeProxy.getClassName(type), name, true) : null;
	}

	/** @return The type of a member of a type of the host or of the library. */
	static function hosted(path:String, name:String, isStatic:Bool):Null<CType> {
		var t:Null<CType> = Members.member(path, name, isStatic);
		if (t == null)
			for (field in Externs.find(path)?.fields ?? [])
				if (field.name == name && field.access.contains(AStatic) == isStatic)
					t = Externs.typeOf(field);
		return known(t);
	}

	/** @return The type an expression names, or null when it names none. */
	function typeBy(at:Spot, e:Expr):Dynamic {
		var path:Null<String> = ScriptedClass.dotted(e);
		if (path == null)
			return null;

		var first:String = path.split('.')[0];
		var isType:Bool = path.substr(path.lastIndexOf('.') + 1).isTypeIdentifier();
		return !isType || first == 'this' || first == 'super' || at.declaration(first) != null || isMember(first) ? null : reader.typeNamed(path);
	}

	/** @return The type of a member of something. */
	function field(at:Spot, owner:Expr, name:String):Null<CType> {
		if (owner.e.match(EIdent('this' | 'super')))
			return member(name);

		var type:Dynamic = typeBy(at, owner);
		return type != null ? ofType(type, name) : memberOf(of(at.at(owner)), name);
	}

	/** @return The type of a member of a value of a type. */
	function memberOf(t:Null<CType>, name:String):Null<CType> {
		switch (solid(t)) {
			case null:
				return null;
			case CTPath(['Dynamic'], _):
				return ANY;
			case CTPath(['Array' | 'String'] | ['haxe', 'ds', 'Vector'], _) if (name == 'length'):
				return WHOLE;
			case one:
				var found:Null<CType> = read(reading(() -> reader.fieldType(one, name)));
				if (found != null && !isLoose(found))
					return found;
				switch (one) {
					case CTPath(path, _):
						var type:Dynamic = reader.typeNamed(path.join('.'));
						if (type is ScriptedClass)
							return inside(cast type, name);
						if (path.length == 1)
							return hosted(path[0], name, false);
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

	/** @return The type of a function. An argument nothing is known of is a type parameter with its name, also in what it answers. */
	function work(at:Spot, args:Array<Argument>, body:Expr, ret:Null<CType>):CType {
		var takes:Array<CType> = [for (arg in args) argument(arg, at) ?? CTPath(['Dynamic'], [CTNamed(arg.name, ANY)])];
		var gives:Null<CType> = null;
		if (ret == null) {
			var inside:Origin = new Origin(reader, around, this);
			inside.found = new ObjectMap();
			for (i => arg in args)
				told.set(arg, takes[i]);
			gives = inside.answered(at.at(body));
		} else {
			gives = full(ret);
		}
		return CTFun([for (i => arg in args) arg.opt ? CTOpt(takes[i]) : takes[i]], gives ?? LEFT);
	}

	/** @return The type of what a function answers, by its body. */
	function answered(body:Spot):Null<CType> {
		var places:Array<Spot> = [];
		var isLeft:Bool = false;
		function look(at:Spot):Void {
			switch (at.e.e) {
				case EFunction(_, _, _, _, _) | EReturn(null):
				case EReturn(v):
					if (isLeaving(v))
						isLeft = true;
					else
						places.push(at.at(v));
					look(at.at(v));
				case _:
					hxscript.syntax.ExprTools.iter(at.e, part -> look(at.at(part)));
			}
		}
		look(body);
		return places.length > 0 ? joined(places) : (isLeft ? null : CTPath(['Void'], null));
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
	 * @return The type with what the other arguments tell in the place of the type parameters.
	 */
	function besides(call:Spot, args:Array<Expr>, type:Null<CType>, t:Null<CType>, but:Int):Null<CType> {
		if (t == null || !TypeParams.mentions(t))
			return t;

		var names:Array<String> = [];
		TypeParams.name(t, names);
		var given:Array<Null<CType>> = [for (_ in names) null];
		for (i => arg in args) {
			var takes:Null<CType> = i == but ? null : Interp.takenAt(type, i);
			if (takes != null && TypeParams.mentions(takes))
				TypeParams.compare(takes, of(call.at(arg)), names, given, false, true);
		}
		return TypeParams.filled(t, names, given);
	}

	/** @return The type of what a function of a type answers. */
	static function given(t:Null<CType>):Null<CType> {
		return switch (solid(t)) {
			case CTFun(_, ret): ret;
			case CTPath(['Dynamic'], _) if (known(t) != null): ANY;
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
		return Ways.unifies(t, by, reader)
			|| Ways.between(t, by, reader.abstractNamed(t), givenBeside(t), reader.abstractNamed(by), givenBeside(by), reader) != null;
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
				return of(a) ?? of(b);
			case '??':
				return solid(of(a)) ?? of(b);
			case '+' | '-' | '*' | '/' | '%' | '&' | '|' | '^' | '<<' | '>>' | '>>>':
			case _:
				return op.length > 1 && StringTools.endsWith(op, '=') ? of(a) : null;
		}

		var one:Null<CType> = solid(of(a));
		var other:Null<CType> = solid(of(b));
		if (op == '+' && (isText(one) || isText(other)))
			return TEXT;
		if (isNumber(one) != isNumber(other) && one != null && other != null && Ways.unifies(isNumber(one) ? other : one, isNumber(one) ? one : other, reader))
			return isNumber(one) ? one : other;
		if (!isNumber(one) || !isNumber(other))
			return null;
		return op == '/' || !(isWhole(one) && isWhole(other)) ? NUMBER : WHOLE;
	}
}
