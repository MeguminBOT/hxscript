package hxscript.runtime;

#if (hxscript_cppia || hxscript_hl)
import haxe.Constraints.IMap;
import hxscript.error.ErrorKind;
import hxscript.error.Hint;
import hxscript.error.InterpException;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.StdProxy;
import hxscript.proxy.TypeProxy;
import hxscript.types.AbstractTools;
import hxscript.types.ArgumentTools;
import hxscript.types.IScriptedType;
import hxscript.types.Lending;
import hxscript.types.Needs;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.Snapshot;
import hxscript.types.TypeParams;
import hxscript.types.TypeTools;

/**
 * What a compiled script asks for where only the value itself tells what has to happen. Each of these answers what the
 * interpreter answers for the same values.
 */
@:keep
class Compiled {
	/** The worlds that wait for classes whose bytecode a host loads by itself: where each class belongs, and what it is called. */
	static var awaited:Array<Null<{world:hxscript.Environment, paths:Map<String, String>}>> = [];

	/**
	 * Notes a world that waits for classes.
	 *
	 * @param world The world.
	 * @param paths What the classes are called, by the path each has in the world.
	 * @return The number their bytecode hands to `arrive`.
	 */
	public static function await(world:hxscript.Environment, paths:Map<String, String>):Int {
		return awaited.push({world: world, paths: paths}) - 1;
	}

	/** Puts classes into the world that waits for them, before anything of them runs. */
	public static function arrive(at:Int):Void {
		var waiting:Null<{world:hxscript.Environment, paths:Map<String, String>}> = awaited[at];
		if (waiting == null)
			return;

		awaited[at] = null;
		var world:hxscript.Environment = waiting.world;
		for (path => name in waiting.paths) {
			var type:Dynamic = Type.resolveClass(name);
			if (type == null)
				type = Type.resolveEnum(name);
			if (type != null)
				world.compiled.set(path, type);
		}
		world.substituting = true;
	}

	/** @return The sum of two numbers, or the text of both one after the other when one is a text. */
	public static function add(a:Dynamic, b:Dynamic):Dynamic {
		var left:Int = Numbers.kind(a);
		var right:Int = Numbers.kind(b);

		if (left == Numbers.INT && right == Numbers.INT)
			return (a : Int) + (b : Int);
		if ((left == Numbers.NONE || right == Numbers.NONE) && (a is String || b is String))
			return Std.string(a) + Std.string(b);

		return (a : Float) + (b : Float);
	}

	/** @return The same as `add`, where one is a text by what is written, which null is then as well. */
	public static function addText(a:Dynamic, b:Dynamic):Dynamic {
		return Numbers.kind(a) != Numbers.NONE && Numbers.kind(b) != Numbers.NONE ? add(a, b) : Std.string(a) + Std.string(b);
	}

	/** @return The same as `add`, where the numbers have a fraction even if nothing stands behind their point. */
	public static function addBroken(a:Dynamic, b:Dynamic):Dynamic {
		return areNumbers(a, b) ? ((a : Float) + (b : Float) : Dynamic) : add(a, b);
	}

	/** @return The difference, which wraps between whole numbers. */
	public static function sub(a:Dynamic, b:Dynamic):Dynamic {
		return areWhole(a, b) ? ((a : Int) - (b : Int) : Dynamic) : ((a : Float) - (b : Float) : Dynamic);
	}

	/** @return The product, which wraps between whole numbers. */
	public static function mul(a:Dynamic, b:Dynamic):Dynamic {
		return areWhole(a, b) ? ((a : Int) * (b : Int) : Dynamic) : ((a : Float) * (b : Float) : Dynamic);
	}

	/** @return The remainder. */
	public static function mod(a:Dynamic, b:Dynamic):Dynamic {
		return areWhole(a, b) ? ((a : Int) % (b : Int) : Dynamic) : ((a : Float) % (b : Float) : Dynamic);
	}

	/** @return The same as `add`, with what an `Int` cannot hold as a `Float`, see `Interp.goesPast`. */
	public static function addPast(a:Dynamic, b:Dynamic):Dynamic {
		if (!areWhole(a, b))
			return add(a, b);

		var x:Int = a;
		var y:Int = b;
		var sum:Int = x + y;
		return (x ^ sum) & (y ^ sum) < 0 ? (x * 1.0 + y : Dynamic) : sum;
	}

	/** @return The same for `sub`. */
	public static function subPast(a:Dynamic, b:Dynamic):Dynamic {
		if (!areWhole(a, b))
			return sub(a, b);

		var x:Int = a;
		var y:Int = b;
		var gap:Int = x - y;
		return (x ^ y) & (x ^ gap) < 0 ? (x * 1.0 - y : Dynamic) : gap;
	}

