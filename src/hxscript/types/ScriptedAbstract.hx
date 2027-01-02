package hxscript.types;

import hxscript.Environment;
import hxscript.Module;
import hxscript.lib.stdlib.Abstracts;
#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Changes;
#end
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.ReflectProxy.ICustomReflection;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Interp;
import hxscript.runtime.Numbers;
import hxscript.runtime.Border;
import hxscript.runtime.Variable;
import hxscript.syntax.Expr;

using hxscript.types.TypeCollection;

/**
 * A script-declared `abstract`. The abstract boxes a value of its underlying type; its methods run against
 * that value rather than against an object.
 *
 * An `enum abstract` is one whose variables are its constants: statics holding one of its values each.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
class ScriptedAbstract implements IScriptedType implements ICustomReflection {
	/** The abstract's short name. */
	public var name:String;

	/** The module that declares this abstract. */
	public var module:Module;

	/** The abstract's package segments. */
	public var pack:Array<String>;

	/** The abstract's fully-qualified path. */
	public var path:String;

	/** The path of the class that Haxe keeps the functions of the abstract in, which a position argument names. */
	public var holder(get, never):String;

	function get_holder():String {
		return TypeTools.pathToString(name + '_Impl_', module == null ? pack : (module.pack ?? []).concat(['_' + module.name]));
	}

	/** The type the abstract boxes, if declared. */
	public var underlying:Null<CType>;

	/** Types accepted implicitly (`from`). */
	public var from:Array<CType> = [];

	/** Types converted to implicitly (`to`). */
	public var to:Array<CType> = [];

	/** Which method serves each operator, keyed as `@:op` and `@:arrayAccess` record them. */
	public var ops:Map<String, String> = [];

	/** Every function serving an operator, in the order declared, keyed as `AbstractOperator.symbol` names it. */
	public var operators:Map<String, Array<AbstractOperator>> = [];

	/** Whether any abstract so far has an operator for two operands. One of them may be null then. */
	public static var serving(default, null):Bool = false;

	/** Whether any abstract has a function that converts a value, which null is given to as well. */
	public static var converting(default, null):Bool = false;

	/** Whether any of them compares with a parameter declared `Null<..>`, which alone takes a `null` written down. */
	public static var comparing(default, null):Bool = false;

	/** For each `@:to` method, the name of the type it converts to, or null where only its value tells. */
	public var toTargets:Map<String, Null<String>> = [];

	/** What makes a value where the constructor has no body, as `@:multiType` allows: the static `@:to` functions, and what each takes. */
	var makers:Array<{name:String, takes:Null<CType>}> = [];

	/** The `@:from` methods in the order declared, with what each takes. */
	var conversions:Array<{name:String, takes:Null<CType>}> = [];

	/** The `@:to` methods in the order declared, with what each gives. */
	var givers:Array<{name:String, gives:Null<CType>}> = [];

	/** The ways into it and out of it, see `Ways`. */
	public var ways(get, null):Null<Ways> = null;

	/** Whether `@:forward` was declared without a field list, forwarding everything. */
	public var forwardsAll:Bool = false;

	/** The field names `@:forward` lists, when it lists any. */
	public var forwarded:Array<String> = [];

	/** Whether `@:forwardStatics` was declared without a field list, forwarding everything. */
	var forwardsAllStatics:Bool = false;

	/** The names `@:forwardStatics` lists, when it lists any. */
	var forwardedStatics:Array<String> = [];

	/** Whether `new` makes a value of the type underneath, as `@:forward.new` says. */
	var forwardsNew:Bool = false;

	/** Whether it is an `enum abstract`. */
	public var isEnum(default, null):Bool;

	/** The names of the constants of an `enum abstract`, in the order declared. */
	public var constants(default, null):Array<String> = [];

	/** The statics the abstract's fields compile to, including its methods. */
	public var impl:ScriptedClass;

	/** Whether it is `haxe.Int64`, a number that its declaration for scripts takes for anything. */
	public var isLong(get, never):Bool;

	inline function get_isLong():Bool {
		return name == 'Int64' && Abstracts.owns(this);
	}

	/** How often what it holds for null is being looked for, which one declared over itself asks for without end. */
	var emptying:Int = 0;

	/** How often that is done, for one that is given another of itself: `Crate<Crate<Int>>`. */
	static inline var DEEPEST:Int = 16;

	#if (hxscript_cppia || hxscript_hl)
	/** Which of its functions may put another value in the place of the one they are called on. */
	public var changes(get, null):Null<Changes> = null;
	#end

	/**
	 * The name the rewritten constructor is stored under. A class skips any field called `new`,
	 * since that is its constructor, and an abstract's is an ordinary static like the rest. The `@`
	 * keeps it out of reach of a script, which cannot write that name.
	 */
	public static inline var CTOR:String = '@new';

	/** @return The name that Haxe has for one of its functions where the class is the one of `holder`. */
	public static inline function heldAs(method:String):String {
		return method == CTOR ? '_new' : method;
	}

	/** The parsed abstract declaration. */
	var decl:AbstractDecl;

	/** True if initialization failed. */
	public var failed:Bool = false;

	/** What initialization failed with, or null. */
	public var failure:Null<String> = null;

	/** True once initialized. */
	public var initialized:Bool = false;

	/** True while initializing (guards re-entrancy). */
	public var initializing:Bool = false;

	/**
	 * Creates the runtime abstract from its declaration.
	 *
	 * @param decl The parsed abstract declaration.
	 * @param module The declaring module, if any.
	 */
	public function new(decl:AbstractDecl, ?module:Module) {
		this.name = decl.name;
		this.pack = TypeTools.packOf(module, decl.isPrivate);
		this.module = module;
		this.decl = decl;

		path = TypeTools.pathToString(name, pack);

		isEnum = decl.isEnum == true;
		if (isEnum)
			for (f in decl.fields)
				if (!f.access.contains(AStatic) && f.kind.match(KVar({get: null, set: null})))
					constants.push(f.name);
	}

	/**
	 * Builds the implementation class: every field becomes a static, every method gains a leading
	 * `this` parameter, and the constructor returns the value it built.
	 *
	 * @param env The world used to resolve types, if any.
	 * @param baseInterp An interpreter whose imports help resolve types.
	 * @param restore Whether to restore a previous snapshot, passed through to the implementation.
	 */
	public function init(?env:Environment, ?baseInterp:Interp, restore:Bool = true):Void {
		underlying = decl.underlying;
		from = (decl.from ?? []);
		to = (decl.to ?? []);
		ops = [];
		operators = [];
		toTargets = [];
		conversions = [];
		givers = [];
		ways = null;
		makers = [];
		forwardsAll = false;
		forwarded = [];
		forwardsAllStatics = false;
		forwardedStatics = [];
		forwardsNew = false;
		readForwards();

		var printer = new Printer();
		var fields:Array<FieldDecl> = [];
		var next:Int = 0;
		for (f in decl.fields) {
			recordOperators(f);
			recordCasts(f, printer);
			if (isBare(f) || isNamed(f))
				continue;
			if (f.access.contains(AStatic) || !constants.contains(f.name)) {
				fields.push(!f.access.contains(AStatic) ? asStatic(f) : Lambda.exists(makers, maker -> maker.name == f.name) ? asMaker(f) : f);
				continue;
			}

			var value:Expr = valueOf(f) ?? {
				e: EConst(baseInterp == null || unifies(underlying, 'Int', baseInterp) ? CInt(next) : CString(f.name)),
				pos: {origin: path, line: 0}
			};
			switch (ExprTools.expr(value)) {
				case EConst(CInt(n)): next = n + 1;
				case _:
			}
			fields.push(constantOf(f, value));
		}

		impl = new ScriptedClass({
			name: name,
			meta: decl.meta,
			params: decl.params,
			extend: null,
			implement: [],
			fields: fields,
			isPrivate: decl.isPrivate,
			isExtern: false
		}, module);
		hxscript.runtime.Shapes.expect();
		impl.holding = this;
		impl.setUp(env, baseInterp, restore);
		#if (hxscript_cppia || hxscript_hl)
		changes = null;
		#end

		if (impl.interp != null)
			impl.interp.imports.set(name, this);
		impl.starter.launch(impl);
	}

	/** @return The value a constant is declared with, or null when Haxe gives it one: its name, or the next number. */
	static function valueOf(f:FieldDecl):Null<Expr> {
		return switch (f.kind) {
			case KVar(v): v.expr;
			case _: null;
		}
	}

	/** @return A constant as the static it is, which takes its value for one of this abstract as it stands. */
	function constantOf(f:FieldDecl, value:Expr):FieldDecl {
		var t:Null<CType> = switch (f.kind) {
			case KVar(v): v.type;
			case _: null;
		}

		return {
			name: f.name,
			meta: f.meta,
			kind: KVar({
				get: null,
				set: null,
				expr: {e: ECast(value, null), pos: value.pos},
				type: t ?? CTPath([name], null),
				isFinal: true
			}),
			access: f.access.concat([AStatic, AInline])
		};
	}

	/**
	 * @param t A type as written in this abstract's module.
	 * @param path `Int`, for which Haxe numbers constants without a value.
	 * @param reader The interpreter that knows the names of that module.
	 * @return Whether a value of it can be used as one of that type.
	 */
	static function unifies(t:Null<CType>, path:String, reader:Interp):Bool {
		return switch (t) {
			case CTPath([name], _) if (name == path): true;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): unifies(inner, path, reader);
			case CTPath(['String'] | ['Float'] | ['Bool'] | ['Dynamic'], _): false;
			case CTPath(parts, _):
				var named:Dynamic = reader.typeNamed(parts.join('.'));
				if (named is ScriptedTypedef && (cast named : ScriptedTypedef).stands != null) {
					unifies((cast named : ScriptedTypedef).stands, path, (cast named : ScriptedTypedef).checker);
				} else if (named is ScriptedAbstract) {
					var other:ScriptedAbstract = cast named;
					Lambda.exists(other.decl.to, given -> unifies(given, path, reader)) || Lambda.exists(other.toTargets, given -> given == path);
				} else {
					false;
				}
			case _: false;
		}
	}

	/**
	 * Reads what the abstract hands on to the type underneath: `@:forward` for fields, `@:forwardStatics` for statics,
	 * bare for every one and with arguments for those named, and `@:forward.new`.
	 */
	function readForwards():Void {
		if (decl.meta == null)
			return;

		for (m in decl.meta) {
			var all:Bool = m.params == null || m.params.length == 0;

			switch (m.name) {
				case ':forward':
					if (all)
						forwardsAll = true;
					else
						named(m.params, forwarded);
				case ':forwardStatics':
					if (all)
						forwardsAllStatics = true;
					else
						named(m.params, forwardedStatics);
				case ':forward.new':
					forwardsNew = true;
				case _:
			}
		}
	}

	/** Adds the names among some arguments to a list. */
	static function named(params:Array<Expr>, into:Array<String>):Void {
		for (p in params)
			switch (ExprTools.expr(p)) {
				case EIdent(n):
					into.push(n);
				default:
			}
	}

	/**
	 * Whether a field the abstract does not declare should be read from the value it boxes.
	 *
	 * @param field The field name.
	 * @return True if `@:forward` covers it.
	 */
	public inline function forwards(field:String):Bool {
		return forwardsAll || forwarded.contains(field);
	}

	/**
	 * @param field The name of a member.
	 * @return The type of what is written there, with full paths: what the member is declared as, or what `@:op(a.b)` takes for
	 *         a name nothing is declared under. Null when nothing says.
	 */
	public function writtenType(field:String):Null<CType> {
		if (!impl.declares(field))
			return forwards(field) || !ops.exists('.=') ? null : impl.argumentType(ops.get('.='), 1);
		var t:Null<CType> = impl.variableType(field);
		return t == null ? null : impl.interp.absolute(t);
	}

	/** @return Whether a field is one that is handed on to the type underneath, as this abstract has none of that name itself. */
	public function passesOn(field:String):Bool {
		return forwards(field) && !impl.declares(field);
	}

	/** @return Whether a value of this abstract has a field of a name, one it hands on to another abstract included. */
	public function answers(field:String):Bool {
		return impl.declares(field) || forwards(field);
	}

	/**
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return The type this abstract is declared over, with full paths, or null when there is none.
	 */
	public function beneath(given:Null<Array<CType>>):Null<CType> {
		if (underlying == null)
			return null;

		var full:CType = impl.interp.absolute(underlying);
		return given == null ? full : TypeParams.filled(full, params(), given);
	}

	/**
	 * Records the operators a field serves, so `a + b` can be dispatched to it.
	 *
	 * @param f The field to inspect.
	 */
	function recordOperators(f:FieldDecl):Void {
		if (f.meta == null)
			return;

		var fun:FunctionDecl = switch (f.kind) {
			case KFunction(fn): fn;
			default: return;
		}

		var serving:AbstractOperator = new AbstractOperator(f, fun);
		for (symbol in serving.symbols(f.meta)) {
			if (!operators.exists(symbol))
				operators.set(symbol, []);
			operators.get(symbol).push(serving);
			ScriptedAbstract.serving = true;
			if (symbol == '==' || symbol == '!=')
				comparing = comparing || Lambda.exists(serving.takes, AbstractOperator.isNullable);

			if (fun.expr != null)
				ops.set(symbol, f.name);
		}
	}

	/**
	 * Records the implicit conversions a field provides: `@:to` by the type it returns, `@:from` by
	 * the type of the value it accepts.
	 *
	 * @param f The field to inspect.
	 * @param printer Used to name the annotated types.
	 */
	function recordCasts(f:FieldDecl, printer:Printer):Void {
		if (f.meta == null)
			return;

		var fn:FunctionDecl = switch (f.kind) {
			case KFunction(fn): fn;
			default: null;
		}
		if (fn == null)
			return;

		for (m in f.meta) {
			if (m.name == ':to') {
				converting = true;
				toTargets.set(f.name, targetName(fn.ret));
				givers.push({name: f.name, gives: fn.ret});
				if (f.access.contains(AStatic) && Lambda.exists(decl.fields, isBare))
					makers.push({name: f.name, takes: fn.args.length > 0 ? fn.args[0].t : null});
			} else if (m.name == ':from' && fn.args.length > 0) {
				converting = true;
				conversions.push({name: f.name, takes: fn.args[0].t});
			}
		}
	}

	/** @return A function that makes the values, where the arguments may be left out that the constructor without a body lets out. */
	function asMaker(f:FieldDecl):FieldDecl {
		var bare:Null<FieldDecl> = Lambda.find(decl.fields, isBare);
		return switch ([f.kind, bare?.kind]) {
			case [KFunction(fn), KFunction(made)]:
				{
					name: f.name,
					meta: f.meta,
					access: f.access,
					kind: KFunction({
						args: [
							for (i => arg in fn.args) {
								name: arg.name,
								t: arg.t,
								opt: arg.opt || i > 0 && i <= made.args.length && made.args[i - 1].opt,
								value: arg.value ?? (i > 0 && i <= made.args.length ? made.args[i - 1].value : null),
								rest: arg.rest,
								isNulled: arg.isNulled || arg.value == null && i > 0 && i <= made.args.length && made.args[i - 1].isNulled
							}
						],
						expr: fn.expr,
						ret: fn.ret,
						params: fn.params
					})
				};
			case _: f;
		}
	}

	/** @return Whether a field is a constructor without a body. */
	static function isBare(f:FieldDecl):Bool {
		return switch (f.kind) {
			case KFunction(fn): f.name == 'new' && fn.expr == null;
			case _: false;
		}
	}

	/** @return Whether a field only names an operator, which then works on the values themselves: it is no function of the abstract, and another one may have its name. */
	static function isNamed(f:FieldDecl):Bool {
		return switch (f.kind) {
			case KFunction(fn): fn.expr == null && f.meta != null && Lambda.exists(f.meta, entry -> entry.name == ':op' || entry.name == ':arrayAccess');
			case _: false;
		}
	}

	/** @return The name of a type as a conversion is asked for by, without its parameters. */
	static function targetName(t:Null<CType>):Null<String> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): targetName(inner);
			case CTPath(['Dynamic'], [CTNamed(_, _)]): null;
			case CTPath(path, _): path.join('.');
			case _: null;
		}
	}

	/**
	 * Whether a value fits what a conversion takes, an array or a map by what is in it as well: that is all a value shows
	 * of the type parameters Haxe picks the conversion by.
	 */
	function takes(v:Dynamic, t:Null<CType>):Bool {
		if (!impl.interp.isOf(v, t))
			return false;

		return switch (t) {
			case CTPath(['Array'], [inner]) if (v is Array): (v : Array<Dynamic>).length == 0 || takes((v : Array<Dynamic>)[0], inner);
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): v == null || takes(v, inner);
			case _: true;
		}
	}

	/**
	 * Boxes a value coming from another type, by the way Haxe finds from the type of the value, see `Ways`. Where that finds
	 * none, a method that takes the value all the same is next, then another abstract this one is made from.
	 *
	 * Haxe requires a `from` for an implicit conversion; boxing directly when none matches keeps a scripted abstract usable
	 * as the thin wrapper it usually is.
	 *
	 * @param v The value to convert.
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @param type The type the value is declared with, with full paths, or null when only the value tells.
	 * @param isLiteral Whether it is a structure that was written where it is converted, which may lack an optional field.
	 *                  That goes for a structure whose type nothing declares as well.
	 * @return The boxed value.
	 */
	public function fromValue(v:Dynamic, ?given:Array<CType>, ?type:CType, isLiteral:Bool = false):ScriptedAbstractValue {
		if (v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).owner == this)
			return v;

		var box:Null<ScriptedAbstractValue> = v is ScriptedAbstractValue ? cast v : null;
		var kind:Null<CType> = isChoosing() || box != null ? type ?? Ways.typeOf(v) : null;
		var way:Null<Way> = kind == null ? null : Ways.between(kind, CTPath(path.split('.'), given), box?.owner, box?.given, this, given, impl.interp, isLiteral || type == null);
		if (way != null)
			return way.by == null ? boxOf(v) : way.owner == this ? convert(way.by, v) : boxOf(way.owner.callField(box.boxed, way.by, []));

		if (!(v is AbstractValue))
			for (t in from)
				if (isExactly(v, t) && (given == null || !TypeParams.mentions(t) || leadsTo(t, given) == null))
					return boxOf(v);

		for (conversion in conversions)
			if (isExactly(v, conversion.takes))
				return convert(conversion.name, v);

		for (conversion in conversions)
			if (takes(v, conversion.takes))
				return convert(conversion.name, v);

		if (!(v is AbstractValue))
			for (t in from) {
				var on:Null<CType> = leadsTo(t, given);
				if (on != null && takes(v, t))
					return boxOf(impl.interp.tryCast(v, on));
			}

		return boxOf(v);
	}

	/**
	 * Boxes a value of something declared `Dynamic`, which only a method made for that converts.
	 *
	 * @param v The value.
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return The boxed value.
	 */
	public function fromAny(v:Dynamic, ?given:Array<CType>):ScriptedAbstractValue {
		var way:Null<Way> = wayFromAny();
		return way == null ? taking(v, given) : convert(way.by, v);
	}

	/** @return A value out of `Dynamic` boxed as it is, which has to be one of the type underneath with what is given there. */
	public function taking(v:Dynamic, ?given:Array<CType>):ScriptedAbstractValue {
		return boxOf(underlying == null || v is AbstractValue ? v : isLong ? Numbers.toLong(v) : impl.interp.releasedAs(v, given != null
			&& Numbers.isConvertible(v) ? beneath(given) : underlying));
	}

	/** @return How something declared `Dynamic` goes into it, or null when it is taken as it is. */
	public function wayFromAny():Null<Way> {
		for (conversion in conversions)
			if (conversion.takes != null && conversion.takes.match(CTPath(['Dynamic'], null | [])))
				return new Way(this, conversion.name);
		return null;
	}

	/** @return How a value of it goes where `Dynamic` is declared, or null when it does as it is. */
	public function wayToAny():Null<Way> {
		for (giver in givers)
			if (giver.gives != null && giver.gives.match(CTPath(['Dynamic'], null | [])))
				return new Way(this, giver.name);
		return null;
	}

	/** @return Whether it has functions that make a value of something else. */
	public inline function isMade():Bool {
		return conversions.length > 0;
	}

	/** @return Whether a value is of the type underneath. */
	public function isBeneath(v:Dynamic):Bool {
		return underlying == null || isExactly(v, underlying);
	}

	/** @return Whether a number with a fraction gets into it, by a `from` or by a `@:from` method. */
	public function takesParts():Bool {
		return Lambda.exists(from, isPart) || Lambda.exists(conversions, conversion -> conversion.takes == null || isPart(conversion.takes));
	}

	function isPart(t:CType):Bool {
		return impl.interp.isFloatType(t) || Interp.isDynamicType(t);
	}

	/** @return Whether a value can get into it in more than one way. */
	public inline function isChoosing():Bool {
		return from.length + conversions.length > 1;
	}

	/** @return Whether it leads on to what it is declared `from` and `to` where another type is wanted. */
	public function isTransitive():Bool {
		return decl.meta != null && Lambda.exists(decl.meta, m -> m.name == ':transitive');
	}

	function get_ways():Ways {
		return ways ??= new Ways(this);
	}

	/**
	 * @param t A type it is declared `from` or `to`.
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return The abstract that names, by a type parameter or itself, or null.
	 */
	public function leadsTo(t:CType, given:Null<Array<CType>>):Null<CType> {
		if (given != null && TypeParams.mentions(t))
			t = TypeParams.filled(impl.interp.absolute(t), params(), given);
		return impl.interp.isAbstractType(t) ? t : null;
	}

	/** @return Whether another abstract takes a value that this one is made from. */
	public function isLed(v:Dynamic):Bool {
		return Lambda.exists(from, t -> leadsTo(t, null) != null && takes(v, t));
	}

	#if (hxscript_cppia || hxscript_hl)
	function get_changes():Changes {
		return changes ??= new Changes(this);
	}
	#end

	/**
	 * @param name One of its functions, which takes the value it is called on first.
	 * @return It the way a script calls it, which gives and takes values of abstracts in their boxes, or null.
	 */
	public function own(name:String):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = impl.standIn();
		if (home != null)
			return impl.border.called(home, name, changes.isChanging(name));
		#end
		var slot:Null<Variable> = impl.__vars.get(name);
		return slot == null ? null : slot.whole();
	}

	/** @return What a `@:from` method makes of a value, boxed. */
	public function convert(method:String, v:Dynamic):ScriptedAbstractValue {
		return boxOf(Interp.convertBy(own(method), v));
	}

	/** @return Whether a type takes a value and is no wider than it: a whole number is taken as a `Float`, but is none. */
	function isExactly(v:Dynamic, t:Null<CType>):Bool {
		return switch (t) {
			case null | CTPath(['Dynamic'], _) | CTPath(['Any'], _): false;
			case _: takes(v, t) && (Numbers.kind(v) != Numbers.INT || !impl.interp.isFloatType(t)) && (v is AbstractValue || !impl.interp.isAbstractType(t));
		}
	}

	/**
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return What null is where this abstract is declared: 0 or false in its box over a type that cannot hold null.
	 */
	public function empty(given:Null<Array<CType>>):Null<ScriptedAbstractValue> {
		#if target.static
		if (emptying == DEEPEST)
			return null;
		emptying++;
		var held:Dynamic = isLong ? Numbers.toLong(null) : AbstractTools.underlying(impl.interp.emptyOf(given == null ? underlying : beneath(given)));
		emptying--;
		if (held != null)
			return new ScriptedAbstractValue(held, this).give(given);
		#end
		return null;
	}

	/**
	 * Whether a value that is none of this abstract's becomes one by itself, as Haxe decides.
	 *
	 * @param v The value.
	 * @return Whether a `from` or a `@:from` method takes it.
	 */
	public function accepts(v:Dynamic):Bool {
		for (t in from)
			if (impl.interp.isOf(v, t))
				return true;

		for (conversion in conversions)
			if (impl.interp.isOf(v, conversion.takes))
				return true;

		return false;
	}

	/**
	 * @param field The name of a member.
	 * @return The type its value is declared with, which is what `@:op(a.b)` answers for a name nothing is declared
	 *         under. Null when nothing says.
	 */
	public function memberType(field:String):Null<CType> {
		return impl.reflectHasField(field) || impl.declares(field) ? impl.variableType(field) : ops.exists('.') ? impl.returnType(ops.get('.')) : null;
	}

	/**
	 * @param literal A list, a map, a structure or a function as it is written where a value of this abstract is wanted.
	 * @param given What is given for the type parameters there, with full paths, or null.
	 * @param depth How many abstracts led here, this one included.
	 * @return The only type of that kind which a `from` or a `@:from` method takes, with full paths, or null.
	 */
	public function takenAs(literal:Expr, given:Null<Array<CType>>, depth:Int):Null<CType> {
		var reader:Interp = impl.interp;
		var found:Null<CType> = null;

		for (t in from) {
			var full:CType = reader.absolute(t);
			var taken:Null<CType> = reader.takenAs(literal, given == null ? full : TypeParams.filled(full, params(), given), depth);
			if (taken != null && found != null)
				return null;
			found ??= taken;
		}

		for (conversion in conversions) {
			var full:Null<CType> = conversion.takes == null ? null : reader.absolute(conversion.takes);
			if (full != null && given != null && TypeParams.mentions(full)) {
				var names:Array<String> = [];
				TypeParams.name(full, names);
				var told:Array<Null<CType>> = [for (_ in names) null];
				var answer:Null<CType> = impl.returnType(conversion.name);
				if (answer != null)
					TypeParams.compare(reader.absolute(answer), CTPath(path.split('.'), given), names, told);
				full = TypeParams.filled(full, names, told);
			}
			var taken:Null<CType> = full == null ? null : reader.takenAs(literal, full, depth);
			if (taken != null && found != null)
				return null;
			found ??= taken;
		}

		return found;
	}

	/** @return Whether there is only one type whose values become one of its own by themselves. */
	public inline function isTakingOne():Bool {
		return from.length + conversions.length == 1;
	}

	/** @return The names of its type parameters. */
	public inline function params():Array<String> {
		return decl.params ?? [];
	}

	/** @return Whether one of its functions may take or answer something whose type a type parameter stands for. */
	public inline function isOpen(name:String):Bool {
		return params().length > 0 || impl.isOpenFunction(name);
	}

	/** @return The type of a method as it is called on a value of this abstract, or null when there is none of that name. */
	public function methodType(name:String):Null<CType> {
		for (field in impl.decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KFunction(fn):
						var gives:Null<CType> = fn.ret ?? Border.answerOf(impl, name);
						Externs.ofFunction(impl.receivers != null && impl.receivers.exists(name) ? fn.args.slice(1) : fn.args, gives);
					case KVar(_): null;
				}

		return null;
	}

	/**
	 * @param id A bare name where a value of this abstract is meant.
	 * @return The constant of that name, or the constructor of an enum whose values become one by themselves, or null.
	 */
	public function constructorFor(id:String):Dynamic {
		if (constants.contains(id))
			return ReflectProxy.kept(impl, id);

		for (t in from) {
			var found:Dynamic = @:privateAccess impl.interp.constructorIn(t, id);
			if (found != null)
				return found;
		}

		return null;
	}

	/** @return Whether a value can lie underneath one of this abstract, which goes for all where another abstract does. */
	public function isOver(v:Dynamic):Bool {
		return v is AbstractValue || impl.interp.isAbstractType(underlying) || impl.interp.isOf(v, underlying);
	}

	/**
	 * @param made What a method of this abstract answered where a value of it is meant.
	 * @return It, boxed.
	 */
	public function boxOf(made:Dynamic):ScriptedAbstractValue {
		if (made is ScriptedAbstractValue && (cast made : ScriptedAbstractValue).owner == this)
			return made;

		var held:Dynamic = AbstractTools.underlying(made);
		if (Numbers.kind(held) == Numbers.INT && impl.interp.isFloatType(underlying))
			held = (held : Int) + 0.0;
		return new ScriptedAbstractValue(held, this);
	}

	/**
	 * @param v A number or a truth value that was put where this abstract is declared by something that knows nothing of it.
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return It as the one that lies underneath a value of this abstract.
	 */
	public function lying(v:Dynamic, given:Null<Array<CType>>):Dynamic {
		if (isLong || emptying == DEEPEST)
			return v;

		emptying++;
		var held:Dynamic = impl.interp.lying(v, given == null ? underlying : beneath(given));
		emptying--;
		return held;
	}

	/**
	 * @param t A type as written inside this abstract's module.
	 * @return Whether it names this abstract.
	 */
	public function isNamedBy(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): isNamedBy(inner);
			case CTPath(p, _): p[p.length - 1] == name;
			case _: false;
		}
	}

	/** @return Whether a value of it is taken where another type is declared, which goes for one that is null as well. */
	public function becomes(t:CType):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): becomes(inner);
			case CTPath(path, _):
				var name:String = path[path.length - 1];
				Lambda.exists(to, one -> one.match(CTPath(_[_.length - 1] => _ == name => true, _))) || Lambda.exists(toTargets, one -> one != null && one.substr(one.lastIndexOf('.') + 1) == name);
			case _: false;
		}
	}

	/** @return Whether a value of it can be used as one of the type underneath, with no method behind that. */
	public function opens():Bool {
		var printer:Printer = new Printer();
		var held:String = underlying == null ? '' : printer.typeToString(underlying);

		for (t in to)
			if (printer.typeToString(t) == held)
				return true;

		return false;
	}

	/**
	 * Rewrites an instance field into the static it compiles to: a method takes the boxed value as a
	 * leading `this` argument, and a constructor returns the value it built, since that value is what
	 * the caller boxes.
	 *
	 * @param f The instance field.
	 * @return The equivalent static field.
	 */
	function asStatic(f:FieldDecl):FieldDecl {
		return staticForm(f, name, underlying, true);
	}

	/**
	 * The implementation form of one of an abstract's fields, independent of any instance.
	 *
	 * @param f The declared field.
	 * @param name The abstract's own name, for spotting self-typed parameters.
	 * @param underlying The type the abstract boxes.
	 * @param boxed Whether a parameter of the abstract's own type is one of its values, with its methods and operators.
	 *              Otherwise it is the value underneath.
	 * @return The field as it appears on the implementation class.
	 */
	public static function staticForm(f:FieldDecl, name:String, underlying:Null<CType>, boxed:Bool = false):FieldDecl {
		function unbox(t:Null<CType>):Null<CType> {
			return switch (t) {
				case CTPath(p, _) if (!boxed && p.length > 0 && p[p.length - 1] == name): underlying;
				default: t;
			}
		}

		var kind:FieldKind = switch (f.kind) {
			case KFunction(fn):
				var args:Array<Argument> = [{name: 'this', t: underlying}];
				for (a in fn.args)
					args.push({
						name: a.name,
						t: unbox(a.t),
						opt: a.opt,
						value: a.value,
						rest: a.rest,
						isNulled: a.isNulled
					});
				var body:Expr = fn.expr;

				if (f.name == 'new') {
					var self:Expr = {e: EIdent('this'), pos: body.pos};
					body = {e: EBlock([answering(fn.expr, self), {e: EReturn(self), pos: body.pos}]), pos: body.pos};
				}

				KFunction({args: args, expr: body, ret: (f.name == 'new') ? underlying : fn.ret});
			default:
				f.kind;
		}

		return {
			name: (f.name == 'new') ? CTOR : f.name,
			meta: f.meta,
			kind: kind,
			access: f.access.concat([AStatic])
		};
	}

	/** @return The body of a constructor with every `return` of it answering the value made so far. */
	static function answering(e:Expr, self:Expr):Expr {
		return switch (e.e) {
			case EReturn(null): {e: EReturn(self), pos: e.pos};
			case EFunction(_, _, _, _, _): e;
			case _: ExprTools.map(e, inner -> answering(inner, self));
		}
	}

	/**
	 * Boxes a value as an instance of this abstract, running the constructor when one is declared.
	 *
	 * @param args The constructor arguments, or the single value to box when there is no constructor.
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return The boxed value.
	 */
	public function create(args:Array<Dynamic>, ?given:Array<CType>):ScriptedAbstractValue {
		var ctor:Dynamic = own(CTOR);
		Interp.writeBehind(args.length);
		if (ctor != null)
			return made(Interp.ask(null, ctor, [null].concat(args)), given);
		var maker:Null<String> = makerFor(given);
		if (maker != null)
			return made(Interp.ask(null, own(maker), [null].concat(args)), given);

		var under:Null<CType> = forwardsNew ? beneath(given) : null;
		return switch (under) {
			case CTPath(path, _): made(impl.interp.cnew(path.join('.'), args, under), given);
			case _: made(args[0], given);
		}
	}

	/**
	 * @param given What is given for the type parameters, with full paths, or null.
	 * @return The function that makes a value of that where the constructor has no body: the first that takes it, or the first
	 *         of all when none does. Null when there is none.
	 */
	public function makerFor(given:Null<Array<CType>>):Null<String> {
		if (makers.length == 0)
			return null;

		var on:Null<CType> = given == null ? null : beneath(given);
		if (on != null)
			for (maker in makers)
				if (maker.takes != null && TypeParams.accepts(impl.interp.absolute(maker.takes), on))
					return maker.name;
		return makers[0].name;
	}

	/** @return A new value over another one, which may be of this abstract itself where a type parameter stands for it. */
	inline function made(v:Dynamic, given:Null<Array<CType>>):ScriptedAbstractValue {
		return boxOf(given == null ? v : AbstractTools.underlying(v)).give(given);
	}

	/**
	 * Finds where a static named on this abstract is.
	 *
	 * @param field The name.
	 * @return The type underneath, when `@:forwardStatics` hands the name on to it, else null.
	 */
	public function staticOwner(field:String):Dynamic {
		if (!forwardsAllStatics && !forwardedStatics.contains(field))
			return null;

		return switch (underlying) {
			case CTPath(path, _): impl.interp.resolve(path.join('.'));
			case _: null;
		}
	}

	/**
	 * Whether this abstract declares a field.
	 *
	 * @param field The field name.
	 * @return True if the field exists.
	 */
	public function hasField(field:String):Bool {
		return impl != null && impl.reflectHasField(field);
	}

	/**
	 * Calls one of this abstract's methods against a boxed value.
	 *
	 * @param value The boxed underlying value, passed as the method's `this`.
	 * @param field The method name.
	 * @param args The call arguments.
	 * @param isCalled Whether a script calls it.
	 * @return The method's result.
	 */
	public function callField(value:Dynamic, field:String, args:Array<Dynamic>, isCalled:Bool = true):Dynamic {
		var f:Dynamic = own(field);
		if (f == null || !ReflectProxy.isFunction(f))
			return f;
		args ??= [];
		Interp.writeBehind(args.length);
		return Interp.handOn(null, f, [value].concat(args), isCalled);
	}

	/**
	 * Reads one of this abstract's fields against a boxed value: a property runs its getter, a method
	 * is returned bound to the value, and anything else is the static itself.
	 *
	 * @param value The boxed underlying value.
	 * @param field The field name.
	 * @param self What a function of the abstract runs on, when that is not the value itself.
	 * @return The field's value.
	 */
	public function getField(value:Dynamic, field:String, ?self:Dynamic):Dynamic {
		if (impl.reflectHasField('get_$field')) {
			var answer:Dynamic = callField(self ?? value, 'get_$field', []);
			var declared:Null<CType> = answer == null || answer is AbstractValue ? null : impl.variableType(field);
			return (declared != null && impl.interp.isAbstractType(declared)) ? impl.interp.tryCast(answer, declared) : answer;
		}

		var f:Dynamic = impl.reflectGetField(field);
		if (f != null && ReflectProxy.isFunction(f))
			return Interp.closure((args, isCalled) -> callField(self ?? value, field, args, isCalled));

		if (f == null && !impl.reflectHasField(field) && (forwards(field) || impl.interp.isInside(impl))) {
			var forwarded:Dynamic = ReflectProxy.keptProperty(value, field);
			if (forwarded == null && ops.exists('.') && !lists(value, field))
				return callField(value, ops.get('.'), [field]);

			#if (js || neko)
			/**
			 * A method read off the underlying value is not bound to it on these targets, and the call
			 * that follows passes the box as its receiver, so `push` on a `@:forward` abstract over an
			 * `Array` pushed onto the box and the array stayed empty. Bound to the value it came from.
			 */
			if (ReflectProxy.isFunction(forwarded))
				return ReflectProxy.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
					return ReflectProxy.callMethod(value, forwarded, args);
				});
			#end

			return forwarded;
		}

		if (f == null && ops.exists('.') && !impl.reflectHasField(field))
			return callField(value, ops.get('.'), [field]);

		return f;
	}

	/** @return Whether a value has a field or a method of a name, as far as the build knows. */
	static function lists(value:Dynamic, field:String):Bool {
		if (TypeTools.isPlain(value) || value is String || value is Array)
			return TypeTools.answers(value, field);

		return TypeProxy.getInstanceFields(TypeProxy.getClass(value)).contains(field);
	}

	/**
	 * Writes one of this abstract's fields against a boxed value, running a setter when declared.
	 *
	 * @param value The boxed underlying value.
	 * @param field The field name.
	 * @param v The value to write.
	 * @return The written value.
	 */
	public function setField(value:Dynamic, field:String, v:Dynamic):Dynamic {
		if (impl.reflectHasField('set_$field')) {
			Interp.writeConverting();
			return callField(value, 'set_$field', [v]);
		}

		if (!impl.reflectHasField(field)) {
			if (forwards(field) || (!ops.exists('.=') && impl.interp.isInside(impl))) {
				ReflectProxy.setProperty(value, field, v);
				return v;
			}

			if (ops.exists('.=')) {
				Interp.writeConverting(true);
				return callField(value, ops.get('.='), [field, v]);
			}
		}

		return impl.reflectSetField(field, v);
	}

	/** @return The abstract's path. */
	@:keep public function toString():String {
		return path;
	}

	/** @return Whether it has a static of a name. */
	public function reflectHasField(field:String):Bool {
		return impl != null && impl.reflectHasField(field);
	}

	/** @return What a static holds, or null when there is none of that name. */
	public function reflectGetField(field:String):Dynamic {
		return impl == null ? null : impl.reflectGetField(field);
	}

	/** @return What was written into a static, or null when there is none of that name. */
	public function reflectSetField(field:String, value:Dynamic):Dynamic {
		return impl == null ? null : impl.reflectSetField(field, value);
	}

	/** @return What reading a static answers, by its getter if it has one. */
	public function reflectGetProperty(property:String):Dynamic {
		return impl == null ? null : impl.reflectGetProperty(property);
	}

	/** @return What writing a static answers, by its setter if it has one. */
	public function reflectSetProperty(property:String, value:Dynamic):Dynamic {
		return impl == null ? null : impl.reflectSetProperty(property, value);
	}

	/** @return The names of its statics. */
	public function reflectListFields():Array<String> {
		return impl == null ? constants.copy() : impl.reflectListFields();
	}

	/** Delegates to the implementation, which owns the state. */
	public function snapshot():Void {
		if (impl != null)
			impl.snapshot();
	}
}
