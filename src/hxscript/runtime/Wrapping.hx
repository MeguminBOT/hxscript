package hxscript.runtime;

import haxe.ds.ObjectMap;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Spot;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeParams;

/** A piece of a script and the class it is written in. */
private typedef Written = {by:ScriptedClass, whole:Spot};

/** The way to a number in something: null into a list or a map, the name of a field, `()` to what a function answers, or a constructor and the place of an argument. */
private typedef Way = Array<Null<String>>;

/**
 * Tells which calculations of a world wrap that Haxe makes a `Float` of. It does so where something comes out of `Dynamic`, or was given a
 * `Float` first, and refuses that between bits and wherever else it takes whole numbers alone. A script that goes there with one, as hashes
 * and random numbers do, means a whole number, which wraps.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.runtime.Origin)
@:access(hxscript.types.ScriptedClass)
class Wrapping {
	/** The longest way that is gone. */
	static inline var FARTHEST:Int = 6;

	/** The step to what a function answers. */
	static inline var ANSWER:String = '()';

	/** Whether what is calculated with an operand goes past what an `Int` holds, by that operand, see `find`. */
	public var past(default, null):ObjectMap<Expr, Bool> = new ObjectMap();

	/** Whether it goes where whole numbers alone are taken, see `seek`. */
	public var kept(default, null):ObjectMap<Expr, Bool> = new ObjectMap();

	/** Whether it goes between bits though it is declared as a `Float`, see `detect`. */
	public var hashed(default, null):ObjectMap<Expr, Bool> = new ObjectMap();

	/** The scripts, or null for one that is none of a world. */
	var world:Null<Environment>;

	/** The pieces in which something is read by a name that is no variable there, once that was asked for. */
	var named:Null<Map<String, Array<Written>>> = null;

	/** The methods that have a name. */
	var methods:Map<String, Array<Written>> = [];

	/** Whether a script of the world looks at bits anywhere. */
	var isBitwise:Bool = false;

	/** What stands in `answers` for what has a name. */
	var marks:Map<String, {}> = [];

	/** Whether something goes there, by what declares it and by the way to it. What is being looked at does not, as far as is known. */
	var answers:ObjectMap<{}, Map<String, Bool>> = new ObjectMap();

	/** What was put there since a question began. */
	var asked:Array<{of:Map<String, Bool>, way:String}> = [];

	/** How many variables, members and functions the value went through that is followed, and rests that were taken of it. */
	var depth:Int = 0;

	/** Whether only what is a `Float` to Haxe where it goes between bits counts, which is refused for sure then. */
	var isBroken:Bool = false;

	/** The script by itself that is asked about, or null, and what reads its types. */
	var alone:Null<Spot> = null;

	var reader:Null<Origin> = null;

	/** @param world The scripts, or null for one that is none of a world. */
	public function new(world:Null<Environment>) {
		this.world = world;
	}

	/**
	 * Finds out whether Haxe calculates with a `Float` somewhere, and takes note of it in `past`.
	 *
	 * @param e The first operand of a calculation, or its only one.
	 * @param at Where that is, or null when that is not known.
	 * @param reader The interpreter that is there.
	 * @param around The class that is written in, or null.
	 * @return It.
	 */
	public function find(e:Expr, at:Null<Spot>, reader:Interp, around:Null<ScriptedClass>):Bool {
		var isPast:Bool = at != null && !at.isWhole && switch (readerOf(around, reader, at).partOf(calculation(at))) {
			case 0: false;
			case 1: !(kept.get(e) ?? seek(e, at, reader, around));
			case _: !(hashed.get(e) ?? detect(e, at, reader, around));
		}
		past.set(e, isPast);
		return isPast;
	}

	/** The same for whether a calculation goes where whole numbers alone are taken, which `kept` takes note of. */
	public function seek(e:Expr, at:Null<Spot>, reader:Interp, around:Null<ScriptedClass>):Bool {
		var isKept:Bool = at != null && !at.isWhole && reaches(calculation(at), readerOf(around, reader, at));
		kept.set(e, isKept);
		return isKept;
	}

	/** The same for whether a calculation with a declared `Float` goes between bits, which `hashed` takes note of. */
	public function detect(e:Expr, at:Null<Spot>, reader:Interp, around:Null<ScriptedClass>):Bool {
		var isHashed:Bool = false;
		if (at != null && !at.isWhole && (around == null || all() != null && isBitwise)) {
			var by:Origin = readerOf(around, reader, at);
			isHashed = by.partOf(calculation(at)) > 1 && reaches(calculation(at), by, true);
		}
		hashed.set(e, isHashed);
		return isHashed;
	}

	/** @return The place of the calculation an operand is in. */
	static function calculation(at:Spot):Spot {
		at = at.out(1);
		while (!at.isWhole && at.e.e.match(EParent(_) | EMeta(_, _, _)))
			at = at.out(1);
		return at;
	}

	/** @return What reads the types in a class, or in a script by itself where something is written in that. */
	function readerOf(around:Null<ScriptedClass>, reader:Interp, ?at:Spot):Origin {
		return around == null ? reader.telling(at) : around.telling();
	}

	/** @return Whether what is calculated somewhere goes where whole numbers alone are taken, by itself or from where it is put, see also `isBroken`. */
	function reaches(at:Spot, by:Origin, isBroken:Bool = false):Bool {
		this.isBroken = isBroken;
		var before:ObjectMap<{}, Map<String, Bool>> = answers;
		if (by.around == null) {
			answers = new ObjectMap();
			alone = at.whole();
			reader = by;
		}

		var isThere:Bool = goes(at, [], by) || switch (at.e.e) {
			case EBinop(op, target, _): op.length > 1 && isReckoned(at, by) && placed(at.at(target), [], by);
			case EUnop('++' | '--', _, target): placed(at.at(target), [], by);
			case _: false;
		}

		if (isThere)
			for (one in asked)
				if (!one.of.get(one.way))
					one.of.remove(one.way);
		asked = [];
		alone = null;
		reader = null;
		answers = before;
		return isThere;
	}

	/**
	 * @param at The place of a value.
	 * @param way The way to the number in that, nothing where it is one.
	 * @param by Reads the types there.
	 * @return Whether it goes from there where whole numbers alone are taken.
	 */
	function goes(at:Spot, way:Way, by:Origin):Bool {
		if (at.isWhole)
			return false;

		var around:Spot = at.out(1);
		switch (around.e.e) {
			case ECall({e: EField({e: EIdent('Std' | 'Math')}, f, _)}, _) if (f != 'string'):
				return way.length == 0 && switch (f) {
					case 'int' | 'floor' | 'round' | 'ceil': depth == 0 && !isBroken;
					case 'abs' | 'min' | 'max': goes(around, way, by);
					case _: false;
				}
			case _:
		}

		var told:Null<Bool> = saidOf(by.wanted(at, true), way, by);
		if (told != null)
			return told;

		var list:Null<Spot> = Origin.gatheredBy(at);
		if (list != null)
			return goes(list, into(null, way), by);

		return switch (around.e.e) {
			case EParent(_) | EMeta(_, _, _) | ECast(_, _) | ECheckType(_, _) | ETry(_, _, _, _, _): goes(around, way, by);
			case EUnop('~', _, _): way.length == 0 && isTaken(at, by);
			case EUnop('-' | '++' | '--', _, _): way.length == 0 && goes(around, way, by);
			case EBinop(op, _, _): combined(op, around, at, way, by);
			case ETernary(test, _, _) | EIf(test, _, _): test != at.e && goes(around, way, by);
			case EBlock(parts): parts[parts.length - 1] == at.e && goes(around, way, by);
			case ESwitch(subject, cases, other):
				if (subject == at.e)
					Lambda.exists(cases, one -> Lambda.exists(one.values, value -> taken(value, value, at.whole(), way, by)));
				else
					(other == at.e || Lambda.exists(cases, one -> one.expr == at.e)) && goes(around, way, by);
			case EFor(name, over, _): over == at.e && way.length > 0 && way[0] == null && uses(at.e, name, at.whole(), way.slice(1), by);
			case EArrayDecl(_): goes(around, into(null, way), by);
			case EObject(fields): member(Lambda.find(fields, field -> field.e == at.e).name, way);
			case EArray(owner, _): owner != at.e ? way.length == 0 && !isBroken : way.length > 0 && way[0] == null && goes(around, way.slice(1), by);
			case EField(_, name, _): read(around, name, way, by);
			case ECall(callee, args): callee == at.e ? way[0] == ANSWER && goes(around, way.slice(1), by) : given(around, callee, args.indexOf(at.e), way, by);
			case ENew(path, args): made(by.reader.typeNamed(path), args.indexOf(at.e), way);
			case EVar(name, _, _, _, _, _, _): around.isWhole ? member(name, way) : uses(around.e, name, at.whole(), way, by);
			case EReturn(_): answered(around.within(), way, by);
			case _: false;
		}
	}

	/** @return The way to something in a list, a map or a structure where that has it which the way goes from. */
	static inline function into(step:Null<String>, way:Way):Way {
		return [step].concat(way);
	}

	/** @return Whether a number between bits is one that counts, see `isBroken`. */
	inline function isTaken(at:Spot, by:Origin):Bool {
		return !isBroken || by.reader.isFloatType(Origin.solid(by.of(at)));
	}

	/** @return Whether a type says that a whole number is at the end of a way, or null when it does not say what is there. */
	function saidOf(t:Null<CType>, way:Way, by:Origin):Null<Bool> {
		t = Origin.solid(t);
		for (step in way) {
			if (t == null || Origin.isAnything(t))
				return null;
			t = Origin.solid(step == null ? by.held(t) : t.match(CTFun(_, _)) ? by.stepIn(t, step) : by.memberOf(t, step));
		}
		if (t == null || Origin.isAnything(t) || Origin.isPart(t) || TypeParams.isName(t) || t.match(CTPath(['Any'], _)))
			return null;
		if (isBroken)
			return by.reader.isFloatType(t) ? null : false;
		return by.reader.isIntType(t) || !Origin.isNumber(t) && by.isTaken(Origin.WHOLE, t) && !by.isTaken(Origin.NUMBER, t);
	}

	/** @return Whether what is calculated somewhere may still be a whole number: it is no text, and nothing in it is declared as a `Float` unless `isBroken`. */
	function isReckoned(at:Spot, by:Origin):Bool {
		var t:Null<CType> = Origin.solid(by.of(at));
		if (isBroken)
			return by.reader.isFloatType(t);
		return t == null || Origin.isAnything(t) || Origin.isWhole(t) || Origin.isPart(t) || TypeParams.isName(t);
	}

	/** @return The same as `goes` for a side of an operator. */
	function combined(op:String, around:Spot, at:Spot, way:Way, by:Origin):Bool {
		var isFirst:Bool = around.e.e.match(EBinop(_, _ == at.e => true, _));
		switch (op) {
			case _ if (isOfBits(op)):
				return way.length == 0 && isTaken(at, by);
			case '...':
				return way.length == 0 && !isBroken;
			case '+' | '-' | '*' | '+=' | '-=' | '*=':
				return way.length == 0 && isReckoned(around, by) && (goes(around, way, by) || !isFirst && op.length > 1 && changed(around, way, by));
			case '%' | '%=':
				depth++;
				var isThere:Bool = way.length == 0 && !isBroken && isReckoned(around, by) && (goes(around, way, by) || !isFirst && op.length > 1 && changed(around, way, by));
				depth--;
				return isThere;
			case 'in':
				return way.length > 0 && way[0] == null && !around.isWhole && ExprTools.getKeyIterator(around.e, (_, name, over) ->
					name != null && uses(over, name, around.whole(), way.slice(1), by));
			case '=>':
				return !isFirst && !around.isWhole && goes(Origin.gatheredBy(around) ?? around.out(1), into(null, way), by);
			case '??':
				return goes(around, way, by);
			case _:
				return (op == '=' || Interp.fillsIn(op)) && !isFirst && (goes(around, way, by) || changed(around, way, by));
		}
	}

	/** @return Whether an operator works on bits. */
	static function isOfBits(op:String):Bool {
		return switch (op) {
			case '&' | '|' | '^' | '<<' | '>>' | '>>>' | '&=' | '|=' | '^=' | '<<=' | '>>=' | '>>>=': true;
			case _: false;
		}
	}

	/** @return The same as `placed` for what stands on the left side of an operator. */
	function changed(at:Spot, way:Way, by:Origin):Bool {
		return switch (at.e.e) {
			case EBinop(_, target, _): placed(at.at(target), way, by);
			case _: false;
		}
	}

	/** @return The same as `goes` for what is put into a place. */
	function placed(target:Spot, way:Way, by:Origin):Bool {
		var told:Null<Bool> = saidOf(by.of(target), way, by);
		if (told != null)
			return told;

		return switch (target.e.e) {
			case EParent(e) | EMeta(_, _, e): placed(target.at(e), way, by);
			case EIdent(name):
				var declared:Null<Declared> = target.declaration(name);
				declared == null ? member(name, way) : uses(markOf(declared), name, target.whole(), way, by);
			case EField(_, name, _): member(name, way);
			case EArray(owner, _): placed(target.at(owner), into(null, way), by);
			case _: false;
		}
	}

	/** @return What stands in `answers` for what declares a name. */
	static function markOf(declared:Null<Declared>):Null<{}> {
		return switch (declared) {
			case DVariable(at) | DFunction(at): at.e;
			case DArgument(arg, _): arg;
			case DStep(over, _): over.e;
			case DTaken(_, pattern): pattern;
			case DCaught(_) | null: null;
		}
	}

	/**
	 * @param mark What stands for something in `answers`.
	 * @param name Its name, since a pattern declares several.
	 * @param way The way to the number in that.
	 * @param look Looks where that goes.
	 * @return What that finds, once for all.
	 */
	function follow(mark:{}, name:String, way:Way, look:Void->Bool):Bool {
		if (way.length > FARTHEST)
			return false;

		var of:Null<Map<String, Bool>> = answers.get(mark);
		if (of == null)
			answers.set(mark, of = new Map());
		var key:String = [for (step in into(name, way)) step ?? '[]'].join('/') + (isBroken ? '!' : '');
		var known:Null<Bool> = of.get(key);
		if (known != null)
			return known;

		of.set(key, false);
		asked.push({of: of, way: key});
		depth++;
		var isThere:Bool = look();
		depth--;
		of.set(key, isThere);
		return isThere;
	}

	/** @return The same as `goes` for what a name has that is declared in a piece of a script: from anywhere it is read. */
	function uses(mark:Null<{}>, name:String, whole:Spot, way:Way, by:Origin):Bool {
		return mark != null && follow(mark, name, way, () -> whole.named(name, use -> markOf(use.declaration(name)) == mark && goes(use, way, by)));
	}

	/** @return The same for what a member has: from anywhere one of that name is read, unless that is known to be another one. */
	function member(name:String, way:Way):Bool {
		var mark:Null<{}> = marks.get(name);
		if (mark == null)
			marks.set(name, mark = {});

		function look(whole:Spot, by:Origin):Bool {
			return whole.visit(use -> memberIn(use) == name && saidOf(by.of(use), way, by) == null && goes(use, way, by));
		}
		return follow(mark, name, way, () -> alone != null && look(alone, reader)
			|| Lambda.exists(all().get(name) ?? [], one -> look(one.whole, readerOf(one.by, one.by.interp))));
	}

	/** @return The name of the member that is read somewhere, or null when none is. */
	static function memberIn(at:Spot):Null<String> {
		return switch (at.e.e) {
			case EIdent(name) if (at.declaration(name) == null): name;
			case EField(_, name, _): name;
			case ECall({e: EField({e: EIdent('Reflect')}, 'field' | 'getProperty', _)}, [_, {e: EConst(CString(name, _))}]): name;
			case _: null;
		}
	}

	/** @return The pieces of the classes of the world in which members are read, by the name of those. */
	function all():Map<String, Array<Written>> {
		if (named != null)
			return named;

		named = [];
		if (world != null)
			for (module in world.modules)
				for (type in module.inOrder()) {
					var held:Null<ScriptedClass> = type is ScriptedClass ? cast type : type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : null;
					if (held == null)
						continue;
					for (piece in held.outline().pieces) {
						var whole:Spot = held.outline().whole(piece);
						if (piece.root.e.match(EFunction(_, _, _, _, _)))
							note(methods, piece.name, held, whole);
						whole.visit(function(use:Spot):Bool {
							var name:Null<String> = memberIn(use);
							if (name != null)
								note(named, name, held, whole);
							isBitwise = isBitwise || use.e.e.match(EBinop(isOfBits(_) => true, _, _) | EUnop('~', _, _));
							return false;
						});
					}
				}
		return named;
	}

	static function note(all:Map<String, Array<Written>>, name:String, by:ScriptedClass, whole:Spot):Void {
		var written:Null<Array<Written>> = all.get(name);
		if (written == null)
			all.set(name, [{by: by, whole: whole}]);
		else if (written[written.length - 1].whole != whole)
			written.push({by: by, whole: whole});
	}

	/** @return The same as `goes` for what has it that a member is read of, or a method called on. */
	function read(around:Spot, name:String, way:Way, by:Origin):Bool {
		if (way.length == 0)
			return false;
		if (way[0] == name)
			return goes(around, way.slice(1), by);
		if (way[0] != null || around.isWhole)
			return false;

		var call:Spot = around.out(1);
		return switch (call.e.e) {
			case ECall(callee, args) if (callee == around.e):
				var isThere:Bool = switch (name) {
					case 'pop' | 'shift' | 'get' | 'first' | 'last' | 'next': goes(call, way.slice(1), by);
					case 'copy' | 'concat' | 'filter' | 'slice' | 'splice' | 'iterator' | 'keyValueIterator' | 'toArray': goes(call, way, by);
					case _: false;
				}
				isThere || Lambda.exists(args, arg -> arg.e.match(EFunction(_, _, _, _, _)) && argument(call.at(arg), 0, way.slice(1), by));
			case _: false;
		}
	}

	/** @return The same for an argument of a function that is given it. */
	function argument(of:Spot, place:Int, way:Way, by:Origin):Bool {
		return switch (of.e.e) {
			case EParent(e): argument(of.at(e), place, way, by);
			case EFunction(args, _, _, _, _) if (args.length > 0):
				var arg:Argument = args[place < args.length ? place : args.length - 1];
				if (arg.rest == true)
					way = into(null, way);
				else if (place >= args.length)
					return false;

				var told:Null<Bool> = arg.t == null || arg.rest == true ? null : saidOf(by.full(arg.t), way, by);
				told ?? uses(arg, arg.name, of.whole(), way, by);
			case _: false;
		}
	}

	/** @return The same for what a call hands on, `place` being which of its arguments that is. */
	function given(call:Spot, callee:Expr, place:Int, way:Way, by:Origin):Bool {
		var gives:Null<CType> = Origin.given(by.of(call.at(callee)));
		var isMaking:Bool = gives != null && by.makesValue(gives);
		return switch (callee.e) {
			case EParent(_) | EFunction(_, _, _, _, _): argument(call.at(callee), place, way, by);
			case EIdent(name) | EField(_, name, _) if (isMaking): goes(call, into('$name $place', way), by);
			case EIdent(name):
				switch (call.at(callee).declaration(name)) {
					case DFunction(at): argument(at, place, way, by);
					case DVariable(at):
						switch (at.e.e) {
							case EVar(_, _, init, _, _, _, _) if (init != null): argument(at.at(init), place, way, by);
							case _: false;
						}
					case null: method(name, place, way);
					case _: false;
				}
			case EField({e: EIdent('Reflect')}, 'setField' | 'setProperty', _):
				switch (call.e.e) {
					case ECall(_, [_, {e: EConst(CString(name, _))}, _]) if (place == 2): member(name, way);
					case _: false;
				}
			case EField(owner, name = 'push' | 'unshift' | 'add' | 'insert' | 'set', _) if (Interp.taken.get(name) == place):
				placed(call.at(callee).at(owner), into(null, way), by) || method(name, place, way);
			case EField(_, 'concat', _): goes(call, way, by);
			case EField(_, name, _): method(name, place, way);
			case _: false;
		}
	}

	/** @return The same for an argument of all methods of a name. */
	function method(name:String, place:Int, way:Way):Bool {
		all();
		return Lambda.exists(methods.get(name) ?? [], one -> argument(one.whole, one.by.receivers?.exists(name) == true ? place + 1 : place, way,
			readerOf(one.by, one.by.interp)));
	}

	/** @return The same for an argument of the constructor of a class. */
	function made(type:Dynamic, place:Int, way:Way):Bool {
		while (type is ScriptedClass) {
			var by:ScriptedClass = cast type;
			var maker:Null<Piece> = by.outline().pieceOf('new');
			if (maker != null)
				return argument(by.outline().whole(maker), place, way, readerOf(by, by.interp));
			type = by.extending;
		}
		return false;
	}

	/** @return The same for what a function answers. */
	function answered(by:Null<Spot>, way:Way, reader:Origin):Bool {
		if (by == null)
			return false;

		var given:Way = into(ANSWER, way);
		if (!by.isWhole)
			return switch (by.e.e) {
				case EFunction(_, _, name, _, _) if (name != null): uses(by.e, name, by.whole(), given, reader);
				case _: goes(by, given, reader);
			}

		var name:Null<String> = reader.around?.outline().nameOf(by.e);
		return name != null && (member(name, given) || StringTools.startsWith(name, 'get_') && member(name.substr(4), way));
	}

	/**
	 * @param part A pattern, or a part of one.
	 * @param whole The pattern, which declares the names in it.
	 * @param within The piece of a script that is in.
	 * @param way The way to the number in what is held against the part.
	 * @param by Reads the types there.
	 * @return The same for what the names have that stand in it.
	 */
	function taken(part:Expr, whole:Expr, within:Spot, way:Way, by:Origin):Bool {
		return switch (part.e) {
			case EIdent(name) | EVar(name, _, _, _, _, _, _): uses(whole, name, within, way, by);
			case EParent(e) | EMeta(_, _, e) | ECheckType(e, _): taken(e, whole, within, way, by);
			case EBinop('=' | '|', a, b): taken(a, whole, within, way, by) || taken(b, whole, within, way, by);
			case EArrayDecl(parts): way.length > 0 && way[0] == null && Lambda.exists(parts, one -> taken(one, whole, within, way.slice(1), by));
			case EObject(fields): Lambda.exists(fields, field -> way[0] == field.name && taken(field.e, whole, within, way.slice(1), by));
			case ECall({e: EIdent(name) | EField(_, name, _)}, args):
				Lambda.exists([for (place in 0...args.length) place], place -> way[0] == '$name $place' && taken(args[place], whole, within, way.slice(1), by));
			case _: false;
		}
	}
}