	/** @return The same for `mul`. Nothing times a negative number is -0, which an `Int` cannot be. */
	public static function mulPast(a:Dynamic, b:Dynamic):Dynamic {
		if (!areWhole(a, b))
			return mul(a, b);

		var x:Int = a;
		var y:Int = b;
		var product:Int = x * y;
		var whole:Float = x * 1.0 * y;
		return whole != product || product == 0 && (x < 0 || y < 0) ? (whole : Dynamic) : product;
	}

	/** @return The same for `mod`, which gives -0 for a negative number of which nothing is left, and no number by 0. */
	public static function modPast(a:Dynamic, b:Dynamic):Dynamic {
		if (!areWhole(a, b))
			return mod(a, b);

		var x:Int = a;
		var y:Int = b;
		if (y == 0)
			return Math.NaN;
		var rest:Int = y == -1 ? 0 : x % y;
		return rest == 0 && x < 0 ? (x * 0.0 : Dynamic) : rest;
	}

	/** @return The sum of two numbers of which only the bits are wanted, see `Interp.isHashed`. */
	public static function addBits(a:Dynamic, b:Dynamic):Float {
		return Numbers.addBits(broken(a), broken(b));
	}

	/** @return The same for the difference. */
	public static function subBits(a:Dynamic, b:Dynamic):Float {
		return Numbers.subBits(broken(a), broken(b));
	}

	/** @return The same for the product. */
	public static function mulBits(a:Dynamic, b:Dynamic):Float {
		return Numbers.mulBits(broken(a), broken(b));
	}

	/** @return The same for a number the other way around. */
	public static function negateBits(v:Dynamic):Float {
		var turned:Float = negateBroken(v);
		return Numbers.isBeyond(turned) ? Numbers.subBits(0, broken(v)) : turned;
	}

	/** @return The number the other way around, and 0 for null. */
	public static function negate(v:Dynamic):Dynamic {
		if (v == null)
			return 0;
		return Numbers.kind(v) == Numbers.INT ? (-(v : Int) : Dynamic) : (-(v : Float) : Dynamic);
	}

	/** @return The same as `negate`, where the number has a fraction even if nothing stands behind its point. */
	public static function negateBroken(v:Dynamic):Float {
		return v == null ? Numbers.turned(null) : -(v : Float);
	}

	/** @return The same as `negate`, with what an `Int` cannot hold as a `Float`: that of the smallest one, and -0. */
	public static function negatePast(v:Dynamic):Dynamic {
		if (v == null || Numbers.kind(v) != Numbers.INT)
			return negate(v);

		var x:Int = v;
		return x == -x ? (-(x + 0.0) : Dynamic) : -x;
	}

	static inline function areWhole(a:Dynamic, b:Dynamic):Bool {
		return Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT;
	}

	static inline function areNumbers(a:Dynamic, b:Dynamic):Bool {
		return Numbers.kind(a) != Numbers.NONE && Numbers.kind(b) != Numbers.NONE;
	}

	/** @return Whether `a` comes before `b`. */
	public static function less(a:Dynamic, b:Dynamic):Bool {
		return Numbers.areOrdered(a, b) ? (a : Float) < (b : Float) : a < b;
	}

	/** @return Whether `a` comes before `b` or is the same. */
	public static function atMost(a:Dynamic, b:Dynamic):Bool {
		return Numbers.areOrdered(a, b) ? (a : Float) <= (b : Float) : a <= b;
	}

	/** @return Whether `a` comes behind `b`. */
	public static function more(a:Dynamic, b:Dynamic):Bool {
		return Numbers.areOrdered(a, b) ? (a : Float) > (b : Float) : a > b;
	}

	/** @return Whether `a` comes behind `b` or is the same. */
	public static function atLeast(a:Dynamic, b:Dynamic):Bool {
		return Numbers.areOrdered(a, b) ? (a : Float) >= (b : Float) : a >= b;
	}

	/** @return Whether both are the same. */
	public static function equals(a:Dynamic, b:Dynamic):Bool {
		if (areNumbers(a, b))
			return (a : Float) == (b : Float);
		if (a is ICustomEnumValueType || b is ICustomEnumValueType)
			return TypeProxy.enumEq(a, b);
		if (a is IScriptedType || b is IScriptedType)
			return TypeProxy.inForce(a) == TypeProxy.inForce(b) || Lending.areOne(a, b);
		return TypeProxy.isSame(a, b);
	}

	/** See `Intrinsics.search`. */
	public static function search(list:Dynamic, f:String, args:Array<Dynamic>):Dynamic {
		return list is Array && Intrinsics.searches(f, args[0]) ? Intrinsics.search(list, f, args) : invoke(list, f, args);
	}

