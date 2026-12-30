package hxscript.proxy;

import hxscript.Environment;
import hxscript.runtime.AnyMap;
import hxscript.runtime.Interp;
import hxscript.types.HostEnumValue;
import hxscript.types.IScriptedInstance;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedInterface;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedEnumValue;
import hxscript.types.ScriptedTypedef;
import hxscript.types.AbstractValue;
import hxscript.types.AbstractTools;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedAbstractValue;
import hxscript.types.TypeTools;
import hxscript.proxy.TypeProxy.ICustomEnumValueType;

/**
 * A drop-in replacement for `Std`, aliased as `Std` inside the interpreter. It adds scripted-type
 * awareness to `isOfType`/`downcast` (walking the scripted class/interface chain) and forwards the
 * rest to native `Std`.
 */
@:keep
class StdProxy {
	/**
	 * Deprecated alias for `isOfType`.
	 *
	 * @param v The value to test.
	 * @param t The class or interface to test against.
	 * @return True if `v` is of type `t`.
	 */
	@:deprecated('Std.is is deprecated. Use Std.isOfType instead.')
	/**
	 * The old name for `isOfType`, kept because scripts written against older Haxe still use it.
	 *
	 * @param v The value.
	 * @param t The type to test against.
	 * @return Whether the value is of that type.
	 */
	public static inline function is(v:Dynamic, t:Dynamic):Bool {
		return isOfType(v, t);
	}

	/**
	 * Tests a scripted value against a scripted class or interface by walking its base chain
	 * (or checking implemented interfaces).
	 *
	 * @param v The value to test; a scripted instance, or one of the compiled class in place of `t`.
	 * @param t The scripted class or interface to test against.
	 * @return True if `v`'s scripted type is, extends, or implements `t`.
	 */
	static function matchesScripted(v:Dynamic, t:Dynamic):Bool {
		if (!(v is IScripted))
			return isCompiledAs(t, v);

		var base:ScriptedClass = @:privateAccess v.__base;
		if (base == null)
			return false;

		if (t is ScriptedInterface)
			return base.implementsInterface(cast t);

		while (base != null) {
			if (base == t)
				return true;

			var extending:Dynamic = base.extending;
			base = (extending is ScriptedClass) ? cast extending : null;
		}

		return false;
	}

	/**
	 * Whether a value is an instance of the compiled form of a scripted class or interface.
	 *
	 * With substitution on, an interpreted module's `new` makes the compiled class, while the name it
	 * tests the instance against still means the scripted one, so the test answers for both.
	 *
	 * @param t The scripted class or interface being tested against.
	 * @param v The value.
	 * @return Whether the value is of that type's compiled form.
	 */
	static function isCompiledAs(t:Dynamic, v:Dynamic):Bool {
		#if (hxscript_cppia || hxscript_hl)
		var interp:Interp = (t is ScriptedInterface) ? (cast t : ScriptedInterface).interp : (cast t : ScriptedClass).interp;
		var environment:Environment = interp.environment ?? TypeProxy.environment;
		if (environment == null || !environment.substituting)
			return false;

		var native:Null<Class<Dynamic>> = environment.compiled.get((cast t : IScriptedType).path);
		if (native != null)
			return Std.isOfType(v, native);
		return t is ScriptedInterface && !TypeTools.isClass(v) && environment.sourceOf(v)?.implementsInterface(cast t) == true;
		#else
		return false;
		#end
	}

	/**
	 * Runtime type check that understands scripted classes/interfaces.
	 *
	 * @param v The value to test.
	 * @param t The class or interface to test against.
	 * @return True if `v` is of type `t`.
	 */
	public static function isOfType(v:Dynamic, t:Dynamic):Bool {
		if (t is CoreType) {
			return switch (cast(t, CoreType)) {
				case CTInt: Std.isOfType(v, Int);
				case CTFloat: Std.isOfType(v, Float);
				case CTBool: Std.isOfType(v, Bool);
			};
		}
		if (t is ScriptedClass || t is ScriptedInterface) {
			return matchesScripted(v, t);
		} else if (t is ScriptedEnum) {
			if (!(v is ICustomEnumValueType))
				return Reflect.isEnumValue(v) && TypeProxy.inForce(t, (cast t : ScriptedEnum).module?.interp?.environment) == Type.getEnum(v);
			var e:Dynamic = cast(v, ICustomEnumValueType).typeGetEnum();
			return e == t || (e is ScriptedEnum && (cast(e, ScriptedEnum).path == cast(t, ScriptedEnum).path));
		} else if (t is ScriptedAbstract) {
			if (!(v is ScriptedAbstractValue))
				return false;
			var o:ScriptedAbstract = cast(v, ScriptedAbstractValue).owner;
			return o == t || (o != null && o.path == cast(t, ScriptedAbstract).path);
		} else if (t is ScriptedTypedef) {
			var named:ScriptedTypedef = cast t;
			return named.stands == null || named.alias is ScriptedTypedef ? named.matchesStructure(v) : isOfType(v, named.alias);
		} else if (v is HostEnumValue) {
			return t == Dynamic || (cast v : HostEnumValue).typeGetEnum() == t;
		#if (hxscript_cppia || hxscript_hl)
		} else if (v is IScriptedInstance && TypeProxy.environment != null && TypeProxy.environment.substituting && TypeTools.isClass(t)) {
			var of:Dynamic = TypeProxy.environment.declared(t);
			return of == t ? Std.isOfType(v, t) || isBehind(v, t) : isOfType(v, of);
		#end
		} else if (v is ScriptedEnumValue) {
			return t == Dynamic || TypeProxy.inForce((cast v : ScriptedEnumValue).typeGetEnum()) == t;
		} else if (v is IScriptedType) {
			return t == Dynamic || (t == (v is ScriptedEnum ? Enum : Class) && !(v is ScriptedAbstract)) || Std.isOfType(v, t);
		} else {
			return Std.isOfType(v, t) || (v is AnyMap && (cast v : AnyMap).isOf(t)) || (v is IScriptedInstance && isBehind(v, t));
		}
	}

