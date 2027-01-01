package hxscript.runtime;

import hxscript.Environment;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.syntax.Expr;
import hxscript.types.AbstractTools;
import hxscript.types.AbstractValue;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.StructInit;
import hxscript.types.TypeParams;

/**
 * Which values of a script's class are of an abstract, for whoever hands it some without its own interpreter in between.
 *
 * The class compiled from it does not tell. Compiled code has what lies underneath a value of an abstract and converts
 * nothing it is given, so what interprets a script has to do both where the two meet.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
class Border {
	/** The class as the script declares it. */
	public var of(default, null):ScriptedClass;

	/** What was found out about its members so far, by name. */
	var members:Map<String, Null<Crossing>> = [];

	/** The types of its variables that were asked for so far, by name. */
	var types:Map<String, Null<CType>> = [];

	/** What members hold or answer that no type is written at, as the compiler found out, by the path of the class and the name. */
	static var told:Map<String, CType> = [];

	/**
	 * @param of A class of a script.
	 * @param name A member of it that is declared without a type.
	 * @param type What it holds or answers, with full paths.
	 */
	public static function tell(of:ScriptedClass, name:String, type:CType):Void {
		told.set(of.path + ' ' + name, type);
	}

	/** Forgets all of that. */
	public static function reset():Void {
		told = [];
	}

	/**
	 * @param of A class of a script.
	 * @param name A method it declares without a result.
	 * @return What it answers, when the class is compiled and the compiler found that out, else null.
	 */
	public static function answerOf(of:ScriptedClass, name:String):Null<CType> {
		#if (hxscript_cppia || hxscript_hl)
		var world:Null<Environment> = of.interp.environment;
		return world != null && world.substituting && world.compiled.exists(of.path) ? told.get(of.path + ' ' + name) : null;
		#else
		return null;
		#end
	}

	/** @param of The class as the script declares it. */
	public function new(of:ScriptedClass) {
		this.of = of;
	}

	/**
	 * @param name The name of a member, `new` for the constructor.
	 * @return How its values go over, or null when compiled code takes and gives them as they are.
	 */
	public function member(name:String):Null<Crossing> {
		if (members.exists(name))
			return members.get(name);

		var made:Null<Crossing> = find(name);
		members.set(name, made);
		return made;
	}

	/**
	 * Reads a static of the class compiled from this one.
	 *
	 * @param home The compiled class.
	 * @param name The static.
	 * @param held What it holds.
	 * @param isKept Whether a script asks, which has a value of an abstract in its box.
	 * @return It the way whoever asks has it.
	 */
	public function read(home:Class<Dynamic>, name:String, held:Dynamic, isKept:Bool):Dynamic {
		var v:Dynamic = of.interp.boolean(home, name, held);
		var crossing:Null<Crossing> = v == null ? null : member(name);
		if (crossing == null || crossing.isPlain)
			return v;
		if (crossing.isFunction)
			return isKept ? crossing.around(null, v) : crossing.open(v);
		return isKept ? crossing.back(v) : v;
	}

	/**
	 * @param home The class compiled from what an abstract declares.
	 * @param name One of its functions, which takes the value it is called on first.
	 * @param isChanging Whether it may put another value in the place of that one.
	 * @return It the way an interpreted script calls it, or null when there is none.
	 */
	public function called(home:Class<Dynamic>, name:String, isChanging:Bool):Dynamic {
		var f:Dynamic = Reflect.field(home, name);
		if (f == null || !Reflect.isFunction(f))
			return f;

		f = asDeclared(name, f, isChanging);
		var crossing:Null<Crossing> = member(name);
		if (crossing != null && crossing.isFunction && !crossing.isPlain)
			return crossing.around(null, f);
		return Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			Interp.takePassing();
			return of.interp.boolean(home, name, Wide.run(null, f, args.map(AbstractTools.opened)));
		});
	}

	/**
	 * What makes a value has no place for that value once compiled, and what may put another one in the place of the value
	 * it is called on takes it in a list of one.
	 *
	 * @param name A function of an abstract.
	 * @param f It, compiled.
	 * @param isChanging Whether it may put another value in the place of the one it is called on.
	 * @return It with the arguments it is declared with, that value first.
	 */
	static function asDeclared(name:String, f:Dynamic, isChanging:Bool):Dynamic {
		if (name == ScriptedAbstract.CTOR)
			return Reflect.makeVarArgs(args -> Wide.run(null, f, args.slice(1)));
		if (!isChanging)
			return f;

		return Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			var was:Dynamic = args[0];
			var held:Array<Dynamic> = [was];
			args[0] = held;
			var answer:Dynamic = Wide.run(null, f, args);
			Interp.reassigned = TypeProxy.isSame(held[0], was) ? null : {ref: held[0]};
			return answer;
		});
	}

	/**
	 * @param name A static.
	 * @param v What the host puts into it.
	 * @return It the way the class compiled from this one keeps it.
	 */
	public function given(name:String, v:Dynamic):Dynamic {
		var crossing:Null<Crossing> = member(name);
		return crossing == null || crossing.isFunction ? AbstractTools.underlying(v) : crossing.given(v);
	}

	/**
	 * @param name A variable.
	 * @return Its type with the full path of every type in it, or null when nothing says or there is no such variable.
	 */
	public function typeOf(name:String):Null<CType> {
		if (types.exists(name))
			return types.get(name);

		var by:Null<ScriptedClass> = declaring(name);
		var found:Null<CType> = switch (by == null ? null : declared(by, name).kind) {
			case KVar(v): v.type ?? heldBy(by, name, v.expr);
			case _: null;
		}
		found = found == null ? null : by.interp.absolute(found);
		types.set(name, found);
		return found;
	}

	function find(name:String):Null<Crossing> {
		var by:Null<ScriptedClass> = declaring(name);
		return switch (by == null ? null : declared(by, name).kind) {
			case KVar(v): Crossing.ofVariable(by.interp, v.type ?? heldBy(by, name, v.expr));
			case KFunction(fn): Crossing.ofFunction(by.interp, fn.args, fn.ret ?? told.get(by.path + ' ' + name), by.receivers?.exists(name) == true, fn.expr);
			case _: null;
		}
	}

	/** @return The class that declares a member, which is this one or one above it, or null. */
	function declaring(name:String):Null<ScriptedClass> {
		var above:Dynamic = of;
		while (above is ScriptedClass) {
			var by:ScriptedClass = cast above;
			if (declared(by, name) != null)
				return by;
			above = by.extending;
		}
		return null;
	}

	static function declared(by:ScriptedClass, name:String):Null<FieldDecl> {
		for (field in by.decl.fields)
			if (field.name == name)
				return field;
		return null;
	}

	/** @return The type of a variable that is declared without one, as the compiler found out or its first value tells it. */
	static function heldBy(by:ScriptedClass, name:String, first:Null<Expr>):Null<CType> {
		var known:Null<CType> = told.get(by.path + ' ' + name);
		if (known != null && !known.match(CTPath(['Dynamic'], null)))
			return known;

		var held:Null<Variable> = by.__vars?.get(name);
		if (held != null && held.a != null)
			return Shapes.ofBox(held.a);

		return first == null ? null : switch (first.e) {
			case ENew(path, _): CTPath(path.split('.'));
			case _: by.interp.declaredType(first);
		}
	}

	/**
	 * What comes from outside for a variable of a script. Whoever has a value of an abstract there has what lies
	 * underneath it, so it is taken for one without a conversion.
	 *
	 * @param o An object or a class of a script, or anything else.
	 * @param f The variable.
	 * @param v The value.
	 * @return The value for the variable.
	 */
	public static function taken(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (v == null || v is AbstractValue)
			return v;

		var base:Null<ScriptedClass> = o is ScriptedClass ? cast o : o is IScriptedInstance ? @:privateAccess (cast o : IScriptedInstance).__base : null;
		if (base == null)
			return v;

		var reader:Interp = base.interp;
		reader.writtenIn = reader;
		var t:Null<CType> = reader.memberType(o, f);
		return t == null ? v : (reader.writtenIn.madeOf(v, t) : Dynamic) ?? v;
	}
}