	/** @return The number as one with a fraction. */
	public static function broken(v:Dynamic):Float {
		return v;
	}

	/** @return The bits of a number, see `Numbers.toBits`. */
	public static function whole(v:Dynamic):Int {
		return Numbers.toBits(v);
	}

	/** @return Whether a condition holds, see `Numbers.holds`. */
	public static function holds(v:Dynamic):Bool {
		return Numbers.holds(v);
	}

	/** @return `true`, whatever it is given, so that something can be done while a condition is looked at. */
	public static function always(v:Dynamic):Bool {
		return true;
	}

	/** @return Whether a value is what a pattern names. */
	public static function matches(v:Dynamic, with:Dynamic):Bool {
		return Interp.matchValues(v, with);
	}

	/** @return The value as an `Int`, which it has to be. */
	public static function int(v:Dynamic):Int {
		if (Numbers.kind(v) == Numbers.INT)
			return v;
		if (v == null)
			return 0;
		return Std.isOfType(v, Int) ? Std.int(v) : wrong(v, 'Int');
	}

	/** @return The value as a `Float`, which it has to be. */
	public static function float(v:Dynamic):Float {
		var kind:Int = Numbers.kind(v);
		if (kind == Numbers.INT)
			return (v : Int);
		if (kind == Numbers.FLOAT)
			return v;
		return v == null ? 0.0 : (Std.isOfType(v, Float) ? v : wrong(v, 'Float'));
	}

	/** @return The value as a `Bool`, which it has to be. */
	public static function bool(v:Dynamic):Bool {
		return v == null ? false : (Std.isOfType(v, Bool) ? v : wrong(v, 'Bool'));
	}

	/** @return What an `Int` holds of a value out of `Dynamic`, which makes a number or a truth value one. */
	public static function toInt(v:Dynamic):Int {
		if (Numbers.kind(v) == Numbers.INT)
			return v;
		return Numbers.isConvertible(v) ? Numbers.toInt(v) : int(v);
	}

	/** See `Numbers.toLong`. With `mayBeNull` null stays null. */
	public static function toLong(v:Dynamic, mayBeNull:Bool):Dynamic {
		return v == null && mayBeNull ? null : Numbers.toLong(v);
	}

	/** @return What a `Float` holds of a value out of `Dynamic`, which makes a truth value a number. */
	public static function toFloat(v:Dynamic):Float {
		return Numbers.isConvertible(v) ? Numbers.toFloat(v) : float(v);
	}

	/** @return The same where a script may have a whole number, which stays one. */
	public static function toNumber(v:Dynamic):Dynamic {
		return v == null || Numbers.kind(v) == Numbers.INT ? v : (toFloat(v) : Dynamic);
	}

	/** @return What a `Bool` holds of a value out of `Dynamic`, which makes a number a truth value. */
	public static function toBool(v:Dynamic):Bool {
		return Numbers.isConvertible(v) ? Numbers.toBool(v) : bool(v);
	}

	/** @return The value as a text, which it has to be. */
	public static function string(v:Dynamic):Null<String> {
		return v == null || v is String ? v : wrong(v, 'String');
	}

	/** @return The value as a text, whatever it is. */
	public static function text(v:Dynamic):Null<String> {
		return v == null || v is String ? v : Std.string(v);
	}

	/**
	 * @param v A value.
	 * @param type What it has to be.
	 * @param name The name of that.
	 * @return The value.
	 */
	public static function checked(v:Dynamic, type:Dynamic, name:String):Dynamic {
		return v == null || type == null || StdProxy.isOfType(v, type) ? v : wrong(v, name);
	}

	/**
	 * @param v What is put where a number or a condition is declared and anything else is kept as well.
	 * @param none What stands there for null.
	 * @return What is kept.
	 */
	public static function filled(v:Dynamic, none:Dynamic):Dynamic {
		return v == null ? none : v;
	}

	/**
	 * @param v What a function gets for an argument without a type, where it goes to something that gives numbers or truth values.
	 * @param none What stands there for null.
	 * @param kind What it is given there: `Numbers.INT`, `Numbers.FLOAT`, or `Numbers.NONE` for a truth value.
	 * @return A number or a truth value as that, and anything else as it is.
	 */
	public static function given(v:Dynamic, none:Dynamic, kind:Int):Dynamic {
		if (v == null)
			return none;

		var is:Int = Numbers.kind(v);
		if (is == kind && is != Numbers.NONE || !Numbers.isConvertible(v))
			return v;
		if (kind == Numbers.INT)
			return Numbers.toInt(v);
		if (kind == Numbers.FLOAT)
			return Numbers.toFloat(v);
		return Numbers.toBool(v);
	}

