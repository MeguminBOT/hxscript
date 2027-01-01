package hxscript.proxy;

import hxscript.types.*;
import hxscript.Config;
import hxscript.runtime.AnyMap;
import hxscript.runtime.ScriptedEnumMap;
import hxscript.runtime.Wide;
import Type.ValueType;

/**
 * A drop-in replacement for `haxe.Type`, aliased as `Type` inside the interpreter. Every method dispatches to
 * a scripted type's own implementation when the value implements the matching `ICustom*` interface, and falls
 * back to native `haxe.Type` (through the `Config.typeProxy` and the blacklist) otherwise.
 */
@:keep
class TypeProxy {
	/** The world used to resolve scripted types by name; set before interpreting. */
	public static var environment:Environment = null;

	/**
	 * @param t What a script gives where a class or an enum is wanted.
	 * @return It. hxcpp would end the process over anything else, where the other targets raise an error.
	 */
	static inline function aClass(t:Dynamic):Dynamic {
		#if cpp
		if (!TypeTools.isClass(t) && !(t is Enum))
			throw 'Not a type: ' + Std.string(t);
		#end
		return t;
	}

	/**
	 * @param v What a script gives where a value of an enum is wanted.
	 * @return It, for the same reason.
	 */
	static inline function anEnumValue(v:Dynamic):Dynamic {
		#if cpp
		if (!Reflect.isEnumValue(v))
			throw 'Not a value of an enum: ' + Std.string(v);
		#end
		return v;
	}

	/**
	 * Returns the class of a value.
	 *
	 * @param o The value to inspect.
	 * @return The scripted class for a scripted instance, else the (proxied, blacklist-gated) native class.
	 */
	public static inline function getClass(o:Dynamic):Dynamic {
		if (o is ICustomClassType) {
			var o:ICustomClassType = cast o;
			return inForce(o.typeGetClass());
		} else {
			var t:Class<Dynamic> = Type.getClass(o);
			if (t == AnyMap)
				t = Type.getClass((cast o : AnyMap).made()) ?? t;
			if (t == null)
				return null;
			if (t == ScriptedEnumMap)
				return haxe.ds.EnumValueMap;

			/**
			 * The class itself when nothing stands in for it, the way `getSuperClass` and
			 * `resolveClass` already answer. Handing back null instead lost every class with no proxy
			 * entry, which is most of them, and a backend that replaces a scripted class outright
			 * makes that reachable: its instances are not the bridge's, so this is the branch they
			 * take.
			 */
			return (ConfigUtil.assertBlacklisted(Config.typeProxy.get(Type.getClassName(t)) ?? t));
		}
	}

	/**
	 * Returns the enum of an enum value.
	 *
	 * @param o The enum value to inspect.
	 * @return The scripted enum for a scripted value, else the (proxied, blacklist-gated) native enum.
	 */
	public static inline function getEnum(o:Dynamic):Dynamic {
		if (o is ICustomEnumValueType) {
			var o:ICustomEnumValueType = cast o;
			return inForce(o.typeGetEnum());
		} else {
			var t:Enum<Dynamic> = Type.getEnum(o);
			if (t == null)
				return null;

			return (ConfigUtil.assertBlacklisted(Config.typeProxy.get(Type.getEnumName(t)) ?? t));
		}
	}

	/**
	 * Returns the super-class of a class.
	 *
	 * @param c The class to inspect.
	 * @return The scripted base for a scripted class (its `extending`), else the native super-class.
	 */
	public static function getSuperClass(c:Dynamic):Dynamic {
		if (c is ScriptedClass) {
			var above:Dynamic = cast(c, ScriptedClass).extending;
			if (above == null || above is ScriptedClass)
				return inForce(above);
			c = above;
		}

		var c:Class<Dynamic> = Type.getSuperClass(aClass(c));
		if (c == null)
			return null;
		#if cpp
		/** What cppia puts above a class that extends nothing. */
		if (Type.getClassName(c) == 'Dynamic')
			return null;
		#end

		return (ConfigUtil.assertBlacklisted(Config.typeProxy.get(Type.getClassName(c)) ?? c));
	}

