package hxscript.runtime;

#if (hxscript_cppia || hxscript_hl)
import haxe.Unserializer;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Gaps.Gap;
import hxscript.syntax.Expr;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeParams;
import hxscript.types.Ways;
import hxscript.Environment;

/** The type parameters of something compiled, as its bytecode writes them down. */
typedef Declared = {
	/** Their names. */
	var names:Array<String>;

	/** The type parameter each is constrained to, or null where that is no other one. */
	var by:Array<Null<String>>;

	/** The types of what it takes, null for each that names no type parameter. */
	var takes:Array<Null<CType>>;

	/** What a class gives for those of its base, or null. */
	var above:Null<Array<CType>>;
}

/**
 * What is given for the type parameters in reach of compiled code: for those of a function, and behind them for those of the
 * object it runs on, one after the other for its class and each of the bases.
 */
@:access(hxscript.runtime.Interp)
class Givens {
	/** The class the type parameters are named in. */
	var home:String;

	/** What they are. */
	var declared:Declared;

	/** What is given for each, or null where that is not known. */
	var given:Array<Null<CType>>;

	/** What else is in reach. */
	var more:Null<Givens> = null;

	/**
	 * @param home The class the type parameters are named in.
	 * @param declared What they are.
	 * @param given What is known to be given for each, or null.
	 * @param args What the function or the constructor was given, which tells the rest.
	 */
	function new(home:String, declared:Declared, given:Null<Array<Null<CType>>>, args:Array<Dynamic>) {
		this.home = home;
		this.declared = declared;
		this.given = given = given == null ? [for (_ in declared.names) null] : given;
		if (given.contains(null))
			for (i => arg in args)
				if (arg != null && declared.takes[i] != null)
					TypeParams.compare(declared.takes[i], Ways.shownBy(arg), declared.names, given);
	}

	/** What was read so far of what bytecode writes down. */
	static var known:Map<String, Dynamic> = [];

	/** @return What a text in bytecode stands for. */
	static function read(text:String):Dynamic {
		var made:Dynamic = known.get(text);
		if (made == null)
			known.set(text, made = Unserializer.run(text));
		return made;
	}

	/**
	 * Begins a function that asks what its type parameters stand for.
	 *
	 * @param f The function.
	 * @param home The class it is written in.
	 * @param text What it declares.
	 * @param of What is given for those of the object it runs on, or null.
	 * @param args What it was called with.
	 * @param isAsked Whether that counts too, not only what it is handed.
	 * @return What is in its reach.
	 */
	public static function received(f:String, home:String, text:String, of:Null<Givens>, args:Array<Dynamic>, isAsked:Bool):Null<Givens> {
		if (!isAsked && !TypeParams.isHanded(f))
			return of;

		var declared:Declared = read(text);
		var made:Givens = new Givens(home, declared, TypeParams.received(f, declared.names.length), args);
		made.more = of;
		return made;
	}

	/**
	 * Begins the constructor of a class whose objects keep what is given for their type parameters.
	 *
	 * @param held What the object keeps so far, which is null for the first of its constructors.
	 * @param home The class.
	 * @param text What it declares.
	 * @param args What the constructor was given.
	 * @param isAsked Whether that counts too, not only what is handed on.
	 * @return What the object keeps from now on.
	 */
	public static function begun(held:Null<Givens>, home:String, text:String, args:Array<Dynamic>, isAsked:Bool):Null<Givens> {
		if (!isAsked && held == null && TypeParams.made?.of != home)
			return null;

		var declared:Declared = read(text);
		if (held == null)
			return new Givens(home, declared, TypeParams.takenBy(home), args);

		var last:Givens = held;
		while (last.more != null)
			last = last.more;
		var above:Null<Array<CType>> = last.declared.above;
		last.more = new Givens(home, declared, above == null ? null : last.all(above, last.home), args);
		return held;
	}