	/** @return A list with what a type parameter stands for that it was made with, see `Gaps.close`. */
	public static function closed(v:Dynamic, blank:Dynamic, isWhole:Bool):Dynamic {
		if (v is Array)
			Gaps.close(v, blank, isWhole);
		return v;
	}

	/** @return The value, which has to be a map. */
	public static function mapped(v:Dynamic):Dynamic {
		return v == null || v is IMap ? v : wrong(v, 'Map');
	}

	/** @return The value, which has to be a list. */
	public static function listed(v:Dynamic):Dynamic {
		return v == null || v is Array ? v : wrong(v, 'Array');
	}

	/** @return The value, which has to be a function. */
	public static function called(v:Dynamic):Dynamic {
		return v == null || Reflect.isFunction(v) ? v : wrong(v, 'a function');
	}

	/**
	 * @param v A value.
	 * @param names The fields it has to have.
	 * @return The value.
	 */
	public static function shaped(v:Dynamic, names:Array<Dynamic>):Dynamic {
		if (v != null)
			for (name in names)
				if (!TypeTools.answers(v, name))
					return wrong(v, '{ ' + names.join(', ') + ' }');
		return v;
	}

	static function wrong(v:Dynamic, name:String):Dynamic {
		throw new InterpException(null, '${AbstractTools.resolveName(v)} should be $name');
	}

	/**
	 * @param v What a script calls.
	 * @return It, when it is a function.
	 */
	public static function callee(v:Dynamic):Dynamic {
		if (v != null && !Reflect.isFunction(v))
			throw new InterpException(null, Hint.typeName(v) + ' is not a function');
		return v;
	}

	/** Calls a function with arguments that are only known now. */
	public static function apply(o:Dynamic, f:Dynamic, args:Array<Dynamic>):Dynamic {
		return ReflectProxy.callMethod(o, callee(f), args);
	}

	/**
	 * Writes values with `trace`.
	 *
	 * @param f What `trace` stands for, which the host can replace.
	 * @param values The values.
	 * @param place Where the script says it.
	 * @return What it answers.
	 */
	public static function trace(f:Dynamic, values:Array<Dynamic>, place:Dynamic):Dynamic {
		Interp.tracedAt = place;
		var given:Dynamic = apply(null, f, values);
		Interp.tracedAt = null;
		return given;
	}

	/** Reads a function of the host that takes a rest argument, see `ArgumentTools.asValue`. */
	public static function valueOf(o:Dynamic, f:String):Dynamic {
		var read:Dynamic = ReflectProxy.getProperty(o, f);
		return ReflectProxy.isFunction(read) ? ArgumentTools.asValue(o, f, read) : read;
	}

	/**
	 * Calls a method that may have been given fewer arguments than it takes, which are then put where they belong.
	 *
	 * @param o What it is called on.
	 * @param f The method.
	 * @param args What the script gives.
	 * @param place Where the call is written, for a method that is told.
	 * @return What it answers.
	 */
	public static function invoke(o:Dynamic, f:String, args:Array<Dynamic>, ?place:Dynamic):Dynamic {
		var fun:Dynamic = method(o, f);
		return ReflectProxy.callMethod(o, fun, ArgumentTools.isLoose(fun, f, args) ? ArgumentTools.forMethod(o, f, args, null, place) : args);
	}

	/**
	 * @param o What a method is called on.
	 * @param f The method.
	 * @return It, or what stands in for it.
	 */
	public static function method(o:Dynamic, f:String):Dynamic {
		if (o == null)
			throw new InterpException(null, 'Null access to field ' + f, null, ENullAccess(f));

		var fun:Dynamic = ReflectProxy.getProperty(o, f);
		return Reflect.isFunction(fun) ? fun : standIn(o, f);
	}

	/** @return What is called on a value that has no function of a name when it runs. */
	static function standIn(o:Dynamic, f:String):Dynamic {
		if (Intrinsics.has(o, f))
			return Reflect.makeVarArgs((args:Array<Dynamic>) -> Intrinsics.call(o, f, args));

		var shim:Null<(Dynamic, Array<Dynamic>) -> Dynamic> = @:privateAccess Interp.resolveCallShim(o, f);
		if (shim != null)
			return Reflect.makeVarArgs((args:Array<Dynamic>) -> shim(o, args));

		var members:Array<String> = Hint.membersOfValue(o);
		if (members.length > 0 && members.indexOf(f) < 0)
			throw new InterpException(null, Hint.typeName(o) + ' has no field ' + f, null, EUnknownField(o, f));
		throw new InterpException(null, 'Cannot call ' + Hint.typeName(o) + '.' + f);
	}

	/** @return A type found by its name the way compiled code has it: as what an interface or an enum was compiled to. */
	public static function standing(t:Dynamic):Dynamic {
		return TypeProxy.inForce(t);
	}