	/**
	 * Returns the fully-qualified name of a class.
	 *
	 * @param c The class to inspect.
	 * @return The scripted class's path, or the native class name.
	 */
	public static inline function getClassName(c:Dynamic):String {
		if (c is ScriptedClass)
			return cast(c, ScriptedClass).path;
		if (c is ScriptedInterface)
			return cast(c, ScriptedInterface).path;

		var name:String = #if (hxscript_cppia || hxscript_hl) hxscript.compile.Built.writtenAs(Type.getClassName(c)) #else Type.getClassName(c) #end;
		return proxied().get(name) ?? name;
	}

	/** What the classes standing in for some of the standard library are called there, by their own names. */
	static var standIns:Null<Map<String, String>> = null;

	static function proxied():Map<String, String> {
		if (standIns == null)
			standIns = [
				for (name => proxy in Config.typeProxy)
					if (proxy != null && TypeTools.isClass(proxy)) Type.getClassName(proxy) => name
			];

		return standIns;
	}

	/**
	 * Returns the fully-qualified name of an enum.
	 *
	 * @param e The enum to inspect.
	 * @return The scripted enum's path, or the native enum name.
	 */
	public static inline function getEnumName(e:Dynamic):String {
		if (e is ScriptedEnum)
			return cast(e, ScriptedEnum).path;

		return #if (hxscript_cppia || hxscript_hl) hxscript.compile.Built.writtenAs(Type.getEnumName(aClass(e))) #else Type.getEnumName(aClass(e)) #end;
	}

	/**
	 * Resolves a class by name, preferring a scripted class in the environment.
	 *
	 * @param name The fully-qualified class name.
	 * @return The scripted or native class, or null if unknown/blacklisted.
	 */
	public static inline function resolveClass(name:String):Dynamic {
		var t:Dynamic = environment?.resolve(name);
		if (t != null && (t is ScriptedClass || t is ScriptedInterface))
			return inForce(t);

		t = Config.typeProxy.get(name) ?? Type.resolveClass(name);
		return t == null ? null : ConfigUtil.assertBlacklisted(t);
	}

