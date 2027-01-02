package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Frame;
import hxscript.compile.Kind;
import hxscript.runtime.Origin;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Site;
import hxscript.syntax.Spot;
import hxscript.types.TypeParams;

/**
 * Makes the body of one function ready for a compiler. What comes out says the same with less: every name is spelled in
 * full, every conversion is written down, and what needs statements of its own, such as a `switch` used as a value, stands
 * in front of what uses it.
 */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.runtime.Interp)
@:access(hxscript.runtime.Origin)
class Body {
	/** How often a function is done again before giving up on what its locals hold. */
	static inline var ROUNDS:Int = 64;

	/** The classes of the batch. */
	public var world(default, null):World;

	/** The class the function is declared in. */
	public var shape(default, null):Shape;

	/** Whether the function runs without an instance. */
	public var isStatic(default, null):Bool;

	/** The name of the function. */
	public var name(default, null):String;

	/** The member of the class that what is read is written in: the function, or a variable whose first value is part of the constructor. */
	public var member:String;

	/** What the names mean that are no locals. */
	public var names(default, null):Names;

	/** What the functions inside this one share with it. */
	public var frame(default, null):Frame;

	/** Makes values fit. */
	public var convert(default, null):Convert;

	/** Works out operators. */
	public var operators(default, null):Operators;

	/** Reaches fields and elements. */
	public var access(default, null):Access;

	/** Makes calls. */
	public var calls(default, null):Calls;

	/** Makes lists, maps, structures and functions. */
	public var literals(default, null):Literals;

	/** Makes loops. */
	public var loops(default, null):Loops;

	/** The argument that is the instance, and may be null, in the version of an inline method that takes it so, or null in any other function. */
	public var seat:Null<String> = null;

	/** Makes `switch` and `try`. */
	public var patterns(default, null):Patterns;

	/** Works with abstracts. */
	public var abstracts(default, null):Abstracts;

	/** Works with what is given for type parameters. */
	public var given(default, null):Params;

	/** Where statements go. */
	public var out:Array<Expr> = [];

	/** Where what is being read was written. */
	public var at:Position;

	/** How many accesses are still to be made straight to the storage, one for each `@:bypassAccessor` around. */
	public var bare:Int = 0;

	/** Whether `@:privateAccess` stands around what is read. */
	public var isAdmitted:Bool = false;

	/** The names of the type parameters of the function, which stand for no type. */
	public var params(default, null):Array<String> = [];

	/** What the function has to know of them while it runs, or null for nothing. */
	public var asks(default, null):Null<Asks> = null;

	/** The locals in reach. */
	var locals:Map<String, Local> = [];

	/** The locals in the order they were declared, and what had the name before. */
	var declared:Array<{name:String, before:Null<Local>}> = [];

	/** The names in what comes out that always hold the same. */
	var steady:Map<String, Bool> = [];

	/** What the function being read has to answer, or null when nothing is written about that. */
	var gives:Null<Kind> = null;

	/** What it answers, as far as it was read. */
	var answers:Kind = KNever;

	/** What stands for the answer of the outermost function while that is worked out, or null. */
	public var asked:Null<Slot> = null;

	/** How many functions are around what is read, with the outermost. */
	var inside:Int = 0;

	/** Whether what it answers is of that kind in any case. */
	var isAnswerSure:Bool = true;

	/** What a bare `return` answers. */
	var returned:Null<Term> = null;

	/** How many loops are around. */
	public var looping:Int = 0;

	/** Whether parameters declared to hold a packed list take one that is stored in another way. */
	public var isLoose:Bool = true;

	/** What is wrong, as far as it was read, which counts only when nothing is found out anymore. */
	var doubt:Null<Unsupported> = null;

	/** The parameters that have to be given a packed list, when `isLoose` is not set. */
	public var packed:Array<{id:String, of:Kind}> = [];

	/**
	 * @param world The classes of the batch.
	 * @param shape The class the function is declared in.
	 * @param isStatic Whether the function runs without an instance.
	 * @param name The name of the function.
	 */
	public function new(world:World, shape:Shape, isStatic:Bool, name:String) {
		this.world = world;
		this.shape = shape;
		this.isStatic = isStatic;
		this.name = name;
		member = name;
		names = new Names(world, shape, isStatic);
		convert = new Convert(this);
		operators = new Operators(this);
		access = new Access(this);
		calls = new Calls(this);
		literals = new Literals(this);
		loops = new Loops(this);
		patterns = new Patterns(this);
		abstracts = new Abstracts(this);
		given = new Params(this);
		at = {origin: shape.scope.position?.origin ?? shape.path, line: 0};
	}

	/** Brings the type parameters of the function it reads into reach. */
	public function open(fn:FunctionDecl):Void {
		params = fn.params ?? [];
		asks = fn.asks;
		given.fn = fn;
		given.isAsking = Params.areAsked(asks) || world.gapsOf(fn).length > 0;
	}

	/**
	 * Does something again until it finds out nothing anymore that it did not know when it began.
	 *
	 * @param e What it reads.
	 * @param work What it does.
	 * @return What comes out.
	 */
	public function settled<T>(e:Null<Expr>, work:Void->T):T {
		var isLoose:Bool = this.isLoose;
		frame = new Frame(e);
		var frame:Frame = this.frame;
		for (_ in 0...ROUNDS) {
			frame.start();
			this.isLoose = isLoose;
			bare = 0;
			isAdmitted = false;
			gives = null;
			returned = null;
			looping = 0;
			inside = 0;
			locals = [];
			declared = [];
			steady = [];
			out = [];
			answers = KNever;
			isAnswerSure = true;
			packed = [];

			doubt = null;
			var made:Null<T> = null;
			try {
				made = work();
			} catch (e:Unsupported) {
				if (!frame.isOutdated)
					throw e;
			}

			if (frame.isOutdated)
				continue;
			frame.isOver = true;
			if (doubt != null)
				throw doubt;
			return made;
		}

		throw new Unsupported('what the locals hold does not settle', e?.pos);
	}

	/**
	 * @param reason What cannot be compiled, unless something is still found out that makes it possible.
	 */
	public function doubtful(reason:String):Void {
		if (doubt == null)
			doubt = new Unsupported(reason, at);
	}

	/**
	 * @param e An expression.
	 * @return What it gives.
	 */
	public function kindOf(e:Expr):Kind {
		return settled(e, () -> value(e).kind);
	}

