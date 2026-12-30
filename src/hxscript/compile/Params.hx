package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import haxe.Serializer;
import hxscript.compile.Calls.Given;
import hxscript.compile.Kind;
import hxscript.runtime.Givens.Declared;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeParams;

/**
 * Hands on what is given for type parameters where a class or a function asks for that while it runs, and asks for it there.
 * Types stand in what comes out as text, as bytecode may be kept and run by another process.
 */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.runtime.Interp)
class Params {
	/** What holds what is given: a variable of a function, and one of an object. */
	public static inline var HELD:String = 'given@';

	/** What holds what lists of a type parameter have where nothing was put, behind the name of that. */
	public static inline var GAP:String = '@gap';

	/** The function it works for. */
	var body:Body;

	/** Whether that asks what its own type parameters stand for. */
	public var isAsking:Bool = false;

	/** The function as it is declared, or null for a constructor. */
	public var fn:Null<FunctionDecl> = null;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/** @return Whether a class or a function has to be told what is given for its type parameters, by what it says about that. */
	public static function areAsked(asks:Null<Asks>):Bool {
		return asks != null && (asks.isNamed || TypeParams.asks && asks.isGapped != true);
	}

	/** @return Whether a name is that of a type parameter in reach. */
	public function has(name:String):Bool {
		return body.params.contains(name) || body.shape.declaration().params?.contains(name) == true;
	}

	/** @return The class names are read in, as text. */
	inline function home():Term {
		return body.text(body.shape.type.path);
	}

	/** @return What is given for the type parameters in reach, or null where nothing keeps that. */
	function held():Term {
		return isAsking ? body.make(EIdent(HELD), KUnknown, false) : ofObject();
	}

	/** @return What is given for the type parameters of the object the function runs on, or null where that does not keep it. */
	function ofObject():Term {
		if (body.isStatic || !body.world.keepsGiven(body.shape))
			return body.nothing();
		return body.access.guarded(body.self(), o -> body.make(EField(o.e, HELD, false), KUnknown, false));
	}

	/** @return An object of the type that is given for a type parameter. */
	public function construct(name:String, args:Term, want:Null<Kind>):Term {
		var kind:Kind = switch (want) {
			case KParameter(_ == name => true, _): want;
			case _: KParameter(name);
		}
		return body.helper('make', [held(), home(), body.text(name), args], kind, false);
	}

	/** @return The constant that is given for a type parameter. */
	public function constant(name:String):Term {
		var made:Term = body.helper('constant', [held(), home(), body.text(name)], KAny, false);
		var isOwn:Bool = body.params.contains(name);
		var asks:Null<Asks> = isOwn ? body.asks : body.shape.declaration().asks;
		var by:Null<CType> = asks?.bounds[(isOwn ? body.params : body.shape.declaration().params).indexOf(name)];
		var kind:Kind = by == null ? KUnknown : Types.kindOf(by, body.shape.scope);
		return Types.isBasic(kind) || kind == KText ? body.convert.to(made, kind) : made;
	}

	/** @return What lists of a type parameter have where nothing was put, or null where nothing tells that. */
	public function gapOf(name:String):Null<Term> {
		if (!isGapKept(name))
			return null;
		if (body.params.contains(name))
			return body.make(EIdent(name + GAP), KInt);
		return body.access.guarded(body.self(), o -> body.make(EField(o.e, name + GAP, false), KInt));
	}

	/** @return Whether a type parameter is one of those of which that is known. If it only has to be, that is noted for the next round. */
	function isGapKept(name:String):Bool {
		var isOwn:Bool = body.params.contains(name);
		if (isOwn ? fn == null : body.isStatic || body.shape.declaration().params?.contains(name) != true)
			return false;

		var by:{} = isOwn ? fn : body.shape.declaration();
		if (body.world.gapsOf(by).contains(name))
			return true;
		body.world.needGap(by, name);
		if (isOwn) {
			fn.asks ??= {isNamed: false, isGapped: true, bounds: [for (_ in fn.params) null]};
			TypeParams.ask(fn.asks);
		}
		return false;
	}