	/**
	 * @param from Where a type parameter is named.
	 * @param name The type parameter.
	 * @return What is given for it, or for the one it is constrained to when only that is known. Null when neither is.
	 */
	function of(from:String, name:String):Null<CType> {
		var at:Null<Givens> = this;
		while (at != null) {
			var index:Int = at.home == from ? at.declared.names.indexOf(name) : -1;
			if (index >= 0)
				return at.given[index] ?? (at.declared.by[index] == null ? null : of(from, at.declared.by[index]));
			at = at.more;
		}
		return null;
	}

	/** @return Some types with what is given in the place of the type parameters in them, and null for each nothing is known of. */
	function all(types:Array<Null<CType>>, from:String):Array<Null<CType>> {
		return [for (t in types) TypeParams.mentions(t) ? within(t, from) : t];
	}

	function within(t:CType, from:String):Null<CType> {
		var names:Array<String> = [];
		TypeParams.name(t, names);
		var full:CType = TypeParams.filled(t, names, [for (name in names) of(from, name)]);
		return TypeParams.isName(full) ? null : full;
	}

	/**
	 * @param text Some types, as bytecode writes them down.
	 * @param by What is given for the type parameters in them, or null.
	 * @param from Where they are written.
	 * @return The types.
	 */
	public static function types(text:String, by:Null<Givens>, from:String):Array<Null<CType>> {
		var list:Array<Null<CType>> = read(text);
		return by == null ? [for (t in list) TypeParams.isName(t) ? null : t] : by.all(list, from);
	}

	/**
	 * @param by What is given for the type parameters in reach, or null.
	 * @param from Where one is named.
	 * @param name That one.
	 * @param args What a constructor takes.
	 * @return An object of the type that is given for it.
	 */
	public static function make(by:Null<Givens>, from:String, name:String, args:Array<Dynamic>):Dynamic {
		var t:Null<CType> = by?.of(from, name);
		return switch (t) {
			case CTPath(path, params) if (path[0] != 'Dynamic'):
				var reader:Null<Interp> = readerAt(from);
				reader == null ? TypeProxy.createInstance(TypeProxy.resolveClass(path.join('.')), args) : reader.cnew(path.join('.'), args, t);
			case _: Compiled.unknown(name);
		}
	}

	/**
	 * @param by What is given for the type parameters in reach, or null.
	 * @param from Where one is named.
	 * @param name That one.
	 * @return The constant that is given for it.
	 */
	public static function constant(by:Null<Givens>, from:String, name:String):Dynamic {
		return switch (by?.of(from, name)) {
			case CTExpr({e: EConst(CInt(v))}): v;
			case CTExpr({e: EConst(CFloat(v))}): v;
			case CTExpr({e: EConst(CString(v))}): v;
			case CTExpr(e): readerAt(from)?.expr(e) ?? Compiled.unknown(name);
			case _: Compiled.unknown(name);
		}
	}

	/**
	 * @param by What is given for the type parameters in reach, or null.
	 * @param from Where one is named.
	 * @param name That one.
	 * @return What a list of such values has where nothing was put.
	 */
	public static function gap(by:Null<Givens>, from:String, name:String):Gap {
		return switch (by?.of(from, name)) {
			case CTPath(['Null'], _) | CTOpt(_): GNull;
			case CTPath(['Int'], _): GWhole;
			case CTPath(['Float'], _): GNumber;
			case CTPath(['Bool'], _): GTruth;
			case _: GShown;
		}
	}

	/** @return What reads names the way a class of a script does, or null when no world has the class. */
	static function readerAt(home:String):Null<Interp> {
		var world:Null<Environment> = TypeProxy.environment;
		if (world == null)
			return null;

		var type:Dynamic = world.resolve(home);
		if (type is ScriptedClass)
			return (cast type : ScriptedClass).interp;
		for (module in world.modules)
			return module.interp;
		return null;
	}
}
#end