	/**
	 * @param fn A function without a written result.
	 * @return What it answers.
	 */
	public function answerOf(fn:FunctionDecl):Kind {
		return settled(fn.expr, () -> literals.compose(fn.args, world.parameters(fn.args, shape.scope), fn.expr, null).gives.kind);
	}

	/** @return What the function that is read answers, as far as it was read. */
	inline function answered():Kind {
		return answers == KNever ? KVoid : answers;
	}

	/**
	 * Reads what lies inside of a function with a result of its own.
	 *
	 * @param result What it has to answer, or null when nothing is written about that.
	 * @param bare What a `return` without a value answers, or null for nothing.
	 * @param work What reads it.
	 * @return What it answers, and whether that is so in any case.
	 */
	public function within(result:Null<Kind>, bare:Null<Term>, work:Void->Void):Finding {
		var givesBefore:Null<Kind> = gives;
		var answersBefore:Kind = answers;
		var isSureBefore:Bool = isAnswerSure;
		var returnedBefore:Null<Term> = returned;
		var loopingBefore:Int = looping;

		gives = result;
		answers = KNever;
		isAnswerSure = true;
		returned = bare;
		looping = 0;
		inside++;
		work();
		inside--;

		var found:Finding = {kind: answered(), isSure: isAnswerSure};
		gives = givesBefore;
		answers = answersBefore;
		isAnswerSure = isSureBefore;
		returned = returnedBefore;
		looping = loopingBefore;
		return found;
	}

	/** @return How many locals were declared so far, to give back to `restore`. */
	public inline function mark():Int {
		return declared.length;
	}

	/** Takes locals out of reach. */
	public function restore(mark:Int):Void {
		while (declared.length > mark) {
			var last = declared.pop();
			if (last.before == null)
				locals.remove(last.name);
			else
				locals.set(last.name, last.before);
		}
	}

	/**
	 * @param name What a local is called in the script.
	 * @return It, or null when there is none in reach.
	 */
	public inline function local(name:String):Null<Local> {
		return locals.get(name);
	}

	/** Brings a local into reach. */
	public function declare(name:String, local:Local):Local {
		local.name = name;
		declared.push({name: name, before: locals.get(name)});
		locals.set(name, local);
		if (local.isSteady && !local.isCell)
			steady.set(local.id, true);
		return local;
	}

	/**
	 * Makes a local and brings it into reach.
	 *
	 * @param name What it is called in the script.
	 * @param from What declares it.
	 * @param kind What it holds.
	 * @param isSure Whether it holds that in any case.
	 * @param isWritten Whether its type was written down.
	 * @return It.
	 */
	public function newLocal(name:String, from:{}, kind:Kind, isSure:Bool, isWritten:Bool):Local {
		var found:Null<Finding> = isWritten ? null : frame.finding(from);
		var made:Local = {
			id: frame.name(name),
			kind: found == null ? kind : found.kind,
			isSure: found == null ? isSure : found.isSure,
			from: from,
			isWritten: isWritten,
			isSteady: !frame.changes(name)
		};
		return declare(name, made);
	}

	/** Writes a statement. */
	public inline function put(def:ExprDef):Void {
		out.push({e: def, pos: at});
	}

	/**
	 * @param work Something that writes statements.
	 * @return What it wrote.
	 */
	public function aside(work:Void->Void):Array<Expr> {
		var before:Array<Expr> = out;
		out = [];
		work();
		var made:Array<Expr> = out;
		out = before;
		return made;
	}

	/** @return What `work` writes, in a block. */
	public function block(work:Void->Void):Expr {
		var from:Position = at;
		var old:Int = mark();
		var made:Array<Expr> = aside(work);
		restore(old);
		at = from;
		return {e: EBlock(made), pos: from};
	}

	/** @return A term for something that was just made up, where the script is being read. */
	public inline function make(def:ExprDef, kind:Kind, isSure:Bool = true):Term {
		return new Term(def, at, kind, isSure);
	}

	/** @return The word `null`. */
	public inline function nothing():Term {
		return make(EIdent('null'), KNothing);
	}

	/** @return A whole number. */
	public inline function whole(v:Int):Term {
		return make(EConst(CInt(v)), KInt);
	}

	/** @return A text. */
	public inline function text(v:String):Term {
		return make(EConst(CString(v)), KText);
	}

	/** @return `true` or `false`. */
	public inline function truth(v:Bool):Term {
		return make(EIdent(v ? 'true' : 'false'), KBool);
	}

	/** @return A call of one of the functions compiled scripts come with. */
	public function helper(name:String, args:Array<Term>, kind:Kind, isSure:Bool = true):Term {
		return make(ECall(mk(EField(mk(EIdent('@hxscript.runtime.Compiled')), name, false)), [for (arg in args) arg.e]), kind, isSure);
	}

	/** @return An expression where the script is being read. */
	public inline function mk(def:ExprDef):Expr {
		return {e: def, pos: at};
	}

	/** @return Where an expression is written, or null for one that was made here. */
	public inline function placeOf(e:Expr):Null<Spot> {
		return frame.placeOf(e, shape.type.outline());
	}

	/**
	 * @param e An expression.
	 * @param isHeld Whether that is what a script has there, and not what it is to Haxe, see `Origin.asHeld`.
	 * @return What it is by all that is written, or null when that does not tell.
	 */
	public function told(e:Expr, isHeld:Bool = false):Null<Kind> {
		var at:Null<Spot> = placeOf(e);
		var t:Null<CType> = at == null ? null : shape.origin.of(at);
		return t == null ? null : Types.kindOf(isHeld ? Origin.asHeld(t) : t, shape.scope);
	}

	/** @return Whether a calculation goes past what an `Int` holds, by the first of what is calculated with, see `Interp.goesPast`. */
	public function goesPast(e:Expr):Bool {
		var at:Null<Spot> = placeOf(e);
		return at != null && shape.type.interp.goesPast(e, at);
	}

	/** @return Whether a calculation with a declared `Float` goes between bits, by the first of what is calculated with, see `Interp.isHashed`. */
	public function isHashed(e:Expr):Bool {
		var at:Null<Spot> = placeOf(e);
		return at != null && shape.type.interp.isHashed(e, at);
	}