	/**
	 * @param t A type.
	 * @param world The world it is of, the one that runs when it is null.
	 * @return It as it runs, which is what was compiled from it where the world has that in its place.
	 */
	public static function inForce(t:Dynamic, ?world:Environment):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		if (t is ScriptedClass || t is ScriptedEnum || t is ScriptedInterface) {
			var of:Null<Environment> = world ?? environment;
			var path:String = (cast t : IScriptedType).path;
			var native:Dynamic = of == null || !of.substituting ? null : (of.compiled.get(path) : Dynamic) #if hxscript_hl ?? of.shared.get(path) #end;
			if (native != null)
				return native;
		}
		#end
		return t;
	}

	/**
	 * Resolves an enum by name, preferring a scripted enum in the environment.
	 *
	 * @param name The fully-qualified enum name.
	 * @return The scripted or native enum, or null if unknown/blacklisted.
	 */
	public static inline function resolveEnum(name:String):Dynamic {
		var t:Dynamic = environment?.resolve(name);
		if (t != null && t is ScriptedEnum)
			return inForce(t);

		t = Type.resolveEnum(name);
		if (t == null)
			return null;

		return (ConfigUtil.assertBlacklisted(Config.typeProxy.get(name) ?? t));
	}

	/**
	 * Constructs an instance of a class.
	 *
	 * @param cl The scripted or native class.
	 * @param args Constructor arguments.
	 * @return The new instance.
	 */
	public static inline function createInstance(cl:Dynamic, args:Array<Dynamic>):Dynamic {
		if (cl is ICustomClassType) {
			var cl:ICustomClassType = cast cl;
			return cl.typeCreateInstance(args);
		} else {
			#if (hxscript_cppia || hxscript_hl)
			return Wide.create(cl, environment != null && environment.substituting && cl is Class ? gathered(cl, args) : args);
			#else
			return Wide.create(cl, args);
			#end
		}
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * Hands the arguments of a constructor that takes any number of them to a compiled class the way it takes them,
	 * which is in a list.
	 *
	 * @param cl A class of the host or a compiled one.
	 * @param args The arguments as they are given.
	 * @return The arguments to hand on.
	 */
	@:access(hxscript.runtime.Interp.isRestType)
	public static function gathered(cl:Class<Dynamic>, args:Array<Dynamic>):Array<Dynamic> {
		var path:String = hxscript.compile.Built.writtenAs(Type.getClassName(cl));
		if (environment.compiled.get(path) != cl)
			return args;

		var type:Dynamic = environment.resolve(path);
		var made:Null<hxscript.syntax.Expr.FunctionDecl> = null;
		while (made == null && type is hxscript.types.ScriptedClass) {
			made = (cast type : hxscript.types.ScriptedClass).constructorDeclared();
			type = (cast type : hxscript.types.ScriptedClass).extending;
		}

		var count:Int = made == null ? 0 : made.args.length - 1;
		if (made == null || count < 0 || !(made.args[count].rest == true || hxscript.runtime.Interp.isRestType(made.args[count].t)))
			return args;

		var first:Array<Dynamic> = args.slice(0, count);
		while (first.length < count)
			first.push(null);
		first.push(args.slice(count));
		return first;
	}
	#end

	/**
	 * Constructs an instance without running its constructor.
	 *
	 * @param cl The scripted or native class.
	 * @return The uninitialized instance.
	 */
	public static inline function createEmptyInstance(cl:Dynamic):Dynamic {
		if (cl is ICustomClassType) {
			var cl:ICustomClassType = cast cl;
			return cl.typeCreateEmptyInstance();
		} else {
			return Type.createEmptyInstance(aClass(cl));
		}
	}

	/**
	 * Constructs an enum value by constructor name.
	 *
	 * @param e The scripted or native enum.
	 * @param constr The constructor name.
	 * @param params Constructor arguments, if any.
	 * @return The enum value.
	 */
	public static inline function createEnum(e:Dynamic, constr:String, ?params:Array<Dynamic>):Dynamic {
		if (e is ICustomEnumType) {
			var e:ICustomEnumType = cast e;
			return e.typeCreateEnum(constr, params);
		} else if (namesScript(e, params)) {
			return ofKind(constr, params[0]);
		} else {
			return Type.createEnum(aClass(e), constr, params);
		}
	}

	/** @return Whether a constructor of `ValueType` is given a type of a script, where the enum wants one of the host. */
	static function namesScript(e:Dynamic, params:Null<Array<Dynamic>>):Bool {
		return params != null && params.length == 1 && params[0] is IScriptedType && e == ValueType;
	}

	/**
	 * Constructs an enum value by constructor index.
	 *
	 * @param e The scripted or native enum.
	 * @param index The constructor index.
	 * @param params Constructor arguments, if any.
	 * @return The enum value.
	 */
	public static inline function createEnumIndex(e:Dynamic, index:Int, ?params:Array<Dynamic>):Dynamic {
		if (e is ICustomEnumType) {
			var e:ICustomEnumType = cast e;
			return e.typeCreateEnumIndex(index, params);
		} else if (namesScript(e, params)) {
			return ofKind(Type.getEnumConstructs(e)[index], params[0]);
		} else {
			return Type.createEnumIndex(aClass(e), index, params);
		}
	}

	/**
	 * Lists a class's instance field names.
	 *
	 * @param c The scripted or native class.
	 * @return The instance field names.
	 */
	public static inline function getInstanceFields(c:Dynamic):Array<String> {
		if (c is ICustomClassType) {
			var c:ICustomClassType = cast c;
			return c.typeGetInstanceFields();
		} else {
			return shown(Type.getInstanceFields(aClass(c)));
		}
	}

	/** @return The names of members without those a compiled class has for itself. */
	static function shown(names:Array<String>):Array<String> {
		#if (hxscript_cppia || hxscript_hl)
		return names.filter(name -> name.indexOf('@') < 0);
		#else
		return names;
		#end
	}

	/**
	 * Lists a class's static field names.
	 *
	 * @param c The scripted or native class.
	 * @return The static field names.
	 */
	public static inline function getClassFields(c:Dynamic):Array<String> {
		if (c is ICustomClassType) {
			var c:ICustomClassType = cast c;
			return c.typeGetClassFields();
		} else {
			return shown(Type.getClassFields(aClass(c)));
		}
	}

	/**
	 * Lists an enum's constructor names.
	 *
	 * @param e The scripted or native enum.
	 * @return The constructor names.
	 */
	public static inline function getEnumConstructs(e:Dynamic):Array<String> {
		if (e is ICustomEnumType) {
			var e:ICustomEnumType = cast e;
			return e.typeGetEnumConstructs();
		} else {
			return Type.getEnumConstructs(aClass(e));
		}
	}

	/**
	 * Returns the runtime value-type tag of a value.
	 *
	 * @param v The value to inspect.
	 * @return Its `ValueType`, or what stands for one that names a type of a script.
	 */
	public static function typeof(v:Dynamic):Dynamic {
		if (v is AbstractValue)
			return typeof(AbstractTools.underlying(v));
		if (v is IScriptedType)
			return ValueType.TObject;
		if (v is ICustomEnumValueType)
			return ofKind('TEnum', (cast v : ICustomEnumValueType).typeGetEnum());
		if (v is IScriptedInstance)
			return ofKind('TClass', (cast v : IScriptedInstance).typeGetClass());

		var kind:ValueType = Type.typeof(v);
		return switch (kind) {
			case TClass(t) if (ConfigUtil.typeIsBlacklisted(t)): TUnknown;
			case TEnum(t) if (ConfigUtil.typeIsBlacklisted(t)): TUnknown;
			case _: kind;
		}
	}

	/** @return A value of `ValueType` that names a type of a script. */
	static function ofKind(kind:String, t:Dynamic):Dynamic {
		t = Lending.given(inForce(t));
		return t is IScriptedType ? new HostEnumValue(ValueType, kind, [t]) : Type.createEnum(ValueType, kind, [t]);
	}

	/**
	 * Structural equality of two enum values.
	 *
	 * @param a The first value.
	 * @param b The second value.
	 * @return True if both are equal; a scripted value only equals another one of a script's enum.
	 */
	public static function enumEq(a:Dynamic, b:Dynamic):Bool {
		if (a is ICustomEnumValueType && b is ICustomEnumValueType)
			return cast(a, ICustomEnumValueType).eq(b);
		if (a is ICustomEnumValueType)
			return a is ScriptedEnumValue && (cast a : ScriptedEnumValue).isLike(b);
		if (b is ICustomEnumValueType)
			return b is ScriptedEnumValue && (cast b : ScriptedEnumValue).isLike(a);

		#if cpp
		return isAlike(a, b);
		#else
		return Type.enumEq(a, b);
		#end
	}

	#if cpp
	/**
	 * Compares two values of enums argument by argument. The library itself asks a text or an enum value how it compares
	 * with null, which ends the process.
	 *
	 * @param a One value.
	 * @param b The other.
	 * @return Whether they were made alike.
	 */
	static function isAlike(a:Dynamic, b:Dynamic):Bool {
		if (a == null || b == null || !Reflect.isEnumValue(a) || !Reflect.isEnumValue(b))
			return a == null ? b == null : b != null && a == b;
		if (Type.enumIndex(a) != Type.enumIndex(b))
			return false;

		var mine:Enum<Dynamic> = Type.getEnum(a);
		var other:Enum<Dynamic> = Type.getEnum(b);
		if (mine != other && Type.getEnumName(mine) != Type.getEnumName(other))
			return false;

		var held:Array<Dynamic> = Type.enumParameters(a);
		var against:Array<Dynamic> = Type.enumParameters(b);
		if (held.length != against.length)
			return false;
		for (i in 0...held.length)
			if (!isSame(held[i], against[i]))
				return false;
		return true;
	}
	#end

	/** @return Whether two values are the same, or values of an enum that were made alike. */
	public static #if !cpp inline #end function isSame(a:Dynamic, b:Dynamic):Bool {
		#if cpp
		if (a == null || b == null)
			return a == null && b == null;
		return Reflect.isEnumValue(a) && Reflect.isEnumValue(b) ? isAlike(a, b) : a == b;
		#else
		return a == b;
		#end
	}

	/**
	 * Returns an enum value's constructor name.
	 *
	 * @param e The enum value.
	 * @return The constructor name.
	 */
	public static inline function enumConstructor(e:Dynamic):String {
		if (e is ICustomEnumValueType)
			return cast(e, ICustomEnumValueType).constructor;

		return Type.enumConstructor(anEnumValue(e));
	}

	/**
	 * Returns an enum value's constructor arguments.
	 *
	 * @param e The enum value.
	 * @return The arguments, or an empty array for a parameterless constructor.
	 */
	public static inline function enumParameters(e:Dynamic):Array<Dynamic> {
		if (e is ICustomEnumValueType)
			return (cast(e, ICustomEnumValueType).arguments ?? []);

		return Type.enumParameters(anEnumValue(e));
	}

	/**
	 * Returns an enum value's constructor index.
	 *
	 * @param e The enum value.
	 * @return The constructor index.
	 */
	public static inline function enumIndex(e:Dynamic):Int {
		if (e is ICustomEnumValueType)
			return cast(e, ICustomEnumValueType).index;

		return Type.enumIndex(anEnumValue(e));
	}

	/**
	 * Returns every parameterless value of an enum.
	 *
	 * @param e The scripted or native enum.
	 * @return The parameterless enum values.
	 */
	public static inline function allEnums(e:Dynamic):Array<Dynamic> {
		if (e is ICustomEnumType) {
			var e:ICustomEnumType = cast e;
			return e.typeAllEnums();
		} else {
			return Type.allEnums(aClass(e));
		}
	}
}