	/** @return What a function does first, or a constructor: it works out what lists of its type parameters have where nothing was put. */
	public function gaps():Array<Expr> {
		return fn == null ? [
			for (name in body.world.gapsOf(body.shape.declaration()))
				body.mk(EBinop('=', body.mk(EField(body.mk(EIdent('this')), name + GAP, false)), body.helper('gapOf', [ofObject(), home(), body.text(name)], KInt).e))
		] : [
			for (name in body.world.gapsOf(fn))
				body.mk(EVar(name + GAP, CTPath(['Int'], null), body.helper('gapOf', [held(), home(), body.text(name)], KInt).e))
		];
	}

	/**
	 * @param f The name of the function.
	 * @param fn The function, which asks what its type parameters stand for.
	 * @param args What it takes, as it comes out.
	 * @return What it does first: it takes what it is handed for them.
	 */
	public function receiving(f:String, fn:FunctionDecl, args:Array<Argument>):Expr {
		var declared:String = declare(fn.params, fn.asks, fn.args, null);
		return body.mk(EVar(HELD, null, body.helper('received',
			[body.text(f), home(), body.text(declared), ofObject(), listed(args), body.truth(areAsked(fn.asks))], KUnknown, false).e));
	}

	/**
	 * @param fn The constructor as it is written, or null when nobody wrote one.
	 * @param args What it takes, as it comes out.
	 * @return What the constructor of a class does first whose objects keep what is given for their type parameters.
	 */
	public function beginning(fn:Null<FunctionDecl>, args:Array<Argument>):Expr {
		var type:ScriptedClass = body.shape.type;
		var declared:String = declare(type.decl.params ?? [], type.decl.asks, fn == null ? [] : fn.args, body.shape.above == null ? null : TypeParams.above(type, null));
		var held:Term = ofObject();
		var isAsked:Bool = body.shape.above != null || areAsked(type.decl.asks);
		return body.mk(EBinop('=', held.e, body.helper('begun', [held, home(), body.text(declared), listed(args), body.truth(isAsked)], KUnknown, false).e));
	}

	function listed(args:Array<Argument>):Term {
		return body.make(EArrayDecl([for (arg in args) body.mk(EIdent(arg.name))]), KUnknown, false);
	}

	/** @return What a function or a class declares, as text. */
	function declare(names:Array<String>, asks:Null<Asks>, args:Array<Argument>, above:Null<Array<CType>>):String {
		var scope:Interp = body.shape.scope;
		var declared:Declared = {
			names: names,
			by: [
				for (i in 0...names.length)
					switch (asks?.bounds[i]) {
						case CTPath(['Dynamic'], [CTNamed(name, _)]): name;
						case _: null;
					}
			],
			takes: [for (arg in args) arg.rest != true && TypeParams.mentions(arg.t) ? plain(scope.absolute(arg.t)) : null],
			above: above == null ? null : above.map(plain)
		};
		return Serializer.run(declared);
	}

	/**
	 * Hands what is known of the type parameters of a function to it, which has to be called next.
	 *
	 * @param f The name of the function.
	 * @param fn The function.
	 * @param owner What it is called on, which is kept in a local then, or null.
	 * @param given What it is given, which is kept in locals then.
	 * @param gives What it answers, as it is declared.
	 * @param want What is wanted in this place, if that is known.
	 * @return Whether there was anything to hand on.
	 */
	public function hand(f:String, fn:FunctionDecl, owner:Null<Array<Term>>, given:Given, gives:Kind, want:Null<Kind>):Bool {
		if (!areAsked(fn.asks) && body.world.gapsOf(fn).length == 0)
			return false;

		if (want != null) {
			var found:Map<String, Kind> = [];
			Types.infer(gives, want, found);
			for (name in fn.params)
				if (found.exists(name) && isUntold(given.bound.get(name)))
					given.bound.set(name, found.get(name));
		}
		return give('hand', f, [for (name in fn.params) given.bound.get(name)], owner, given, areAsked(fn.asks));
	}