	/**
	 * Gives a function some of its arguments, or calls the method `bind` of anything else.
	 *
	 * @param f The function.
	 * @param given The arguments.
	 * @param left Which of them are given later.
	 * @return A function that takes these and whatever follows them.
	 */
	public static function bound(f:Dynamic, given:Array<Dynamic>, left:Array<Dynamic>):Dynamic {
		if (!Reflect.isFunction(f))
			return invoke(f, 'bind', given);

		return Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			var all:Array<Dynamic> = given.copy();
			for (i => at in left)
				if (i < args.length)
					all[at] = args[i];
			return ReflectProxy.callMethod(null, f, args.length > left.length ? all.concat(args.slice(left.length)) : all);
		});
	}

	/** Calls what `Config.callShims` has in place of a static function of the host. */
	public static function replaced(type:Dynamic, f:String, args:Array<Dynamic>):Dynamic {
		var standIn:Null<(Dynamic, Array<Dynamic>) -> Dynamic> = @:privateAccess Interp.resolveCallShim(type, f);
		return standIn == null ? invoke(type, f, args) : standIn(type, args);
	}

	/** Calls one of the functions every enum value has, on something that may as well be an object with a method of that name. */
	public static function ofEnum(o:Dynamic, f:String, args:Array<Dynamic>):Dynamic {
		if (constructor(o) == null)
			return invoke(o, f, args);

		return switch (f) {
			case 'getName': TypeProxy.enumConstructor(o);
			case 'getIndex': TypeProxy.enumIndex(o);
			case 'getParameters': TypeProxy.enumParameters(o);
			case _: TypeProxy.enumEq(o, args[0]);
		}
	}

	/** See `ArgumentTools.complete`. */
	public static function completed(type:Dynamic, f:Null<String>, args:Array<Dynamic>, count:Int, ?place:Dynamic):Array<Dynamic> {
		return ArgumentTools.complete(type, f, args, count, place);
	}

	/**
	 * Writes a field of something only the value itself knows.
	 *
	 * @param o The value, which must not be null.
	 * @param f The field.
	 * @param v What to put there.
	 * @return What the assignment answers.
	 */
	public static function assign(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (o == null)
			throw new InterpException(null, 'Null access to field ' + f, null, ENullAccess(f));
		#if cpp
		if (Fields.isStructure(o))
			return Fields.put(o, f, v);
		#end
		return Fields.assign(o, f, Border.taken(o, f, v));
	}

	/**
	 * Calls a method the value has, or else the first function a `using` brings that takes the value.
	 *
	 * @param o The value.
	 * @param f The name.
	 * @param args What the script gives.
	 * @param holders The types the `using` names.
	 * @param takes What the function of each takes first, or null for anything.
	 * @param place Where the call is written, for a function that is told.
	 * @return What it answers.
	 */
	public static function either(o:Dynamic, f:String, args:Array<Dynamic>, holders:Array<Dynamic>, takes:Array<Dynamic>, ?place:Dynamic):Dynamic {
		var own:Dynamic = o == null ? null : ReflectProxy.getProperty(o, f);
		if (own != null && Reflect.isFunction(own))
			return invoke(o, f, args, place);

		for (i => holder in holders)
			if (isTaken(o, f, holder, takes[i])) {
				var fun:Dynamic = ReflectProxy.field(holder, f);
				var given:Array<Dynamic> = [o].concat(args);
				return ReflectProxy.callMethod(holder, fun, ArgumentTools.isLoose(fun, f, given) ? ArgumentTools.forMethod(holder, f, given, null, place) : given);
			}

		return invoke(o, f, args, place);
	}

	/**
	 * Reads a member the value has, or else the first function a `using` brings that takes the value.
	 *
	 * @param o The value.
	 * @param f The name.
	 * @param holders The types the `using` names.
	 * @param takes What the function of each takes first, or null for anything.
	 * @return The member, or a function that hands the value on in front of what it is given.
	 */
	public static function eitherOf(o:Dynamic, f:String, holders:Array<Dynamic>, takes:Array<Dynamic>):Dynamic {
		var own:Dynamic = o == null ? null : valueOf(o, f);
		if (own != null || TypeTools.isWithout(o, f) != true)
			return own;

		for (i => holder in holders)
			if (isTaken(o, f, holder, takes[i]))
				return ReflectProxy.makeVarArgs(args -> either(o, f, args, [holder], [takes[i]]));
		return null;
	}

	/**
	 * @param o The value a `using` is asked for.
	 * @param f The name.
	 * @param holder The type the `using` names.
	 * @param takes What its function takes first: a type, the names of the fields of a structure, or `()` for a function.
	 *        Null when only the host may know.
	 * @return Whether the function takes the value.
	 */
	static function isTaken(o:Dynamic, f:String, holder:Dynamic, takes:Dynamic):Bool {
		if (o == null)
			return true;
		if (takes == null)
			return !(holder is Class) || ArgumentTools.takesFirst(holder, f, o);
		if (!(takes is Array))
			return StdProxy.isOfType(o, takes);

		for (name in (takes : Array<String>))
			if (name == '()' ? !ReflectProxy.isFunction(o) : TypeTools.lacks(o, name))
				return false;
		return true;
	}

	/**
	 * @param v Anything a `for` can walk.
	 * @param holders The types a `using` names that have an `iterator`, if any.
	 * @param takes What the function of each takes first, see `isTaken`.
	 * @return What walks it.
	 */
	public static function walk(v:Dynamic, ?holders:Array<Dynamic>, ?takes:Array<Dynamic>):Walker {
		if (v is Array)
			return new Walker((v : Array<Dynamic>).iterator());
		if (v is IntIterator) {
			var range:Iterator<Int> = (v : IntIterator);
			return new Walker(cast range);
		}

		return new Walker((v is String && holders != null ? null : Iterators.of(v)) ?? stepping(v, 'iterator', holders, takes));
	}

	/**
	 * @param v Anything a `for` with a key and a value can walk.
	 * @param holders The types a `using` names that have a `keyValueIterator`, if any.
	 * @param takes What the function of each takes first, see `isTaken`.
	 * @return What walks it.
	 */
	public static function walkPairs(v:Dynamic, ?holders:Array<Dynamic>, ?takes:Array<Dynamic>):Walker {
		return new Walker((v is String && holders != null ? null : cast Iterators.ofPairs(v)) ?? stepping(v, 'keyValueIterator', holders, takes));
	}

	/**
	 * @param more Tells whether there is another element.
	 * @param take Gives the next one.
	 * @return What walks them.
	 */
	public static function steps(more:Dynamic, take:Dynamic):Walker {
		return new Walker(new hxscript.runtime.Iterators.CallIterator(() -> ReflectProxy.callMethod(null, more, []) == true, () -> ReflectProxy.callMethod(null, take, [])));
	}

	/**
	 * Finds out how a value is made one of an abstract: by the first type that is exactly its own, or else by the first
	 * that takes it.
	 *
	 * @param v The value.
	 * @param takes The types that are taken as they are, and then what each function takes. Null is anything, or when it is
	 *        the only one what has no type that can be asked for.
	 * @param count How many of them are taken as they are.
	 * @param told Which one it is by the types that are written, or -1 when those do not tell.
	 * @return Which one it is, or -1 when the value is taken as it is.
	 */
	public static function wayFor(v:Dynamic, takes:Array<Dynamic>, count:Int, told:Int):Int {
		if (told >= 0 && (v == null || takes[told] != null && StdProxy.isOfType(v, takes[told])))
			return told;
		if (v == null)
			return -1;

		var isWhole:Bool = Numbers.kind(v) == Numbers.INT;
		for (i => type in takes)
			if (type == null ? takes.length == 1 && AbstractTools.isKept(v) && !(v is String || v is Array) : !(isWhole && type == Float) && StdProxy.isOfType(v, type))
				return i;
		for (i => type in takes)
			if (type == null ? i >= count : StdProxy.isOfType(v, type))
				return i;
		return -1;
	}

	static function stepping(v:Dynamic, by:String, holders:Null<Array<Dynamic>>, takes:Null<Array<Dynamic>>):Iterator<Dynamic> {
		var isPlain:Bool = v == null || v is String || v is Float || v is Bool;
		var it:Dynamic = v;
		if (isPlain || ReflectProxy.field(v, 'hasNext') == null || ReflectProxy.field(v, 'next') == null) {
			var make:Dynamic = isPlain ? null : ReflectProxy.field(v, by);
			if (make != null)
				it = ReflectProxy.callMethod(v, make, []);
			else if (holders != null)
				for (i => holder in holders)
					if (isTaken(v, by, holder, takes[i])) {
						it = ReflectProxy.callMethod(holder, ReflectProxy.field(holder, by), [v]);
						break;
					}
			if (it is String)
				return by == 'iterator' ? Iterators.of(it) : cast Iterators.ofPairs(it);
		}

		var has:Dynamic = it == null || it is Float || it is Bool ? null : ReflectProxy.field(it, 'hasNext');
		var next:Dynamic = has == null ? null : ReflectProxy.field(it, 'next');

		if (has == null || next == null)
			throw new InterpException(null, 'Invalid iterator ' + it, null, EInvalidIterator(it));

		return new hxscript.runtime.Iterators.CallIterator(() -> ReflectProxy.callMethod(it, has, []) == true, () -> ReflectProxy.callMethod(it, next, []));
	}

	/**
	 * @param into The map so far, or null.
	 * @param key A key.
	 * @param v What it leads to.
	 * @return The map, made for that kind of key when there was none.
	 */
	public static function put(into:Dynamic, key:Dynamic, v:Dynamic):Dynamic {
		into ??= AnyMap.forKey(key);
		(into : IMap<Dynamic, Dynamic>).set(key, v);
		return into;
	}

	/** @return A map that takes the kind of its first key. */
	public static function map():Dynamic {
		return new AnyMap();
	}

	/**
	 * @param v A map, or null.
	 * @param empty A map with nothing in it for the keys of the place it is put into.
	 * @return The first, which takes such keys from now on when it had none.
	 */
	public static function settled(v:Dynamic, empty:Dynamic):Dynamic {
		if (v is AnyMap)
			(cast v : AnyMap).settle(empty);
		return v;
	}

	/**
	 * @param e What a `catch` was given.
	 * @return What was thrown.
	 */
	public static function thrown(e:Dynamic):Dynamic {
		var raw:Dynamic = e is haxe.Exception ? @:privateAccess (e : haxe.Exception).unwrap() : e;
		return raw is haxe.ValueException ? (raw : haxe.ValueException).value : raw;
	}

	/**
	 * @param e What a `catch` was given.
	 * @return The exception around it.
	 */
	public static function exception(e:Dynamic):haxe.Exception {
		return @:privateAccess haxe.Exception.caught(e);
	}

	/**
	 * @param held What was thrown.
	 * @param raised The exception around it.
	 * @param f What a script asks of it.
	 * @return The one of both that answers.
	 */
	public static function raised(held:Dynamic, raised:haxe.Exception, f:String):Dynamic {
		var own:Dynamic = (held is String || !Reflect.isObject(held)) ? null : ReflectProxy.getProperty(held, f);
		return own != null ? held : raised;
	}

	/**
	 * @param held What was thrown.
	 * @param raised The exception around it.
	 * @param type What a `catch` takes.
	 * @return What the `catch` holds, or null when it does not take that.
	 */
	public static function caught(held:Dynamic, raised:haxe.Exception, type:Dynamic):Dynamic {
		if (StdProxy.isOfType(held, type))
			return held;
		return !(held is haxe.Exception) && StdProxy.isOfType(raised, type) ? raised : null;
	}

	/**
	 * @param v A value.
	 * @param name A name in a pattern that nothing else answers to.
	 * @return Whether the value was made with a constructor of that name.
	 */
	public static function isNamed(v:Dynamic, name:String):Bool {
		var made:Null<String> = constructor(v);
		if (made == null && v != null)
			throw new InterpException(null, 'Unknown identifier: $name, pattern variables must be lower-case or with \'var \' prefix');
		return made == name;
	}

	/** @return The name of the constructor an enum value was made with, or null for anything else. */
	public static function constructor(v:Dynamic):Null<String> {
		if (v == null || !(v is ICustomEnumValueType || Reflect.isEnumValue(v)))
			return null;
		return TypeProxy.enumConstructor(v);
	}

	/** @return What an enum value was made with, at a position. */
	public static function parameter(v:Dynamic, at:Int):Dynamic {
		var held:Array<Dynamic> = TypeProxy.enumParameters(v);
		return held == null ? null : held[at];
	}

	/** @return Whether a value has a field of that name. */
	public static function has(v:Dynamic, name:String):Bool {
		if (v == null || !Reflect.isObject(v))
			return false;
		if (ReflectProxy.hasField(v, name))
			return true;

		var of:Dynamic = TypeProxy.getClass(v);
		return of != null && TypeProxy.getInstanceFields(of).indexOf(name) >= 0;
	}

	/** @return Whether a value is a list with that many elements. */
	public static function isList(v:Dynamic, length:Int):Bool {
		return v is Array && (v : Array<Dynamic>).length == length;
	}

	/** @return Whether a value is something with fields. */
	public static function isStructure(v:Dynamic):Bool {
		return Reflect.isObject(v);
	}

	/**
	 * @param v A list, or null.
	 * @param of What its type says it holds: `Int`, `Float`, `Bool` or `String`.
	 * @return Whether it is stored that way, or can be from now on.
	 */
	public static function isPacked(v:Dynamic, of:String):Bool {
		if (v == null)
			return true;
		#if hxscript_cppia
		return hxscript.cppia.Arrays.isPacked(v, of);
		#else
		return !(v is Array) || Lambda.foreach((v : Array<Dynamic>), item -> switch (of) {
			case 'Int': Numbers.kind(item) == Numbers.INT;
			case 'Float': Numbers.kind(item) != Numbers.NONE;
			case 'Bool': item is Bool;
			case _: item == null || item is String;
		});
		#end
	}

	/** @return A function that takes any number of arguments and hands them on in a list. */
	public static function gathering(f:Array<Dynamic>->Dynamic):Dynamic {
		return Reflect.makeVarArgs(f);
	}

	/**
	 * @param type A class, of the host or of a script.
	 * @param blanks What null is for each argument that is given, or null where it is null for all of them.
	 * @return A function that makes objects of it.
	 */
	public static function maker(type:Dynamic, blanks:Null<Array<Dynamic>>):Dynamic {
		return Reflect.makeVarArgs(args -> TypeProxy.createInstance(type, blanks == null ? args : filledWith(args, blanks)));
	}

	/**
	 * @param f A function.
	 * @param blanks What null is for each argument that is given.
	 * @return The same where null is that, and not what the function has for an argument that is left out.
	 */
	public static function filling(f:Dynamic, blanks:Array<Dynamic>):Dynamic {
		return Reflect.makeVarArgs(args -> Wide.run(null, f, filledWith(args, blanks)));
	}

	/** @return Arguments with something else in the place of null. */
	static function filledWith(args:Array<Dynamic>, blanks:Array<Dynamic>):Array<Dynamic> {
		return [for (i => arg in args) arg ?? blanks[i]];
	}

	/** See `Givens.received`. */
	public static function received(f:String, home:String, text:String, of:Dynamic, args:Array<Dynamic>, isAsked:Bool):Dynamic {
		return Givens.received(f, home, text, of, args, isAsked);
	}

	/** See `Givens.begun`. */
	public static function begun(held:Dynamic, home:String, text:String, args:Array<Dynamic>, isAsked:Bool):Dynamic {
		return Givens.begun(held, home, text, args, isAsked);
	}

	/** See `Givens.gap`. */
	public static function gapOf(by:Dynamic, from:String, name:String):Int {
		return Givens.gap(by, from, name);
	}

	/**
	 * Hands what is given for the type parameters of a function to it, right before it is called.
	 *
	 * @param f The function.
	 * @param text That, as bytecode writes it down.
	 * @param by What is given for the type parameters in it, or null.
	 * @param from The class this is written in.
	 */
	public static function hand(f:String, text:String, by:Dynamic, from:String):Void {
		TypeParams.hand(f, Givens.types(text, by, from));
	}

	/** Hands what is given for the type parameters of a class to the object that is made of it next, see `hand`. */
	public static function making(path:String, text:String, by:Dynamic, from:String):Void {
		TypeParams.made = {of: path, given: Givens.types(text, by, from)};
	}

	/** See `Givens.make`. */
	public static function make(by:Dynamic, from:String, name:String, args:Array<Dynamic>):Dynamic {
		return Givens.make(by, from, name, args);
	}

	/** See `Givens.constant`. */
	public static function constant(by:Dynamic, from:String, name:String):Dynamic {
		return Givens.constant(by, from, name);
	}

	/**
	 * Stands where a script names something that does not exist when it runs.
	 *
	 * @param name What it names.
	 * @throws InterpException Always.
	 */
	public static function unknown(name:String):Dynamic {
		throw new InterpException(null, 'Unknown identifier: $name', null, EUnknownVariable(name));
	}

	/** @return The type at a path, as the host knows it. */
	public static function type(path:String):Dynamic {
		return switch (path) {
			case 'Class': Class;
			case 'Enum': Enum;
			case _: TypeTools.resolve(path);
		}
	}

	/** @return What a static held before its class was compiled, by the path of that and its name, see `Snapshot.before`. */
	public static function kept(path:String, name:String):Dynamic {
		var world:hxscript.Environment = TypeProxy.environment;
		return AbstractTools.underlying(new Snapshot(world, true).before(Needs.classOf(world.resolve(path)), name));
	}

	/**
	 * Reports what a method threw that the host calls, when the class of the object is one marked `@:safe`.
	 *
	 * @param o The object.
	 * @param e What was thrown.
	 * @param name The method.
	 * @throws Dynamic The same when it is not.
	 */
	public static function failed(o:Dynamic, e:Dynamic, name:String):Void {
		var type:Null<ScriptedClass> = TypeProxy.environment?.sourceOf(o);
		if (type == null || !type.safe)
			throw e;
		type.threw(e, name);
		type.onInstanceError(e, name);
	}
}

/** Walks a value one element after the other. */
@:keep
class Walker {
	var items:Iterator<Dynamic>;

	/** @param items What gives the elements. */
	public function new(items:Iterator<Dynamic>) {
		this.items = items;
	}

	/** @return Whether there is another one. */
	public function hasNext():Bool {
		return items.hasNext();
	}

	/** @return The next one. */
	public function next():Dynamic {
		return items.next();
	}
}
#end