/** How what one member of a class, one constructor of an enum or a function handed over takes and gives is converted. */
@:access(hxscript.runtime.Interp)
class Crossing {
	/** The interpreter of the module the types are written in. */
	public var reader(default, null):Interp;

	/** The type of the variable, or of what the function answers. Null when that is of no abstract. */
	public var gives(default, null):Null<CType>;

	/** Whether it is a function. */
	public var isFunction(default, null):Bool = false;

	/** The parameters of the function. */
	var params:Array<Argument> = [];

	/** Which of them are of an abstract, by its type. */
	var takes:Array<Null<CType>> = [];

	/** How many arguments have to be given. */
	var required:Int = 0;

	/** Whether the last parameter takes all that are left. */
	var hasRest:Bool = false;

	/** Whether one may be left out that is not the last, which only the types can tell. */
	var isSkipping:Bool = false;

	/** Whether an argument is of an abstract. */
	var isTaking:Bool = false;

	/** Which of them are told where the call is written when they are left out, or null when none is. */
	var places:Null<Array<Bool>> = null;

	/** The type of each parameter, null for one that says nothing. A variable has only one. */
	var types:Array<Null<CType>> = [];

	/** Whether all goes over as it is but a value of an abstract that has a function to become what is declared there. */
	public var isPlain(default, null):Bool = false;