	/**
	 * Hands what is known of the type parameters of a class to the object that has to be made of it next.
	 *
	 * @param shape The class.
	 * @param params What is given for each.
	 * @param given What the constructor is given, which is kept in locals then.
	 * @return Whether there was anything to hand on.
	 */
	public function making(shape:Shape, params:Array<Kind>, given:Given):Bool {
		return body.world.keepsGiven(shape) && give('making', shape.type.path, params, null, given, areAsked(shape.declaration().asks) || shape.above != null);
	}

	function give(by:String, to:String, params:Array<Kind>, owner:Null<Array<Term>>, given:Given, isAsked:Bool):Bool {
		var types:Array<Null<CType>> = [
			for (param in params)
				switch (toldOf(param)) {
					case KParameter(name, _) if (!isAsked): isGapKept(name) ? Types.told(param) : null;
					case KNull(of = KInt | KFloat | KBool): CTPath(['Null'], [Types.told(of)]);
					case kind: isUntold(kind) || !isAsked && !Types.isBasic(kind) ? null : plain(Types.told(Types.solid(kind)));
				}
		];
		if (!Lambda.exists(types, t -> t != null))
			return false;

		if (owner != null && !Calls.isIdle(owner[0].e))
			owner[0] = body.hold(owner[0]);
		given.args = given.args.map(kept);
		given.rest = given.rest?.map(kept);
		if (given.spread != null)
			given.spread = kept(given.spread);
		body.out.push(body.helper(by, [body.text(to), body.text(Serializer.run(types)), TypeParams.mentionsAny(types) ? held() : body.nothing(), home()], KVoid).e);
		return true;
	}

	/** @return What is given for a type parameter by all that is known now, also by what is put first where that stands. */
	static function toldOf(kind:Null<Kind>):Kind {
		return switch (kind) {
			case null: KUnknown;
			case KOpen(slot) if (slot.kind == null): slot.begun() ?? KUnknown;
			case _: Types.known(kind);
		}
	}

	/** @return An expression in a form that can be read later. */
	function kept(e:Expr):Expr {
		return Calls.isIdle(e) ? e : body.keepLater(e);
	}

	/** @return Whether a kind says nothing about what is given for a type parameter. */
	static function isUntold(kind:Null<Kind>):Bool {
		return kind == null || switch (Types.solid(Types.known(kind))) {
			case KUnknown | KAny | KSealed | KNothing | KNever | KVoid | KOpen(_) | KCaught(_) | KType(_): true;
			case _: false;
		}
	}

	/** @return A type without what is only of use where it was read. */
	static function plain(t:CType):CType {
		return switch (t) {
			case CTPath(path, params): CTPath(path, params == null ? null : params.map(plain));
			case CTFun(args, ret): CTFun(args.map(plain), plain(ret));
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: plain(field.t), meta: [for (entry in field.meta ?? []) {name: entry.name, params: []}]}]);
			case CTParent(inner): CTParent(plain(inner));
			case CTOpt(inner): CTOpt(plain(inner));
			case CTNamed(name, inner): CTNamed(name, plain(inner));
			case CTIntersect(types): CTIntersect(types.map(plain));
			case CTExpr(e): CTExpr(bare(e));
		}
	}

	static function bare(e:Expr):Expr {
		return {
			e: switch (e.e) {
				case EConst(_): e.e;
				case EIdent(_): e.e;
				case EParent(inner): bare(inner).e;
				case EUnop(op, isPrefix, inner): EUnop(op, isPrefix, bare(inner));
				case EArrayDecl(list): EArrayDecl(list.map(bare));
				case _: throw new Unsupported('a constant for a type parameter', e.pos);
			},
			pos: {origin: '', line: 0}
		};
	}
}
#end
