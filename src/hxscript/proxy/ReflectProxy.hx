package hxscript.proxy;

import hxscript.proxy.TypeProxy;
import hxscript.runtime.Wide;
import hxscript.types.AbstractTools;
#if (hxscript_cppia || hxscript_hl)
import hxscript.types.ScriptedClass;
import hxscript.types.TypeTools;
#end

/**
 * A drop-in replacement for `Reflect`, aliased as `Reflect` inside the interpreter. Field/property
 * access and listing dispatch to an object's own `ICustomReflection` implementation when present
 * (so scripted instances expose their script fields); everything else forwards to native `Reflect`.
 */
@:keep
class ReflectProxy {
	/**
	 * Tests whether an object has a field.
	 *
	 * @param o The object.
	 * @param field The field name.
	 * @return True if the field exists.
	 */
	public inline static function hasField(o:Dynamic, field:String):Bool {
		if (o is ICustomReflection) {
			return cast(o, ICustomReflection).reflectHasField(field);
		} else {
			return Reflect.hasField(o, field) #if (hxscript_cppia || hxscript_hl) || declaredBy(o)?.hasMember(field) == true #end;
		}
	}

	#if (hxscript_cppia || hxscript_hl)
	/** @return The class of a script an object is of, when it is compiled. What became of it does not tell what it declares. */
	static function declaredBy(o:Dynamic):Null<ScriptedClass> {
		var world:Null<Environment> = TypeProxy.environment;
		return world == null || !world.substituting || o == null || TypeTools.isClass(o) ? null : world.sourceOf(o);
	}

	/** @return The fields an object holds, of a script's class those it stores something in. */
	static function listed(o:Dynamic):Array<String> {
		var of:Null<ScriptedClass> = declaredBy(o);
		var names:Array<String> = Reflect.fields(o);
		return of == null ? names : names.filter(name -> name.indexOf('@') < 0 && (of.stores(name) || !of.isDeclared(name)));
	}
	#end

	/**
	 * Reads a field's value.
	 *
	 * @param o The object.
	 * @param field The field name.
	 * @return The field value, or null if absent.
	 */
	public inline static function field(o:Dynamic, field:String):Dynamic {
		if (o is ICustomReflection) {
			return cast(o, ICustomReflection).reflectGetField(field);
		} else {
			return Reflect.field(o, field);
		}
	}

	/**
	 * Writes a field's value.
	 *
	 * @param o The object.
	 * @param field The field name.
	 * @param value The value to store.
	 */
	public inline static function setField(o:Dynamic, field:String, value:Dynamic):Void {
		if (o is ICustomReflection) {
			cast(o, ICustomReflection).reflectSetField(field, value);
		} else {
			Reflect.setField(o, field, value);
		}
	}

	/**
	 * Reads a property, honouring getters.
	 *
	 * @param o The object.
	 * @param field The property name.
	 * @return The property value.
	 */
	public inline static function getProperty(o:Dynamic, field:String):Dynamic {
		if (o is ICustomReflection) {
			return cast(o, ICustomReflection).reflectGetProperty(field);
		} else {
			return Reflect.getProperty(o, field);
		}
	}

	/**
	 * Reads a field for a script, which gets a value of an abstract in its box.
	 *
	 * @param o The object.
	 * @param field The field name.
	 * @return The field value, or null if absent.
	 */
	public inline static function kept(o:Dynamic, field:String):Dynamic {
		if (o is ICustomReflection) {
			AbstractTools.keepsBox = true;
			return cast(o, ICustomReflection).reflectGetField(field);
		} else {
			return Reflect.field(o, field);
		}
	}

	/**
	 * Reads a property for a script, which gets a value of an abstract in its box.
	 *
	 * @param o The object.
	 * @param field The property name.
	 * @return The property value.
	 */
	public inline static function keptProperty(o:Dynamic, field:String):Dynamic {
		if (o is ICustomReflection) {
			AbstractTools.keepsBox = true;
			return cast(o, ICustomReflection).reflectGetProperty(field);
		} else {
			return Reflect.getProperty(o, field);
		}
	}

	/**
	 * Writes a property, honouring setters.
	 *
	 * @param o The object.
	 * @param field The property name.
	 * @param value The value to store.
	 */
	public inline static function setProperty(o:Dynamic, field:String, value:Dynamic):Void {
		if (o is ICustomReflection) {
			cast(o, ICustomReflection).reflectSetProperty(field, value);
		} else {
			Reflect.setProperty(o, field, value);
		}
	}

	/**
	 * Lists an object's field names.
	 *
	 * @param o The object.
	 * @return The field names.
	 */
	public inline static function fields(o:Dynamic):Array<String> {
		if (o is ICustomReflection) {
			return cast(o, ICustomReflection).reflectListFields();
		} else {
			return #if (hxscript_cppia || hxscript_hl) listed(o) #else Reflect.fields(o) #end;
		}
	}

