package hxscript.proxy;

import haxe.rtti.Meta;
import hxscript.syntax.Expr;
import hxscript.types.*;

/**
 * A stand-in for `haxe.rtti.Meta` inside scripts, which answers for the types the host was compiled with. What a script
 * tagged its own types with is read from their declarations.
 */
@:keep
@:access(hxscript.types)
class MetaProxy {
	/**
	 * @param t A class, an interface or an enum.
	 * @return What it is tagged with: an array of arguments for each name, or null for a name without any.
	 */
	public static function getType(t:Dynamic):Dynamic {
		var own:Dynamic = declared(t);

		if (own is ScriptedClass)
			return entries((cast own : ScriptedClass).decl.meta, own);
		if (own is ScriptedInterface)
			return entries((cast own : ScriptedInterface).decl.meta, own);
		if (own is ScriptedEnum)
			return entries((cast own : ScriptedEnum).decl.meta, own);

		return Meta.getType(t);
	}

	/**
	 * @param t A class.
	 * @return What each of its statics is tagged with, by name.
	 */
	public static function getStatics(t:Dynamic):Dynamic {
		var own:Dynamic = declared(t);

		if (own is ScriptedClass)
			return members((cast own : ScriptedClass).decl.fields, true, own);
		if (own is IScriptedType)
			return {};

		return Meta.getStatics(t);
	}

	/**
	 * @param t A class, an interface or an enum.
	 * @return What each of its fields or constructors is tagged with, by name, a class's constructor as `_`.
	 */
	public static function getFields(t:Dynamic):Dynamic {
		var own:Dynamic = declared(t);

		if (own is ScriptedClass)
			return members((cast own : ScriptedClass).decl.fields, false, own);
		if (own is ScriptedInterface)
			return members((cast own : ScriptedInterface).decl.fields, false, own);

		if (own is ScriptedEnum) {
			var found:Dynamic = {};
			for (name => construct in (cast own : ScriptedEnum).decl.constructs)
				put(found, name, construct.meta, own);
			return found;
		}

		return Meta.getFields(t);
	}

	/**
	 * @param t A type as a script has it.
	 * @return The script's declaration of it, also for the class compiled from one, or `t`.
	 */
	static function declared(t:Dynamic):Dynamic {
		if (t is ScriptedTypedef)
			return declared((cast t : ScriptedTypedef).alias);

		#if (hxscript_cppia || hxscript_hl)
		if (!(t is IScriptedType) && TypeProxy.environment != null && (TypeTools.isClass(t) || t is Enum)) {
			var written:Null<IScriptedType> = TypeProxy.environment.resolve(TypeTools.pathOf(t));
			if (written != null)
				return written;
		}
		#end

		return t;
	}

	/**
	 * @param fields The fields of a type.
	 * @param statics Whether its statics are asked for, or the others.
	 * @param owner The type.
	 * @return The tags of each field that has any.
	 */
	static function members(fields:Array<FieldDecl>, statics:Bool, owner:IScriptedType):Dynamic {
		var found:Dynamic = {};
		for (field in fields)
			if (field.access.contains(AStatic) == statics)
				put(found, field.name == 'new' ? '_' : field.name, field.meta, owner);
		return found;
	}

	/** Adds the tags of a member under its name, when it has any. */
	static function put(into:Dynamic, name:String, meta:Metadata, owner:IScriptedType):Void {
		var tags:Dynamic = entries(meta, owner);
		if (Reflect.fields(tags).length > 0)
			Reflect.setField(into, name, tags);
	}

	/**
	 * @param meta What is written in front of a declaration.
	 * @param owner The type it belongs to.
	 * @return The arguments by name. What starts with a colon is for the compiler, and is not kept.
	 */
	static function entries(meta:Metadata, owner:IScriptedType):Dynamic {
		var found:Dynamic = {};

		if (meta != null)
			for (entry in meta) {
				if (StringTools.startsWith(entry.name, ':'))
					continue;

				var given:Null<Array<Dynamic>> = null;
				if (entry.params != null && entry.params.length > 0)
					given = [for (param in entry.params) owner.module.interp.expr(param)];
				Reflect.setField(found, entry.name, given);
			}

		return found;
	}
}