	/**
	 * @param given A value that is put where no type is written.
	 * @param e It as it is written.
	 * @param isSought Whether it is only looked for there: what comes out of `Dynamic` may be another object then.
	 * @param isKeyed Whether a map gets it by its key, which Haxe lets have the word null and makes it 0 as well.
	 * @return It with 0 or false in the place of null where Haxe has a number or a truth value, see `Origin.firm`. One out of
	 *         `Dynamic` is what was first there, see `Origin.taken`.
	 */
	public function firmed(given:Term, e:Expr, isSought:Bool = false, isKeyed:Bool = false):Term {
		var isBox:Bool = Types.isAbstract(given.kind);
		var mayBeNull:Bool = Types.isOpen(given.kind) || given.kind.match(KNull(KInt | KFloat | KBool)) || Types.isBasic(given.kind) && !given.isSure;
		if (given.kind == KNothing ? !isKeyed && Spot.isNothing(e) : !isBox && !mayBeNull)
			return given;

		var at:Null<Spot> = placeOf(e);
		var isReleased:Bool = Types.isAnything(given.kind);
		var t:Null<CType> = at == null ? null : isBox || isReleased ? shape.origin.taken(at) : shape.origin.firm(at);
		if (t == null)
			return isReleased ? filledIn(given, e) : given;
		if (given.kind == KNothing)
			return filledAs(given, t);

		if (!isBox && Origin.isPart(Origin.solid(t))) {
			var number:Term = isReleased ? helper('toNumber', [given], KUnknown, false) : convert.open(given);
			return shape.origin.firm(at) == null ? number : helper('filled', [number, whole(0)], KUnknown, false);
		}

		var kind:Kind = Types.kindOf(isBox ? t : Origin.asHeld(t), shape.scope);
		if (isReleased && isSought && !Types.isBasic(Types.solid(kind)) && kind != KText)
			return given;
		if (isReleased) {
			if (Types.isBasic(Types.solid(kind)))
				return convert.to(given, shape.origin.firm(at) == null ? KNull(Types.solid(kind)) : Types.solid(kind));
			return convert.to(given, Types.isAbstract(kind) && Origin.isFilledIn(at) ? KNull(kind) : kind);
		}
		if (!isBox)
			return convert.filled(given, kind);
		if (Types.isSameAbstract(given.kind, kind) ? !given.kind.match(KNull(_)) || !Types.isFilled(kind) || shape.origin.firm(at) == null : abstracts.fits(given.kind, kind) != Yes)
			return given;
		return convert.to(given, kind);
	}

	/**
	 * @param given A value that is put or given where no type is written.
	 * @param e It as it is written.
	 * @return It with 0 or false in the place of null where Haxe has a number or a truth value, see `Origin.firm`. Anything else stays what it is.
	 */
	public function filledIn(given:Term, e:Expr):Term {
		var at:Null<Spot> = given.kind == KNothing ? null : placeOf(e);
		var t:Null<CType> = at == null ? null : shape.origin.firm(at);
		return t == null ? given : filledAs(given, t);
	}

	/** @return A value with 0 or false in the place of null, as a type of numbers or truth values has it. */
	function filledAs(given:Term, t:CType):Term {
		var none:Term = Origin.isPart(Origin.solid(t)) ? whole(0) : convert.unset(Types.kindOf(t, shape.scope), true);
		return given.kind == KNothing ? none : helper('filled', [convert.open(given), none], Types.solid(given.kind), false);
	}

	/**
	 * @param made What comes from something which only has numbers or truth values to Haxe.
	 * @param from What a loop goes over, or with `isBack` the element that something was assigned to.
	 * @param isBack Whether it is what the assignment gives, see `Origin.firmBack`, and not what the loop takes, see `Origin.firmStep`.
	 * @return It with 0 or false in the place of null.
	 */
	public function withoutNull(made:Term, from:Expr, isBack:Bool):Term {
		var at:Null<Spot> = placeOf(from);
		var t:Null<CType> = at == null ? null : isBack ? shape.origin.firmBack(at) : shape.origin.firmStep(at);
		return t == null ? made : filledAs(made, t);
	}

	/** @return Whether Haxe puts null from there into a list or a map as it is, see `Origin.isHandedOn`. */
	public function isHandedOn(e:Expr):Bool {
		var at:Null<Spot> = placeOf(e);
		return at != null && shape.origin.isHandedOn(at);
	}

	/**
	 * @param e What a function does.
	 * @param arg One of its arguments that says no type.
	 * @return Whether it compares that with null, or gives it the word.
	 */
	public function isAsked(e:Expr, arg:Argument):Bool {
		var at:Null<Spot> = placeOf(e);
		return at != null && !at.isWhole && shape.origin.isArgumentAsked(at.out(1), arg.name);
	}

	/** @return What a function takes that the script hands on by its name, by what it does, see `Origin.passedOn`, or null for any other. */
	public function passedOn(args:Array<Argument>, e:Expr):Null<Array<Null<CType>>> {
		if (!Lambda.exists(args, arg -> arg.t == null && arg.value == null && arg.rest != true))
			return null;

		var at:Null<Spot> = placeOf(e);
		return at == null || at.isWhole ? null : shape.origin.passedOn(at.out(1));
	}

	/** @return What a variable without a written type holds that begins with something, by what a script does with it later. */
	function begun(kind:Kind, e:Expr, name:String):Kind {
		if (kind == KNothing)
			return begunBare(e) ?? kind;

		var at:Null<Spot> = switch (Types.solid(kind)) {
			case KInt | KFloat | KBool | KArray(_, _) | KMap(_, _): placeOf(e);
			case _: null;
		}
		if (at == null || shape.origin.putInto(at, name) == 0)
			return kind;

		var levels:Int = shape.origin.nulledBy(at, name);
		return levels == 0 ? Types.loosened(kind) : Types.holding(kind, levels);
	}

	/** @return What a variable holds that begins with null, where Haxe makes something else of what is put into that. Null where it does not, or nothing tells. */
	function begunBare(e:Expr):Null<Kind> {
		var at:Null<Spot> = placeOf(e);
		var t:Null<CType> = at == null ? null : shape.origin.variable(at);
		var kind:Kind = t == null ? KUnknown : Types.kindOf(Origin.asHeld(t), shape.scope);
		return Types.solid(kind) == KFloat || Types.holdsAbstract(kind) && !Types.holdsOpen(kind) ? Types.nullable(kind) : null;
	}

