package hxscript.runtime;

import Reflect as HaxeReflect;
import Type as HaxeType;
import hxscript.error.ErrorKind;
import hxscript.error.InterpException;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.types.Members;
import hxscript.types.TypeTools;

/**
 * A host object's field, read or written by name from a compiled body.
 *
 * `Reflect.getProperty` answers null for a null object and `Reflect.setProperty` does nothing. With
 * `Config.strictNullAccess` both raise here instead, with the interpreter's text, so a compiled body
 * stops at the line an interpreted one stops at. Without it they keep doing what they always did.
 */
@:keep
class Fields {
	/**
	 * @param type An enum.
	 * @param name One of its constructors that takes something.
	 * @return The function that makes a value with it.
	 */
	public static function maker(type:Dynamic, name:String):Dynamic {
		var isHost:Bool = TypeTools.isEnumType(type);
		return HaxeReflect.makeVarArgs((args:Array<Dynamic>) -> TypeProxy.createEnum(type, name, isHost ? Members.whole(type, name, args) : args));
	}

	/**
	 * @param o The object.
	 * @param f The field.
	 * @return Its value, through its getter if it has one.
	 */
	public static function get(o:Dynamic, f:String):Dynamic {
		if (o == null) {
			if (Config.strictNullAccess)
				nullAccess(f);
			return null;
		}

		var v:Dynamic = ReflectProxy.getProperty(o, f);
		return #if hl Elements.read(o, f, v) #else v #end;
	}

	/**
	 * @param o The object.
	 * @param f The field.
	 * @param v What to store, through its setter if it has one.
	 * @return The value stored, because an assignment is an expression.
	 */
	public static function set(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (o == null && Config.strictNullAccess)
			nullAccess(f);

		ReflectProxy.setProperty(o, f, v);
		return v;
	}

	/**
	 * Writes a field as an assignment does, and answers what the assignment is worth: what its setter returned, or
	 * the value where nothing stands in between.
	 *
	 * @param o The object or class.
	 * @param f The field.
	 * @param v The value.
	 * @return What the assignment answers.
	 */
	public static function assign(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (o is ICustomReflection)
			return (cast o : ICustomReflection).reflectSetProperty(f, v);

		#if cpp
		if (o == null)
			return v;

		/** A static property answers what it was given instead of what its setter returned. */
		if (!(o is Class))
			return put(o, f, v);
		#end

		#if hl
		if (v is hl.types.ArrayDyn)
			Elements.fitArray(v, o, f);
		else if (Reflect.isFunction(v))
			v = Elements.fitFunction(v, o, f);
		#end

		var isAccessed:Bool = #if cpp o is Class && HaxeType.getClassFields(o).contains('set_' + f) #else o is Class || HaxeType.getClass(o) != null #end;
		if (isAccessed) {
			var setter:Dynamic = HaxeReflect.field(o, 'set_' + f);
			if (HaxeReflect.isFunction(setter))
				return HaxeReflect.callMethod(o, setter, [v]);
		}

		Reflect.setProperty(o, f, v);
		return v;
	}

	#if cpp
	/** What `__GetType` answers for a structure, and for a class. */
	static inline var STRUCTURE:Int = 4;
	#end

	/** @return Whether something that is not null is a structure, which keeps what it is given just as it is. */
	public static inline function isStructure(o:Dynamic):Bool {
		#if cpp
		var type:Int = untyped o.__GetType();
		return type == STRUCTURE && !(o is Class);
		#else
		return false;
		#end
	}

	#if cpp
	/** Hands a value to an object, which gives it to its setter if it has one. */
	public static inline function put(o:Dynamic, f:String, v:Dynamic):Dynamic {
		return untyped __cpp__("::Dynamic({0}->__SetField({1}, {2}, ::hx::paccAlways))", o, f, v);
	}
	#end

	/** @return What a field keeps, past the function that reads it. */
	public static function stored(o:Dynamic, f:String):Dynamic {
		var v:Dynamic = ReflectProxy.field(o, f);
		return #if hl Elements.read(o, f, v) #else v #end;
	}

	/** Writes what a field keeps, past the function that writes it, and answers the value. */
	public static function store(o:Dynamic, f:String, v:Dynamic):Dynamic {
		ReflectProxy.setField(o, f, v);
		return v;
	}

	/** @param f The field a null object was asked for. */
	static function nullAccess(f:String):Void {
		throw new InterpException(null, 'Null access to field ' + f, null, ENullAccess(f));
	}
}
