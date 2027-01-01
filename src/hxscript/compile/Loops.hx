package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Abstracts.Walk;
import hxscript.compile.Frame.Local;
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

/** Makes loops, and the lists and maps that loops fill. */
class Loops {
	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/** @return Whether an expression between square brackets is a loop that fills them. */
	public static function isComprehension(e:Expr):Bool {
		return switch (e.e) {
			case EFor(_, _, _) | EForGen(_, _) | EWhile(_, _) | EDoWhile(_, _): true;
			case EParent(inner): isComprehension(inner);
			case _: false;
		}
	}

	/** @return What `work` writes for one round of a loop. */
	function round(work:Void->Void):Array<Expr> {
		body.looping++;
		var mark:Int = body.mark();
		var made:Array<Expr> = body.aside(work);
		body.restore(mark);
		body.looping--;
		return made;
	}

	/** Writes a loop that runs as long as `test` holds. */
	inline function loop(test:Expr, list:Array<Expr>):Void {
		body.put(EWhile(test, body.mk(EBlock(list))));
	}

	/** Leaves a loop when `test` does not hold. */
	function leave(test:Expr):Expr {
		return body.mk(EIf(body.operators.not(new Term(test.e, test.pos, KBool)).e, body.mk(EBreak), null));
	}

	/** Reads `while (cond) work`. */
	public function whileLoop(cond:Expr, work:Void->Void):Void {
		var from:Position = body.at;
		var test:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> test = body.condition(cond));
		body.at = from;