	/**
	 * @param args What a function in this one takes, as it is written.
	 * @param e What it does.
	 * @return What it takes. An argument without a type takes values of an abstract where all that is written tells that, also
	 *         where the function is handed on, see `Origin.argument`.
	 */
	public function taking(args:Array<Argument>, e:Expr):Array<Parameter> {
		var params:Array<Parameter> = world.parameters(args, shape.scope);
		var at:Null<Spot> = Shapes.any ? placeOf(e) : null;
		if (at == null || at.isWhole)
			return params;

		for (i => param in params)
			if (args[i].t == null && args[i].value == null && args[i].rest != true && Types.isUnknown(param.kind)) {
				var t:Null<CType> = shape.origin.argument(args[i], at.out(1));
				var kind:Kind = t == null ? KUnknown : Types.kindOf(t, shape.scope);
				if (Types.holdsAbstract(kind) && !Types.isOpen(kind) && !Types.holdsOpen(kind))
					param.kind = param.opt ? Types.nullable(kind) : kind;
			}
		return params;
	}

	/** @return Whether reading a term again, or later, gives the same. */
	public function isSteady(term:Term):Bool {
		return switch (term.e.e) {
			case EConst(CReg(_, _)): false;
			case EConst(_): true;
			case EIdent(id): id == 'null' || id == 'true' || id == 'false' || id == 'this' || id == seat || id.charAt(0) == '@' || steady.exists(id);
			case _: false;
		}
	}

	/**
	 * @param term A value.
	 * @return It in a form that can be read more than once.
	 */
	public inline function hold(term:Term):Term {
		return isSteady(term) ? term : heldAt(term, out.length);
	}

	/** @return An expression that gives later what one that is ready for a compiler gives now. */
	public function keepLater(e:Expr):Expr {
		var id:String = frame.temporary();
		steady.set(id, true);
		out.push({e: EVar(id, e.t, e), pos: e.pos});
		return {e: EIdent(id), pos: e.pos, t: e.t};
	}

	/** Puts a value into a local of its own, in front of what was written from `index` on. */
	public function heldAt(term:Term, index:Int):Term {
		var id:String = frame.temporary();
		steady.set(id, true);
		out.insert(index, {e: EVar(id, term.e.t, term.e), pos: term.e.pos});
		return term.kept(EIdent(id));
	}

	/**
	 * Makes a local that is filled in later, on more than one way.
	 *
	 * @param kind What it holds.
	 * @param isSure Whether it holds that in any case.
	 * @return It.
	 */
	public function later(kind:Kind, isSure:Bool):Term {
		var id:String = frame.temporary();
		steady.set(id, true);
		var made:Term = make(EIdent(id), kind, isSure);
		put(EVar(id, made.e.t, convert.unset(kind, isSure).e));
		return made;
	}

	/** Writes what fills in a local. */
	public inline function fill(into:Term, with:Term):Void {
		put(EBinop('=', into.e, with.e));
	}

	/**
	 * Reads several expressions, one after the other. Where a later one needs statements, what the earlier ones gave is
	 * kept in locals, so that nothing gets ahead of them.
	 *
	 * @param reads What reads them.
	 * @return What each gives.
	 */
	public function several(reads:Array<Void->Term>):Array<Term> {
		var terms:Array<Term> = [];
		for (read in reads) {
			var mark:Int = out.length;
			terms.push(read());
			keep(terms, terms.length - 1, mark);
		}
		return terms;
	}

	/** Keeps the first `count` of some terms in locals when anything was written since `mark`. */
	public function keep(terms:Array<Term>, count:Int, mark:Int):Void {
		if (out.length == mark)
			return;

		for (i in 0...count)
			if (!isSteady(terms[i])) {
				terms[i] = heldAt(terms[i], mark);
				mark++;
			}
	}

	/**
	 * Reads an expression as a statement.
	 *
	 * @param e The expression.
	 */
	public function run(e:Null<Expr>):Void {
		if (e == null)
			return;

		at = e.pos;
		switch (e.e) {
			case EBlock(list):
				var inner:Expr = block(function():Void {
					for (part in list)
						run(part);
				});
				out.push(inner);
			case EParent(inner):
				run(inner);
			case EVar(name, t, init, get, set, isFinal, isStatic):
				variable(e, name, t, init, get, set, isFinal == true, isStatic == true);
			case EFunction(args, body, name, ret) if (name != null):
				literals.named(e, args, body, name, ret);
			case EIf(cond, yes, no):
				var test:Expr = condition(cond);
				at = e.pos;
				var then:Expr = block(() -> run(yes));
				put(EIf(test, then, no == null ? null : block(() -> run(no))));
			case EWhile(cond, body):
				loops.whileLoop(cond, () -> run(body));
			case EDoWhile(cond, body):
				loops.doWhileLoop(cond, () -> run(body));
			case EFor(name, it, body):
				loops.forLoop(e, name, it, () -> run(body));
			case EForGen(it, body):
				loops.forPairs(e, it, () -> run(body));
			case EBreak:
				if (looping == 0)
					throw new Unsupported('break outside of a loop', e.pos);
				put(EBreak);
			case EContinue:
				if (looping == 0)
					throw new Unsupported('continue outside of a loop', e.pos);
				put(EContinue);
			case EReturn(inner):
				answer(inner);
			case EThrow(inner):
				var raised:Term = value(inner);
				at = e.pos;
				if (raised.kind != KNever)
					put(EThrow(convert.open(raised).e));
			case ESwitch(subject, cases, def):
				patterns.choose(subject, cases, def, run);
			case ETry(body, name, t, caught, extra):
				patterns.attempt(body, name, t, caught, extra, run);
			case ETernary(cond, yes, no):
				run({e: EIf(cond, yes, no), pos: e.pos});
			case EBinop('=', target, v):
				drop(access.assign(target, v, true));
			case EMeta(name, _, inner) if (name != ':bypassAccessor'):
				admitted(name, () -> run(inner));
			case EUnop(op = '++' | '--', isPrefix, target):
				drop(access.step(target, isPrefix, op == '++' ? 1 : -1, true));
			case EDecl(_) | EImport(_, _) | EUsing(_):
				throw new Unsupported('a declaration inside a function', e.pos);
			case _:
				drop(value(e));
		}
	}

	/** Writes a value nobody asked for, when working it out does something. */
	public function drop(term:Term):Void {
		for (e in remains(term.e))
			out.push(e);
	}