	/** @return Whether the class of a script that an object is of names an interface of the host. */
	static function isBehind(v:IScriptedInstance, t:Dynamic):Bool {
		var type:Null<ScriptedClass> = @:privateAccess v.__base;
		return t is Class && type != null && type.implementsHost(Type.getClassName(t));
	}

	/**
	 * Safe cast that understands scripted classes/interfaces.
	 *
	 * @param value The value to cast.
	 * @param c The target class or interface.
	 * @return `value` if it is of type `c`, otherwise null.
	 */
	public static inline function downcast(value:Dynamic, c:Dynamic):Dynamic {
		if (c is CoreType)
			return (isOfType(value, c) ? value : null);
		if (c is ScriptedClass || c is ScriptedInterface) {
			return (matchesScripted(value, c) ? value : null);
		} else if (c is ScriptedEnum || c is ScriptedTypedef) {
			return (isOfType(value, c) ? value : null);
		} else {
			return isOfType(value, c) ? value : null;
		}
	}

	/**
	 * Deprecated alias for `downcast`.
	 *
	 * @param value The value to cast.
	 * @param c The target class.
	 * @return `value` if it is of type `c`, otherwise null.
	 */
	@:deprecated('Std.instance() is deprecated. Use Std.downcast() instead.')
	/**
	 * The old name for `downcast`, kept for the same reason as `is`.
	 *
	 * @param value The value.
	 * @param c The class to cast to.
	 * @return The value as that class, or null when it is not one.
	 */
	public static inline function instance(value:Dynamic, c:Dynamic):Dynamic {
		return downcast(value, c);
	}

	/**
	 * Converts a value to its string representation.
	 *
	 * @param s The value.
	 * @return Its string form.
	 */
	public static function string(s:Dynamic):String {
		#if hl
		/** HashLink takes a text for ended where a character of it is a zero. */
		if (s is String)
			return s;
		#end

		if (s is AbstractValue) {
			var box:Null<ScriptedAbstractValue> = s is ScriptedAbstractValue ? cast s : null;
			if (box != null && box.owner != null)
				return box.owner.hasField('toString') ? box.asString() : Std.string(box.asDynamic());

			var custom:Dynamic = Reflect.field(s, 'toString');

			#if js
			/**
			 * Every JavaScript object answers `toString`, from `Object.prototype`, so a wrapper with no
			 * `toString` of its own printed `[object Object]` where every other target printed the value.
			 */
			if (custom == js.Syntax.code("Object.prototype.toString"))
				custom = null;
			#end

			if (custom != null && Reflect.isFunction(custom))
				return Std.string(ReflectProxy.callMethod(s, custom, []));

			return Std.string(AbstractTools.underlying(s));
		}

		#if hl
		/** HashLink asks a structure for a `toString` that is a function of its own kind, which a script's is not. */
		if (s != null && Reflect.isObject(s) && Type.typeof(s) == TObject && Reflect.hasField(s, 'toString')) {
			var custom:Dynamic = Reflect.field(s, 'toString');
			if (Reflect.isFunction(custom))
				return Std.string(ReflectProxy.callMethod(s, custom, []));
		}
		#end

		return Std.string(s);
	}

	/**
	 * Truncates a float toward zero.
	 *
	 * @param x The float.
	 * @return The integer part.
	 */
	public static inline function int(x:Float):Int {
		return Std.int(x);
	}

	/**
	 * Parses an integer from a string.
	 *
	 * @param x The string.
	 * @return The parsed integer, or null if it isn't one.
	 */
	public static inline function parseInt(x:String):Null<Int> {
		return Std.parseInt(x);
	}

	/**
	 * Parses a float from a string.
	 *
	 * @param x The string.
	 * @return The parsed float, or `Math.NaN` if it isn't one.
	 */
	public static inline function parseFloat(x:String):Float {
		return Std.parseFloat(x);
	}

	/**
	 * Returns a random integer in `[0, x)`.
	 *
	 * @param x The exclusive upper bound.
	 * @return A random integer below `x`.
	 */
	public static inline function random(x:Int):Int {
		return Std.random(x);
	}
}
