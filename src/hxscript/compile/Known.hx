package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.runtime.Interp;
import hxscript.types.Externs;
import hxscript.types.Members;

/** What the members of the types everybody uses take and answer, see `Externs`, in the terms of the pass. */
class Known {
	/**
	 * @param kind What a value is.
	 * @param name One of its members.
	 * @return What that holds, or null when that is not known.
	 */
	public static function fieldOf(kind:Kind, name:String):Null<Kind> {
		return switch (Types.solid(kind)) {
			case KText: member('String', name, [], false);
			case KArray(of, _): member('Array', name, [of], false);
			case KMap(key, of): member('Map', name, [key, of], false);
			case KHost('haxe.ds.StringMap', [of]): member('Map', name, [KText, of], false);
			case KHost('haxe.ds.IntMap', [of]): member('Map', name, [KInt, of], false);
			case KHost('haxe.ds.ObjectMap' | 'haxe.ds.EnumValueMap', [key, of]): member('Map', name, [key, of], false);
			case KHost(path, params): member(path, name, params, false);
			case _: null;
		}
	}

	/**
	 * @param path A type.
	 * @param name One of its statics.
	 * @return What that holds, or null when that is not known.
	 */
	public static inline function staticOf(path:String, name:String):Null<Kind> {
		return member(path, name, [], true);
	}

	/**
	 * @param kind What a value is.
	 * @param name One of its members.
	 * @param within Whose names the types are read with.
	 * @return What that holds where the host declares it, or null when that is not known.
	 */
	public static function hosted(kind:Kind, name:String, within:Interp):Null<Kind> {
		return switch (Types.solid(kind)) {
			case KHost(path, params):
				var bound:Map<String, Kind> = Types.bind(Members.params(path), [for (param in params) Types.kept(param)]);
				told(Members.member(path, name, false), within, bound);
			case KClass(type, params): ofBase(type, params, name, within);
			case KInterface(type, _): behind(type, name, within);
			case _: null;
		}
	}

	/** @return Whether it is told what a value of a class of the host with type parameters has for them. */
	public static function isFilled(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KHost(path, params): params.length > 0 && params.length == Members.params(path).length;
			case KClass(type, params): Types.hostGiven(type, params) != null;
			case _: false;
		}
	}

	/** @return What a member holds that an interface of a script has from one of the host it extends, or null when that is not known. */
	static function behind(type:hxscript.types.ScriptedInterface, name:String, within:Interp):Null<Kind> {
		var hosted:Array<String> = [];
		hxscript.types.ScriptedInterface.gather(type, hosted);
		for (path in hosted) {
			var t:Null<CType> = Members.member(path, name, false);
			if (t != null)
				return told(t, within, null);
		}
		return null;
	}

	/** @return What a member holds that a class of a script has from the class of the host it extends, or null when that is not known. */
	static function ofBase(type:hxscript.types.ScriptedClass, params:Array<Kind>, name:String, within:Interp):Null<Kind> {
		var above:Dynamic = type;
		while (above is hxscript.types.ScriptedClass)
			above = (cast above : hxscript.types.ScriptedClass).extending;
		return above is Class ? hostedBy(cast above, name, false, within, Types.hostGiven(type, params)) : null;
	}

	/**
	 * @param type A class of the host.
	 * @param name One of its members, or `new`.
	 * @param isStatic Whether that is a static.
	 * @param within Whose names the types are read with.
	 * @param bound What is put in for the type parameters of the class, or null.
	 * @return What that holds, or null when that is not known.
	 */
	public static function hostedBy(type:Null<Class<Dynamic>>, name:String, isStatic:Bool, within:Interp, ?bound:Map<String, Kind>):Null<Kind> {
		return told(Members.of(type, name, isStatic), within, bound);
	}

	static function told(t:Null<CType>, within:Interp, bound:Null<Map<String, Kind>>):Null<Kind> {
		if (t == null)
			return null;

		var kind:Kind = Types.kindOf(t, within, bound);
		switch (kind) {
			case KCallable(takes, _): marked(takes);
			case _:
		}
		return kind;
	}

	/** @return The parameters, each with the mark that a function of the host has them. */
	static function marked(takes:Array<Parameter>):Array<Parameter> {
		for (param in takes)
			param.isHosted = true;
		return takes;
	}

	/** @return What a function takes, or null when a kind is none. */
	public static function taken(kind:Null<Kind>):Null<Array<Parameter>> {
		return switch (kind) {
			case KCallable(takes, _): takes;
			case _: null;
		}
	}

	/** @return What a function of the host answers. That is no more than told, and nothing where it answers nothing. */
	public static function given(kind:Null<Kind>):Kind {
		return switch (kind) {
			case KCallable(_, KVoid | KParameter(_, _)): KUnknown;
			case KCallable(_, gives): Types.loosened(gives);
			case _: KUnknown;
		}
	}

	/** @return What a constructor of an enum of the host takes, as far as that is told, or null. */
	public static function constructed(type:Enum<Dynamic>, constructor:String, within:Interp):Null<Array<Parameter>> {
		return taken(told(Members.member(Type.getEnumName(type), constructor, true), within, null));
	}

	/**
	 * @param type An enum of the host.
	 * @param constructor One of its constructors.
	 * @param bound What is put in for its type parameters.
	 * @return What that takes, or null when that is not known.
	 */
	public static function takesOf(type:Dynamic, constructor:String, ?bound:Map<String, Kind>):Null<Array<Parameter>> {
		var of:Null<EnumDecl> = Externs.enumOf(type);
		return of == null ? null : marked(Types.parameters(of.constructs.get(constructor)?.arguments ?? [], null, bound));
	}

	static function member(path:String, name:String, params:Array<Kind>, isStatic:Bool):Null<Kind> {
		var type:Null<ClassDecl> = Externs.find(path);
		if (type == null)
			return null;

		var bound:Map<String, Kind> = Types.bind(type.params, [for (param in params) Types.kept(param)]);
		for (field in type.fields)
			if (field.name == name && field.access.contains(AStatic) == isStatic)
				return switch (field.kind) {
					case KVar(v): Types.kindOf(v.type, null, bound);
					case KFunction(fn): KCallable(marked(Types.parameters(fn.args, null, bound)), Types.kindOf(fn.ret, null, bound));
				}

		return null;
	}

	/**
	 * @param kind What a value is.
	 * @return Whether everything it has is known, so that a name that is not known is none of its members.
	 */
	public static function isWhole(kind:Kind):Bool {
		return switch (Types.solid(kind)) {
			case KText | KInt | KFloat | KBool | KArray(_, _) | KMap(_, _): true;
			case _: false;
		}
	}
}
#end