	/** @return What is left to do of a value nobody asked for. */
	static function remains(e:Expr):Array<Expr> {
		return switch (e.e) {
			case EIdent(_) | EConst(_) | EFunction(_, _, _, _, _):
				[];
			case ETernary(cond, yes, no):
				var taken:Array<Expr> = remains(yes);
				var other:Array<Expr> = remains(no);
				if (taken.length == 0 && other.length == 0)
					remains(cond);
				else
					[{e: EIf(cond, {e: EBlock(taken), pos: yes.pos}, other.length == 0 ? null : {e: EBlock(other), pos: no.pos}), pos: e.pos}];
			case ECheckType(inner, _) | ECast(inner, _):
				remains(inner);
			case _:
				[e];
		}
	}

	/** Reads `return`. */
	function answer(e:Null<Expr>):Void {
		var from:Position = at;
		if (e == null) {
			if (returned == null)
				note(KVoid, true);
			put(EReturn(returned == null ? null : returned.e));
			return;
		}

		var wanted:Null<Kind> = gives != null ? Types.loosened(gives) : Types.holdsAbstract(answers) ? Types.loosened(Types.solid(answers)) : null;
		var given:Term = value(e, wanted);
		at = from;
		if (given.kind == KNever)
			return;
		if (gives == null) {
			given = firmed(given, e);
			if (wanted != null && Types.isAbstract(wanted) && !Types.isAbstract(given.kind) && given.kind != KNothing
				&& abstracts.fits(toldOf(given, wanted) ?? given.kind, wanted) == Yes)
				given = convert.to(given, wanted);
		}

		if (gives == KVoid || returned != null || given.kind == KVoid) {
			drop(given);
			note(KVoid, true);
			put(EReturn(returned == null ? null : returned.e));
			return;
		}

		if (gives == null) {
			note(given.kind, given.isSure);
			put(EReturn(convert.open(given).e));
		} else {
			put(EReturn(convert.to(given, wanted).e));
		}
	}

	/** Takes note of what the function answers. */
	function note(kind:Kind, isSure:Bool):Void {
		answers = answers == KVoid && kind != KVoid ? Types.nullable(kind) : (kind == KVoid && answers != KNever && answers != KVoid ? Types.nullable(answers) : Types.join(answers, kind));
		isAnswerSure = isAnswerSure && isSure;
		if (asked != null && inside == 1)
			asked.tell(answers);
	}

	/** Reads the declaration of a local. */
	function variable(e:Expr, name:String, t:Null<CType>, init:Null<Expr>, get:Null<String>, set:Null<String>, isFinal:Bool, isStatic:Bool):Void {
		if (isStatic) {
			keepStatic(e, name, t, init, isFinal);
			return;
		}

		var kind:Null<Kind> = t == null ? null : Types.kindOf(t, shape.scope);
		var found:Null<Finding> = t == null ? frame.finding(e) : null;
		var given:Null<Term> = init == null ? null : value(init, kind ?? found?.kind);
		at = e.pos;

		if (given != null && given.kind == KNever)
			given = nothing();

		var made:Local;
		if (kind != null) {
			given = given == null ? convert.unset(kind, true) : convert.to(given, kind);
			kind = frame.finding(e)?.kind ?? (Types.isLoose(given.kind, kind) ? Types.loosened(kind) : kind);
			made = newLocal(name, e, kind, true, true);
		} else {
			if (given == null)
				given = nothing();
			else if (given.kind == KVoid)
				throw new Unsupported('$name is given the result of something that has none', e.pos);

			made = newLocal(name, e, begun(given.kind, e, name), given.isSure, false);
			given = fitted(made, given);
		}

		made.isFinal = isFinal;
		made.get = get;
		made.set = set;
		if (get != null || set != null)
			made.isSteady = false;

		if (made.isCell)
			put(EVar(made.id, null, mk(EArrayDecl([given.e]))));
		else
			put(EVar(made.id, slotOf(made), given.e));
	}

	/** Reads the declaration of a static local, which is a static no script can name. */
	function keepStatic(e:Expr, name:String, t:Null<CType>, init:Null<Expr>, isFinal:Bool):Void {
		var kind:Null<Kind> = t == null ? null : Types.kindOf(t, shape.scope);
		var given:Kind = kind ?? (init == null ? KUnknown : begun(Types.kept(new Body(world, shape, isStatic, member).kindOf(init)), e, name));
		var field:String = '${this.name}@$name@${frame.statics.length}';

		frame.statics.push({
			name: field,
			meta: [],
			access: [AStatic, APrivate],
			kind: KVar({get: null, set: null, expr: init, type: t, isFinal: null})
		});

		var made:Local = newLocal(name, e, given, kind != null, true);
		made.isSteady = false;
		made.isFinal = isFinal;
		made.kept = field;
	}

	/** @return The type a local is declared with in what comes out. */
	public inline function slotOf(local:Local):Null<CType> {
		return local.isSure ? Types.written(local.kind) : null;
	}

	/**
	 * Makes a value fit a local it is put into. Of one without a written type, what it holds is found out that way.
	 *
	 * @param local The local.
	 * @param given The value.
	 * @return The value in the form the local takes.
	 */
	public function fitted(local:Local, given:Term):Term {
		if (local.isWritten || Types.isAbstract(local.kind) && !Types.isSameAbstract(local.kind, given.kind) && given.kind != KNothing) {
			given = convert.to(given, local.kind);
			if (Types.isLoose(given.kind, local.kind)) {
				local.kind = Types.loosened(local.kind);
				frame.decide(local.from, local.kind, true);
			}
			return given;
		}

		if (Types.isAbstract(given.kind) && !Types.isAbstract(local.kind) && !Types.isOpen(local.kind) && abstracts.fits(given.kind, local.kind) == Yes)
			given = convert.to(given, local.kind);

		if (local.kind == KNothing) {
			if (given.kind != KNothing) {
				local.kind = Types.nullable(given.kind);
				local.isSure = given.isSure;
				frame.decide(local.from, local.kind, local.isSure);
			}
			return given;
		}

		var isFloat:Bool = Types.solid(local.kind) == KFloat;
		if (isFloat && given.isSure && given.kind == KInt)
			return convert.to(given, KFloat);

		var joined:Kind = mixed(local.kind, given.kind);
		var isSure:Bool = local.isSure && given.isSure && joined != KUnknown;
		if (!Types.same(joined, local.kind) || isNullable(joined) != isNullable(local.kind) || isSure != local.isSure) {
			frame.decide(local.from, joined, isSure);
			local.kind = joined;
			local.isSure = isSure;
		}

		return convert.open(given);
	}