/** Implemented by a scripted class so `TypeProxy` can reflect on it like a native `Class`. */
interface ICustomClassType extends ICustomType {
	/** @return A new instance with no constructor run. */
	public function typeCreateEmptyInstance():Dynamic;

	/**
	 * @param args Constructor arguments.
	 * @return A new instance.
	 */
	public function typeCreateInstance(args:Array<Dynamic>):Dynamic;

	/** @return The instance field names. */
	public function typeGetInstanceFields():Array<String>;

	/** @return The static field names. */
	public function typeGetClassFields():Array<String>;

	/** @return The class object standing in for this scripted class. */
	public function typeGetClass():Dynamic;
}

/** Implemented by a scripted enum so `TypeProxy` can reflect on it like a native `Enum`. */
interface ICustomEnumType extends ICustomType {
	/**
	 * @param index The constructor index.
	 * @param params Constructor arguments, if any.
	 * @return The enum value.
	 */
	public function typeCreateEnumIndex(index:Int, ?params:Array<Dynamic>):Dynamic;

	/**
	 * @param constr The constructor name.
	 * @param params Constructor arguments, if any.
	 * @return The enum value.
	 */
	public function typeCreateEnum(constr:String, ?params:Array<Dynamic>):Dynamic;

	/** @return The constructor names. */
	public function typeGetEnumConstructs():Array<String>;

	/** @return The enum's fully-qualified name. */
	public function typeGetEnumName():String;

	/** @return Every parameterless value of the enum. */
	public function typeAllEnums():Array<Dynamic>;
}

/** Implemented by a scripted enum value so `TypeProxy` can reflect on it like a native `EnumValue`. */
interface ICustomEnumValueType extends ICustomType {
	/** The value's constructor index. */
	public var index:Int;

	/** The value's constructor name. */
	#if (js || lua) @:native("constructorName") #end public var constructor:String;

	/** The value's constructor arguments. */
	public var arguments:Array<Dynamic>;

	/** @return The enum this value belongs to. */
	public function typeGetEnum():Dynamic;

	/**
	 * Structural equality against another scripted enum value.
	 *
	 * @param e The value to compare with.
	 * @return True if equal.
	 */
	public function eq(e:ICustomEnumValueType):Bool;
}

/** Base marker for the reflection interfaces a scripted type may implement. */
interface ICustomType {}