		var list:Array<Expr> = round(work);
		body.at = from;
		if (before.length == 0)
			loop(test, list);
		else
			loop(body.truth(true).e, before.concat([leave(test)]).concat(list));
	}

	/** Reads `do work while (cond)`. */
	public function doWhileLoop(cond:Expr, work:Void->Void):Void {
		var from:Position = body.at;
		var list:Array<Expr> = round(work);
		var test:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> test = body.condition(cond));
		body.at = from;

		if (before.length == 0) {
			body.put(EDoWhile(test, body.mk(EBlock(list))));
			return;
		}

		var first:Expr = body.mk(EIdent(body.frame.temporary()));
		var id:String = switch (first.e) {
			case EIdent(id): id;
			case _: '';
		}
		body.put(EVar(id, CTPath(['Bool'], null), body.truth(true).e));
		var again:Expr = body.mk(EIf(first, body.mk(EBinop('=', first, body.truth(false).e)), body.mk(EBlock(before.concat([leave(test)])))));
		loop(body.truth(true).e, [again].concat(list));
	}

	/** @return A local that counts, which starts with `from`. */
	function counter(from:Term):Term {
		var id:String = body.frame.temporary();
		body.put(EVar(id, CTPath(['Int'], null), from.e));
		return body.make(EIdent(id), KInt);
	}

	/** Counts up. */
	inline function next(at:Term):Void {
		body.put(EBinop('=', at.e, body.mk(EBinop('+', at.e, body.whole(1).e))));
	}

	/** Brings the variable of a loop into reach, with what it holds in this round. */
	function give(name:String, from:{}, held:Term):Void {
		var made:Local = body.newLocal(name, from, held.kind, held.isSure, false);
		var given:Term = body.fitted(made, held);
		body.put(EVar(made.id, body.slotOf(made), given.e));
	}

	/**
	 * Reads `for (name in it) work`.
	 *
	 * @param e The whole loop.
	 * @param name What the variable is called.
	 * @param it What is walked.
	 * @param work Writes what happens in one round.
	 */
	public function forLoop(e:Expr, name:String, it:Expr, work:Void->Void):Void {
		var from:Position = body.at;

		switch (plain(it).e) {
			case EBinop('...', lo, hi):
				var ends:Array<Term> = body.several([
					() -> body.convert.to(body.value(lo, KInt), KInt, true),
					() -> body.convert.to(body.value(hi, KInt), KInt, true)
				]);
				body.at = from;
				var max:Term = body.isSteady(ends[1]) ? ends[1] : null;
				var at:Term = counter(ends[0]);
				max ??= body.hold(ends[1]);

				var list:Array<Expr> = round(function():Void {
					give(name, e, at);
					next(at);
					work();
				});
				body.at = from;
				loop(body.mk(EBinop('<', at.e, max.e)), list);
				return;
			case _:
		}

		var walked:Term = body.value(it).bounded();
		body.at = from;
		if (walked.kind == KNever)
			return;

		var by:Null<Walk> = Types.isAbstract(walked.kind) ? body.abstracts.walked(walked, false) : null;
		if (by?.count != null) {
			byCount(by, function(at:Term):Void {
				give(name, e, by.item(at));
				next(at);
				work();
			});
			return;
		}
		if (by != null)
			walked = by.it;

		switch (Types.solid(walked.kind)) {
			case KArray(of, isFixed) if (walked.isSure):
				byIndex(walked, function(list:Term, at:Term):Void {
					give(name, e, body.make(EArray(list.e, at.e), of, isFixed && Access.isStoredAs(of)));
					next(at);
					work();
				});

			case kind:
				var steps:Term = walker(walked, false);
				var isBrought:Bool = steps.kind != walked.kind && !isPlain(steps);
				byStep(steps, function(item:Term):Void {
					give(name, e, kind.match(KText) && !isBrought ? item.as(KInt, true) : body.withoutNull(item, it, false));
					work();
				}, isBrought ? KUnknown : by?.of ?? Types.elementOf(kind));
		}
	}

	/** Reads `for (key => value in it) work`. */
	public function forPairs(e:Expr, it:Expr, work:Void->Void):Void {
		var from:Position = body.at;
		var key:Null<String> = null;
		var name:Null<String> = null;
		var items:Null<Expr> = null;
		ExprTools.getKeyIterator(it, function(k:String, v:String, walked:Expr):Void {
			key = k;
			name = v;
			items = walked;
		});
		if (key == null)
			throw new Unsupported('a loop over nothing', from);

		var walked:Term = body.value(items).bounded();
		body.at = from;
		if (walked.kind == KNever)
			return;
		if (Types.isAbstract(walked.kind))
			walked = body.abstracts.walked(walked, true).it;

		switch (Types.solid(walked.kind)) {
			case KArray(of, isFixed) if (walked.isSure):
				byIndex(walked, function(list:Term, at:Term):Void {
					give(key, items, at);
					give(name, e, body.make(EArray(list.e, at.e), of, isFixed && Access.isStoredAs(of)));
					next(at);
					work();
				});

			case walks:
				var steps:Term = walker(walked, true);
				var kind:Kind = steps.kind == walked.kind || isPlain(steps) ? walks : Types.solid(steps.kind);
				var keys:Kind = switch (kind) {
					case KMap(k, _): k;
					case KText | KHost('haxe.ds.List', _): KInt;
					case KStructure(_): Types.partOf(Types.elementOf(kind), 'key');
					case _: KUnknown;
				}
				var of:Kind = switch (kind) {
					case KText: KInt;
					case KStructure(_): Types.partOf(Types.elementOf(kind), 'value');
					case _: Types.elementOf(kind);
				}

				byStep(steps, function(item:Term):Void {
					var pair:Term = body.hold(item);
					give(key, items, body.make(EField(pair.e, 'key', false), keys, false));
					give(name, e, body.withoutNull(body.make(EField(pair.e, 'value', false), of, false), items, false));
					work();
				}, KUnknown);
		}
	}

	/** @return An expression without what only holds it together. */
	static function plain(e:Expr):Expr {
		return switch (e.e) {
			case EParent(inner): plain(inner);
			case _: e;
		}
	}

	/** Walks a list, asking for its length in every round. */
	function byIndex(walked:Term, work:(list:Term, at:Term) -> Void):Void {
		var from:Position = body.at;
		var list:Term = body.hold(walked);
		if (!body.isPresent(walked))
			body.put(EIf(body.convert.isNull(list), body.helper('walk', [body.nothing()], KUnknown, false).e, null));

		var at:Term = counter(body.whole(0));
		var made:Array<Expr> = round(() -> work(list, at));
		body.at = from;
		loop(body.mk(EBinop('<', at.e, body.make(EField(list.e, 'length', false), KInt).e)), made);
	}

	/** Walks a value that is asked for how many there are, and for each of them by its number. */
	function byCount(by:Walk, work:Term->Void):Void {
		var from:Position = body.at;
		var at:Term = counter(body.whole(0));
		var test:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> test = body.mk(EBinop('<', at.e, by.count().e)));
		body.at = from;

		var made:Array<Expr> = round(() -> work(at));
		body.at = from;
		if (before.length == 0)
			loop(test, made);
		else
			loop(body.truth(true).e, before.concat([leave(test)]).concat(made));
	}

	/** Walks something that is asked whether there is more, and for the next one then. */
	function byStep(it:Term, work:Term->Void, of:Kind):Void {
		var from:Position = body.at;
		var held:Term = body.hold(it);
		var test:Null<Expr> = null;
		var before:Array<Expr> = body.aside(() -> test = body.convert.holds(step(held, 'hasNext', KBool)).e);
		body.at = from;

		var made:Array<Expr> = round(() -> work(step(held, 'next', of)));
		body.at = from;
		if (before.length == 0)
			loop(test, made);
		else
			loop(body.truth(true).e, before.concat([leave(test)]).concat(made));
	}

	/** Asks what walks something. */
	function step(it:Term, name:String, kind:Kind):Term {
		return switch (Types.solid(it.kind)) {
			case KHost('hxscript.runtime.Walker', _): body.make(ECall(body.mk(EField(it.e, name, false)), []), kind, name == 'hasNext');
			case _: body.calls.ofMethod(it, name, [], it.e);
		}
	}

	/** @return Whether a value is walked the way every one of its kind is, not by what a `using` brings. */
	static function isPlain(steps:Term):Bool {
		return steps.kind.match(KHost('hxscript.runtime.Walker', _)) && steps.e.e.match(ECall(_, [_]));
	}

	/** @return What walks a value that is no list. */
	function walker(walked:Term, isPairs:Bool):Term {
		var name:String = isPairs ? 'keyValueIterator' : 'iterator';

		var kind:Kind = Types.solid(walked.kind);
		var holders:Array<Dynamic> = [];
		switch (kind) {
			case KHost('hxscript.runtime.Walker', _):
				return walked;

			case KClass(_, _) | KInterface(_, _) | KStructure(_):
				if (has(kind, 'hasNext') && has(kind, 'next'))
					return walked;
				if (!has(kind, name)) {
					var made:Null<Term> = body.calls.extension(walked, name, []);
					if (made != null)
						return made;
				} else if (!kind.match(KStructure(_)))
					return body.calls.ofMethod(walked, name, [], walked.e);

			case KHost(_, _) | KUnknown | KAny | KSealed | KParameter(_) | KCaught(_) | KInt | KFloat | KBool | KText | KEnum(_, _) | KType(_) | KCallable(_, _):
				holders = body.calls.holdersOf(kind, name);
				if (kind == KText)
					holders.remove(StringTools);
				if (holders.length > 0 && walked.isSure && !kind.match(KHost(_, _)))
					return body.calls.extension(walked, name, [], holders);
			case _:
		}

		var given:Array<Term> = holders.length == 0 ? [] : body.calls.asked(name, holders);
		return body.helper(isPairs ? 'walkPairs' : 'walk', [walked].concat(given), KHost('hxscript.runtime.Walker', []));
	}

	/** @return Whether everything of a kind surely has a member. */
	function has(kind:Kind, name:String):Bool {
		return switch (Types.solid(kind)) {
			case KClass(type, _): body.world.shapeOf(type).holderOf(name) != null;
			case KInterface(type, _): type.required(name) != null;
			case KStructure(shape): shape.kindOf(name) != null;
			case _: false;
		}
	}

	/**
	 * Reads a loop between square brackets.
	 *
	 * @param e The loop.
	 * @param wanted What is wanted in this place.
	 * @return The list or the map it fills.
	 */
	public function comprehension(e:Expr, wanted:Kind):Term {
		var from:Position = body.at;
		if (yieldsPairs(e))
			return mapFrom(e, wanted);

		var of:Null<Kind> = null;
		var declared:Null<Kind> = null;
		var isFixed:Bool = false;
		switch (wanted) {
			case KArray(held, fixed) if (!Types.isOpen(held)):
				of = held;
				isFixed = fixed;
			case KArray(held, _):
				declared = held;
			case KMap(_, _):
				return mapFrom(e, wanted);
			case _:
		}

		var isStored:Bool = of != null && isFixed && Access.isStoredAs(of);
		var into:Term = body.hold(body.make(EArrayDecl([]), KArray(of ?? KUnknown, isFixed)));
		var joined:Kind = KNever;
		collect(e, function(part:Expr):Void {
			var given:Term = of == null ? body.convert.loosely(body.firmed(body.value(part), part), declared) : body.convert.stored(body.value(part, of), of, isStored);
			body.at = from;
			if (given.kind == KNever)
				return;
			if (given.kind == KVoid) {
				body.drop(given);
				given = body.nothing();
			}
			joined = Types.join(joined, given.kind);
			body.put(ECall(body.mk(EField(into.e, 'push', false)), [body.convert.open(given).e]));
		});
		body.at = from;
		if (of == null && joined == KNothing)
			return into.as(KArray(body.world.opened(e, KNothing, body.frame, false, () -> Types.paramAt(body.told(e), 0)), false), true);
		return into.as(KArray(of ?? (joined == KNever ? KNever : Types.kept(joined)), isFixed), true);
	}

	/** Reads a loop that gives keys and values. */
	function mapFrom(e:Expr, wanted:Kind):Term {
		var from:Position = body.at;
		var key:Null<Kind> = null;
		var of:Null<Kind> = null;
		var declared:Null<Kind> = null;
		switch (wanted) {
			case KMap(wantedKey, wantedOf):
				declared = wantedOf;
				key = Types.isOpen(wantedKey) ? null : wantedKey;
				of = Types.isOpen(wantedOf) ? null : wantedOf;
			case _:
		}

		var isPlain:Bool = key != null && switch (Types.plain(key)) {
			case KText | KInt: true;
			case _: false;
		}
		var into:Term = isPlain ? body.hold(body.literals.newMap(key)) : body.later(KUnknown, false);
		var keys:Kind = KNever;
		var values:Kind = KNever;

		collect(e, function(part:Expr):Void {
			switch (part.e) {
				case EBinop('=>', k, v):
					var terms:Array<Term> = body.several([
						() -> key == null ? body.firmed(body.value(k), k) : body.convert.to(body.value(k, key), key),
						() -> of == null ? body.convert.loosely(body.firmed(body.value(v), v), declared) : body.convert.stored(body.value(v, of), of)
					]);
					body.at = from;
					if (terms[0].kind == KNever || terms[1].kind == KNever)
						return;
					keys = Types.join(keys, terms[0].kind);
					values = Types.join(values, terms[1].kind);

					var given:Array<Term> = [for (term in terms) body.convert.open(term)];
					if (isPlain)
						body.put(ECall(body.mk(EField(into.e, 'set', false)), [given[0].e, given[1].e]));
					else
						body.fill(into, body.helper('put', [into, given[0], given[1]], KUnknown, false));
				case _:
					throw new Unsupported('a value without a key in a map', part.pos);
			}
		});

		body.at = from;
		var kind:Kind = KMap(key ?? (keys == KNever ? KNever : Types.kept(keys)), of ?? (values == KNever ? KNever : Types.kept(values)));
		if (isPlain)
			return into.as(kind, true);

		body.put(EIf(body.convert.isNull(into), body.mk(EBinop('=', into.e, body.literals.newMap(key ?? KUnknown).e)), null));
		return into.as(kind, true);
	}

	/**
	 * Reads what fills a list or a map.
	 *
	 * @param e A loop, or what it does.
	 * @param add Is given each expression that gives an element.
	 */
	function collect(e:Expr, add:Expr->Void):Void {
		body.at = e.pos;
		switch (e.e) {
			case EFor(name, it, inner):
				forLoop(e, name, it, () -> collect(inner, add));
			case EForGen(it, inner):
				forPairs(e, it, () -> collect(inner, add));
			case EWhile(cond, inner):
				whileLoop(cond, () -> collect(inner, add));
			case EDoWhile(cond, inner):
				doWhileLoop(cond, () -> collect(inner, add));
			case EParent(inner):
				collect(inner, add);
			case EBlock(list) if (list.length > 0):
				body.out.push(body.block(function():Void {
					for (i in 0...list.length - 1)
						body.run(list[i]);
					collect(list[list.length - 1], add);
				}));
			case EIf(cond, yes, no):
				var test:Expr = body.condition(cond);
				body.at = e.pos;
				var then:Expr = body.block(() -> collect(yes, add));
				body.put(EIf(test, then, no == null ? null : body.block(() -> collect(no, add))));
			case ESwitch(subject, cases, def):
				body.patterns.choose(subject, cases, def, part -> if (part != null) collect(part, add));
			case EBreak | EContinue:
				body.run(e);
			case _:
				add(e);
		}
	}

	/** @return Whether a loop gives keys and values. */
	static function yieldsPairs(e:Null<Expr>):Bool {
		return e != null && switch (e.e) {
			case EFor(_, _, inner) | EForGen(_, inner) | EWhile(_, inner) | EDoWhile(_, inner) | EParent(inner): yieldsPairs(inner);
			case EBlock(list): yieldsPairs(list[list.length - 1]);
			case EIf(_, yes, no): yieldsPairs(yes) || yieldsPairs(no);
			case ESwitch(_, cases, def): yieldsPairs(cases.length > 0 ? cases[0].expr : def);
			case EBinop('=>', _, _): true;
			case _: false;
		}
	}
}
#end
