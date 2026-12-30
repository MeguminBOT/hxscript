package hxscript.hl;

#if (hl && hxscript_hl)
import hxscript.compile.Layout.Machine;
import hxscript.compile.Layout.Plan;
import hxscript.syntax.Expr;

/**
 * What the types of a batch look like to each other once they are HashLink bytecode.
 *
 * The place of a value is the kind of register it is kept in: `Int`, `Float` and `Bool` for those, `Void` for no result
 * and `Dynamic` for everything that is an object. A method of the host keeps what it takes and gives the way the host does,
 * which adds `Single`, `Own` for a result of one type of the host, `Other` for what no script can hold, and a `?` behind
 * the place of an argument that is given by where it lies, because it can be left out.
 */
class Layout extends hxscript.compile.Layout {
	/** What the classes of the host at the end of a chain are to HashLink, by path. */
	var shapes:Map<String, Null<hl.Type>> = [];

	/** @return The class of the host at the end of a type's chain, or null. */
	public function hostTypeOf(plan:Plan):Null<hl.Type> {
		var host:Null<String> = hostOf(plan);
		return host == null ? null : typeOf(host);
	}

	/** @return What a class of the host is to HashLink, or null when there is none of that path. */
	public function typeOf(path:String):Null<hl.Type> {
		if (!shapes.exists(path)) {
			var type:Null<Class<Dynamic>> = hxscript.Config.typeProxy.get(path) ?? Type.resolveClass(path);
			shapes.set(path, type == null ? null : (cast type : hl.BaseType.Class).__type__);
		}
		return shapes.get(path);
	}

	override function placeOfVariable(t:Null<CType>):String {
		return placeOf(t);
	}

	override function machineOfFunction(fn:FunctionDecl, isDynamic:Bool):Machine {
		return {args: [for (arg in fn.args) placeOfArgument(arg)], gives: placeOf(fn.ret), isDynamic: isDynamic};
	}

	override function machineOfMethod(plan:Plan, name:String, fn:FunctionDecl, isDynamic:Bool):Machine {
		var host:Null<hl.Type> = hostTypeOf(plan);
		var shape:Null<Array<Int>> = host == null ? null : Loader.protoShape(host, name);
		if (shape == null)
			return machineOfFunction(fn, isDynamic);

		var gives:String = placeOfKind(shape[1], null);
		return {
			args: [for (i in 3...shape.length) placeOfKind(shape[i], i - 3 < fn.args.length ? fn.args[i - 3].t : null)],
			gives: gives == 'Dynamic' && shape[1] & 0xFF != TypeKind.HDyn ? 'Own' : gives,
			isDynamic: false
		};
	}

	/**
	 * @param kind What `Loader.protoShape` says about something a method of the host takes or gives.
	 * @param t The type a script writes for it, or null.
	 * @return Its place.
	 */
	static function placeOfKind(kind:Int, t:Null<CType>):String {
		return switch (kind & 0xFF) {
			case TypeKind.HVoid: 'Void';
			case TypeKind.HI32: 'Int';
			case TypeKind.HF32: 'Single';
			case TypeKind.HF64: 'Float';
			case TypeKind.HBool: 'Bool';
			case TypeKind.HRef: (kind >> 8 == 0 ? placeOf(t) : placeOfKind(kind >> 8, null)) + '?';
			case TypeKind.HDyn | TypeKind.HFun | TypeKind.HObj | TypeKind.HArray | TypeKind.HVirtual | TypeKind.HDynObj | TypeKind.HEnum | TypeKind.HNull: 'Dynamic';
			case _: 'Other';
		}
	}

	/** @return The place of an argument, which has to be able to be null where it may be left out. */
	public static function placeOfArgument(arg:Argument):String {
		return arg.opt == true || arg.value != null ? 'Dynamic' : placeOf(arg.t);
	}

	/** @return The place of a value of a written type. */
	public static function placeOf(t:Null<CType>):String {
		return t == null ? 'Dynamic' : switch (t) {
			case CTPath([name = 'Int' | 'Float' | 'Bool' | 'Void'], _): name;
			case _: 'Dynamic';
		}
	}
}
#end
