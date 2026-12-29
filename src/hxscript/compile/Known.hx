package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.types.Externs;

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
	 * @param type An enum of the host.
	 * @param constructor One of its constructors.
	 * @param bound What is put in for its type parameters.
	 * @return What that takes, or null when that is not known.
	 */
	public static function takesOf(type:Dynamic, constructor:String, ?bound:Map<String, Kind>):Null<Array<Parameter>> {
		var of:Null<EnumDecl> = Externs.enumOf(type);
		return of == null ? null : Types.parameters(of.constructs.get(constructor)?.arguments ?? [], null, bound);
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
					case KFunction(fn): KCallable(Types.parameters(fn.args, null, bound), Types.kindOf(fn.ret, null, bound));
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