	/** What a local holds that is given two different things. */
	static function mixed(a:Kind, b:Kind):Kind {
		if (b == KNothing)
			return Types.isBasic(a) ? Types.nullable(a) : a;

		return switch ([Types.solid(a), Types.solid(b)]) {
			case [KInt, KFloat] | [KFloat, KInt]: KUnknown;
			case [KUnknown, _] | [_, KUnknown]: KUnknown;
			case [KAny, _] | [_, KAny]: KAny;
			case [KSealed, _] | [_, KSealed]: KSealed;
			case [KMap(KUnknown, x), KMap(_, y)]: KMap(KUnknown, Types.join(x, y));
			case [x, y] if (!isNullable(a) && isNullable(b) && !Types.isBasic(y)): Types.join(a, y);
			case _: Types.join(a, b);
		}
	}

	static inline function isNullable(kind:Kind):Bool {
		return kind.match(KNull(_));
	}

	/**
	 * Reads an expression for its value.
	 *
	 * @param e The expression.
	 * @param want What is wanted in its place, which tells what a literal or the name of a constructor means.
	 * @return What it gives. Nothing in it needs a statement anymore.
	 */
	public function value(e:Expr, ?want:Kind):Term {
		var from:Position = at;
		at = e.pos;
		var made:Term = asParameter(e, asGiven(e, read(e, want)));
		at = from;
		return switch (made.kind) {
			case KCallable(_, _) if (want != null && Types.isFree(made.kind)): tuned(made, want);
			case _ if (want != null && Types.isAbstract(want) && (isGathered(made.kind) && Origin.isBrought(e) || isUndecided(e, made.kind, want))):
				made.beside(toldBeside(e, made.kind));
			case _ if (Types.isPartly(made.kind) && Origin.speaksFor(e)): made.writtenAs(e);
			case _: made;
		}
	}

	/** @return Something that is read, out of `Dynamic` where it may be such a value that is not of the type Haxe has for it, see `Origin.isGivenAnything`. */
	function asGiven(e:Expr, made:Term):Term {
		if (made.isSure || Types.isAnything(made.kind) || !Types.isBasic(Types.solid(made.kind)) && !Types.isOpen(made.kind) || !Origin.isBrought(e))
			return made;

		var place:Null<Spot> = placeOf(e);
		return place != null && shape.origin.isGivenAnything(place) ? made.as(KAny, false) : made;
	}

	/**
	 * @return Something that is read, with 0 or false in the place of null where it is declared with nothing but a type parameter
	 *         that stands for a number or a truth value there, see `Origin.firmRead`. A text in a part of a structure stays one.
	 */
	public function asParameter(e:Expr, made:Term):Term {
		if (!TypeParams.any && !Site.parts)
			return made;
		switch (made.kind) {
			case KNothing | KVoid | KNever: return made;
			case KArray(_, _):
			case _ if (made.isSure): return made;
			case _:
		}

		var place:Null<Spot> = placeOf(e);
		if (place == null)
			return made;
		var t:Null<CType> = made.isSure ? null : shape.origin.firmRead(place);
		if (t == null)
			return closed(made, shape.origin.firmList(place));
		var kind:Kind = Types.kindOf(t, shape.scope);
		if (!Types.isOpen(made.kind) && !Types.same(Types.solid(made.kind), Types.solid(kind)))
			return made;
		if (shape.origin.isStructurePart(place))
			return asPart(made, kind);
		var held:Kind = Types.plain(kind);
		if (!Types.isBasic(Types.solid(held)))
			return filledAs(made, t);
		var given:Term = convert.to(convert.open(made).as(KAny, false), held);
		return given.as(kind, given.isSure);
	}

	/**
	 * @param made A part of a structure that is read.
	 * @param kind What it is declared as: a number or a truth value, or an abstract over one.
	 * @return It as that, where it is a number, a truth value or null.
	 */
	public function asPart(made:Term, kind:Kind):Term {
		var held:Kind = Types.plain(kind);
		if (!Types.isBasic(Types.solid(held)))
			return made;
		return Types.isAbstract(kind) ? convert.given(convert.open(made), held).as(kind, false) : convert.given(made, kind);
	}

	/** @return A list that is read with what is in it as a type has it, or as it is for null. */
	function closed(made:Term, t:Null<CType>):Term {
		if (t == null)
			return made;
		var kind:Kind = Types.kindOf(t, shape.scope);
		return helper('closed', [convert.open(made), convert.unset(kind, true), truth(kind == KInt)], made.kind, false);
	}

	/** @return Whether something out of `Dynamic` stays what it is where it is given or assigned, see `Origin.isLeftThere`. */
	public function isLeftThere(e:Expr):Bool {
		var place:Null<Spot> = TypeParams.any ? placeOf(e) : null;
		return place != null && shape.origin.isLeftThere(place);
	}

	/** @return Whether null stays null that is written for a part of a structure, see `Origin.isPartBare`. */
	public function isPartBare(e:Expr):Bool {
		var place:Null<Spot> = TypeParams.any ? placeOf(e) : null;
		return place != null && shape.origin.isPartBare(place);
	}

	/** @return What something is by all that is written, or as far as its kind says it where that does not tell. */
	function toldBeside(e:Expr, kind:Kind):Kind {
		var put:Kind = Types.begun(kind);
		return Types.completed(told(e) ?? put, put);
	}

	/**
	 * @param term A value.
	 * @param want The abstract it is converted to, or null where it is held against what several functions take.
	 * @return What it is by the rest of the script, where its kind leaves that open, or null.
	 */
	public function toldOf(term:Term, want:Null<Kind>):Null<Kind> {
		return term.told ?? (term.from != null && isUndecided(term.from, term.kind, want) ? toldBeside(term.from, term.kind) : null);
	}

