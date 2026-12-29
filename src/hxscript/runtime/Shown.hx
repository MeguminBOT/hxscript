package hxscript.runtime;

#if (hl || cpp)
import hxscript.types.AbstractTools;
import hxscript.types.IScriptedInstance;
import hxscript.types.ScriptedClass;

/**
 * Shows the host what an object the interpreter made has of its own, where the host reads or writes it by name: one that
 * takes a structure, or `Reflect` in a library that is given the object.
 *
 * On HashLink only what is read and what goes through `Reflect.setProperty` gets here.
 */
@:keep
@:access(hxscript.types.IScriptedInstance)
@:access(hxscript.types.ScriptedClass)
class Shown {
	/** @return Whether a class of a script declares a member for an object. */
	public static function has(o:IScriptedInstance, name:String):Bool {
		if (o.__vars == null || !o.__vars.exists(name))
			return false;

		var type:Null<ScriptedClass> = o.__base;
		while (type != null) {
			for (field in type.decl.fields)
				if (field.name == name)
					return !field.access.contains(AStatic);
			type = type.extending is ScriptedClass ? cast type.extending : null;
		}
		return false;
	}

	/**
	 * @param o An object the interpreter made.
	 * @param name One of its members.
	 * @param isAsked Whether a getter answers for it.
	 * @return What it holds, or null.
	 */
	public static function get(o:IScriptedInstance, name:String, isAsked:Bool):Dynamic {
		if (!has(o, name))
			return null;

		var slot:Variable = o.__vars.get(name);
		return AbstractTools.opened(isAsked && slot.get != null ? o.__interp.getLocal(name, o.__vars) : slot.a ?? slot.r);
	}

	/**
	 * @param o An object the interpreter made, which has the member.
	 * @param name The member.
	 * @param v What it is to hold.
	 * @param isAsked Whether a setter is called for it.
	 * @return What it holds then.
	 */
	public static function set(o:IScriptedInstance, name:String, v:Dynamic, isAsked:Bool):Dynamic {
		if (isAsked)
			return AbstractTools.opened(o.__interp.setLocal(name, v, o.__vars));
		return o.reflectSetField(name, v);
	}

	#if hl
	@:hlNative("std", "field_name") static function nameOf(hash:Int):hl.Bytes {
		return null;
	}

	/** @return What `get` answers for a name by its hash. For `set_x` that is a function that writes `x`. */
	public static function find(o:IScriptedInstance, hash:Int):Dynamic {
		if (o.__vars == null)
			return null;

		var name:String = @:privateAccess String.fromUCS2(nameOf(hash));
		if (StringTools.startsWith(name, 'set_') && !has(o, name)) {
			var stored:String = name.substr(4);
			return has(o, stored) ? (v:Dynamic) -> set(o, stored, v, true) : null;
		}
		return get(o, name, false);
	}
	#end
}
#end