	/**
	 * Calls a function with an explicit receiver and argument array.
	 *
	 * @param o The receiver (`this`).
	 * @param func The function to call.
	 * @param args The arguments.
	 * @return The call result.
	 */
	public inline static function callMethod(o:Dynamic, func:haxe.Constraints.Function, args:Array<Dynamic>):Dynamic {
		#if cpp
		/** hxcpp puts the receiver in place of the text a method was read from, a missing one too. */
		if (o == null && Reflect.isFunction(func))
			return untyped (func : Dynamic).__Run(args);
		#end

		return Wide.run(o, #if hl uncast(func) #else func #end, args);
	}

	#if hl
	/**
	 * HashLink itself calls a function that was cast to another type only when it holds a value or takes any arguments.
	 *
	 * @param f A function.
	 * @return The one it was made of where HashLink could not call it, else itself.
	 */
	public static function uncast(f:Dynamic):Dynamic {
		var type:hl.Type = hl.Type.getDynamic(f);
		if (f == null || type.kind != HFun || type.getArgsCount() < 0 || hl.Api.getClosureValue(f) != null)
			return f;

		var plain:Dynamic = hl.Api.noClosure(f);
		return hl.Type.getDynamic(plain).getArgsCount() == type.getArgsCount() ? plain : f;
	}
	#end

	/**
	 * Tests whether a value is a function.
	 *
	 * @param f The value.
	 * @return True if `f` is callable.
	 */
	public inline static function isFunction(f:Dynamic):Bool {
		return Reflect.isFunction(f);
	}

	/**
	 * Compares two values for ordering.
	 *
	 * @param a The first value.
	 * @param b The second value.
	 * @return A negative, zero, or positive result as `a` is less than, equal to, or greater than `b`.
	 */
	public inline static function compare<T>(a:T, b:T):Int {
		#if cpp
		if (Reflect.isEnumValue(a) && TypeProxy.isSame(a, b))
			return 0;
		#end
		return Reflect.compare(a, b);
	}

	/**
	 * Tests whether two values reference the same method closure.
	 *
	 * @param f1 The first function.
	 * @param f2 The second function.
	 * @return True if they are the same method.
	 */
	public static function compareMethods(f1:Dynamic, f2:Dynamic):Bool {
		if (Reflect.compareMethods(f1, f2))
			return true;

		#if cpp
		/** hxcpp does not compare the methods of an array of any kind of values, which are known by their array and name. */
		if (Reflect.isFunction(f1) && Reflect.isFunction(f2) && Reflect.field([], Std.string(f1)) != null)
			return (untyped __cpp__('({0}->__GetHandle() == {1}->__GetHandle())', f1, f2) : Bool) && Std.string(f1) == Std.string(f2);
		#end

		return false;
	}

	/**
	 * Tests whether a value is an anonymous object or class instance.
	 *
	 * @param v The value.
	 * @return True if it is an object.
	 */
	public static function isObject(v:Dynamic):Bool {
		return !(v is ICustomEnumValueType) && Reflect.isObject(v);
	}

	/**
	 * Tests whether a value is an enum value, including scripted ones.
	 *
	 * @param v The value.
	 * @return True if it is an enum value.
	 */
	public inline static function isEnumValue(v:Dynamic):Bool {
		if (v is ICustomEnumValueType)
			return true;
		return Reflect.isEnumValue(v);
	}

	/**
	 * Removes a field from an anonymous object.
	 *
	 * @param o The object.
	 * @param field The field name.
	 * @return True if the field existed and was removed.
	 */
	public inline static function deleteField(o:Dynamic, field:String):Bool {
		return Reflect.deleteField(o, field);
	}

	/**
	 * Shallow-copies an object.
	 *
	 * @param o The object to copy.
	 * @return A shallow copy, or null if `o` is null.
	 */
	public inline static function copy<T>(o:Null<T>):Null<T> {
		return Reflect.copy(o);
	}

	/**
	 * Wraps a function taking an argument array as a variadic callable.
	 *
	 * @param f The function receiving all arguments as an array.
	 * @return A callable that collects its arguments and forwards them to `f`.
	 */
	@:overload(function(f:Array<Dynamic>->Void):Dynamic {})
	/**
	 * @param f A function taking every argument as one array.
	 * @return A function callable with any number of arguments, which packs them into that array.
	 */
	public static function makeVarArgs(f:Array<Dynamic>->Dynamic):Dynamic {
		return Reflect.makeVarArgs(f);
	}
}

/** Implemented by a scripted instance so `ReflectProxy` can read/write/list its script fields. */
interface ICustomReflection {
	/**
	 * @param field The field name.
	 * @return True if the field exists.
	 */
	public function reflectHasField(field:String):Bool;

	/**
	 * @param field The field name.
	 * @return The field value.
	 */
	public function reflectGetField(field:String):Dynamic;

	/**
	 * @param field The field name.
	 * @param value The value to store.
	 * @return The stored value.
	 */
	public function reflectSetField(field:String, value:Dynamic):Dynamic;

	/**
	 * @param property The property name.
	 * @return The property value (via its getter, if any).
	 */
	public function reflectGetProperty(property:String):Dynamic;

	/**
	 * @param property The property name.
	 * @param value The value to store (via its setter, if any).
	 * @return The stored value.
	 */
	public function reflectSetProperty(property:String, value:Dynamic):Dynamic;

	/** @return The instance's field names. */
	public function reflectListFields():Array<String>;
}