	/** @return Whether an abstract may take a literal or a calculation for several things, and this pass does not know which of them it is. */
	function isUndecided(e:Expr, kind:Kind, want:Null<Kind>):Bool {
		return Types.isPartly(kind) && Origin.speaksFor(e) && switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isUndecided(inner, kind, want);
			case EArrayDecl(_): want == null || abstracts.wishedList(want) == null;
			case EObject(_): want == null || abstracts.wish(want, one -> one.match(KStructure(_))) == null;
			case _: true;
		}
	}

	/** @return Whether Haxe may know more of it than this pass, which goes by what is put into a list and not by how that is used. */
	static function isGathered(kind:Kind):Bool {
		return Types.isVague(kind) || Types.solid(kind).match(KArray(_, _) | KMap(_, _));
	}

	/** @return A function with type parameters of its own as one that takes and gives what is wanted in its place. */
	static function tuned(made:Term, want:Kind):Term {
		switch ([made.kind, Types.solid(want)]) {
			case [KCallable(takes, gives), KCallable(asked, answer)]:
				var known:Map<String, Kind> = [];
				for (i => param in takes)
					if (i < asked.length)
						Types.infer(param.kind, asked[i].kind, known);
				Types.infer(gives, answer, known);
				return made.as(Types.substitute(made.kind, known), made.isSure);
			case _:
				return made;
		}
	}

	/** @return Something that was made, of which its uses tell what it does not say itself. */
	function left(e:Expr, made:Term, isAll:Bool):Term {
		return switch (made.kind) {
			case KArray(_, _) | KMap(_, _) | KClass(_, _) | KHost(_, _) | KNull(_): made.as(world.opened(e, made.kind, frame, isAll, () -> told(e)), made.isSure);
			case _: made;
		}
	}

	function read(e:Expr, want:Null<Kind>):Term {
		return switch (e.e) {
			case EConst(CInt(v)): whole(v);
			case EConst(CFloat(v)): make(EConst(CFloat(v)), KFloat);
			case EConst(CString(v, _)): text(v);
			case EConst(CReg(pattern, options)): make(EConst(CReg(pattern, options)), KHost('EReg', []));
			case EIdent(name): ident(name, want);
			case EParent(inner): value(inner, want);
			case EField(_, _, _): access.field(e, want);
			case EArray(_, _) if (Access.isSafe(e)): access.safely(e, want);
			case EArray(owner, index): access.element(owner, index).read();
			case EBinop(op, a, b): operators.binary(op, a, b, want);
			case EUnop(op, isPrefix, a): operators.unary(op, isPrefix, a, want);
			case ECall(callee, args): left(e, calls.call(callee, args, want), false);
			case ENew(path, args): left(e, calls.construct(path, args, want, e), true);
			case EArrayDecl(list): left(e, literals.list(list, abstracts.wishedList(want)), false);
			case EObject(fields): literals.structure(fields, abstracts.wish(want, kind -> kind.match(KStructure(_))));
			case EFunction(args, body, name, ret):
				if (name == null) {
					var wished:Null<Kind> = abstracts.wish(want, kind -> kind.match(KCallable(_, _)));
					literals.closure(args, body, ret, want != null && wished == null ? told(e) : wished);
				} else {
					run(e);
					access.local(local(name)).read();
				}
			case EIf(cond, yes, no) | ETernary(cond, yes, no): either(cond, yes, no, want);
			case EBlock(list): last(list, want);
			case ECheckType(inner, t):
				var kind:Kind = Types.kindOf(t, shape.scope);
				ExprTools.isNewOf(inner, t) ? value(inner, kind == KUnknown ? want : kind) : convert.to(value(inner, kind), kind);
			case ECast(inner, null):
				var given:Term = convert.open(value(inner, want != null && Types.isAbstract(want) && ExprTools.isChoice(inner) ? null : want));
				given.kind == KNever ? given : (want != null && Types.isAbstract(want) ? abstracts.asItIs(given.as(KAny, false), want) : given.as(KAny, false));
			case ECast(inner, t):
				convert.castTo(value(inner, Types.kindOf(t, shape.scope)), Types.kindOf(t, shape.scope));
			case EMeta(name, _, inner): marked(name, inner, want);
			case ESwitch(subject, cases, def):
				gathered(want, function(give:Expr->Void):Void {
					patterns.choose(subject, cases, def, give, true);
				});
			case ETry(body, name, t, caught, extra):
				gathered(want, function(give:Expr->Void):Void {
					patterns.attempt(body, name, t, caught, extra, give);
				});
			case EReturn(_) | EThrow(_) | EBreak | EContinue:
				run(e);
				make(EIdent('null'), KNever);
			case EVar(_, _, _, _, _, _, _) | EWhile(_, _) | EDoWhile(_, _) | EFor(_, _, _) | EForGen(_, _):
				run(e);
				nothing();
			case EDecl(_) | EImport(_, _) | EUsing(_):
				throw new Unsupported('a declaration inside a function', e.pos);
		}
	}

	/** @return What `work` gives, which may use what is private when the metadata around it says so. */
	function admitted<T>(name:String, work:Void->T):T {
		var before:Bool = isAdmitted;
		isAdmitted = before || name == ':privateAccess';
		var made:T = work();
		isAdmitted = before;
		return made;
	}

	/** Reads what is marked with metadata. */
	function marked(name:String, inner:Expr, want:Null<Kind>):Term {
		if (name != ':bypassAccessor')
			return admitted(name, () -> value(inner, want));

		var before:Int = bare;
		bare = before + 1;
		var made:Term = value(inner, want);
		bare = before;
		return made;
	}

	/** Reads a list of statements for the value of the last one. */
	function last(list:Array<Expr>, want:Null<Kind>):Term {
		if (list.length == 0)
			return nothing();

		var old:Int = mark();
		for (i in 0...list.length - 1)
			run(list[i]);

		var made:Term = value(list[list.length - 1], want);
		restore(old);
		return made;
	}

	/** Reads a name. */
	function ident(name:String, want:Null<Kind>):Term {
		var known:Null<Local> = local(name);
		if (known != null)
			return access.local(known).read();

		switch (name) {
			case 'null':
				return nothing();
			case 'true' | 'false':
				return truth(name == 'true');
			case 'this':
				return self();
			case 'super':
				throw new Unsupported('super by itself', at);
			case 'abstract':
				return abstracts.self();
			case _:
		}

		var own:Null<Names.Named> = names.own(name);
		if (own == null && want != null) {
			var expected:Null<Term> = access.constructorIn(want, name);
			if (expected != null)
				return expected;
		}

		if (own == null && given.has(name) && !shape.scope.imports.exists(name) && !shape.scope.variables.exists(name))
			return given.constant(name);
		return access.named(name, own ?? names.value(name)).read();
	}

	/** @return Whether the access being made is one that goes straight to the storage. */
	public function takeBare():Bool {
		if (bare == 0)
			return false;
		bare--;
		return true;
	}

	/** @return The instance the function runs on. */
	public function self():Term {
		if (isStatic)
			throw new Unsupported('this in a static function', at);
		return make(EIdent(seat ?? 'this'), KClass(shape.type, ownParams()));
	}

	/** @return Whether a term is the instance the function runs on. */
	public function isSelf(term:Term):Bool {
		return switch (term.e.e) {
			case EIdent(id): id == 'this' || id == seat;
			case _: false;
		}
	}

	/** @return The type parameters of the class the function is written in. */
	function ownParams():Array<Kind> {
		return [for (param in shape.declaration().params ?? []) KParameter(param)];
	}

	/**
	 * @param holder The class the function is written in, or one of its bases.
	 * @return What the instance the function runs on gives for the type parameters of that.
	 */
	public function paramsAt(holder:Shape):Array<Kind> {
		return Types.asBase(shape.type, ownParams(), holder.type) ?? [];
	}

	/** @return Whether a term is something that is never null. */
	public function isPresent(term:Term):Bool {
		return switch (term.e.e) {
			case EIdent('this') | ENew(_, _) | EConst(_) | EObject(_) | EArrayDecl(_) | EFunction(_, _, _, _, _): true;
			case EIdent(id): id.charAt(0) == '@';
			case _: term.isSure && Types.isBasic(term.kind);
		}
	}

	/** Reads something that has to hold, and gives a `Bool`. */
	public function condition(e:Expr):Expr {
		var given:Term = value(e, KBool);
		return convert.holds(given).e;
	}

	/**
	 * Reads one of several expressions something is chosen from.
	 *
	 * @param e The expression.
	 * @param want What is wanted in its place, if that is known.
	 * @return What it gives. What comes out of `Dynamic` is what Haxe makes of it beside the others, see `Origin.taken`.
	 */
	public function branch(e:Expr, want:Null<Kind>):Term {
		var given:Term = value(e, want);
		return Types.isAnything(given.kind) ? firmed(given, e) : given;
	}

	/** Reads `if` or `?:` for its value. */
	function either(cond:Expr, yes:Expr, no:Null<Expr>, want:Null<Kind>):Term {
		var from:Position = at;
		var test:Expr = condition(cond);
		at = from;

		var left:Null<Term> = null;
		var right:Null<Term> = null;
		var leftOut:Array<Expr> = aside(() -> left = branch(yes, want));
		var rightOut:Array<Expr> = aside(() -> right = no == null ? nothing() : branch(no, want));
		return joined(test, {out: leftOut, term: left}, {out: rightOut, term: right}, want);
	}

	/**
	 * Puts two ways to a value together.
	 *
	 * @param test What decides which way is taken.
	 * @param yes The first way.
	 * @param no The second way.
	 * @param want What is wanted in this place, if that is known.
	 * @return The value.
	 */
	public function joined(test:Expr, yes:Way, no:Way, want:Null<Kind>):Term {
		var kind:Kind = settle([yes, no], want);
		var isSure:Bool = isSettled(yes, want) && isSettled(no, want) && kind != KUnknown;

		if (yes.out.length == 0 && no.out.length == 0 && yes.term.kind != KNever && no.term.kind != KNever)
			return make(ETernary(test, yes.term.e, no.term.e), kind, isSure);

		var made:Term = kind == KNever ? make(EIdent('null'), KNever) : later(kind, isSure);
		for (way in [yes, no])
			if (way.term.kind != KNever)
				way.out.push(mk(EBinop('=', made.e, way.term.e)));

		put(EIf(test, mk(EBlock(yes.out)), mk(EBlock(no.out))));
		return made;
	}

	static function isSettled(way:Way, want:Null<Kind>):Bool {
		return way.term.isSure || way.term.kind == KNever;
	}

	/** Makes what several ways give fit each other, and tells what that is. */
	function settle(ways:Array<Way>, want:Null<Kind>):Kind {
		var kind:Kind = KNever;
		for (way in ways) {
			way.out = way.out.concat(aside(() -> way.term = convert.loosely(way.term, want)));
			kind = Types.join(kind, way.term.kind);
		}

		var target:Kind = want == null || Types.isOpen(want) || want == KVoid ? kind : want;
		if (kind == KNever)
			return KNever;

		var told:Kind = target == want && Types.isFree(want) ? Types.learned(want, [for (way in ways) way.term.kind]) : target;
		for (way in ways)
			if (way.term.kind != KNever)
				way.out = way.out.concat(aside(() -> way.term = want == target ? convert.to(way.term, target) : convert.towards(way.term, target)));

		return told;
	}

	/**
	 * Reads something whose value comes out of statements, on more than one way.
	 *
	 * @param want What is wanted in this place, if that is known.
	 * @param work Reads it, and hands each expression that gives the value to what it is given.
	 * @return The value.
	 */
	function gathered(want:Null<Kind>, work:(Expr->Void)->Void):Term {
		var ways:Array<{into:Array<Expr>, index:Int, way:Way}> = [];
		var written:Array<Expr> = aside(function():Void {
			work(function(e:Expr):Void {
				var given:Term = e == null ? nothing() : branch(e, want);
				if (given.kind == KVoid) {
					drop(given);
					given = nothing();
				}
				ways.push({into: out, index: out.length, way: {out: [], term: given}});
				if (given.kind != KNever)
					out.push(given.e);
			});
		});

		var kind:Kind = settle([for (one in ways) one.way], want);
		var isSure:Bool = kind != KUnknown;
		for (one in ways)
			isSure = isSure && isSettled(one.way, want);

		if (ways.length == 0)
			kind = KNever;

		var made:Term = kind == KNever ? make(EIdent('null'), KNever) : later(kind, isSure);
		for (one in ways)
			if (one.way.term.kind != KNever) {
				one.into.splice(one.index, 1);
				var at:Int = one.index;
				for (extra in one.way.out)
					one.into.insert(at++, extra);
				one.into.insert(at, mk(EBinop('=', made.e, one.way.term.e)));
			}

		for (e in written)
			out.push(e);
		return made;
	}
}

/** One of several ways to a value: what has to happen on it, and what it gives. */
typedef Way = {
	/** What has to happen. */
	var out:Array<Expr>;

	/** What it gives. */
	var term:Term;
}
#end