	/** Whether a value of an abstract stays in its box where a type parameter is declared, which only an enum can hold. */
	var isKeeping:Bool = false;

	/** Which of them are of a class of a script, by that class. */
	var classes:Array<Null<ScriptedClass>> = [];

	/** The class of a script the variable is of, or null. */
	var holds:Null<ScriptedClass> = null;

	/** Whether classes go over, for which compiled code has those of the host. */
	var isLending:Bool = false;

	/** What the function answers where that mentions type parameters which its arguments tell about, or null. */
	var unfilled:Null<CType> = null;

	/** Those type parameters. */
	var names:Array<String> = [];

	/** The types of the parameters that mention any, null for the others. */
	var telling:Array<Null<CType>> = [];

	function new(reader:Interp) {
		this.reader = reader;
	}

	/** @return How a variable of a type goes over, or null when no type is written. */
	public static function ofVariable(reader:Interp, t:Null<CType>):Null<Crossing> {
		var made:Crossing = new Crossing(reader);
		made.gives = made.meant(t);
		made.holds = made.classOf(t);
		made.isLending = reader.holdsClasses(t);
		made.isPlain = made.gives == null && made.holds == null && !made.isLending;
		made.types.push(t);
		return t == null ? null : made;
	}

	/** @return The class of a script a type is, or null for any other. */
	function classOf(t:Null<CType>):Null<ScriptedClass> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): classOf(inner);
			case CTPath(path, _):
				var named:Dynamic = reader.typeNamed(path.join('.'));
				named is ScriptedClass ? cast named : null;
			case _: null;
		}
	}

	/**
	 * Compiled code trusts what is declared, so that it cannot be handed an object of another class.
	 *
	 * @param v What an interpreted script hands over.
	 * @param of The class it is declared as, or null.
	 * @return The value, or the object that is made of a structure where the class is marked `@:structInit`.
	 * @throws String When the class is compiled and the value is no object of it.
	 */
	function checked(v:Dynamic, of:Null<ScriptedClass>):Dynamic {
		if (v == null || of == null)
			return v;
		var type:Dynamic = TypeProxy.inForce(of, reader.environment);
		if (type == of || Std.isOfType(v, type))
			return v;
		if (StructInit.isOn(of) && AbstractTools.isStructure(v))
			return StructInit.made(of, v, reader);

		var base:Null<ScriptedClass> = v is IScriptedInstance ? @:privateAccess (cast v : IScriptedInstance).__base : null;
		throw base != null && base.isOrExtends(of) ? 'This object of ${base.path} was made before its class was compiled' : '${AbstractTools.resolveName(v)} should be ${of.path}';
	}

	/**
	 * @param reader The interpreter of the module the function is written in.
	 * @param params What it takes.
	 * @param gives What it answers, or null when it does not say.
	 * @param isReceiving Whether the first argument is what lies underneath the value of an abstract it is a member of.
	 * @param body What it does, or null when that is not known.
	 * @return How what it takes and gives goes over, or null when nothing says what it takes and gives.
	 */
	public static function ofFunction(reader:Interp, params:Array<Argument>, gives:Null<CType>, isReceiving:Bool = false, ?body:Expr):Null<Crossing> {
		var made:Crossing = new Crossing(reader);
		made.isFunction = true;
		made.params = params;
		made.gives = made.meant(gives);
		var isGuarded:Bool = false;
		if (gives != null)
			TypeParams.name(gives, made.names);

		for (i => param in params) {
			var isRest:Bool = param.rest == true || Interp.isRestType(param.t);
			var t:Null<CType> = isReceiving && i == 0 ? null : Interp.isRestType(param.t) ? Interp.elementType(param.t) : param.t;
			var of:Null<CType> = t != null && reader.isAbstractType(t) ? t : null;
			var type:Null<ScriptedClass> = of == null ? made.classOf(t) : null;
			made.isLending = made.isLending || reader.holdsClasses(t);
			isGuarded = isGuarded || type != null || made.isLending || made.meant(t) != null;
			var isTelling:Bool = made.names.length > 0 && t != null && TypeParams.mentions(t);
			made.telling.push(isTelling ? t : null);
			if (isTelling)
				made.unfilled = gives;
			made.classes.push(type);
			made.takes.push(of);
			made.types.push(t == null && param.value != null && !isRest ? reader.valued(param) : t);
			made.isTaking = made.isTaking || of != null;
			if (param.opt && reader.isPlace(params, body, i)) {
				made.places = made.places ?? [for (_ in params) false];
				made.places[i] = true;
			}
			if (made.required < i)
				made.isSkipping = true;
			if (isRest)
				made.hasRest = true;
			else if (!param.opt)
				made.required++;
		}
		made.isPlain = !(made.gives != null || made.isTaking || made.isSkipping || made.places != null || isGuarded || made.unfilled != null);
		return made.isPlain && !Lambda.exists(made.types, t -> t != null) ? null : made;
	}

	/**
	 * @param reader The interpreter of the module the enum is written in.
	 * @param params What the constructor takes.
	 * @return How what it takes goes over, or null when nothing says what that is.
	 */
	public static function ofConstructor(reader:Interp, params:Array<Argument>):Null<Crossing> {
		var made:Null<Crossing> = ofFunction(reader, params, null);
		if (made != null)
			made.isKeeping = true;
		return made;
	}

	/**
	 * @param args What an interpreted script calls the function with.
	 * @return The type of what it answers to that, where a value of an abstract among it or in it tells that, else null.
	 */
	public function answered(args:Array<Dynamic>):Null<CType> {
		var given:Null<Array<Null<CType>>> = unfilled == null ? null : TypeParams.toldBy(names, telling, args);
		return given == null ? null : TypeParams.filled(unfilled, names, given);
	}

	/** @return A type when a value of it is one of an abstract, holds some, or is a function that takes or gives one. */
	function meant(t:Null<CType>):Null<CType> {
		return switch (t) {
			case null: null;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): meant(inner);
			case CTFun(args, ret): meant(ret) != null || Lambda.exists(args, arg -> meant(arg) != null) ? t : null;
			case CTNamed(_, inner): meant(inner);
			case _: reader.isAbstractType(t) || reader.holdsAbstracts(t) ? t : null;
		}
	}

	/**
	 * @param v What an interpreted script puts into the variable.
	 * @param from What it was written as, or null.
	 * @param by The interpreter whose code wrote it.
	 * @return It the way compiled code keeps it.
	 */
	public function put(v:Dynamic, ?from:Expr, ?by:Interp):Dynamic {
		var made:Dynamic = if (v == null || gives != null && reader.isAbstractType(gives)) reader.tryCast(v, types[0]) else v is AbstractValue ? reader.leftFor(v, types[0]) : handedOver(v, types[0], from, by);
		return checked(AbstractTools.opened(made), holds);
	}

	/** @return A value of no abstract the way compiled code takes it: one out of `Dynamic` as what is declared, and for a class of a script that of the host. */
	function handedOver(v:Dynamic, t:CType, from:Null<Expr>, by:Null<Interp>):Dynamic {
		if (from != null && by != null)
			v = by.fitting(v, t, from, reader);
		return isLending ? reader.lentFor(v, t) : v;
	}

	/** @return Whether a value of an abstract is among arguments, null where one could have been, or what is not of the type declared for it. */
	public function isMeeting(args:Array<Dynamic>):Bool {
		for (i => v in args)
			if (v is AbstractValue || (v == null ? ScriptedAbstract.converting : i < types.length && types[i] != null && !reader.isHeldBy(v, types[i])))
				return true;
		return false;
	}

	/**
	 * @param v An argument.
	 * @param at Which parameter takes it.
	 * @param from What it was written as, or null.
	 * @param by The interpreter whose code wrote it.
	 * @return It the way the parameter takes it. Null stays null where it may be left out.
	 */
	function taken(v:Dynamic, at:Int, from:Null<Expr>, by:Null<Interp>):Dynamic {
		var t:Null<CType> = types[at];
		if (t == null || v == null && from == null)
			return v;
		if (v == null && (params[at].opt || params[at].value != null))
			t = CTPath(['Null'], [t]);
		if (v != null && takes[at] == null)
			return v is AbstractValue ? reader.leftFor(v, t) : handedOver(v, t, from, by);
		return from == null || by == null ? reader.tryCast(v, t) : by.placedAs(v, t, from, reader);
	}

	/** @return What the host puts into the variable, which has what lies underneath a value of an abstract. */
	public function given(v:Dynamic):Dynamic {
		return checked(AbstractTools.underlying(v), holds);
	}

	/**
	 * @param args What the host calls the function with, which has what lies underneath a value of an abstract.
	 * @return The arguments the way compiled code takes them, one for each parameter.
	 */
	public function handed(args:Array<Dynamic>):Array<Dynamic> {
		var given:Array<Dynamic> = args.length < params.length ? reader.place(params, args, required, hasRest) : args.copy();
		for (i => v in given)
			given[i] = checked(AbstractTools.underlying(v), classes[i < classes.length ? i : classes.length - 1]);
		return given;
	}

	/**
	 * @param f The compiled function.
	 * @return It as a function the host can call.
	 */
	public function open(f:Dynamic):Dynamic {
		return Reflect.makeVarArgs(args -> Wide.run(null, f, handed(args)));
	}

	/**
	 * @param args What an interpreted script calls the function with.
	 * @param isCalled Whether it is a script that calls. The library hands over what lies underneath a value of an abstract.
	 * @return The arguments the way compiled code takes them, one for each parameter.
	 */
	public inline function into(args:Array<Dynamic>, isCalled:Bool = true):Array<Dynamic> {
		return arranged(args, isCalled, false);
	}

	/**
	 * @param args What an interpreted script calls the function with.
	 * @param isCalled Whether it is a script that calls.
	 * @param isBoxed Whether the values of abstracts stay in their boxes, which an interpreted function needs.
	 * @return The arguments, one for each parameter, as those take them.
	 */
	function arranged(args:Array<Dynamic>, isCalled:Bool, isBoxed:Bool):Array<Dynamic> {
		var from:Null<Array<Null<Expr>>> = isCalled && Interp.written != null && Interp.written.length == args.length ? Interp.written : null;
		var by:Null<Interp> = Interp.writtenBy;
		var given:Array<Dynamic>;
		Interp.written = null;

		if (args.length < params.length) {
			var was:Null<Array<Null<Expr>>> = reader.arriving;
			var wasFrom:Null<Interp> = reader.arrivingFrom;
			reader.arriving = from;
			reader.arrivingFrom = from == null ? null : by;
			if (from != null && by != null)
				for (e in from)
					if (e != null)
						by.isReleased(e);
			given = reader.place(params, args, required, hasRest);
			from = reader.arriving;
			reader.arriving = was;
			reader.arrivingFrom = wasFrom;
			if (places != null && isCalled && Interp.running != null)
				for (i => isPlace in places)
					if (isPlace && i < given.length && given[i] == null)
						given[i] = Interp.running.posInfos();
		} else
			given = args.copy();

		for (i => v in given) {
			var at:Int = i < takes.length ? i : takes.length - 1;
			var made:Dynamic = if (isCalled) taken(v, at, from == null ? null : from[i], by) else if (isBoxed && v != null && takes[at] != null)
				(reader.madeOf(v, takes[at]) : Dynamic) ?? v; else v;
			given[i] = isBoxed || isKeeping && takes[at] == null && reader.keepsBoxes(types[at]) ? made : checked(AbstractTools.opened(made), classes[at]);
		}

		Interp.written = isBoxed && from != null && from.length == given.length ? from : null;
		return given;
	}

	/**
	 * @param args What an interpreted script calls an interpreted function with.
	 * @param isCalled Whether it is a script that calls. The library hands over what lies underneath a value of an abstract.
	 * @return The arguments with those that are of an abstract as values of it.
	 */
	public function boxed(args:Array<Dynamic>, isCalled:Bool = true):Array<Dynamic> {
		return isTaking ? arranged(args, isCalled, true) : args;
	}

	/**
	 * @param v What compiled code gives.
	 * @param t The type of that where the arguments of the function told it, see `answered`.
	 * @return It the way an interpreted script has it: a value of an abstract as one, and of a list or a structure of such
	 *         values it is noted what they are.
	 */
	public function back(v:Dynamic, ?t:CType):Dynamic {
		t = t ?? gives;
		if (v == null || t == null || v is AbstractValue)
			return v;

		switch (t) {
			case CTFun(args, ret):
				var within:Null<Crossing> = Reflect.isFunction(v) ? ofFunction(reader, [
					for (i => arg in args)
						switch (arg) {
							case CTNamed(name, CTOpt(inner)): {name: name, t: inner, opt: true};
							case CTNamed(name, inner): {name: name, t: inner};
							case CTOpt(inner): {name: 'a$i', t: inner, opt: true};
							case inner: {name: 'a$i', t: inner};
						}
				], ret) : null;
				return within == null ? v : within.around(null, v);
			case _:
				if (reader.isAbstractType(t))
					return reader.asKept(v, t);
				Shapes.note(v, reader.absolute(t));
				return v;
		}
	}

	/**
	 * @param o What the function is a member of, or null.
	 * @param f The compiled function.
	 * @return It as a function an interpreted script can call.
	 */
	public function around(o:Dynamic, f:Dynamic):Dynamic {
		return Interp.closure(function(args:Array<Dynamic>, isCalled:Bool):Dynamic {
			var told:Null<CType> = answered(args);
			return back(Wide.run(o, #if hl ReflectProxy.uncast(f) #else f #end, into(args, isCalled)), told);
		});
	}
}
